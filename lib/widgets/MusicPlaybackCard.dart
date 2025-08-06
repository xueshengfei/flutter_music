import 'package:flutter/material.dart';
import 'package:get/get.dart'; // 导入 GetX 库
import 'package:ohos_music/app/route.dart';
import 'package:just_audio_ohos/just_audio_ohos.dart';

import 'package:ohos_music/constants/ApiConstants.dart';
import 'package:ohos_music/models/SongItem.dart';
import 'package:ohos_music/providers/current_song_provider.dart';

class MusicPlaybackCard extends StatelessWidget {
  const MusicPlaybackCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 使用 Get.find() 获取 CurrentSongProvider 的实例
    final CurrentSongProvider currentSongProvider = Get.find<CurrentSongProvider>();

    // 使用 Obx 监听 currentSongProvider 中的响应式变量
    return Obx(() {
      // Obx 会在其内部引用的响应式变量 _currentPlayingSongItem 变化时自动重建
      final SongItem? currentSong = currentSongProvider.currentPlayingSongItem;
      final AudioPlayer audioPlayer = currentSongProvider.audioPlayer;

      // 如果没有当前播放的歌曲，则不显示播放卡片
      if (currentSong == null) {
        return const SizedBox.shrink();
      }

      // 歌单点击事件
      return GestureDetector(
        onTap: () {
          // 使用 GetX 路由导航到 nowPlayingPage
          Get.toNamed(AppRoutes.nowPlayingPage);
        },
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 8.0,
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                // 专辑封面或歌曲图片
                currentSong.imageTags != null && currentSong.imageTags!['Primary'] != null
                    ? Image.network(
                  '${ApiConstants.JELLYFIN_BASE_URL}/Items/${currentSong.id}/Images/Primary?tag=${currentSong.imageTags!['Primary']}',
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                )
                    : const Icon(Icons.music_note, size: 50),
                const SizedBox(width: 16),

                // 歌曲信息
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentSong.name ?? "未知歌曲",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        currentSong.albumArtist ?? "未知艺术家",
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // 播放/暂停按钮 (使用 StreamBuilder 保持不变)
                StreamBuilder<PlayerState>(
                  stream: audioPlayer.playerStateStream,
                  builder: (context, snapshot) {
                    final playerState = snapshot.data;
                    final processingState = playerState?.processingState;
                    final playing = playerState?.playing;

                    if (playing != true || processingState == ProcessingState.buffering || processingState == ProcessingState.loading) {
                      return IconButton(
                        icon: const Icon(Icons.play_circle_filled, size: 40),
                        color: Colors.blue,
                        onPressed: () {
                          currentSongProvider.resumeSong();
                          print('点击播放按钮');
                        },
                      );
                    } else if (processingState != ProcessingState.completed) {
                      return IconButton(
                        icon: const Icon(Icons.pause_circle_filled, size: 40),
                        color: Colors.blue,
                        onPressed: () {
                          currentSongProvider.pauseSong();
                          print('点击暂停按钮');
                        },
                      );
                    } else {
                      return IconButton(
                        icon: const Icon(Icons.play_circle_filled, size: 40),
                        color: Colors.blue,
                        onPressed: () {
                          currentSongProvider.playSong(currentSong);
                          print('点击播放（已完成）按钮');
                        },
                      );
                    }
                  },
                ),

                // 下一首按钮
                IconButton(
                  icon: const Icon(Icons.skip_next, size: 40),
                  color: Colors.grey,
                  onPressed: () {
                    // TODO: 在此处实现实际的下一首歌曲逻辑。
                    print('点击下一首按钮');
                  },
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}