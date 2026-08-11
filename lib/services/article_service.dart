import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';
import '../models/article_model.dart';

class ArticleService {
  Future<List<Article>> getAllArticle() async {
    try {
      final response = await http.get(
        Uri.parse('$host/posts'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        return data
            .map((json) => Article.fromJson(json))
            .toList();
      } else {
        throw Exception(
          'Failed to load articles. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Failed to load articles: $e');
    }
  }
}