// 文件路径: lib/screens/page/Album_Detail_Page.dart

import 'package:flutter/material.dart';
import 'package:ohos_music/services/Jellyfin_api.dart';
import 'package:ohos_music/utils/image.dart';
import 'package:ohos_music/widgets/song_card.dart';
import '../../models/AlbumItem.dart';
import '../../models/SongItem.dart';// 假设有一个 SongItem 组件用于显示歌曲

class AlbumDetailPage extends StatefulWidget {
  final AlbumItem album;

  const AlbumDetailPage({super.key, required this.album});

  @override
  State<AlbumDetailPage> createState() => _AlbumDetailPageState();
}

class _AlbumDetailPageState extends State<AlbumDetailPage> {
  List<SongItem> _songList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlbumSongs();
  }


  Future<void> _loadAlbumSongs() async {
    try {
      if (mounted) {
        setState(() => _isLoading = true);
      }

      final songsResponse = await JeLlyFinApi.getAlbumSongs(
          parentId: widget.album.id,
        sortBy: 'IndexNumber',
      );

      if (mounted) {
        setState(() {
          _songList = songsResponse.items;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('加载专辑歌曲时出错: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载专辑歌曲失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: AppBar(
        title: Text(widget.album.name),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 专辑封面和基本信息
          _buildAlbumHeader(),
          // 歌曲列表
          _buildSongList(),
        ],
      ),
    );
  }

  Widget _buildAlbumHeader() {
    final imageUrl = getImageUrl(widget.album); // 先获取图片URL
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 专辑封面
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              image: imageUrl != null
                  ? DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              )
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          // 专辑信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.album.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if ( widget.album.albumArtist != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      widget.album.albumArtist ?? '未知艺术家',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                if (widget.album.productionYear != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      '年份: ${widget.album.productionYear}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                if (widget.album.childCount != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      '${widget.album.childCount} 首歌曲',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSongList() {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 50.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_songList.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 50.0),
          child: Text('暂无歌曲'),
        ),
      );
    }

    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: _songList.length,
      itemBuilder: (context, index) {
        final song = _songList[index];
        return SongCard(
          song: song,

        );
      },
    );
  }

}