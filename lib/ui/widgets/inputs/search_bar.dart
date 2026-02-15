import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class KleanSearchBar extends StatefulWidget {
  const KleanSearchBar({super.key});

  @override
  State<KleanSearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<KleanSearchBar> {
  String searchQuery = '';
  void handleSearch(String query) {
      setState(() {
        searchQuery = query;
      });
    }
    
  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search for food, restaurants, etc.',
        prefixIcon: Icon(Icons.search, color: KleanColors.inactive,),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: KleanColors.textWhite,
      ),
      onChanged: handleSearch,
    );
  }
}