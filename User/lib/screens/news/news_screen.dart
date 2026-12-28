import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../model/api/news_article.dart';
import '../../providers/api_providers.dart';
import '../../widgets/api_error_state.dart';
import '../../widgets/empty_state.dart';

class NewsScreen extends ConsumerStatefulWidget {
  const NewsScreen({super.key});

  @override
  ConsumerState<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends ConsumerState<NewsScreen> {
  String category = 'All';
  final searchController = TextEditingController();
  bool showSearch = false;

  static const _categories = <String, String?>{
    'All': null,
    'Liga 1': 'liga1',
    'Liga 2': 'liga2',
    'National Team': 'national_team',
    'Transfer': 'transfer',
  };

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = (
      category: _categories[category],
      search: searchController.text.trim().isEmpty
          ? null
          : searchController.text.trim(),
    );
    final news = ref.watch(newsProvider(filter));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Football News',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang berita',
            onPressed: () => ref.invalidate(newsProvider(filter)),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Cari berita',
            onPressed: () => setState(() {
              showSearch = !showSearch;
              if (!showSearch) searchController.clear();
            }),
            icon: Icon(showSearch ? Icons.close : Icons.search),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'LATEST UPDATES',
            style: TextStyle(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Football Stories',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          if (showSearch) ...[
            const SizedBox(height: 18),
            TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari berita...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.keys.map((item) {
                final selected = category == item;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(item),
                    selected: selected,
                    onSelected: (_) => setState(() => category = item),
                    selectedColor: AppTheme.primary,
                    backgroundColor: AppTheme.surface,
                    side: BorderSide.none,
                    labelStyle: TextStyle(
                      color: selected ? Colors.black : Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 25),
          news.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(30),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => ApiErrorState(
              error: error,
              onRetry: () => ref.invalidate(newsProvider(filter)),
            ),
            data: (articles) => articles.isEmpty
                ? const EmptyState(
                    icon: Icons.newspaper_outlined,
                    title: 'Belum ada artikel berita',
                    description:
                        'Artikel yang diterbitkan akan muncul di sini.',
                  )
                : Column(
                    children: articles
                        .map((article) => _articleCard(context, article))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _articleCard(BuildContext context, NewsArticle article) {
    final publishedAt = article.publishedAt?.toLocal();

    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/news/${article.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.imageUrl != null && article.imageUrl!.isNotEmpty)
              Image.network(
                article.imageUrl!,
                width: double.infinity,
                height: 190,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _imagePlaceholder(),
              )
            else
              _imagePlaceholder(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _categoryLabel(article.category).toUpperCase(),
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    article.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    article.summary,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    [
                      if (article.author != null &&
                          article.author!.isNotEmpty)
                        article.author!,
                      if (publishedAt != null)
                        DateFormat('dd MMM yyyy · HH:mm').format(publishedAt),
                    ].join(' • '),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 190,
      color: AppTheme.surfaceLight,
      alignment: Alignment.center,
      child: const Icon(
        Icons.newspaper_outlined,
        size: 42,
        color: AppTheme.primary,
      ),
    );
  }

  String _categoryLabel(String category) => switch (category) {
    'liga1' => 'Liga 1',
    'liga2' => 'Liga 2',
    'national_team' => 'National Team',
    'transfer' => 'Transfer',
    _ => category,
  };
}
