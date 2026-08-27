import 'dart:async';
import 'package:klean_app/core/logging/app_log.dart';

import 'package:flutter/material.dart';
import 'package:klean_app/services/budget_service.dart';
import 'package:klean_app/services/recent_search_service.dart';
import 'package:klean_app/services/search_service.dart';

class ExploreSearchViewModel extends ChangeNotifier {
  static const int _maxRecentItems = 3;

  final SearchService _searchService;
  final RecentSearchService _recentSearchService;
  final BudgetService _budgetService;

  ExploreSearchViewModel({
    SearchService? searchService,
    RecentSearchService? recentSearchService,
    BudgetService? budgetService,
  }) : _searchService = searchService ?? SearchService(),
       _recentSearchService = recentSearchService ?? RecentSearchService(),
       _budgetService = budgetService ?? BudgetService();

  final TextEditingController searchController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();

  Timer? _searchDebounce;
  bool _isSearching = false;
  bool _isInitialized = false;
  List<SearchResultItem> _results = const [];
  List<String> _recentSearches = const [];
  double? _budget;

  bool get isSearching => _isSearching;
  List<SearchResultItem> get results => _results;
  List<String> get recentSearches => _recentSearches;
  double? get budget => _budget;

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
    await loadRecentSearches();
    await loadBudget();
  }

  Future<void> loadBudget() async {
    try {
      final value = await _budgetService.getBudget();
      _budget = value;
      budgetController.text = value == null ? '' : _formatBudget(value);
    } catch (e) {
      AppLog.d('loadBudget failed', e);
      _budget = null;
      budgetController.text = '';
    }

    notifyListeners();

    final activeQuery = searchController.text.trim();
    if (activeQuery.isNotEmpty) {
      await runSearch(activeQuery);
    }
  }

  Future<bool> setBudgetFromInput(String rawInput) async {
    final parsed = _parseBudget(rawInput);
    if (parsed == null) {
      if (rawInput.trim().isEmpty) {
        _budget = null;
        budgetController.text = '';
        notifyListeners();
        final activeQuery = searchController.text.trim();
        if (activeQuery.isNotEmpty) {
          await runSearch(activeQuery);
        }
        await _budgetService.clearBudget();
        return true;
      }

      budgetController.text = _budget == null ? '' : _formatBudget(_budget!);
      notifyListeners();
      return false;
    }

    _budget = parsed;
    budgetController.text = _formatBudget(parsed);
    notifyListeners();

    final activeQuery = searchController.text.trim();
    if (activeQuery.isNotEmpty) {
      await runSearch(activeQuery);
    }

    try {
      await _budgetService.setBudget(parsed);
      return true;
    } catch (e) {
      AppLog.d('setBudgetFromInput failed', e);
      return false;
    }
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
      _recentSearches = values.take(_maxRecentItems).toList();
    } catch (e) {
      AppLog.d('loadRecentSearches failed', e);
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
    } catch (e) {
      AppLog.d('removeRecentSearch failed', e);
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
      final matches = await _searchService.searchAll(
        trimmed,
        maxBudget: _budget,
      );
      _results = matches;
    } catch (e) {
      AppLog.d('runSearch failed', e);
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
    } catch (e) {
      AppLog.d('_recordRecentSearch failed', e);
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

  String _formatBudget(double value) {
    return value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
  }

  double? _parseBudget(String input) {
    final cleaned = input.replaceAll(RegExp(r'[^0-9.]'), '').trim();
    if (cleaned.isEmpty) return null;

    final parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite || parsed < 0) {
      return null;
    }

    return parsed;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    budgetController.dispose();
    super.dispose();
  }
}
