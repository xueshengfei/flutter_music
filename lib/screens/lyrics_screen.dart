// lib/screens/lyrics_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart'; // 导入 GetX 库
import '../models/SongLyrics.dart';
import '../providers/current_song_provider.dart';

class LyricsScreen extends StatelessWidget {
  LyricsScreen({Key? key}) : super(key: key);

  // 获取 CurrentSongProvider 的实例
  final CurrentSongProvider currentSongProvider = Get.find<CurrentSongProvider>();

  // 滚动控制器
  final ScrollController _scrollController = ScrollController();

  // 自动滚动到当前播放的歌词行
  void _scrollToCurrentLyric(Duration position, List<LyricLine> lyrics) {
    if (lyrics.isEmpty || !_scrollController.hasClients) return;

    // 找到当前时间对应的歌词行索引
    int currentLineIndex = lyrics.indexWhere((line) => position < line.start);
    if (currentLineIndex == -1) {
      // 找不到表示正在播放最后一行或播放已结束
      currentLineIndex = lyrics.length - 1;
    } else {
      currentLineIndex = currentLineIndex > 0 ? currentLineIndex - 1 : 0;
    }

    if (currentLineIndex >= 0) {
      // 计算需要滚动到的位置，滚动到屏幕中间
      final double itemHeight = 30.0; // 假设每行歌词的高度
      final double viewportHeight = _scrollController.position.viewportDimension;
      final double scrollTo = currentLineIndex * itemHeight - (viewportHeight / 2) + (itemHeight / 2);

      _scrollController.animateTo(
        scrollTo.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // 使用 Obx 监听歌曲名称的变化来更新 AppBar
        title: Obx(() {
          final songName = currentSongProvider.currentPlayingSongItem?.name ?? '歌词';
          return Text(songName);
        }),
      ),
      // 使用 Obx 监听整个页面的歌词和播放位置
      body: Obx(() {
        final song = currentSongProvider.currentPlayingSongItem;
        if (song == null) {
          return const Center(child: Text('没有歌曲正在播放。'));
        }

        // 使用 FutureBuilder 异步获取歌词，它会处理加载和错误状态
        return FutureBuilder<List<LyricLine>>(
          future: currentSongProvider.getLyricsForCurrentSong(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('加载歌词失败: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('当前歌曲暂无歌词。'));
            }

            final lyrics = snapshot.data!;
            // 监听播放位置流，并根据位置更新UI
            return StreamBuilder<Duration>(
              stream: currentSongProvider.audioPlayer.positionStream,
              builder: (context, positionSnapshot) {
                final currentPosition = positionSnapshot.data ?? Duration.zero;

                // 自动滚动逻辑
                _scrollToCurrentLyric(currentPosition, lyrics);

                return ListView.builder(
                  controller: _scrollController,
                  itemCount: lyrics.length,
                  itemBuilder: (context, index) {
                    final lyricLine = lyrics[index];
                    final bool isHighlight = currentPosition >= lyricLine.start &&
                        (index + 1 < lyrics.length ? currentPosition < lyrics[index + 1].start : true);

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                      child: Text(
                        lyricLine.text,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isHighlight ? 20 : 16,
                          fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
                          color: isHighlight ? Colors.blueAccent : Colors.white70,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      }),
    );
  }
}