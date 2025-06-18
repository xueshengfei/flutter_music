import 'package:flutter/material.dart';

class SongDetailScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Map song = ModalRoute.of(context)!.settings.arguments as Map;
    return Scaffold(
      appBar: AppBar(title: Text(song['title'])),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('歌曲: ${song['title']}', style: const TextStyle(fontSize: 24)),
            Text('歌手: ${song['artist']}', style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
