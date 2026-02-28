import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/article.dart';

class NewsServiceException implements Exception {
  final String message;
  const NewsServiceException(this.message);

  @override
  String toString() => message;
}

class NewsService {
  static final NewsService _instance = NewsService._();
  factory NewsService() => _instance;
  NewsService._();

  final _client = http.Client();

  Future<List<Article>> fetchTopHeadlines({
    String category = 'general',
    int page = 1,
  }) =>
      _get(ApiConfig.topHeadlines(category: category, page: page));

  Future<List<Article>> search({required String query, int page = 1}) {
    if (query.trim().isEmpty) return Future.value([]);
    return _get(ApiConfig.everything(query: query, page: page));
  }

  Future<List<Article>> _get(String url) async {
    String effectiveUrl = url;
    
    // NewsAPI free plan does not allow requests from web browsers (CORS policies).
    // We use a CORS proxy to bypass this restriction on the web.
    if (kIsWeb) {
      effectiveUrl = 'https://api.allorigins.win/raw?url=${Uri.encodeComponent(url)}';
    }

    try {
      final response = await _client
          .get(Uri.parse(effectiveUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 401) {
        throw const NewsServiceException(
          'Invalid API key.\nGet a free key at newsapi.org/register',
        );
      }
      if (response.statusCode == 429) {
        throw const NewsServiceException(
          'Rate limit reached. Please try again later.',
        );
      }
      if (response.statusCode != 200) {
        throw NewsServiceException('Server error (${response.statusCode})');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['status'] != 'ok') {
        throw NewsServiceException(
          (body['message'] as String?) ?? 'Unknown API error',
        );
      }

      return (body['articles'] as List)
          .cast<Map<String, dynamic>>()
          .map(Article.fromJson)
          .where((a) => a.title.isNotEmpty && a.title != '[Removed]')
          .toList();
    } on NewsServiceException {
      rethrow;
    } catch (e) {
      throw NewsServiceException('Network error: $e');
    }
  }
}
