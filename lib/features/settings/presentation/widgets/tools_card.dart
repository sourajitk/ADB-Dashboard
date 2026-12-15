import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../../tools/presentation/tools_controller.dart';
import '../../../tools/presentation/widgets/tools_panel.dart';

/// Downloads adb and scrcpy and checks for newer versions.
class ToolsCard extends StatelessWidget {
  const ToolsCard({super.key, required this.tools});

  final ToolsController tools;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.toolsTitle,
    child: ToolsPanel(tools: tools),
  );
}
