
import 'package:ohos_music/models/SongLyrics.dart';

import '../providers/Response/SongResponse.dart';
import '../constants/ApiConstants.dart';
import '../models/SongDetailItem.dart';
import 'DioInstance.dart';

class SongApi{
  // 搜索歌曲，返回一个列表
  static Future<SongResponse> searchSongList({
    String? searchTerm,
    String? includeItemTypes = 'Music', // 改为Music以匹配示例URL
    bool recursive = true,
    String? fields = 'PrimaryImageAspectRatio,SortName,MediaSources', // 默认字段
    int? imageTypeLimit,
    String? enableImageTypes,
    int? startIndex,
    int? limit,
    bool? isFavorite,
    String? years,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      // 构建查询参数
      final queryParameters = {
        if (searchTerm != null) 'SearchTerm': searchTerm,
        'IncludeItemTypes': includeItemTypes,
        'Recursive': recursive.toString(),
        if (fields != null) 'Fields': fields,
        if (imageTypeLimit != null) 'ImageTypeLimit': imageTypeLimit.toString(),
        if (enableImageTypes != null) 'EnableImageTypes': enableImageTypes,
        if (startIndex != null) 'StartIndex': startIndex.toString(),
        if (limit != null) 'Limit': limit.toString(),
        if (isFavorite != null) 'IsFavorite': isFavorite.toString(),
        if (years != null) 'Years': years,
        if (sortBy != null) 'SortBy': sortBy,
        if (sortOrder != null) 'SortOrder': sortOrder,
      };

      // 打印请求URL用于调试
      final dio = DioClient.getDio2();
      // 发送请求
      final response = await dio.get(
        "/Items",
        queryParameters: queryParameters,
      );

      // 打印响应数据用于调试
      print('📦 Search Song Response Data: ${response.data}');
      return SongResponse.fromJson(response.data);
    } catch (e) {
      print('❌ Error searching songs: $e');
      throw Exception('Failed to search songs: $e');
    }
  }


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
      String SongSteamUrl =  ApiConstants.JELLYFIN_BASE_URL +"/Audio/${id}/stream?Static=true";
      print("歌曲播放链接:$SongSteamUrl");
      return SongSteamUrl;
  }

  // 获取歌曲歌词
  // Jellyfin 返回的歌词通常是 JSON 格式，包含一个 'Lyrics' 数组
  static Future<List<LyricLine>> getSongLyrics(String songId) async {
    try {
      // 假设歌词 API 接口是 /Items/{songId}/Lyrics
      final response = await DioClient.getDio2().get("/Audio/$songId/Lyrics");
      // 检查返回数据结构，根据您的示例，歌词在一个名为 "Lyrics" 的列表中
      final List<dynamic> lyricsJson = response.data['Lyrics'] as List<dynamic>;
      print("原始歌词响应数据:"); // <<< 添加这行
      return lyricsJson.map((json) => LyricLine.fromJson(json)).toList();
    } catch (e) {
      print("获取歌曲 $songId 歌词失败: $e");
      // 可以返回空列表或者抛出异常，取决于你的错误处理策略
      return [];
    }
  }
}