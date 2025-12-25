// lib/providers/current_song_provider.dart
import 'package:flutter/material.dart'; // 保持导入，但不再用于 ChangeNotifier
import 'package:get/get.dart'; // 导入 GetX
import 'package:just_audio/just_audio.dart';
import 'package:ohos_music/models/SongItem.dart';
import '../database/dp_helper.dart';
import '../models/SongLyrics.dart';
import '../models/db_song.dart';
import '../services/song_api.dart';

// 将 with ChangeNotifier 替换为 extends GetxController
class CurrentSongProvider extends GetxController {
  final AudioPlayer _audioPlayer = AudioPlayer();
  // 使用 .obs 使变量成为响应式状态
  final Rxn<SongItem> _currentPlayingSongItem = Rxn<SongItem>();
  List<LyricLine>? _currentSongLyrics;
  String? _cachedLyricsSongId;
  final dbHelper = DbHelper(); // 数据库
  // 响应式变量的 Getter
  AudioPlayer get audioPlayer => _audioPlayer;
  SongItem? get currentPlayingSongItem => _currentPlayingSongItem.value;
  Rxn<SongItem> get currentPlayingSong => _currentPlayingSongItem;

  // 使用 onInit 生命周期方法替代构造函数中的监听初始化
  @override
  void onInit() {
    _initPlayerListeners();
    super.onInit();

  }

  // 获取当前播放歌曲的歌词
  Future<List<LyricLine>> getLyricsForCurrentSong() async {
    final songId = _currentPlayingSongItem.value?.id;
    if (songId == null) {
      return [];
    }
    if (_currentSongLyrics != null && _cachedLyricsSongId == songId) {
      return _currentSongLyrics!;
    }
    try {
      _currentSongLyrics = await SongApi.getSongLyrics(songId);
      _cachedLyricsSongId = songId;
      return _currentSongLyrics!;
    } catch (e) {
      print(" 从CurrentSongProvider 获取歌词失败: $e");
      _currentSongLyrics = [];
      _cachedLyricsSongId = null;
      return [];
    }
  }

  Future<void> playSong(SongItem songItem) async {
    if (_currentPlayingSongItem.value?.id == songItem.id) {
      if (!_audioPlayer.playing) {
        _audioPlayer.play();
      }
      return;
    }

    _currentPlayingSongItem.value = songItem;
    _currentSongLyrics = null;
    _cachedLyricsSongId = null;
    // 响应式变量的更新会自动触发 UI 刷新，无需手动调用 notifyListeners()。

    // 保存歌曲到数据库
    await dbHelper.insertSong(DbSong.fromSongItem(songItem));
    // 添加到历史记录
    await dbHelper.addToHistory(songItem.id);

    try {
      print("正在为歌曲 '${songItem.name}' (ID: ${songItem.id}) 获取播放链接...");
      final String mediaUrl = SongApi.getSongSteam(songItem.id);

      if (mediaUrl.isNotEmpty) {
        print("成功获取到媒体URL: $mediaUrl");
        await _audioPlayer.setUrl(mediaUrl);
        _audioPlayer.play();
      } else {
        print("错误: 无法为歌曲 '${songItem.name+ songItem.id}' 获取有效的播放URL。");
        _currentPlayingSongItem.value = null;
      }
    } catch (e) {
      print("获取播放链接或播放歌曲 '${songItem.name}' 时出错: $e");
      _currentPlayingSongItem.value = null;
    }
  }
  Future<void> playSongFromUrl(String url, String name,String Artist) async {
    try {
      // 停掉之前的播放
      if (_audioPlayer.playing) {
        await _audioPlayer.stop();
      }

      // 创建一个临时 SongItem（只填必须字段）
      final tempSong = SongItem(
        id: "temp_${DateTime.now().millisecondsSinceEpoch}", // 临时ID
        name: name,
        artists: [Artist],
        album: '',
        serverId: '', isFolder: false, type: '', locationType: '', mediaType: '',
      );

      // 更新当前播放的 SongItem
      _currentPlayingSongItem.value = tempSong;
      _currentSongLyrics = null;
      _cachedLyricsSongId = null;

      // 设置播放源并播放
      print("直接播放音频: $name  -> $url");
      await _audioPlayer.setUrl(url);
      _audioPlayer.play();
    } catch (e) {
      print("直接播放音频时出错: $e");
      _currentPlayingSongItem.value = null;
    }
  }

  void pauseSong() {
    _audioPlayer.pause();
    // GetX 状态管理中，对于非 .obs 变量，我们需要手动调用 update() 来触发 UI 刷新
    update();
  }

  void resumeSong() {
    _audioPlayer.play();
    update();
  }

  void stopSong() {
    _audioPlayer.stop();
    _currentPlayingSongItem.value = null;
    _currentSongLyrics = null;
    _cachedLyricsSongId = null;
  }

  void _initPlayerListeners() {
    _audioPlayer.playerStateStream.listen((playerState) {
      final processingState = playerState.processingState;

      if (processingState == ProcessingState.completed) {
        print("歌曲播放完成！");
        stopSong();
      }
      // 对于 _audioPlayer 状态的变更，如果需要在 UI 中响应，
      // 我们需要调用 update() 或者将相关状态也定义为响应式变量。
      update();
    });

    _audioPlayer.durationStream.listen((duration) {
      update();
    });
  }

  @override
  void onClose() {
    _audioPlayer.dispose();
    super.onClose();
  }
}