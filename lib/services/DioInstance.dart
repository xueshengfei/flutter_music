import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'; // 导入 flutter/foundation 用于 debugPrint

import '../constants/ApiConstants.dart'; // 确保路径正确

class DioClient {
  // 将 _dio1 设置为 private，并通过 getter 暴露
  static final Dio _dio1 = Dio();
  static final Dio _dio2 = Dio();
  static final Dio _rvcDio = Dio();
  // 私有构造函数，防止外部实例化
  DioClient._();

  // 初始化 Dio 实例的方法
  static void init() {
    _dio1.options.baseUrl = ApiConstants.baseUrl;
    _dio1.options.connectTimeout = const Duration(seconds: 5);
    _dio1.options.receiveTimeout = const Duration(seconds: 3);
    _dio1.options.headers = {
      'Content-Type': 'application/json',
      'X-Emby-Token': ApiConstants.Token, // 确保 ApiConstants.Token 有值
    };

    // 添加 Dio 自带的 LogInterceptor 拦截器
    _dio1.interceptors.add(

      LogInterceptor(
        request: true,         // 打印请求（会包含 URL）
        requestHeader: false,   // 打印请求头
        requestBody: false,     // 打印请求体
        responseHeader: true,  // 打印响应头
       // responseBody: true,    // 打印响应体
        error: true,           // 打印错误信息
        logPrint: (Object? obj) { // 自定义日志打印函数，确保在 debug 模式下才打印
          if (kDebugMode) { // 只在 Debug 模式下打印
            debugPrint(obj.toString());
          }
        },
      ),
    );

    _dio2.options.baseUrl = ApiConstants.JELLYFIN_BASE_URL;
    _dio2.options.connectTimeout = const Duration(seconds: 10);
    _dio2.options.receiveTimeout = const Duration(seconds: 10);
    _dio2.options.headers = {
      'Content-Type': 'application/json',
      'X-Emby-Token': ApiConstants.Token, // 确保 ApiConstants.Token 有值
    };
    // 添加 Dio 自带的 LogInterceptor 拦截器
    _dio2.interceptors.add(

      LogInterceptor(
        request: true,         // 打印请求（会包含 URL）
        requestHeader: true,   // 打印请求头
        requestBody: true,     // 打印请求体
        responseHeader: true,  // 打印响应头
        // responseBody: true,    // 打印响应体
        error: true,           // 打印错误信息
        logPrint: (Object? obj) { // 自定义日志打印函数，确保在 debug 模式下才打印
          if (kDebugMode) { // 只在 Debug 模式下打印
            debugPrint(obj.toString());
          }
        },
      ),
    );

    _rvcDio.options.baseUrl =ApiConstants.RVC_URL;
    _dio2.options.connectTimeout = const Duration(seconds: 10);
    _dio2.options.receiveTimeout = const Duration(seconds: 10);
  }

  // 获取 Dio 实例的 getter
  static Dio get dio1 => _dio1;
  static Dio getDio2(){
    return _dio2;
}

static Dio getRvcDio(){
    return _rvcDio;
}
}