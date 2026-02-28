import 'package:flutter/foundation.dart';

import '../models/article.dart';
import '../services/news_service.dart';

class NewsProvider extends ChangeNotifier {
  final _service = NewsService();

  // Headlines per category
  final _articles = <String, List<Article>>{};
  final _loading = <String, bool>{};
  String _category = 'general';
  String? _error;

  // Search
  List<Article> _searchResults = [];
  bool _searchLoading = false;
  String? _searchError;
  String _lastQuery = '';

  static const List<String> categories = [
    'general',
    'business',
    'technology',
    'science',
    'health',
    'sports',
    'entertainment',
  ];

  // --- Headlines ---
  String get selectedCategory => _category;
  List<Article> get articles => _articles[_category] ?? [];
  bool get isLoading => _loading[_category] ?? false;
  String? get error => _error;

  Future<void> fetchHeadlines({bool refresh = false}) async {
    final cat = _category;
    if (_loading[cat] == true) return;
    if (!refresh && _articles.containsKey(cat)) return;

    _loading[cat] = true;
    _error = null;
    notifyListeners();

    try {
      _articles[cat] = await _service.fetchTopHeadlines(category: cat);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading[cat] = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    if (_category == category) return;
    _category = category;
    notifyListeners();
    fetchHeadlines();
  }

  Future<void> refresh() => fetchHeadlines(refresh: true);

  // --- Search ---
  List<Article> get searchResults => _searchResults;
  bool get searchLoading => _searchLoading;
  String? get searchError => _searchError;

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed == _lastQuery) return;
    _lastQuery = trimmed;

    if (trimmed.isEmpty) {
      _searchResults = [];
      _searchError = null;
      notifyListeners();
      return;
    }

    _searchLoading = true;
    _searchError = null;
    notifyListeners();

    try {
      _searchResults = await _service.search(query: trimmed);
    } catch (e) {
      _searchError = e.toString();
    } finally {
      _searchLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    _searchError = null;
    _lastQuery = '';
    notifyListeners();
  }
}
