import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/news_provider.dart';
import '../widgets/article_card.dart';
import '../widgets/shimmer_loading.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    // Clear search state when leaving screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) return;
      // provider already disposed if screen is gone
    });
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() => _query = value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) context.read<NewsProvider>().search(value);
    });
  }

  void _clear() {
    _controller.clear();
    setState(() => _query = '');
    context.read<NewsProvider>().clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: (v) {
            _debounce?.cancel();
            context.read<NewsProvider>().search(v);
          },
          decoration: InputDecoration(
            hintText: 'Search news...',
            border: InputBorder.none,
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: _clear,
                  )
                : null,
          ),
        ),
      ),
      body: Consumer<NewsProvider>(
        builder: (context, provider, _) {
          if (provider.searchLoading) {
            return const ShimmerLoading();
          }

          if (provider.searchError != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded,
                        size: 56, color: cs.error),
                    const SizedBox(height: 12),
                    Text(
                      provider.searchError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cs.onSurface.withValues(alpha:0.6)),
                    ),
                  ],
                ),
              ),
            );
          }

          if (provider.searchResults.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _query.isEmpty
                        ? Icons.search_rounded
                        : Icons.search_off_rounded,
                    size: 72,
                    color: cs.onSurface.withValues(alpha:0.2),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _query.isEmpty
                        ? 'Search for any topic'
                        : 'No results for "$_query"',
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha:0.45),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: provider.searchResults.length,
            itemBuilder: (context, index) =>
                ArticleCard(article: provider.searchResults[index]),
          );
        },
      ),
    );
  }
}
