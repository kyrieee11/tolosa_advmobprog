import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/article_model.dart';
import '../widgets/custom_text.dart';

class ArticleDetailScreen extends StatelessWidget {
  final Article article;

  const ArticleDetailScreen({
    super.key,
    required this.article,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Article Details'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: article.title,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),

            SizedBox(height: 16.h),

            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: 18.sp,
                ),
                SizedBox(width: 6.w),
                CustomText(
                  text: 'User ID: ${article.userId}',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),

            SizedBox(height: 24.h),

            CustomText(
              text: article.body,
              fontSize: 16,
            ),
          ],
        ),
      ),
    );
  }
}