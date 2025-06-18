import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/SongLyrics.dart';
import '../providers/current_song_provider.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/SongLyrics.dart';
import '../providers/current_song_provider.dart';

class LyricsContent extends StatefulWidget {
  const LyricsContent({Key? key}) : super(key: key);

  @override
  State<LyricsContent> createState() => _LyricsContentState();
}

class _LyricsContentState extends State<LyricsContent> {
  final ScrollController _scrollController = ScrollController();
  List<LyricLine> _lyrics = [];
  Duration _currentPosition = Duration.zero;
  int _currentLineIndex = 0;
  bool _isUserScrolling = false;

  // 样式配置（完全匹配截图）
  static const double _highlightSize = 20.0;
  static const double _normalSize = 16.0;
  static const double _lineHeight = 42.0;
  static const Color _highlightColor = Color(0xFF7B1FA2);
  static const Color _normalColor = Colors.black;

  @override
  void initState() {
    super.initState();
    _loadLyrics();
    _scrollController.addListener(_handleScroll);
  }

  Future<void> _loadLyrics() async {
    final provider = Provider.of<CurrentSongProvider>(context, listen: false);
    _lyrics = await provider.getLyricsForCurrentSong();

    provider.audioPlayer.positionStream.listen((position) {
      if (!mounted) return;

      setState(() {
        _currentPosition = position;
        _updateCurrentLine();
      });

      if (!_isUserScrolling) {
        _autoScrollToCurrentLine();
      }
    });
  }

  void _handleScroll() {
    _isUserScrolling = _scrollController.position.isScrollingNotifier.value;
  }

  void _updateCurrentLine() {
    for (int i = 0; i < _lyrics.length; i++) {
      if (_currentPosition >= _lyrics[i].start &&
          (i == _lyrics.length - 1 || _currentPosition < _lyrics[i + 1].start)) {
        if (_currentLineIndex != i) {
          setState(() => _currentLineIndex = i);
        }
        break;
      }
    }
  }

  void _autoScrollToCurrentLine() {
    if (!_scrollController.hasClients || _lyrics.isEmpty) return;

    final viewportHeight = _scrollController.position.viewportDimension;
    final targetOffset = (_currentLineIndex * _lineHeight) - (viewportHeight / 2) + (_lineHeight / 2);

    if ((_scrollController.offset - targetOffset).abs() > 5) {
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  // 新增：点击歌词跳转功能
  void _seekToLyric(LyricLine lyric) {
    final provider = Provider.of<CurrentSongProvider>(context, listen: false);
    provider.audioPlayer.seek(lyric.start);
    setState(() => _currentPosition = lyric.start);
  }

  @override
  Widget build(BuildContext context) {
    if (_lyrics.isEmpty) {
      return const Center(
        child: Text('加载歌词中...',
            style: TextStyle(color: Colors.grey, fontSize: 14)),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ListView.builder(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              top: constraints.maxHeight * 0.25,
              bottom: constraints.maxHeight * 0.35,
            ),
            itemCount: _lyrics.length,
            itemBuilder: (_, index) {
              final isCurrent = index == _currentLineIndex;
              final lyric = _lyrics[index];

              if (lyric.text.trim().isEmpty) {
                return const SizedBox.shrink();
              }

              return GestureDetector(  // 包裹可点击区域
                onTap: () => _seekToLyric(lyric),
                child: SizedBox(
                  height: _lineHeight,
                  child: Center(
                    child: Text(
                      lyric.text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isCurrent ? _highlightSize : _normalSize,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        color: isCurrent ? _highlightColor : _normalColor,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}