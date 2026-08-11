import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/article_model.dart';
import '../services/article_service.dart';
import '../widgets/custom_text.dart';
import 'article_detail_screen.dart';

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  final ArticleService _articleService = ArticleService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Article>> _articlesFuture;

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    _articlesFuture = _articleService.getAllArticle();

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Article> _filterArticles(List<Article> articles) {
    if (_searchQuery.isEmpty) {
      return articles;
    }

    return articles.where((article) {
      return article.title.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  Future<void> _refreshArticles() async {
    setState(() {
      _articlesFuture = _articleService.getAllArticle();
    });

    await _articlesFuture;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Article>>(
      future: _articlesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 50.sp,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  SizedBox(height: 12.h),
                  CustomText(
                    text: 'Failed to load articles.',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  CustomText(
                    text: 'Please check your internet connection and try again.',
                    fontSize: 14,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton.icon(
                    onPressed: _refreshArticles,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        }

        final articles = snapshot.data ?? [];
        final filteredArticles = _filterArticles(articles);

        return RefreshIndicator(
          onRefresh: _refreshArticles,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              16.w,
              16.h,
              16.w,
              24.h,
            ),
            children: [
              // Search bar
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search articles...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: _searchController.clear,
                          icon: const Icon(Icons.clear),
                        )
                      : null,
                  filled: true,
                  fillColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              SizedBox(height: 16.h),

              // Search result information
              if (_searchQuery.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: CustomText(
                    text:
                        '${filteredArticles.length} article${filteredArticles.length == 1 ? '' : 's'} found',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),

              // No articles from API
              if (articles.isEmpty)
                SizedBox(
                  height: 300.h,
                  child: const Center(
                    child: Text('No articles available.'),
                  ),
                )

              // No search results
              else if (filteredArticles.isEmpty)
                SizedBox(
                  height: 300.h,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 50.sp,
                        ),
                        SizedBox(height: 12.h),
                        CustomText(
                          text: 'No articles found',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        SizedBox(height: 6.h),
                        CustomText(
                          text: 'Try searching for another title.',
                          fontSize: 14,
                        ),
                      ],
                    ),
                  ),
                )

              // Article cards
              else
                ...filteredArticles.map(
                  (article) => _buildArticleCard(
                    context,
                    article,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildArticleCard(
    BuildContext context,
    Article article,
  ) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ArticleDetailScreen(
                article: article,
              ),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: article.title,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              SizedBox(height: 8.h),

              CustomText(
                text: article.body,
                fontSize: 14,
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withValues(alpha: 0.75),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),

              SizedBox(height: 12.h),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomText(
                    text: 'Read more',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 13.sp,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}