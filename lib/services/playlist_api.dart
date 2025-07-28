
import 'DioInstance.dart';

class PlaylistApi{

  // FavoriteItems/[id] 收藏歌曲/专辑/歌手

  static FavoriteItems(String id) async {

    try {
      final response = await DioClient.dio1.post("FavoriteItems/$id");

    } catch (e) {
      throw Exception('Failed to fetch song item: $e');
    }
  }
 // FavoriteItems[id] 取消收藏
  static deleteFavoriteItems(String id) async {

    try {
      final response = await DioClient.dio1.delete("FavoriteItems/$id");

    } catch (e) {
      throw Exception('Failed to fetch song item: $e');
    }
  }
  // Items 添加歌曲到歌单

}