import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/transfer_status.dart';
import '../../domain/tool.dart';
import '../tools_controller.dart';

/// One tool: its name, what is known about its version, and the button that
/// downloads or updates it.
class ToolRow extends StatelessWidget {
  const ToolRow({
    super.key,
    required this.tool,
    required this.state,
    required this.onInstall,
  });

  final Tool tool;
  final ToolState state;
  final VoidCallback onInstall;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final failure = state.failure;
    return Row(
      spacing: 16,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(_name(l10n), style: theme.textTheme.titleSmall),
              Text(_role(l10n), style: theme.textTheme.bodySmall),
              Text(_status(l10n)),
              if (failure != null)
                Text(
                  describeToolFailure(l10n, failure),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              if (state.phase == ToolPhase.downloading)
                _Progress(
                  fraction: state.download?.fraction,
                  label: _status(l10n),
                ),
            ],
          ),
        ),
        SizedBox(width: AppDimensions.cellButtonWidth, child: _action(l10n)),
      ],
    );
  }

  Widget _action(AppLocalizations l10n) {
    if (state.isUnsupported || !state.isWanted && !state.isBusy) {
      return const SizedBox.shrink();
    }
    return FilledButton.tonal(
      onPressed: state.isBusy ? null : onInstall,
      child: Text(
        state.installed == null ? l10n.toolDownload : l10n.toolUpdate,
      ),
    );
  }

  String _name(AppLocalizations l10n) => switch (tool) {
    Tool.adb => l10n.toolAdbName,
    Tool.scrcpy => l10n.toolScrcpyName,
  };

  String _role(AppLocalizations l10n) => switch (tool) {
    Tool.adb => l10n.toolAdbRole,
    Tool.scrcpy => l10n.toolScrcpyRole,
  };

  String _status(AppLocalizations l10n) {
    final download = state.download;
    return switch (state.phase) {
      ToolPhase.checking => l10n.toolChecking,
      ToolPhase.downloading =>
        download == null
            ? l10n.toolDownloading
            : l10n.toolDownloadingStats(describeCopy(l10n, download)),
      ToolPhase.installing => l10n.toolInstalling,
      ToolPhase.idle => _idleStatus(l10n),
    };
  }

  String _idleStatus(AppLocalizations l10n) {
    final installed = state.installed;
    if (state.isUnsupported) {
      return l10n.toolUnsupported;
    }
    if (installed == null) {
      return l10n.toolNotDownloaded;
    }
    final latest = state.latest;
    if (state.hasUpdate && latest != null) {
      return '${l10n.toolVersion(installed.version)} · '
          '${l10n.toolUpdateAvailable(latest.version)}';
    }
    return state.isUpToDate
        ? '${l10n.toolVersion(installed.version)} · ${l10n.toolUpToDate}'
        : l10n.toolVersion(installed.version);
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.fraction, required this.label});

  final double? fraction;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: LinearProgressIndicator(
      value: fraction,
      semanticsLabel: label,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

/// The message for a failure, in words the user can act on.
String describeToolFailure(AppLocalizations l10n, ToolFailure failure) =>
    switch (failure) {
      ToolFailure.network => l10n.toolFailureNetwork,
      ToolFailure.noChecksum => l10n.toolFailureNoChecksum,
      ToolFailure.checksumMismatch => l10n.toolFailureChecksumMismatch,
      ToolFailure.damagedArchive => l10n.toolFailureDamagedArchive,
      ToolFailure.storage => l10n.toolFailureStorage,
    };
