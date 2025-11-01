import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:news_app/controllers/bookmark_controller.dart';
import 'package:news_app/controllers/news_controller.dart';
import 'package:news_app/routes/app_pages.dart';
import 'package:news_app/utils/app_colors.dart';

class BookmarkScreen extends StatelessWidget {
  final BookmarkController bookmarkController = Get.find<BookmarkController>();
  final NewsController newsController = Get.find<NewsController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
          ),
          onPressed: () {
               final newsController = Get.find<NewsController>();
    newsController.onItemTapped(0); 
            Get.toNamed('/home'); // ⬅️ balik ke Home
          },
        ),
        title: const Text(
          'Bookmarks',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Divider(color: Colors.black, height: 1.0, thickness: 1.0),
        ),
      ),

      // === BODY ===
      body: SafeArea(
        child: Obx(() {
          final bookmarks = bookmarkController.bookmarks;

          if (bookmarks.isEmpty) {
            return const Center(
              child: Text(
                'No news available',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          // 📰 Daftar bookmark
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: bookmarks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final article = bookmarks[index];

              return GestureDetector(
                onTap: () {
                  Get.toNamed(Routes.NEWS_DETAIL, arguments: article);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🖼️ Gambar artikel
                      if (article.urlToImage != null &&
                          article.urlToImage!.isNotEmpty)
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: Image.network(
                            article.urlToImage!,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  height: 180,
                                  color: Colors.grey[200],
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                  ),
                                ),
                          ),
                        ),

                      // 📰 Konten artikel
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              article.source?.name ?? "Unknown Source",
                              style: TextStyle(
                                color: Colors.brown[700],
                                fontSize: 13,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              article.title ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              article.description ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // 🔖 Tombol hapus bookmark
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    bookmarkController.toggleBookmark(article);
                                    Get.snackbar(
                                      "Removed",
                                      "Article removed from bookmarks",
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.white,
                                      colorText: Colors.black87,
                                      margin: const EdgeInsets.all(12),
                                      duration: const Duration(seconds: 2),
                                    );
                                  },
                                  child: Icon(
                                    Icons.bookmark_remove_rounded,
                                    size: 22,
                                    color: Colors.brown[800],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ),

      // === BOTTOM NAV ===
    );
  }
}
