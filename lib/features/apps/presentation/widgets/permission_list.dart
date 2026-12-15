import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';
import '../../domain/app_info.dart';

/// Runtime permissions, each with a button showing and changing its state.
class PermissionList extends StatelessWidget {
  const PermissionList({
    super.key,
    required this.permissions,
    required this.onChanged,
  });

  /// Null while they are being read.
  final List<AppPermission>? permissions;

  /// Null disables the buttons.
  final void Function(AppPermission permission, {required bool granted})?
  onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      if (permissions?.isEmpty ?? false) Text(context.l10n.noPermissions),
      for (final permission in permissions ?? const <AppPermission>[])
        // Read as one: the permission, then its state.
        MergeSemantics(
          key: ValueKey(permission.name),
          child: Row(
            spacing: 8,
            children: [
              Expanded(child: Text(permission.title)),
              SizedBox(
                width: AppDimensions.cellButtonWidth,
                child: _button(context, permission),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _button(BuildContext context, AppPermission permission) {
    final change = onChanged;
    final toggle = change == null
        ? null
        : () => change(permission, granted: !permission.isGranted);
    return permission.isGranted
        ? FilledButton.tonalIcon(
            onPressed: toggle,
            icon: const Icon(Icons.check),
            label: Text(context.l10n.allowed),
          )
        : OutlinedButton(onPressed: toggle, child: Text(context.l10n.denied));
  }
}
