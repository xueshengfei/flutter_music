// lib/app/route.dart
import 'package:get/get.dart'; // 导入 GetX
import 'package:ohos_music/models/AlbumItem.dart';
import 'package:ohos_music/screens/main_screen.dart';
import 'package:ohos_music/screens/song_detail_screen.dart';
import 'package:ohos_music/screens/page/Artist_Detail_Page.dart';
import 'package:ohos_music/models/ArtistItem.dart';
import '../screens/page/Album_detail_page.dart';
import '../screens/page/favorite_page.dart';
import '../screens/page/history_page.dart';
import '../screens/page/now_playing_page.dart';
import '../screens/page/rvc_page.dart';

class AppRoutes {
  static const String mainScreen = '/';
  static const String songDetailScreen = '/songDetail';
  static const String artistDetailPage = '/artistDetail';
  static const String albumDetailPage = '/albumDetail';
  static const String nowPlayingPage = '/nowPlaying';
  static const String aiPlayingPage = '/aiSing';
  static const String historyPage = '/historyPage';
  static const String favoritePage = '/favoritePage';

  // 定义 GetPage 列表
  static final routes = [
    GetPage(name: mainScreen, page: () => MainScreen()),
    GetPage(name: songDetailScreen, page: () => SongDetailScreen()),
    GetPage(name: artistDetailPage, page: () {
      // 路由传递参数的 GetX 方式
      final artist = Get.arguments as ArtistItem;
      return ArtistDetailPage(artist: artist);
    }),
    GetPage(name: albumDetailPage, page: () {
      final album = Get.arguments as AlbumItem;
      return AlbumDetailPage(album: album);
    }),
    GetPage(name: nowPlayingPage, page: () => const NowPlayingPage()),
    GetPage(name: aiPlayingPage, page: () {
      final path =Get.arguments as String;
      return  RVCPage(path: path);
  } ),
    GetPage(
      name: AppRoutes.historyPage,
      page: () => const HistoryPage(),
    ),
    GetPage(
        name: AppRoutes.favoritePage,
        page:() => const FavoritesPage(),
    ),
  ];
}