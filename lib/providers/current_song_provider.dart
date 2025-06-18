// lib/providers/current_song_provider.dart
import 'package:flutter/material.dart';
import 'package:just_audio_ohos/just_audio_ohos.dart';
import 'package:ohos_music/models/SongItem.dart';

import '../models/SongLyrics.dart';
import '../services/song_api.dart'; // 导入 LyricLine

class CurrentSongProvider with ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  SongItem? _currentPlayingSongItem;
  // 新增：用于缓存当前歌曲的歌词
  List<LyricLine>? _currentSongLyrics;
  String? _cachedLyricsSongId; // 记录当前缓存歌词对应的歌曲ID

  AudioPlayer get audioPlayer => _audioPlayer;
  SongItem? get currentPlayingSongItem => _currentPlayingSongItem;

  CurrentSongProvider() {
    _initPlayerListeners();
  }

  // 获取当前播放歌曲的歌词
  // 如果歌词已缓存且歌曲未变，直接返回缓存；否则从 API 获取
  Future<List<LyricLine>> getLyricsForCurrentSong() async {
    final songId = _currentPlayingSongItem?.id;
    if (songId == null) {
      return []; // 没有歌曲播放，返回空列表
    }

    // 如果歌词已缓存且是当前歌曲的歌词，直接返回缓存
    if (_currentSongLyrics != null && _cachedLyricsSongId == songId) {
      return _currentSongLyrics!;
    }

    // 否则，从 API 获取歌词并缓存
    try {
      _currentSongLyrics = await SongApi.getSongLyrics(songId);
      _cachedLyricsSongId = songId;
      return _currentSongLyrics!;
    } catch (e) {
      print("从 CurrentSongProvider 获取歌词失败: $e");
      _currentSongLyrics = []; // 获取失败则清空缓存
      _cachedLyricsSongId = null;
      return [];
    }
  }

  /// 播放歌曲，直接根据 [SongItem] 的 ID 获取播放链接。
  Future<void> playSong(SongItem songItem) async {
    // 如果是同一首歌，并且当前正在播放，则无需重新播放
    if (_currentPlayingSongItem?.id == songItem.id) {
      if (!_audioPlayer.playing) {
        _audioPlayer.play(); // 如果是同一首但暂停了，则继续播放
      }
      return; // 无需重新获取或设置
    }

    _currentPlayingSongItem = songItem; // 保存当前播放的简化歌曲信息
    _currentSongLyrics = null; // 切换歌曲时清空歌词缓存
    _cachedLyricsSongId = null; // 清空缓存ID
    notifyListeners(); // 通知UI当前歌曲已更新（例如，歌曲名称变化）

    try {
      print("正在为歌曲 '${songItem.name}' (ID: ${songItem.id}) 获取播放链接...");
      final String mediaUrl = SongApi.getSongSteam(songItem.id);

      if (mediaUrl.isNotEmpty) {
        print("成功获取到媒体URL: $mediaUrl");
        await _audioPlayer.setUrl(mediaUrl);
        _audioPlayer.play();
        // notifyListeners(); // 播放成功后立即通知一次，以更新播放器状态和UI
      } else {
        print("错误: 无法为歌曲 '${songItem.name}' 获取有效的播放URL。");
        _currentPlayingSongItem = null;
        // notifyListeners(); // 如果播放失败也通知，更新UI
      }
    } catch (e) {
      print("获取播放链接或播放歌曲 '${songItem.name}' 时出错: $e");
      _currentPlayingSongItem = null;
      // notifyListeners(); // 如果播放失败也通知，更新UI
    } finally {
      // 无论成功失败，都通知一次，确保 UI 反映最新状态
      notifyListeners();
    }
  }

  // 暂停播放
  void pauseSong() {
    _audioPlayer.pause();
    notifyListeners();
  }

  // 恢复播放
  void resumeSong() {
    _audioPlayer.play();
    notifyListeners();
  }

  // 停止播放并清空当前歌曲
  void stopSong() {
    _audioPlayer.stop();
    _currentPlayingSongItem = null;
    _currentSongLyrics = null; // 停止播放时也清空歌词缓存
    _cachedLyricsSongId = null;
    notifyListeners();
  }

  // 播放器状态监听
  void _initPlayerListeners() {
    _audioPlayer.playerStateStream.listen((playerState) {
      final processingState = playerState.processingState;

      if (processingState == ProcessingState.completed) {
        print("歌曲播放完成！");
        stopSong();
      }
      // 只有当 playerState 发生变化时才通知监听者，避免过度刷新
      // 这里保留 notifyListeners() 是因为 playerStateStream 包含了 playing 状态，
      // 用于 NowPlayingPage 的播放/暂停按钮更新。
      notifyListeners();
    });

    // 移除这里对 positionStream 的 notifyListeners() 调用
    // 因为 LyricsContent 已经直接监听 audioPlayer.positionStream 了
    // _audioPlayer.positionStream.listen((position) {
    //   notifyListeners();
    // });

    _audioPlayer.durationStream.listen((duration) {
      // durationStream 的变化相对较少，可以保留 notifyListeners()
      // 用于更新 NowPlayingPage 中的总时长显示。
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}