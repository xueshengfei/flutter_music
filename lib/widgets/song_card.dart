import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ohos_music/constants/ApiConstants.dart';
import 'package:ohos_music/models/SongItem.dart';
import 'package:get/get.dart'; // 导入 GetX 库

import '../providers/current_song_provider.dart';

class SongCard extends StatelessWidget { // 推荐将 StatelessWidget 替换为 StateX 或 GetView
  final SongItem? song;

  const SongCard({Key? key, this.song}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 使用 Obx 来监听响应式变量 _currentPlayingSongItem 的变化
    // Obx 会在其内部引用的响应式变量发生变化时自动重建
    return Obx( ()
    {
      // 通过 Get.find() 获取 CurrentSongProvider 的实例
      final currentSongProvider = Get.find<CurrentSongProvider>();
      // 检查当前播放歌曲的ID是否与此卡片的歌曲ID匹配
      final bool isCurrentPlaying =
          currentSongProvider.currentPlayingSongItem?.id == song?.id;

      return song != null
          ? Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        color: isCurrentPlaying ? Colors.blue[50] : Colors.white,
        child: ListTile(
          leading: song!.imageTags != null &&
              song!.imageTags!['Primary'] != null
              ? Image.network(
            '${ApiConstants.JELLYFIN_BASE_URL}/Items/${song!.id}/Images/Primary?tag=${song!.imageTags!['Primary']}',
            width: 50,
            height: 50,
            fit: BoxFit.cover,
          )
              : const Icon(Icons.music_note, size: 50),
          title: Text(
            song!.name ?? "未知歌曲",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            '${song!.albumArtist ?? "未知艺术家"} • ${song!.productionYear?.toString() ?? "未知年份"}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () {
            if (song != null) {
              // 调用控制器的方法来播放歌曲
              currentSongProvider.playSong(song!);
            }
          },
        ),
      )
          : Container();
    } );
  }
}