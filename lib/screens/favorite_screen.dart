import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/news_provider.dart';
import '../widgets/news_item.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tin tức yêu thích'),
      ),
      body: Consumer<NewsProvider>(
        builder: (ctx, newsProvider, child) {
          final favorites = newsProvider.favoriteItems;

          if (favorites.isEmpty) {
            return const Center(
              child: Text('Chưa có bài viết yêu thích nào.'),
            );
          }

          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (ctx, i) => NewsItem(news: favorites[i]),
          );
        },
      ),
    );
  }
}
