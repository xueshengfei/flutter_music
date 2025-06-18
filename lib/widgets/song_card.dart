import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ohos_music/constants/ApiConstants.dart';
import 'package:ohos_music/models/SongItem.dart';
import 'package:provider/provider.dart';

import '../providers/current_song_provider.dart';

class SongCard extends StatefulWidget {
  final SongItem? song; // 修改为可空类型

  const SongCard({Key? key, this.song}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _SongCard();
}

class _SongCard extends State<SongCard> {
  // 移除 _isPlaying 状态，SongCard 不再管理播放状态的显示

  @override
  Widget build(BuildContext context) {
    // 使用 Consumer 来监听 CurrentSongProvider，以便更新选中歌曲的背景色
    return Consumer<CurrentSongProvider>(
      builder: (context, currentSongProvider, child) {
        final bool isCurrentPlaying = currentSongProvider.currentPlayingSongItem?.id == widget.song?.id;

        return widget.song != null // 确保song不为空
            ? Card(
          margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          // 根据是否是当前播放的歌曲来改变背景色
          color: isCurrentPlaying ? Colors.blue[50] : Colors.white,
          child: ListTile(
            leading: widget.song!.imageTags != null && widget.song!.imageTags!['Primary'] != null
                ? Image.network(
              '${ApiConstants.JELLYFIN_BASE_URL}/Items/${widget.song!.id}/Images/Primary?tag=${widget.song!.imageTags!['Primary']}',
              width: 50,
              height: 50,
              fit: BoxFit.cover,
            )
                : Icon(Icons.music_note, size: 50),
            title: Text(
              widget.song!.name ?? "未知歌曲", // 如果name为空，则显示"未知歌曲"
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${widget.song!.albumArtist ?? "未知艺术家"} • ${widget.song!.productionYear?.toString() ?? "未知年份"}', // 处理可能的null值
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            // SongCard 不再显示播放/暂停图标，这个逻辑移到 MusicPlaybackCard
            // trailing: Icon(
            //   _isPlaying ? Icons.pause_circle : Icons.play_circle,
            //   color: _isPlaying ? Colors.blue : Colors.grey,
            // ),

            onTap: () {
              // 当点击歌曲卡片时，通知 CurrentSongProvider 播放这首歌
              if (widget.song != null) {
                currentSongProvider.playSong(widget.song!);
              }
            },
          ),
        )
            : Container(); // 如果song为null，则返回一个空容器或其他占位符
      },
    );
  }

  // 这个方法在 SongCard 中不再使用，但为了完整性可以保留，
  // 或者如果它与歌曲数据处理有关，则应放在 SongItem 或一个工具类中。
  String _formatDuration(int ticks) {
    final duration = Duration(microseconds: ticks ~/ 10);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}