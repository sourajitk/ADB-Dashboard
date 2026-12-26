import 'package:material_ui/material_ui.dart';

import '../../../../shared/file_dialogs.dart';
import '../../../../shared/file_name.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../../../shared/transfer_status.dart';
import '../../../apps/presentation/widgets/apk_progress.dart';
import '../../../apps/presentation/widgets/install_messages.dart';
import '../overview_controller.dart';

class TransferCard extends StatelessWidget {
  const TransferCard({
    super.key,
    required this.overview,
    required this.dialogs,
  });

  final OverviewController overview;
  final FileDialogs dialogs;

  Future<void> _install(BuildContext context) async {
    final path = await dialogs.pickFile(extensions: ['apk']);
    if (path != null && context.mounted) {
      await reportInstall(context, fileName(path), overview.install(path));
    }
  }

  Future<void> _send(BuildContext context) async {
    final path = await dialogs.pickFile();
    if (path != null && context.mounted) {
      await report(
        context,
        overview.upload(path),
        success: context.l10n.fileSent,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isBusy = overview.isBusy;
    return SectionCard(
      title: l10n.filesCardTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(l10n.filesCardBody),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: isBusy ? null : () => _install(context),
                icon: const Icon(Icons.android),
                label: Text(l10n.installApk),
              ),
              OutlinedButton.icon(
                onPressed: isBusy ? null : () => _send(context),
                icon: const Icon(Icons.upload_file),
                label: Text(l10n.sendFile),
              ),
            ],
          ),
          if (overview.transfer case final transfer?)
            TransferStatus(transfer: transfer),
          if (overview.installing case final install?)
            ApkProgress(install: install),
        ],
      ),
    );
  }
}
