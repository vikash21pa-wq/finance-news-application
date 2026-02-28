import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/news_provider.dart';
import '../widgets/article_card.dart';
import '../widgets/category_bar.dart';
import '../widgets/featured_card.dart';
import '../widgets/shimmer_loading.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsProvider>().fetchHeadlines();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'News Daily',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Search',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Consumer<NewsProvider>(
        builder: (context, provider, _) => Column(
          children: [
            const SizedBox(height: 4),
            CategoryBar(
              selected: provider.selectedCategory,
              onSelected: provider.setCategory,
            ),
            const SizedBox(height: 4),
            Expanded(child: _buildBody(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(NewsProvider provider) {
    if (provider.isLoading && provider.articles.isEmpty) {
      return const ShimmerLoading();
    }

    if (provider.error != null && provider.articles.isEmpty) {
      return _ErrorView(
        message: provider.error!,
        onRetry: provider.refresh,
      );
    }

    final articles = provider.articles;
    if (articles.isEmpty) {
      return const Center(child: Text('No articles found.'));
    }

    return RefreshIndicator(
      onRefresh: provider.refresh,
      child: ListView.builder(
        // index 0 → featured card (articles[0])
        // index 1..n-1 → article cards (articles[1..n-1])
        itemCount: articles.length,
        itemBuilder: (context, index) {
          if (index == 0) return FeaturedCard(article: articles.first);
          return ArticleCard(article: articles[index]);
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 64,
              color: cs.error.withValues(alpha:0.8),
            ),
            const SizedBox(height: 16),
            Text(
              'Could not load news',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurface.withValues(alpha:0.55),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
