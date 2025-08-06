import 'package:flutter/material.dart';
import 'package:ohos_music/providers/current_song_provider.dart';
import 'package:provider/provider.dart';
import 'package:ohos_music/services/DioInstance.dart';
import 'app/route.dart';
import 'package:get/get.dart'; // 导入 GetX 库

void main() {
  DioClient.init();

  // 在这里进行依赖注入。
  // 使用 Get.put() 将 CurrentSongProvider 注册为全局可用的单例。
  Get.put(CurrentSongProvider());
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 将 MaterialApp 替换为 GetMaterialApp
    return GetMaterialApp(
      title: 'Ohos Music',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.mainScreen,
      // 使用 GetX 的方式处理路由
      getPages: AppRoutes.routes,
    );
  }
}

// flutter run -d edge --web-port=8080