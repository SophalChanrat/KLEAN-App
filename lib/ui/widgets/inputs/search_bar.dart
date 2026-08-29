import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class KleanSearchBar extends StatefulWidget {
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final String hintText;
  final bool readOnly;

  const KleanSearchBar({
    super.key,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.controller,
    this.hintText = 'Search for food, restaurants, etc.',
    this.readOnly = false,
  });

  @override
  State<KleanSearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<KleanSearchBar> {
  String searchQuery = '';

  void handleSearch(String query) {
    setState(() {
      searchQuery = query;
    });
    widget.onChanged?.call(query);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: const Icon(Icons.search, color: KleanColors.inactive),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: KleanColors.textWhite,
      ),
      onChanged: handleSearch,
      onSubmitted: (value) {
        widget.onSubmitted?.call(value);
      },
    );
  }
}
