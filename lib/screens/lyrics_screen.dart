// lib/screens/lyrics_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/SongLyrics.dart';
import '../providers/current_song_provider.dart';

class LyricsScreen extends StatefulWidget {
  const LyricsScreen({Key? key}) : super(key: key);

  @override
  State<LyricsScreen> createState() => _LyricsScreenState();
}

class _LyricsScreenState extends State<LyricsScreen> {
  final ScrollController _scrollController = ScrollController();
  List<LyricLine> _lyrics = []; // 用于存储歌词
  Duration _currentPosition = Duration.zero; // 当前播放位置

  @override
  void initState() {
    super.initState();
    // 在initState中，我们可以获取Provider并开始监听
    // 但在 build 方法中进行 StreamBuilder 监听更 Flutter 风格
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // 自动滚动到当前播放的歌词行
  void _scrollToCurrentLyric(Duration position, List<LyricLine> lyrics) {
    if (lyrics.isEmpty) return;

    // 找到当前时间对应的歌词行索引
    int currentLineIndex = lyrics.indexWhere((line) => position >= line.start);
    if (currentLineIndex == -1) {
      // 如果找不到，可能是播放器刚启动，或者歌词不匹配，滚动到第一行
      currentLineIndex = 0;
    } else {
      // 找到最后一个符合条件的歌词行（确保是当前正在唱的）
      int nextLineIndex = lyrics.indexWhere((line) => position < line.start, currentLineIndex + 1);
      if (nextLineIndex != -1) {
        currentLineIndex = nextLineIndex - 1;
      } else {
        // 如果是最后一行，确保选中最后一行
        currentLineIndex = lyrics.length - 1;
      }
    }

    if (currentLineIndex >= 0 && _scrollController.hasClients) {
      // 计算需要滚动到的位置，例如，滚动到屏幕中间
      final double itemHeight = 30.0; // 假设每行歌词的高度，可以根据实际情况调整
      final double scrollTo = currentLineIndex * itemHeight - (_scrollController.position.viewportDimension / 2) + (itemHeight / 2);

      _scrollController.animateTo(
        scrollTo.clamp(0.0, _scrollController.position.maxScrollExtent), // 确保不超出滚动范围
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<CurrentSongProvider>(
          builder: (context, provider, child) {
            return Text(provider.currentPlayingSongItem?.name ?? '歌词');
          },
        ),
      ),
      body: Consumer<CurrentSongProvider>(
        builder: (context, currentSongProvider, child) {
          final song = currentSongProvider.currentPlayingSongItem;
          final audioPlayer = currentSongProvider.audioPlayer;

          // 只有当歌曲ID变化时才重新获取歌词
          if (song == null) {
            _lyrics = []; // 没有歌曲时清空歌词
            return const Center(child: Text('没有歌曲正在播放。'));
          }

          // 如果歌词为空，并且有当前歌曲，尝试获取歌词
          // 这个逻辑可以放在 CurrentSongProvider 中，由它来管理歌词的加载
          // 这里为了演示，暂时放在这里。更优雅的方式是在 CurrentSongProvider 中加载
          // final String currentSongId = song.id;
          // if (_lyrics.isEmpty && currentSongId != null) {
          //   currentSongProvider.getLyricsForCurrentSong().then((lyrics) {
          //     if (mounted) {
          //       setState(() {
          //         _lyrics = lyrics;
          //       });
          //     }
          //   });
          // }

          // 获取并监听歌词和播放位置
          return FutureBuilder<List<LyricLine>>(
            future: currentSongProvider.getLyricsForCurrentSong(), // 从 Provider 获取歌词
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('加载歌词失败: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                _lyrics = []; // 没有歌词数据时清空
                return const Center(child: Text('当前歌曲暂无歌词。'));
              }

              _lyrics = snapshot.data!; // 更新歌词数据

              return StreamBuilder<Duration>(
                stream: audioPlayer.positionStream, // 监听播放位置
                builder: (context, positionSnapshot) {
                  _currentPosition = positionSnapshot.data ?? Duration.zero;

                  // 自动滚动到当前歌词行
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _scrollToCurrentLyric(_currentPosition, _lyrics);
                  });

                  return ListView.builder(
                    controller: _scrollController,
                    itemCount: _lyrics.length,
                    itemBuilder: (context, index) {
                      final lyricLine = _lyrics[index];
                      // 判断当前歌词是否是正在播放的行
                      final bool isHighlight =
                          _currentPosition >= lyricLine.start &&
                              (index + 1 < _lyrics.length
                                  ? _currentPosition < _lyrics[index + 1].start
                                  : true);

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 16.0),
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
        },
      ),
    );
  }
}