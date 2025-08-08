import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import '../../constants/ApiConstants.dart';
import '../../models/pth.dart';
import '../DioInstance.dart';

/// 封装了网络请求逻辑的服务类
class GetPthListService {
  /// 发送 GET 请求获取模型列表。
  /// @returns 一个包含模型名称列表的 Future。
  static Future<List<String>> fetchModelList() async {
    try {
      final response = await DioClient.getRvcDio().get('/list_models');

      // Dio 会自动解析 JSON，所以 response.data 直接就是 Map<String, dynamic>
      final pthModelResponse = PthModelResponse.fromJson(response.data);
      return pthModelResponse.models;

    } on DioException catch (e) {
      debugPrint("请求模型列表失败：${e.message}");
      // 根据需要可以抛出自定义异常
      throw Exception('获取模型列表失败，请检查网络或服务器');
    }
  }

  /// 获取指定文件路径的下载链接。
  /// @param filePath 文件路径。
  /// @returns 一个包含可直接访问的文件 URL 的 Future。
  static Future<String> getFileLink(String filePath) async {
    try {
      final response = await DioClient.getRvcDio().get(
        '/get_file_link',
        queryParameters: {'file_path': filePath}, // 使用 queryParameters 传递查询参数
      );

      final fileLinkResponse = FileLinkResponse.fromJson(response.data);
      if (fileLinkResponse.downloadUrl.isNotEmpty) {
        // 拼接完整的 URL，这里使用 ApiConstants.RVC_URL
        final fullUrl = '${ApiConstants.RVC_URL}${fileLinkResponse.downloadUrl}';
        return fullUrl;
      } else {
        throw Exception('响应中未找到 download_url 字段');
      }

    } on DioException catch (e) {
      debugPrint("获取文件链接失败：${e.message}");
      throw Exception('获取文件链接失败，请检查路径或服务器');
    }
  }
}

