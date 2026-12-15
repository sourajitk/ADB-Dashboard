import 'dart:io';

import '../../../core/safe_change_notifier.dart';
import '../data/http_downloads.dart';
import '../data/tool_catalog.dart';
import '../data/tool_store.dart';
import '../domain/tool.dart';

enum ToolPhase { idle, checking, downloading, installing }

/// Everything known about one tool.
final class ToolState {
  const ToolState({
    this.installed,
    this.latest,
    this.isUnsupported = false,
    this.phase = ToolPhase.idle,
    this.percent,
    this.failure,
  });

  final InstalledTool? installed;

  /// The newest version found by the last check, if there was one.
  final ToolRelease? latest;

  /// True when the last check found no build for this computer.
  final bool isUnsupported;
  final ToolPhase phase;

  /// How much of the download is done, 0 to 100, or null when not known.
  final int? percent;
  final ToolFailure? failure;

  bool get isBusy => phase != ToolPhase.idle;

  bool get hasUpdate {
    final latest = this.latest;
    final installed = this.installed;
    return latest != null &&
        installed != null &&
        compareVersions(latest.version, installed.version) > 0;
  }

  /// A check has found that the version in use is the newest.
  bool get isUpToDate {
    final latest = this.latest;
    final installed = this.installed;
    return latest != null &&
        installed != null &&
        compareVersions(latest.version, installed.version) <= 0;
  }

  /// Whether downloading would give something new, as far as is known.
  bool get isWanted => !isUnsupported && (installed == null || hasUpdate);

  ToolState copyWith({
    InstalledTool? installed,
    ToolRelease? latest,
    bool? isUnsupported,
    ToolPhase? phase,
    int? percent,
    ToolFailure? failure,
    bool clearFailure = false,
    bool clearPercent = false,
  }) => ToolState(
    installed: installed ?? this.installed,
    latest: latest ?? this.latest,
    isUnsupported: isUnsupported ?? this.isUnsupported,
    phase: phase ?? this.phase,
    percent: clearPercent ? null : percent ?? this.percent,
    failure: clearFailure ? null : failure ?? this.failure,
  );
}

/// Downloads, installs and checks for updates of the tools the app uses.
final class ToolsController extends SafeChangeNotifier {
  ToolsController({
    required this._catalog,
    required this._downloader,
    required this._store,
  });

  final ToolCatalog _catalog;
  final ToolDownloader _downloader;
  final ToolStore _store;

  Map<Tool, ToolState> _states = {
    for (final tool in Tool.values) tool: const ToolState(),
  };

  ToolState stateOf(Tool tool) => _states[tool]!;

  /// Where downloaded tools are kept.
  String get folder => _store.folder;

  /// The downloaded program, or null if there is none.
  String? pathOf(Tool tool) => stateOf(tool).installed?.executable;

  bool get isBusy => _states.values.any((state) => state.isBusy);

  /// Whether some tool is missing or known to be out of date.
  bool get hasWanted => _states.values.any((state) => state.isWanted);

  /// Whether some tool has not been downloaded at all.
  bool get hasMissing => _states.values.any(
    (state) => !state.isUnsupported && state.installed == null,
  );

  /// Reads what is already downloaded. No network is used.
  Future<void> load() async {
    for (final tool in Tool.values) {
      final installed = await _store.installed(tool);
      _states = {
        ..._states,
        tool: ToolState(installed: installed, latest: stateOf(tool).latest),
      };
    }
    notifyListeners();
  }

  /// Asks what the newest versions are.
  Future<void> checkForUpdates() async {
    for (final tool in Tool.values) {
      if (!stateOf(tool).isBusy) {
        await _check(tool);
      }
    }
  }

  /// Downloads every tool that is missing or out of date, one after another.
  Future<void> installWanted() async {
    for (final tool in Tool.values) {
      final state = stateOf(tool);
      if (state.isWanted && !state.isBusy) {
        await install(tool);
      }
    }
  }

  Future<void> _check(Tool tool) async {
    _update(
      tool,
      (state) => state.copyWith(phase: ToolPhase.checking, clearFailure: true),
    );
    try {
      final latest = await _catalog.latest(tool);
      _states = {
        ..._states,
        tool: ToolState(
          installed: stateOf(tool).installed,
          latest: latest,
          isUnsupported: latest == null,
        ),
      };
    } on ToolException catch (error) {
      _update(
        tool,
        (state) =>
            state.copyWith(phase: ToolPhase.idle, failure: error.failure),
      );
      return;
    }
    notifyListeners();
  }

  /// Downloads the newest version of [tool] and starts using it.
  Future<void> install(Tool tool) async {
    if (stateOf(tool).isBusy) {
      return;
    }
    _update(
      tool,
      (state) => state.copyWith(
        phase: ToolPhase.downloading,
        clearFailure: true,
        clearPercent: true,
      ),
    );
    File? archive;
    try {
      final release = stateOf(tool).latest ?? await _catalog.latest(tool);
      if (release == null) {
        _update(
          tool,
          (state) => state.copyWith(phase: ToolPhase.idle, isUnsupported: true),
        );
        return;
      }
      archive = await _downloader.download(
        release,
        onProgress: (received, total) => _progress(tool, received, total),
      );
      _update(tool, (s) => s.copyWith(phase: ToolPhase.installing));
      final installed = await _store.install(release, archive);
      _states = {
        ..._states,
        tool: ToolState(installed: installed, latest: release),
      };
      notifyListeners();
    } on ToolException catch (error) {
      _update(
        tool,
        (state) => state.copyWith(
          phase: ToolPhase.idle,
          failure: error.failure,
          clearPercent: true,
        ),
      );
    } finally {
      await _remove(archive);
    }
  }

  /// Tells listeners only when a whole percent has passed, as a download
  /// reports many times a second.
  void _progress(Tool tool, int received, int? total) {
    final percent = total == null || total <= 0
        ? null
        : (received * 100 ~/ total).clamp(0, 100);
    if (percent != stateOf(tool).percent) {
      _update(
        tool,
        (state) => percent == null
            ? state.copyWith(clearPercent: true)
            : state.copyWith(percent: percent),
      );
    }
  }

  void _update(Tool tool, ToolState Function(ToolState state) change) {
    _states = {..._states, tool: change(stateOf(tool))};
    notifyListeners();
  }

  Future<void> _remove(File? file) async {
    try {
      await file?.delete();
    } on FileSystemException {
      // The download folder is the app's own; a leftover does no harm.
    }
  }
}
