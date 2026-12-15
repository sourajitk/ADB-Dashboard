import 'package:material_ui/material_ui.dart';

/// The one search box used by every page.
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    decoration: InputDecoration(
      hintText: hint,
      // Keeps the icon clear of the rounded end. The decorator adds 4 px
      // before the text, which makes the gap to the hint 8 px.
      prefixIcon: const Padding(
        padding: EdgeInsetsDirectional.only(start: 16, end: 4),
        child: Icon(Icons.search, size: 20),
      ),
    ),
    onChanged: onChanged,
  );
}
