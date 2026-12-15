import 'package:material_ui/material_ui.dart';

import '../../../../app/services.dart';
import '../../../../core/adb/adb_client.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../../../shared/section_card.dart';
import '../app_settings.dart';

/// Shows which adb program is in use and lets the user change it.
class AdbCard extends StatefulWidget {
  const AdbCard({super.key, required this.services});

  final AppServices services;

  @override
  State<AdbCard> createState() => _AdbCardState();
}

class _AdbCardState extends State<AdbCard> {
  late final Future<String> _version;

  @override
  void initState() {
    super.initState();
    _version = _readVersion();
  }

  /// The first line of `adb version`, which also shows that adb works.
  Future<String> _readVersion() async {
    final output = await widget.services.adb.output(['version']);
    return output.split('\n').first.trim();
  }

  Future<void> _choose() async {
    final path = await widget.services.dialogs.pickFile();
    if (path != null) {
      await widget.services.settings.chooseAdb(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = widget.services.settings;
    return SectionCard(
      title: l10n.adbProgram,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          SelectableText(
            settings.adbPath ?? l10n.adbMissingTitle,
            style: monospace,
          ),
          Text(switch (settings.adbSource) {
            AdbSource.chosen => l10n.adbChosen,
            AdbSource.downloaded => l10n.adbDownloaded,
            AdbSource.system || AdbSource.none => l10n.adbDetected,
          }),
          _buildVersion(context),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: _choose,
                icon: const Icon(Icons.folder_open),
                label: Text(l10n.locateAdb),
              ),
              if (settings.isAdbChosen)
                OutlinedButton(
                  onPressed: settings.useDetectedAdb,
                  child: Text(l10n.useDetectedAdb),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVersion(BuildContext context) => FutureBuilder<String>(
    future: _version,
    builder: (context, snapshot) {
      final error = snapshot.error;
      if (error is AdbException) {
        return Text(
          describeError(context.l10n, error),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        );
      }
      return Text(snapshot.data ?? '…');
    },
  );
}
