import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ohos_music/models/SongItem.dart';
import 'package:ohos_music/providers/current_song_provider.dart';
import 'package:ohos_music/database/dp_helper.dart';
import 'package:ohos_music/widgets/song_card.dart';
import '../../models/history_item.dart';

// 定义一个新模型，将历史记录和歌曲信息组合在一起
class HistoryWithSong {
  final HistoryItem history;
  final SongItem? song;
  HistoryWithSong(this.history, this.song);
}

class HistoryPage extends StatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final DbHelper _dbHelper = DbHelper();
  late Future<List<HistoryWithSong>> _historyWithSongsFuture;

  @override
  void initState() {
    super.initState();
    _refreshHistory();
  }

  // 刷新历史记录，并一次性获取所有歌曲信息
  void _refreshHistory() {
    setState(() {
      _historyWithSongsFuture = _loadHistoryWithSongs();
    });
  }

  Future<List<HistoryWithSong>> _loadHistoryWithSongs() async {
    final historyItems = await _dbHelper.getAllHistory();
    // 使用 Future.wait 并发获取所有歌曲信息
    final songFutures = historyItems.map((history) => _dbHelper.getSongById(history.songId)).toList();
    final dbSongs = await Future.wait(songFutures);

    // 将历史记录和歌曲数据组合成新列表
    final List<HistoryWithSong> result = [];
    for (int i = 0; i < historyItems.length; i++) {
      // 将 DbSong 转换为 SongItem
      final songItem = dbSongs[i]?.toSongItem();
      result.add(HistoryWithSong(historyItems[i], songItem));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('播放历史'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await _showClearAllDialog();
            },
          ),
        ],
      ),
      body: FutureBuilder<List<HistoryWithSong>>(
        future: _historyWithSongsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('错误: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('暂无播放历史'));
          }

          final historyWithSongs = snapshot.data!;
          return ListView.builder(
            itemCount: historyWithSongs.length,
            itemBuilder: (context, index) {
              final item = historyWithSongs[index];
              // 检查歌曲是否存在，如果不存在则不显示这个 ListTile
              if (item.song == null) {
                return const SizedBox.shrink(); // 返回一个空占位符
              }

              return Column(
                children: [
                  SongCard(song: item.song), // 直接使用已经加载好的 song 数据
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '播放时间: ${_formatTime(item.history.playTime)}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Text(
                          '播放 ${item.history.playCount} 次',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 16, thickness: 0.5),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // ... (_showClearAllDialog 和 _formatTime 保持不变)
  Future<void> _showClearAllDialog() async {
    await Get.defaultDialog(
      title: '清空历史记录',
      middleText: '确定要清空所有播放历史吗？此操作不可撤销',
      textConfirm: '清空',
      textCancel: '取消',
      confirmTextColor: Colors.white,
      onConfirm: () async {
        await _dbHelper.clearAllHistory();
        _refreshHistory();
        Get.back();
        Get.snackbar('提示', '已清空所有历史记录');
      },
    );
  }
  String _formatTime(DateTime time) {
    return '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')} '
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}