import 'package:flutter/material.dart';
import 'package:ohos_music/models/SongItem.dart';
import 'package:ohos_music/widgets/song_card.dart';
import 'package:ohos_music/services/Jellyfin_api.dart';

import '../services/song_api.dart';

class SongSearchDelegate extends SearchDelegate<String?> {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.isEmpty) {
      return const Center(child: Text('请输入搜索内容'));
    }

    return FutureBuilder<List<SongItem>>(
      future: _searchSongs(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('搜索出错: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('没有找到相关歌曲'));
        }

        return SongList(songs: snapshot.data!);
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    // 这里可以添加搜索建议，例如热门搜索或历史记录
    return ListView(
      // children: [
      //   ListTile(
      //     leading: const Icon(Icons.search),
      //     title: const Text('热门搜索'),
      //     onTap: () {
      //       query = '热门歌曲';
      //       showResults(context);
      //     },
      //   ),
      //   ListTile(
      //     leading: const Icon(Icons.search),
      //     title: const Text('最新歌曲'),
      //     onTap: () {
      //       query = '最新发布';
      //       showResults(context);
      //     },
      //   ),
      // ],
    );
  }

  Future<List<SongItem>> _searchSongs(String query) async {
    try {
      final response = await SongApi.searchSongList(
        searchTerm: query,
        fields: 'PrimaryImageAspectRatio,SortName,MediaSources',
        limit: 50,
      );

      // 假设 SongResponse 有一个 items 属性返回 List<SongItem>
      return response.items;
    } catch (e) {
      throw Exception('搜索失败: $e');
    }
  }
}

/// 一个用于展示歌曲列表的无状态组件。
class SongList extends StatelessWidget {
  final List<SongItem> songs;

  const SongList({
    Key? key,
    required this.songs,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final song = songs[index];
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