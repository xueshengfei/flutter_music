import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ohos_music/database/dp_helper.dart';
import 'package:ohos_music/models/SongItem.dart';
import 'package:ohos_music/widgets/song_card.dart';
import '../../models/favorite_item.dart';

// 定义一个新模型，将收藏记录和歌曲信息组合在一起
class FavoriteWithSong {
  final FavoriteItem favorite;
  final SongItem? song;
  FavoriteWithSong(this.favorite, this.song);
}

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({Key? key}) : super(key: key);

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final DbHelper _dbHelper = DbHelper();
  late Future<List<FavoriteWithSong>> _favoritesWithSongsFuture;

  @override
  void initState() {
    super.initState();
    _refreshFavorites();
  }

  // 刷新收藏列表
  void _refreshFavorites() {
    setState(() {
      _favoritesWithSongsFuture = _loadFavoritesWithSongs();
    });
  }

  // 加载收藏和歌曲信息
  Future<List<FavoriteWithSong>> _loadFavoritesWithSongs() async {
    final favoriteItems = await _dbHelper.getAllFavorites();
    final songFutures =
    favoriteItems.map((fav) => _dbHelper.getSongById(fav.songId)).toList();
    final dbSongs = await Future.wait(songFutures);

    final List<FavoriteWithSong> result = [];
    for (int i = 0; i < favoriteItems.length; i++) {
      final songItem = dbSongs[i]?.toSongItem();
      result.add(FavoriteWithSong(favoriteItems[i], songItem));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的收藏'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await _showClearAllDialog();
            },
          ),
        ],
      ),
      body: FutureBuilder<List<FavoriteWithSong>>(
        future: _favoritesWithSongsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('错误: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('暂无收藏'));
          }

          final favoritesWithSongs = snapshot.data!;
          return ListView.builder(
            itemCount: favoritesWithSongs.length,
            itemBuilder: (context, index) {
              final item = favoritesWithSongs[index];
              if (item.song == null) {
                return const SizedBox.shrink();
              }

              return Column(
                children: [
                  SongCard(song: item.song),
                  const Divider(height: 16, thickness: 0.5),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // 清空收藏
  Future<void> _showClearAllDialog() async {
    await Get.defaultDialog(
      title: '清空收藏',
      middleText: '确定要清空所有收藏吗？此操作不可撤销',
      textConfirm: '清空',
      textCancel: '取消',
      confirmTextColor: Colors.white,
      onConfirm: () async {
        final favorites = await _dbHelper.getAllFavorites();
        for (var fav in favorites) {
          await _dbHelper.removeFromFavorites(fav.songId);
        }
        _refreshFavorites();
        Get.back();
        Get.snackbar('提示', '已清空所有收藏');
      },
    );
  }

  String _formatTime(DateTime time) {
    return '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')} '
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
