import 'package:flutter/material.dart';
import 'package:ohos_music/services/Jellyfin_api.dart'; // 确保 JellyfinAPI 的路径正确
import 'package:ohos_music/widgets/song_card.dart'; // 确保 song_card 的路径正确
import '../../models/SongItem.dart'; // 确保 SongItem 的路径正确

// 歌曲列表页面组件
class SongListPage extends StatefulWidget {
  const SongListPage({Key? key}) : super(key: key);

  @override
  State<SongListPage> createState() => _SongListPageState();
}

class _SongListPageState extends State<SongListPage> {
  List<SongItem> _songList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSongs(); // 组件初始化时加载歌曲数据
  }

  // 异步加载歌曲数据的方法
  Future<void> _loadSongs() async {
    try {
      setState(() {
        _isLoading = true; // 开始加载，设置加载状态为 true
      });

      final songs = await JeLlyFinApi.getSongList(
        sortBy: 'SortName',
        sortOrder: 'Ascending',
        includeItemTypes: 'Audio', // 注意：如果实际是获取音频文件，这里可能需要改为 'Audio' 或 'Song'
        recursive: true,
        fields: 'PrimaryImageAspectRatio,SortName',
        imageTypeLimit: 1,
        enableImageTypes: 'Primary,Backdrop,Banner,Thumb',
        startIndex: 100,
        limit: 100,
      );
      setState(() {
        _songList = songs.items; // 更新歌曲列表
        _isLoading = false; // 加载完成，设置加载状态为 false
      });
    } catch (e) {
      // 捕获加载错误
      print('Error loading songs: $e');
      setState(() {
        _isLoading = false; // 加载失败也取消加载状态
        // 可以在这里添加代码来显示错误信息给用户，例如 SnackBar
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      // 如果正在加载，返回一个 SliverToBoxAdapter 包裹的加载指示器
      // 这样它可以在 CustomScrollView 中正确显示
      return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
    } else if (_songList.isEmpty) {
      // 如果没有歌曲数据，返回一个 SliverToBoxAdapter 包裹的提示文本
      return const SliverToBoxAdapter(child: Center(child: Text('暂无歌曲推荐。')));
    } else {
      // 如果有数据，直接返回 SliverList
      // SliverList 是 CustomScrollView 的一个子项，用于显示列表
      return SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) => SongCard(song: _songList[index]),
          childCount: _songList.length,
        ),
      );
    }
  }
}