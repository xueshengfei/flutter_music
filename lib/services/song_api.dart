
import 'package:ohos_music/models/SongLyrics.dart';

import '../constants/ApiConstants.dart';
import '../models/SongDetailItem.dart';
import 'DioInstance.dart';

class SongApi{
  // 获取歌曲详细信息
  static Future<SongDetailItem> getSongDetailItem(String id) async {
    try {
      final response = await DioClient.dio1.get("/Items/$id");
     // print(response.data);
      return SongDetailItem.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch song item: $e');
    }
  }
  // 获取歌曲在服务器的路径
  static Future<String> getSongMediaPath(String id) async{
      final data = await getSongDetailItem(id);
      return data.path;
  }

  // stream 歌曲播放链接
  static getSongSteam(String id){
      return  ApiConstants.JELLYFIN_BASE_URL +"/Audio/${id}/stream?Static=true";
  }

  // 获取歌曲歌词
  // Jellyfin 返回的歌词通常是 JSON 格式，包含一个 'Lyrics' 数组
  static Future<List<LyricLine>> getSongLyrics(String songId) async {
    try {
      // 假设歌词 API 接口是 /Items/{songId}/Lyrics
      final response = await DioClient.getDio2().get("/Audio/$songId/Lyrics");
      // 检查返回数据结构，根据您的示例，歌词在一个名为 "Lyrics" 的列表中
      final List<dynamic> lyricsJson = response.data['Lyrics'] as List<dynamic>;
      print("原始歌词响应数据: ${response.data}"); // <<< 添加这行
      return lyricsJson.map((json) => LyricLine.fromJson(json)).toList();
    } catch (e) {
      print("获取歌曲 $songId 歌词失败: $e");
      // 可以返回空列表或者抛出异常，取决于你的错误处理策略
      return [];
    }
  }
}