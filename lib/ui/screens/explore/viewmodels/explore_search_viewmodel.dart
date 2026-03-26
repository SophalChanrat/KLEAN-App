import 'dart:async';

import 'package:flutter/material.dart';
import 'package:klean_app/services/recent_search_service.dart';
import 'package:klean_app/services/search_service.dart';

class ExploreSearchViewModel extends ChangeNotifier {
  static const int _maxRecentItems = 8;

  final SearchService _searchService;
  final RecentSearchService _recentSearchService;

  ExploreSearchViewModel({
    SearchService? searchService,
    RecentSearchService? recentSearchService,
  })  : _searchService = searchService ?? SearchService(),
        _recentSearchService = recentSearchService ?? RecentSearchService();

  final TextEditingController searchController = TextEditingController();

  Timer? _searchDebounce;
  bool _isSearching = false;
  bool _isInitialized = false;
  List<SearchResultItem> _results = const [];
  List<String> _recentSearches = const [];

  bool get isSearching => _isSearching;
  List<SearchResultItem> get results => _results;
  List<String> get recentSearches => _recentSearches;

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
    await loadRecentSearches();
  }

  void onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      runSearch(query);
    });
  }

  Future<void> loadRecentSearches() async {
    try {
      final values = await _recentSearchService.getRecentSearches();
      _recentSearches = values;
    } catch (_) {
      _recentSearches = const [];
    }
    notifyListeners();
  }

  Future<void> onSearchSubmitted(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    await _recordRecentSearch(trimmed);
    await runSearch(trimmed);
  }

  Future<void> recordRecentFromResult(SearchResultItem result) async {
    await _recordRecentSearch(_recentLabelForResult(result));
  }

  void onRecentSearchTap(String term) {
    searchController.text = term;
    searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: term.length),
    );
    runSearch(term);
  }

  Future<void> removeRecentSearch(String term) async {
    try {
      await _recentSearchService.removeRecentSearch(term);
      await loadRecentSearches();
    } catch (_) {
      // Keep the screen interactive even if persistence fails.
    }
  }

  Future<void> runSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _isSearching = false;
      _results = const [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      final matches = await _searchService.searchAll(trimmed);
      _results = matches;
    } catch (_) {
      _results = const [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  Future<void> _recordRecentSearch(String term) async {
    final normalized = term.trim();
    if (normalized.isEmpty) return;

    _upsertRecentInMemory(normalized);

    try {
      await _recentSearchService.addRecentSearch(
        normalized,
        maxItems: _maxRecentItems,
      );
    } catch (_) {
      // Do not block search UX if persistence fails.
    }
  }

  void _upsertRecentInMemory(String term) {
    final normalized = term.trim();
    if (normalized.isEmpty) return;

    final next = _recentSearches
        .where((item) => item.trim().toLowerCase() != normalized.toLowerCase())
        .toList();
    next.insert(0, normalized);
    if (next.length > _maxRecentItems) {
      next.removeRange(_maxRecentItems, next.length);
    }

    _recentSearches = next;
    notifyListeners();
  }

  String _recentLabelForResult(SearchResultItem result) {
    final title = result.title.trim();
    final restaurantId = (result.restaurantId ?? '').trim();

    if (title.isNotEmpty && title != restaurantId) {
      return title;
    }

    final query = searchController.text.trim();
    if (query.isNotEmpty && query != restaurantId) {
      return query;
    }

    return 'Restaurant';
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.dispose();
  }
}