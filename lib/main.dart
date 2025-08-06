import 'package:flutter/material.dart';
import 'package:ohos_music/providers/current_song_provider.dart';
import 'package:provider/provider.dart';
import 'package:ohos_music/services/DioInstance.dart';
import 'app/route.dart';

void main() {
  DioClient.init();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CurrentSongProvider(),
      child: MaterialApp(
        title: 'Ohos Music',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: Colors.white,
          useMaterial3: true,
        ),
        initialRoute: AppRoutes.mainScreen,
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}

// flutter run -d edge --web-port=8080