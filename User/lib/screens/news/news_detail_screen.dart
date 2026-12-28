import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/api_providers.dart';
import '../../widgets/api_error_state.dart';

class NewsDetailScreen extends ConsumerWidget {
  final String articleId;

  const NewsDetailScreen({super.key, required this.articleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final article = ref.watch(newsArticleProvider(articleId));

    return Scaffold(
      appBar: AppBar(title: const Text('Berita')),
      body: article.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ApiErrorState(
              error: error,
              onRetry: () => ref.invalidate(newsArticleProvider(articleId)),
            ),
          ),
        ),
        data: (item) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.network(
                  item.imageUrl!,
                  height: 230,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _imagePlaceholder(),
                ),
              )
            else
              _imagePlaceholder(),
            const SizedBox(height: 20),
            Text(
              item.category.replaceAll('_', ' ').toUpperCase(),
              style: const TextStyle(
                color: AppTheme.primary,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Text(
              [
                if (item.author != null && item.author!.isNotEmpty)
                  item.author!,
                if (item.publishedAt != null)
                  MaterialLocalizations.of(context).formatMediumDate(
                    item.publishedAt!.toLocal(),
                  ),
              ].join(' • '),
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
              ),
            ),
            const Divider(height: 30),
            Text(
              item.summary,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 18),
            SelectableText(
              item.content,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() => Container(
    width: double.infinity,
    height: 230,
    decoration: BoxDecoration(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(18),
    ),
    alignment: Alignment.center,
    child: const Icon(
      Icons.newspaper_outlined,
      size: 48,
      color: AppTheme.primary,
    ),
  );
}
