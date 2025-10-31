import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:news_app/controllers/news_controller.dart';
import 'package:news_app/models/news_articles.dart';
import 'package:news_app/routes/app_pages.dart';

class SearchScreen extends StatefulWidget {
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();
  final NewsController newsController = Get.find<NewsController>();

  var hasSearched = false.obs;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void clearSearch() {
    searchController.clear();
    hasSearched.value = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: Row(
          children: [
            Expanded(
              child: TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  hintText: 'Search news...',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  if (value.trim().isEmpty) {
                    hasSearched.value = false;
                    newsController.articles.clear();
                  } else {
                    hasSearched.value = true;
                    newsController.searchNews(value);
                    newsController.addToHistory(value);
                  }
                },
              ),
            ),
            Obx(
              () => hasSearched.value
                  ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: clearSearch,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1.0),
          child: Divider(height: 1, thickness: 1, color: Colors.black),
        ),
      ),

      // 👇 Semua UI utama masuk di dalam Obx biar reactive
      body: Obx(() {
        // 🔹 Kalau belum search apa-apa
        if (!hasSearched.value) {
          if (newsController.recentSearches.isEmpty) {
            return const Center(
              child: Text(
                'Start typing to search news',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          // 🔹 Kalau ada history
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Recent Searches + Clear All
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Searches',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        newsController.recentSearches.clear();
                      },
                      child: const Text(
                        'Clear All',
                        style: TextStyle(
                          color: Colors.redAccent,
                          decoration: TextDecoration.underline,
                          decorationColor:
                              Colors.redAccent,
                          decorationThickness: 2, 
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // List Recent Search Items
                Expanded(
                  child: ListView.builder(
                    itemCount: newsController.recentSearches.length,
                    itemBuilder: (context, index) {
                      final NewsArticles article =
                          newsController.recentSearches[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              article.urlToImage ?? '',
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.image_not_supported,
                                    size: 50,
                                    color: Colors.grey,
                                  ),
                            ),
                          ),
                          title: Text(
                            article.title ?? 'No Title',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            article.description ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () {
                            newsController.addToRecent(article);
                            Get.toNamed(Routes.NEWS_DETAIL, arguments: article);
                          },
                          trailing: IconButton(
                            icon: const Icon(Icons.close, color: Colors.grey),
                            onPressed: () {
                              newsController.recentSearches.removeAt(index);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        }

        // 🔹 Kalau lagi loading hasil pencarian
        if (newsController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // 🔹 Kalau hasil search kosong
        if (newsController.searchResults.isEmpty) {
          return const Center(
            child: Text(
              'No results found.\nTry searching something else!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        // 🔹 Kalau ada hasil pencarian
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: newsController.searchResults.length,
          itemBuilder: (context, index) {
            final NewsArticles article = newsController.searchResults[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    article.urlToImage ?? '',
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.image_not_supported,
                      size: 50,
                      color: Color.fromARGB(255, 201, 201, 201),
                    ),
                  ),
                ),
                title: Text(
                  article.title ?? 'No Title',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  article.description ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  newsController.addToRecent(article);
                  Get.toNamed(Routes.NEWS_DETAIL, arguments: article);
                },
              ),
            );
          },
        );
      }),
    );
  }
}
