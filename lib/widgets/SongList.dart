import 'package:flutter/material.dart';
import 'package:ohos_music/models/SongItem.dart';
// 假设 SongCard 组件位于 widgets/song_card.dart
import 'package:ohos_music/widgets/song_card.dart';

/// 一个用于展示歌曲列表的无状态组件。
/// 它接受一个 SongItem 列表，并为列表中的每首歌曲渲染一个 SongCard。
class SongList extends StatelessWidget {
  /// 歌曲列表，可以为空。
  final List<SongItem>? songs;

  const SongList({
    Key? key,
    this.songs,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 如果歌曲列表为空或没有数据，显示一个提示信息。
    if (songs == null || songs!.isEmpty) {
      return const Center(
        child: Text('暂无歌曲'),
      );
    }

    // 使用 ListView.builder 来高效地渲染歌曲卡片列表。
    return ListView.builder(
      itemCount: songs!.length,
      itemBuilder: (context, index) {
        final song = songs![index];
        // 为每首歌曲渲染一个 SongCard 组件，并添加分割线以增强视觉效果。
        return Column(
          children: [
            SongCard(song: song),
            const Divider(height: 16, thickness: 0.5),
          ],
        );
      },
    );
  }
}
