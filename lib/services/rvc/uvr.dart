// uvr_service.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'; // 用于debugPrint
import '../../constants/ApiConstants.dart'; // 根据实际路径调整
import '../DioInstance.dart'; // 假设这里包含DioClient配置

/// 输出文件数据结构
class OutPutFile {
  final String instrumental; // 伴奏文件路径
  final String vocal; // 人声文件路径

  OutPutFile({
    required this.instrumental,
    required this.vocal,
  });

  factory OutPutFile.fromJson(Map<String, dynamic> json) {
    return OutPutFile(
      instrumental: json['instrumental'],
      vocal: json['vocal'],
    );
  }
}

/// 人声分离响应数据结构
class VocalSeparationResponse {
  final String result; // 处理结果
  final OutPutFile outputFiles; // 输出文件
  final String inputFile; // 输入文件路径

  VocalSeparationResponse({
    required this.result,
    required this.outputFiles,
    required this.inputFile,
  });

  factory VocalSeparationResponse.fromJson(Map<String, dynamic> json) {
    return VocalSeparationResponse(
      result: json['result'],
      outputFiles: OutPutFile.fromJson(json['output_files']),
      inputFile: json['input_file'],
    );
  }
}

/// 封装了人声分离网络请求逻辑的服务类
class UvrService {
  /**
   * 执行人声分离
   * @param audioFile 音频文件路径
   * @returns 返回一个包含人声分离响应的 Future
   */
  static Future<VocalSeparationResponse?> vocalSeparation({
    required String audioFile,
  }) async {
    try {
      debugPrint('[UvrService] 开始人声分离请求，文件路径: $audioFile');

      // 发送POST请求到人声分离接口
      final response = await DioClient.getRvcDio().post(
        '/vocal_separation',
        data: {'audio_file': audioFile},
        options: Options(contentType: 'application/json'),
      );

      debugPrint('[UvrService] 原始响应数据: ${response.data}');
      debugPrint('[UvrService] 响应状态码: ${response.statusCode}');
      debugPrint('[UvrService] 响应头: ${response.headers}');

      final responseData = response.data as Map<String, dynamic>;

      // 检查响应格式是否正确
      if (responseData['output_files'] == null) {
        debugPrint('[UvrService] 响应格式无效 - 缺少output_files字段');
        return null;
      }

      // 解析响应数据
      final separationResponse = VocalSeparationResponse.fromJson(responseData);

      debugPrint('[UvrService] 人声分离成功');
      debugPrint('[UvrService] 伴奏文件路径: ${separationResponse.outputFiles.instrumental}');
      debugPrint('[UvrService] 人声文件路径: ${separationResponse.outputFiles.vocal}');

      return separationResponse;
    } on DioException catch (e) {
      // 处理Dio异常
      debugPrint('[UvrService] 请求失败: ${e.message}');
      debugPrint('[UvrService] 错误详情: ${e.response?.data}');
      return null;
    } catch (e) {
      // 处理其他异常
      debugPrint('[UvrService] 发生未知错误: $e');
      return null;
    }
  }
}