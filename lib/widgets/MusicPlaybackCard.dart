import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio_ohos/just_audio_ohos.dart'; // 导入 just_audio_ohos 以获取 ProcessingState

// 假设这个文件存在，用于存放Jellyfin服务器的基础URL
import 'package:ohos_music/constants/ApiConstants.dart';
// 假设这个文件存在，定义了歌曲的数据模型
import 'package:ohos_music/models/SongItem.dart';
import 'package:ohos_music/providers/current_song_provider.dart'; // 导入 CurrentSongProvider

class MusicPlaybackCard extends StatefulWidget {
  const MusicPlaybackCard({Key? key}) : super(key: key);

  @override
  State<MusicPlaybackCard> createState() => _MusicPlaybackCardState();
}

class _MusicPlaybackCardState extends State<MusicPlaybackCard> {
  // 定义一个变量来跟踪上一次播放的歌曲ID，用于检测歌曲是否切换
  String? _lastPlayingSongId;

  @override
  Widget build(BuildContext context) {
    // 使用 Consumer 来监听 CurrentSongProvider 的变化
    return Consumer<CurrentSongProvider>(
      builder: (context, currentSongProvider, child) {
        final SongItem? currentSong = currentSongProvider.currentPlayingSongItem;
        final AudioPlayer audioPlayer = currentSongProvider.audioPlayer;

        // --- 核心逻辑：检测歌曲变化并自动播放 ---
        // 如果当前有歌曲，并且歌曲ID与上一次不同
        if (currentSong != null && currentSong.id != _lastPlayingSongId) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            // 在下一帧触发播放，避免在 build 期间直接调用 setState 或修改 Provider
            currentSongProvider.playSong(currentSong);
            _lastPlayingSongId = currentSong.id; // 更新上一次播放的歌曲ID
          });
        }
        // --- 核心逻辑结束 ---

        // 如果没有当前播放的歌曲，则不显示播放卡片
        if (currentSong == null) {
          return const SizedBox.shrink(); // 返回一个空占位符
        }

        return Card(
          // 移除外边距，让卡片紧贴底部或边缘，实现悬浮效果
          margin: EdgeInsets.zero,
          // 添加阴影效果，让卡片看起来像是浮在页面上方
          elevation: 8.0,
          child: Container(
            // 设置卡片固定的高度
            height: 70,
            // 设置卡片内部内容的水平填充
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                // 专辑封面或歌曲图片
                // 检查 song 对象中是否存在图片标签，并且 Primary 类型的图片标签是否存在
                currentSong.imageTags != null && currentSong.imageTags!['Primary'] != null
                    ? Image.network(
                  // 拼接图片URL，从 Jellyfin 服务器获取歌曲主图
                  '${ApiConstants.JELLYFIN_BASE_URL}/Items/${currentSong.id}/Images/Primary?tag=${currentSong.imageTags!['Primary']}',
                  width: 50, // 图片宽度
                  height: 50, // 图片高度
                  fit: BoxFit.cover, // 图片填充模式，覆盖整个区域
                )
                    : const Icon(Icons.music_note, size: 50), // 如果没有图片，则显示一个默认的音乐图标
                const SizedBox(width: 16), // 图片和文字信息之间的间距

                // 歌曲信息（标题和艺术家）
                Expanded(
                  // 使用Expanded让这部分内容占据剩余的所有水平空间
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center, // 垂直居中对齐
                    crossAxisAlignment: CrossAxisAlignment.start, // 水平左对齐
                    children: [
                      Text(
                        currentSong.name ?? "未知歌曲", // 歌曲标题，如果为空则显示“未知歌曲”
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 1, // 标题最多显示一行
                        overflow: TextOverflow.ellipsis, // 如果标题过长，则显示省略号
                      ),
                      Text(
                        currentSong.albumArtist ?? "未知艺术家", // 专辑艺术家，如果为空则显示“未知艺术家”
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        maxLines: 1, // 艺术家名称最多显示一行
                        overflow: TextOverflow.ellipsis, // 如果艺术家名称过长，则显示省略号
                      ),
                    ],
                  ),
                ),

                // 播放/暂停按钮
                StreamBuilder<PlayerState>(
                  stream: audioPlayer.playerStateStream,
                  builder: (context, snapshot) {
                    final playerState = snapshot.data;
                    final processingState = playerState?.processingState;
                    final playing = playerState?.playing;

                    // 根据播放状态显示不同的图标
                    if (playing != true || processingState == ProcessingState.buffering || processingState == ProcessingState.loading) {
                      return IconButton(
                        icon: const Icon(Icons.play_circle_filled, size: 40),
                        color: Colors.blue,
                        onPressed: () {
                          currentSongProvider.resumeSong(); // 恢复播放
                          print('点击播放按钮');
                        },
                      );
                    } else if (processingState != ProcessingState.completed) {
                      return IconButton(
                        icon: const Icon(Icons.pause_circle_filled, size: 40),
                        color: Colors.blue,
                        onPressed: () {
                          currentSongProvider.pauseSong(); // 暂停播放
                          print('点击暂停按钮');
                        },
                      );
                    } else {
                      // 播放完成或未知状态，显示播放按钮
                      return IconButton(
                        icon: const Icon(Icons.play_circle_filled, size: 40),
                        color: Colors.blue,
                        onPressed: () {
                          // 播放完成时，点击可以重新播放当前歌曲或播放下一首
                          currentSongProvider.playSong(currentSong); // 重新播放当前歌曲
                          print('点击播放（已完成）按钮');
                        },
                      );
                    }
                  },
                ),

                // 下一首按钮 (可选)
                IconButton(
                  icon: const Icon(Icons.skip_next, size: 40), // 下一首图标
                  color: Colors.grey, // 按钮颜色
                  onPressed: () {
                    // TODO: 在此处实现实际的下一首歌曲逻辑。
                    // 这也需要与你的音频播放服务进行交互。
                    print('点击下一首按钮');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}