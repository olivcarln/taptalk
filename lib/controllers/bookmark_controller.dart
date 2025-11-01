import 'package:get/get.dart';
import 'package:news_app/models/news_articles.dart';

class BookmarkController extends GetxController {
  final RxList<NewsArticles> bookmarks = <NewsArticles>[].obs;

  bool isBookmarked(NewsArticles article) {
    return bookmarks.any((a) => a.title == article.title);
  }


  bool toggleBookmark(NewsArticles article) {
    if (isBookmarked(article)) {
      bookmarks.removeWhere((a) => a.title == article.title);
      return false;
    } else {
      bookmarks.add(article);
      return true;
    }
  }
}
