import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:news_app/controllers/bookmark_controller.dart';
import 'package:news_app/models/news_articles.dart';
import 'package:news_app/routes/app_pages.dart';
import 'package:news_app/utils/app_colors.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:timeago/timeago.dart' as timeago;

class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({super.key});

  String cleanHtml(String htmlString) {
    final RegExp exp = RegExp(r'<[^>]+>', multiLine: true, caseSensitive: false);
    var cleaned = htmlString.replaceAll(exp, ' ').trim();
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');
    cleaned = cleaned.replaceAll('. ', '.\n\n');
    return cleaned;
  }

  @override
  Widget build(BuildContext context) {
    final NewsArticles article = Get.arguments as NewsArticles;
    final BookmarkController bookmarkController = Get.find<BookmarkController>();

    void shareArticle() {
      if (article.url != null) {
        Share.share(
          '${article.title ?? 'Check out this news'}\n\n${article.url}',
          subject: article.title,
        );
      }
    }

    void copyLink() {
      if (article.url == null) return;
      Clipboard.setData(ClipboardData(text: article.url!));
      Get.snackbar(
        'Success',
        'Link copied to clipboard',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }

    Future<void> openInBrowser() async {
      if (article.url != null) {
        final Uri url = Uri.parse(article.url!);
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } else {
          Get.snackbar(
            'Error',
            "Couldn't open the link",
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    }

    Widget buildBlurIcon({
      required IconData icon,
      required VoidCallback onTap,
      Color color = Colors.white,
    }) {
      return ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
        
Builder(
  builder: (_) {
    String? imageUrl = article.urlToImage;
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        width: double.infinity,
        height: 350,
        color: AppColors.divider,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_rounded,
          size: 80,
          color: Colors.grey,
        ),
      );
    }

    if (!imageUrl.startsWith('http')) {
      imageUrl = 'https:$imageUrl';
    }
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: 350,
      placeholder: (context, url) => Container(
        color: AppColors.divider,
        child: const Center(child: CircularProgressIndicator()),
      ),
      errorWidget: (context, url, error) => Container(
        color: AppColors.divider,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_rounded,
          size: 50,
          color: Colors.grey,
        ),
      ),
    );
  },
),


          // Overlay gradient
          Container(
            height: 380,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.transparent,
                  Colors.black.withOpacity(0.5),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Tombol atas (back, share, more)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildBlurIcon(
                    icon: Icons.arrow_back,
                    onTap: () => Get.toNamed(Routes.HOME),
                  ),
                  Row(
                    children: [
                      buildBlurIcon(icon: Icons.share, onTap: shareArticle),
                      const SizedBox(width: 10),
                      buildBlurIcon(
                        icon: Icons.more_vert,
                        onTap: () {
                          showMenu(
                            context: context,
                            position:
                                const RelativeRect.fromLTRB(1000, 80, 16, 0),
                            items: [
                              PopupMenuItem(
                                value: 'copy_link',
                                child: const Text('Copy Link'),
                                onTap: copyLink,
                              ),
                              PopupMenuItem(
                                value: 'open_browser',
                                child: const Text('Open in Browser'),
                                onTap: openInBrowser,
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Konten bawah (scrollable sheet)
          DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.65,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, -3),
                    ),
                  ],
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (article.source?.name != null)
                            Text(
                              article.source!.name!,
                              style: const TextStyle(
                                color: Colors.brown,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                                decorationThickness: 2,
                              ),
                            ),
                          const SizedBox(width: 12),
                          if (article.publishedAt != null)
                            Text(
                              timeago.format(
                                  DateTime.parse(article.publishedAt!)),
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Text(
                        article.title ?? '',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (article.description != null)
                        Text(
                          cleanHtml(article.description!),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            height: 1.5,
                          ),
                        ),
                      const SizedBox(height: 20),

                      if (article.content != null) ...[
                        const Text(
                          'Content',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cleanHtml(article.content!),
                          style: const TextStyle(fontSize: 16, height: 1.6),
                        ),
                      ],

                      const SizedBox(height: 24),
                      if (article.url != null)
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: openInBrowser,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.secondary,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Read full article',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Obx(() {
                              final isBookmarked =
                                  bookmarkController.isBookmarked(article);
                              return GestureDetector(
                                onTap: () {
                                  final isNowBookmarked =
                                      bookmarkController.toggleBookmark(article);
                                  Get.rawSnackbar(
                                    message: isNowBookmarked
                                        ? 'Added to Bookmarks'
                                        : 'Removed from Bookmarks',
                                    backgroundColor:
                                        AppColors.primary.withOpacity(0.8),
                                    snackPosition: SnackPosition.BOTTOM,
                                    margin: const EdgeInsets.all(12),
                                    borderRadius: 12,
                                    duration: const Duration(seconds: 2),
                                  );
                                },
                                child: Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                    color: isBookmarked
                                        ? AppColors.secondary.withOpacity(0.9)
                                        : Colors.grey[200],
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isBookmarked
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                    color: isBookmarked
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
