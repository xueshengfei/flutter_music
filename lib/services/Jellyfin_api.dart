
import 'package:dio/dio.dart';
import 'package:ohos_music/services/DioInstance.dart';

import '../providers/Response/AlbumResponse.dart';
import '../providers/Response/ArtistResponse.dart';
import '../providers/Response/SongResponse.dart';
import '../constants/ApiConstants.dart';
import '../models/AlbumDetailItem.dart';
import '../models/SongDetailItem.dart';

 class JeLlyFinApi{
  // 获取歌曲列表
  static Future<SongResponse> getSongList({
    String? sortBy,
    String? sortOrder,
    String? includeItemTypes = 'Audio',
    bool recursive = true,
    String? fields,
    int? imageTypeLimit,
    String? enableImageTypes,
    int? startIndex,
    int? limit,
    bool? isFavorite,
    String? searchTerm,
    String? years,
  }) async
  {
    try {
      final queryParameters = {
        if (sortBy != null) 'SortBy': sortBy,
        if (sortOrder != null) 'SortOrder': sortOrder,
        'IncludeItemTypes': includeItemTypes,
        'Recursive': recursive.toString(),
        if (fields != null) 'Fields': fields,
        if (imageTypeLimit != null) 'ImageTypeLimit': imageTypeLimit.toString(),
        if (enableImageTypes != null) 'EnableImageTypes': enableImageTypes,
        if (startIndex != null) 'StartIndex': startIndex.toString(),
        if (limit != null) 'Limit': limit.toString(),
        if (isFavorite != null) 'isFavorite': isFavorite.toString(),
        if (searchTerm != null) 'SearchTerm': searchTerm,
        if (years != null) 'Years': years,
      };

      final response = await DioClient.dio1.get(
        "/Items",
        queryParameters: queryParameters,
      );

      return SongResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch song list: $e');
    }
  }

  // 获取专辑列表
  static Future<AlbumResponse> getAlbumList({
    String? genreIds,
    String? sortBy,
    String? sortOrder,
    String? includeItemTypes = 'MusicAlbum',
    bool recursive = true,
    String? fields,
    int? imageTypeLimit,
    String? enableImageTypes,
    int? startIndex,
    int? limit,
    String? artistIds,
    String? searchTerm,
  }) async
  {
    try {
      final queryParameters = {
        if (genreIds != null) 'GenreIds': genreIds,
        if (sortBy != null) 'SortBy': sortBy,
        if (sortOrder != null) 'SortOrder': sortOrder,
        'IncludeItemTypes': includeItemTypes,
        'Recursive': recursive.toString(),
        if (fields != null) 'Fields': fields,
        if (imageTypeLimit != null) 'ImageTypeLimit': imageTypeLimit.toString(),
        if (enableImageTypes != null) 'EnableImageTypes': enableImageTypes,
        if (startIndex != null) 'StartIndex': startIndex.toString(),
        if (limit != null) 'Limit': limit.toString(),
        if (artistIds != null) 'artistIds': artistIds,
        if (searchTerm != null) 'SearchTerm': searchTerm,
      };

      final response = await DioClient.dio1.get(
        "/Items",
        queryParameters: queryParameters,
      );

      return AlbumResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch album list: $e');
    }
  }

  // 获取专辑信息
  static Future<AlbumDetailItem> getAlbumDetail(String id) async {
    try {
      final response = await DioClient.dio1.get("/Items/$id");
      return AlbumDetailItem.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch album detail: $e');
    }
  }
  // 获取歌手列表

  static Future<ArtistResponse> getArtistList({
    String? sortBy,
    String? sortOrder,
    bool recursive = true,
    String? fields,
    int? imageTypeLimit,
    String? enableImageTypes,
    int? startIndex,
    int? limit,
    String? userId,
    String? nameStartsWith, // Add this parameter
  }) async {
    try {
      final queryParameters = {
        if (sortBy != null) 'SortBy': sortBy,
        if (sortOrder != null) 'SortOrder': sortOrder,
        'Recursive': recursive.toString(),
        if (fields != null) 'Fields': fields,
        if (imageTypeLimit != null) 'ImageTypeLimit': imageTypeLimit.toString(),
        if (enableImageTypes != null) 'EnableImageTypes': enableImageTypes,
        if (startIndex != null) 'StartIndex': startIndex.toString(),
        if (limit != null) 'Limit': limit.toString(),
        if (userId != null) 'userId': userId,
        if (nameStartsWith != null) 'NameStartsWith': nameStartsWith, // Add this
      };

      final dio = DioClient.getDio2();
      final uri = dio.options.baseUrl + "/Artists" +
          (queryParameters.isNotEmpty ? '?' : '') +
          Uri(queryParameters: queryParameters).query;
      print('🌐 Request URL: $uri');

      final response = await dio.get(
        "/Artists",
        queryParameters: queryParameters,
      );

      print('📦 Raw Response Data: ${response.data}');

      return ArtistResponse.fromJson(response.data);
    } catch (e) {
      print('❌ Error fetching artist list: $e');
      throw Exception('Failed to fetch artist list: $e');
    }
  }

// 获取专辑中的歌曲
  static Future<SongResponse> getAlbumSongs({
    required String parentId,
    String? sortBy,
    String? fields,

  }) async
  {
    try {
      final queryParameters = <String, dynamic>{
        'ParentId': parentId,
        if (sortBy != null) 'SortBy': sortBy,
        if (fields != null) 'Fields': fields,
      };

      final response = await DioClient.dio1.get(
        "/Items",
        queryParameters: queryParameters,
        options: Options(
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 200) {
        return SongResponse.fromJson(response.data);
      } else {
        throw Exception('API请求失败: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('网络请求异常: ${e.message}');
    } catch (e) {
      throw Exception('未知错误: ${e.toString()}');
    }
  }

   // 获取歌手下的名下所有歌曲
   static Future<SongResponse> getSongsByArtist({
     required String artistIds,
     String? sortBy,
     String? sortOrder,
     String includeItemTypes = 'Audio',
     bool recursive = true,
     String? fields,
     int? startIndex,
     int? limit,
     String? searchTerm,
     String? years,
   }) async
   {
     try {
       final queryParameters = {
         if(artistIds != null) 'artistIds':artistIds,
         if (sortBy != null) 'SortBy': sortBy,
         if (sortOrder != null) 'SortOrder': sortOrder,
         'IncludeItemTypes': includeItemTypes,
         'Recursive': recursive.toString(),
         if (fields != null) 'Fields': fields,
         if (startIndex != null) 'StartIndex': startIndex.toString(),
         if (limit != null) 'Limit': limit.toString(),
         if (searchTerm != null) 'SearchTerm': searchTerm,
         if (years != null) 'Years': years,
       };

       final response = await DioClient.dio1.get(
         "/Items",
         queryParameters: queryParameters,
       );

       return SongResponse.fromJson(response.data);
     } catch (e) {
       throw Exception('Failed to fetch song list: $e');
     }
   }

   // 获取歌手下的名下所有专辑，  ParentId：歌手id
   static Future<AlbumResponse> getAlbumsByArtist(String ParentId) async {
     try {
       final queryParameters = {
          "ParentId":ParentId,
          "IncludeItemTypes":"MusicAlbum",
          "fields":'SortName,AlbumArtist'
       };

       final response = await DioClient.dio1.get(
         "/Items",
         queryParameters: queryParameters,
       );

       return AlbumResponse.fromJson(response.data);
     } catch (e) {
       throw Exception('Failed to fetch song list: $e');
     }

   }



}