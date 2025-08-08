// uvr_service.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'; // 用于 debugPrint
import '../../constants/ApiConstants.dart'; // 确保路径正确
import '../DioInstance.dart'; // 假设这个文件包含了你的 DioClient 配置

/// 合并音频响应数据结构
class MergeAudioResponse {
  final String mergedPath;
  final String downloadUrl;
  final String playUrl;

  MergeAudioResponse({
    required this.mergedPath,
    required this.downloadUrl,
    required this.playUrl,
  });

  /// 从 JSON 数据创建 MergeAudioResponse 实例的工厂方法
  factory MergeAudioResponse.fromJson(Map<String, dynamic> json) {
    return MergeAudioResponse(
      mergedPath: json['merged_path'],
      downloadUrl: json['download_url'],
      playUrl: json['play_url'],
    );
  }
}

/// 封装了网络请求逻辑的服务类
class MergeService {
  /**
   * 获取合并音频的下载链接
   * @param vocalPath 人声文件路径
   * @param instrumentalPath 伴奏文件路径
   * @returns 返回一个包含合并音频响应的 Future。
   */
  static Future<MergeAudioResponse> fetchMergeAudioUrl({
    required String vocalPath,
    required String instrumentalPath,
  }) async {
    try {
      final response = await DioClient.getRvcDio().get(
        '/merge_audio',
        // 使用 queryParameters 传递查询参数，dio 会自动进行 URL 编码
        queryParameters: {
          'vocal_path': vocalPath,
          'instrumental_path': instrumentalPath,
        },
      );
      print("开始合成音频");
      // Dio 自动解析 JSON，但为了类型安全，我们显式将其转换为 Map<String, dynamic>
      final Map<String, dynamic> responseData = Map<String, dynamic>.from(response.data);

      // 响应中的 URL 可能是相对路径，我们将其与 baseURL 拼接成完整的 URL
      final fullDownloadUrl = '${ApiConstants.RVC_URL}${responseData['download_url']}';
      final fullPlayUrl = '${ApiConstants.RVC_URL}${responseData['play_url']}';

      // 创建一个新的 Map，包含完整的 URL，以便传递给 fromJson 工厂方法
      final completeResponse = {
        ...responseData,
        'download_url': fullDownloadUrl,
        'play_url': fullPlayUrl,
      };

      return MergeAudioResponse.fromJson(completeResponse);
    } on DioException catch (e) {
      // 捕获 Dio 库特有的异常，例如网络问题、超时等
      debugPrint("请求合并音频失败：${e.message}");
      // 抛出自定义异常，方便上层业务逻辑处理
      throw Exception('获取合并音频链接失败，请检查网络或服务器');
    }
  }
}