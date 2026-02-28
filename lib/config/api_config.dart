/// NewsAPI configuration.
/// Get a free API key at: https://newsapi.org/register
class ApiConfig {
  static const String apiKey = '4db6383f0fac48928fb4c7779042f478';
  static const String baseUrl = 'https://newsapi.org/v2';

  static String topHeadlines({
    String category = 'general',
    String country = 'us',
    int page = 1,
    int pageSize = 20,
  }) =>
      '$baseUrl/top-headlines'
      '?country=$country'
      '&category=$category'
      '&page=$page'
      '&pageSize=$pageSize'
      '&apiKey=$apiKey';

  static String everything({
    required String query,
    int page = 1,
    int pageSize = 20,
    String language = 'en',
    String sortBy = 'publishedAt',
  }) =>
      '$baseUrl/everything'
      '?q=${Uri.encodeComponent(query)}'
      '&language=$language'
      '&sortBy=$sortBy'
      '&page=$page'
      '&pageSize=$pageSize'
      '&apiKey=$apiKey';
}
