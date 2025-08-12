import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart'; // 导入 GetX 库
import 'package:just_audio_ohos/just_audio_ohos.dart';
import 'package:ohos_music/constants/ApiConstants.dart';
import 'package:ohos_music/models/SongItem.dart';
import 'package:ohos_music/providers/current_song_provider.dart';
import 'package:ohos_music/widgets/seek_bar.dart';
import 'package:rxdart/rxdart.dart' as rxdart; // <--- 添加别名
import 'package:ohos_music/widgets/lyrics_content.dart';

import '../../database/dp_helper.dart';
import '../../models/favorite_item.dart';

class NowPlayingPage extends StatefulWidget {
  static const String routeName = '/now_playing';

  const NowPlayingPage({Key? key}) : super(key: key);

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  bool _showLyrics = false;
  bool isFavoriteSong = false;
  final DbHelper _dbHelper = DbHelper();

  // 获取 CurrentSongProvider 的实例
  final CurrentSongProvider currentSongProvider = Get.find<CurrentSongProvider>();
  Future<void> toggleFavorite(String songId) async {
    bool favorite = await _dbHelper.isFavorite(songId);
    if (favorite) {
      await _dbHelper.removeFromFavorites(songId);
      print("取消收藏: $songId");
    } else {
      await _dbHelper.addToFavorites(songId);
      print("添加收藏: $songId");
    }
    // 更新UI
    setState(() {
      isFavoriteSong = !favorite;
    });
  }


  Future<void> checkFavorite(String songId) async {
    bool favorite = await _dbHelper.isFavorite(songId);
    setState(() {
      isFavoriteSong = favorite;
    });
  }

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // 当播放歌曲变化时，更新收藏状态
    ever(currentSongProvider.currentPlayingSong, (SongItem? song) {
      if (song != null) {
        checkFavorite(song.id);
      }
    });

    // 订阅播放状态控制唱片转动
    currentSongProvider.audioPlayer.playerStateStream.listen((playerState) {
      if (playerState.playing) {
        _rotationController.repeat();
      } else {
        _rotationController.stop();
      }
    });
  }


  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  // 格式化时间显示为 MM:SS
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('正在播放'),
        centerTitle: true,
      ),
      body: Obx(() { // 使用 Obx 替换 Consumer
        final SongItem? currentSong = currentSongProvider.currentPlayingSongItem;
        final AudioPlayer audioPlayer = currentSongProvider.audioPlayer;

        if (currentSong == null) {
          return const Center(
            child: Text('没有歌曲正在播放。'),
          );
        }

        final String imageUrl = currentSong.imageTags != null && currentSong.imageTags!['Primary'] != null
            ? '${ApiConstants.JELLYFIN_BASE_URL}/Items/${currentSong.id}/Images/Primary?tag=${currentSong.imageTags!['Primary']}'
            : 'https://via.placeholder.com/150'; // 默认图片

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _showLyrics
                      ? const LyricsContent(key: ValueKey('lyrics'))
                      : Column(
                    key: const ValueKey('album_info'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RotationTransition(
                        turns: _rotationController,
                        child: CircleAvatar(
                          radius: 120,
                          backgroundColor: Colors.grey[300],
                          backgroundImage: NetworkImage(imageUrl),
                          onBackgroundImageError: (exception, stackTrace) {
                            print('Error loading image: $exception');
                          },
                          child: currentSong.imageTags == null || currentSong.imageTags!['Primary'] == null
                              ? const Icon(Icons.music_note, size: 80, color: Colors.grey)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        currentSong.name ?? "未知歌曲",
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentSong.albumArtist ?? "未知艺术家",
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              GestureDetector(
                onTap: () {
                  setState(() {
                    _showLyrics = !_showLyrics;
                  });
                },
                child: Text(
                  _showLyrics ? "专辑信息" : "歌词",
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 16),

              StreamBuilder<PositionData>(
                stream: ambiguate(audioPlayer.createPositionDataStream()),
                builder: (context, snapshot) {
                  final positionData = snapshot.data ?? PositionData(Duration.zero, Duration.zero, Duration.zero);
                  final Duration position = positionData.position;
                  final Duration bufferedPosition = positionData.bufferedPosition;
                  final Duration duration = positionData.duration;

                  return Column(
                    children: [
                      SeekBar(
                        duration: duration,
                        position: position,
                        bufferedPosition: bufferedPosition,
                        onChanged: (newPosition) {
                          audioPlayer.seek(newPosition);
                        },
                        onChangeEnd: (newPosition) {
                          audioPlayer.seek(newPosition);
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_formatDuration(position), style: const TextStyle(fontSize: 14)),
                            Text(_formatDuration(duration), style: const TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
            IconButton(
        icon: Icon(
        isFavoriteSong ? Icons.favorite : Icons.favorite_border,
        size: 30,
        ),
        color: isFavoriteSong ? Colors.red : Colors.grey,
        onPressed: () {
        final SongItem? currentSong = currentSongProvider.currentPlayingSongItem;
        if (currentSong != null) {
        toggleFavorite(currentSong.id);
        }
        },
        ),

                   ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      textStyle: TextStyle(fontSize: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                     onPressed: ()
                      {

                      final songPath = currentSong.mediaSources?[0].path;
                      print("songPath:"+songPath!);
                       // 2. 检查路径是否存在
                       if (songPath != null) {
                         // 如果路径存在，则跳转
                         Get.toNamed('/aiSing', arguments: songPath);
                       } else {
                         // 如果路径不存在，给用户一个提示
                         Get.snackbar(
                           '操作失败',
                           '无法获取歌曲文件路径，无法进行AI翻唱',
                           snackPosition: SnackPosition.BOTTOM,
                         );
                       }
                       print(jsonEncode(currentSong));
                     },
                    child: Text('AI翻唱'),
                  ),

                  IconButton(
                    icon: const Icon(Icons.replay_10, size: 40),
                    color: Colors.blue,
                    onPressed: () {
                      audioPlayer.seek(audioPlayer.position - const Duration(seconds: 10));
                      print('快退10秒');
                    },
                  ),
                  StreamBuilder<PlayerState>(
                    stream: audioPlayer.playerStateStream,
                    builder: (context, snapshot) {
                      final playerState = snapshot.data;
                      final processingState = playerState?.processingState;
                      final playing = playerState?.playing;

                      if (playing != true || processingState == ProcessingState.buffering || processingState == ProcessingState.loading) {
                        return IconButton(
                          icon: const Icon(Icons.play_circle_filled, size: 70),
                          color: Colors.blue,
                          onPressed: () {
                            currentSongProvider.resumeSong();
                            print('点击播放按钮 (NowPlayingPage)');
                          },
                        );
                      } else if (processingState != ProcessingState.completed) {
                        return IconButton(
                          icon: const Icon(Icons.pause_circle_filled, size: 70),
                          color: Colors.blue,
                          onPressed: () {
                            currentSongProvider.pauseSong();
                            print('点击暂停按钮 (NowPlayingPage)');
                          },
                        );
                      } else {
                        return IconButton(
                          icon: const Icon(Icons.play_circle_filled, size: 70),
                          color: Colors.blue,
                          onPressed: () {
                            currentSongProvider.playSong(currentSong);
                            print('点击播放（已完成）按钮 (NowPlayingPage)');
                          },
                        );
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.forward_10, size: 40),
                    color: Colors.blue,
                    onPressed: () {
                      audioPlayer.seek(audioPlayer.position + const Duration(seconds: 10));
                      print('快进10秒');
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.shuffle, size: 30),
                    color: Colors.grey,
                    onPressed: () {
                      print('点击播放顺序按钮');
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
      ),
    );
  }
}

// 用于组合 just_audio Stream 的扩展方法
extension on AudioPlayer {
  Stream<PositionData> createPositionDataStream() {
    return rxdart.Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
      positionStream,
      bufferedPositionStream,
      durationStream,
          (position, bufferedPosition, duration) =>
          PositionData(position, bufferedPosition, duration ?? Duration.zero),
    );
  }
}

// ambiguate 辅助函数，确保在任何 Flutter 版本下都能正常使用
T? ambiguate<T>(T? value) => value;