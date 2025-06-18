import 'package:flutter/material.dart';
import 'package:ohos_music/models/AlbumItem.dart';
import 'package:ohos_music/screens/main_screen.dart';
import 'package:ohos_music/screens/song_detail_screen.dart';
import 'package:ohos_music/screens/page/Artist_Detail_Page.dart';
import 'package:ohos_music/models/ArtistItem.dart';
import '../screens/page/Album_detail_page.dart';
import '../screens/page/now_playing_page.dart'; // <-- 导入 NowPlayingPage

class AppRoutes {
  static const String mainScreen = '/';
  static const String songDetailScreen = '/songDetail';
  static const String artistDetailPage = '/artistDetail';
  static const String albumDetailPage = '/albumDetail';
  static const String nowPlayingPage = '/nowPlaying'; // <-- 定义 NowPlayingPage 的路由名称

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case mainScreen:
        return MaterialPageRoute(builder: (_) => MainScreen());
      case songDetailScreen:
        return MaterialPageRoute(builder: (_) => SongDetailScreen());
      case artistDetailPage:
        if (settings.arguments is ArtistItem) {
          final artist = settings.arguments as ArtistItem;
          return MaterialPageRoute(
            builder: (_) => ArtistDetailPage(artist: artist),
          );
        }
        return _errorRoute('无效的歌手参数');
      case albumDetailPage:
        if (settings.arguments is AlbumItem) {
          final album = settings.arguments as AlbumItem;
          return MaterialPageRoute(builder: (_) => AlbumDetailPage(album: album));
        }
        return _errorRoute('无效的专辑参数');
      case nowPlayingPage: // <-- 添加 NowPlayingPage 的路由处理
        return MaterialPageRoute(builder: (_) => const NowPlayingPage());
      default:
        return _errorRoute('未定义路由: ${settings.name}');
    }
  }

  static MaterialPageRoute _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('错误')),
        body: Center(child: Text(message)),
      ),
    );
  }
}