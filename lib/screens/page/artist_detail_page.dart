// 文件路径: lib/screens/page/Artist_Detail_Page.dart

import 'package:flutter/material.dart';
import 'package:ohos_music/models/ArtistItem.dart'; // 导入歌手模型
import 'package:ohos_music/services/Jellyfin_api.dart'; // 导入 Jellyfin API 服务
import 'package:ohos_music/utils/image.dart';
import 'package:ohos_music/widgets/album_card.dart'; // 导入专辑卡片组件 (注意：这里通常指 AlbumCard，但你用作 ArtistCard 了)
import 'package:ohos_music/widgets/song_card.dart'; // 导入歌曲卡片组件
import 'package:ohos_music/models/AlbumItem.dart'; // 导入专辑模型
import 'package:ohos_music/models/SongItem.dart'; // 导入歌曲模型

// ArtistDetailPage 是一个有状态组件，用于显示歌手的详细信息、歌曲和专辑
class ArtistDetailPage extends StatefulWidget {
  final ArtistItem artist; // 接收传入的歌手对象

  const ArtistDetailPage({Key? key, required this.artist}) : super(key: key);

  @override
  State<ArtistDetailPage> createState() => _ArtistDetailPageState();
}

class _ArtistDetailPageState extends State<ArtistDetailPage> with SingleTickerProviderStateMixin {
  late TabController _tabController; // TabBarView 的控制器
  late Future<List<SongItem>> _songsFuture; // 存储异步获取的歌曲列表的 Future
  late Future<List<AlbumItem>> _albumsFuture; // 存储异步获取的专辑列表的 Future

  @override
  void initState() {
    super.initState();
    // 初始化 TabController，有两个 Tab（歌曲和专辑）
    _tabController = TabController(length: 2, vsync: this);
    // 开始加载歌手的歌曲和专辑
    _songsFuture = _loadArtistSongs();
    _albumsFuture = _loadArtistAlbums();
  }

  @override
  void dispose() {
    _tabController.dispose(); // 释放 TabController 资源
    super.dispose();
  }

  // 异步加载歌手歌曲的方法
  Future<List<SongItem>> _loadArtistSongs() async {
    try {
      // 调用 JellyfinAPI 获取指定歌手的歌曲列表
      final songsResult = await JeLlyFinApi.getSongsByArtist(
        artistIds: widget.artist.id, // 传入歌手 ID
        sortBy: 'SortName',
        sortOrder: 'Ascending',
        includeItemTypes: 'Audio', // 确保获取的是音频类型
        fields:'SortName,AlbumArtist,MediaSources',
        limit: 100, // 限制获取数量
      );
      return songsResult.items; // 返回歌曲列表
    } catch (e) {
      print('加载歌手歌曲时出错: $e');
      // 可以在这里显示错误信息给用户
      return []; // 出错时返回空列表
    }
  }

  // 异步加载歌手专辑的方法
  Future<List<AlbumItem>> _loadArtistAlbums() async {
    try {
      // 调用 JellyfinAPI 获取指定歌手的专辑列表
      final albumsResult = await JeLlyFinApi.getAlbumsByArtist(
          widget.artist.id
      );
      return albumsResult.items; // 返回专辑列表
    } catch (e) {
      print('加载歌手专辑时出错: $e');
      // 可以在这里显示错误信息给用户
      return []; // 出错时返回空列表
    }
  }

  @override
  Widget build(BuildContext context) {
    // 获取歌手图片的 URL
    final String? artistImageUrl = getImageUrl(widget.artist);

    return Scaffold(
      // AppBar 显示歌手的名称
      appBar: AppBar(title: Text(widget.artist.name)),
      body: NestedScrollView(
        // headerSliverBuilder 用于构建可折叠的 AppBar
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 250.0, // AppBar 展开时的高度
            floating: false, // 不浮动
            pinned: true, // 固定在顶部
            flexibleSpace: FlexibleSpaceBar(
              background: Stack( // 使用 Stack 来叠加图片和渐变
                fit: StackFit.expand,
                children: [
                  artistImageUrl != null
                      ? Image.network(
                    artistImageUrl,
                    fit: BoxFit.cover, // 图片填充方式
                    errorBuilder: (context, error, stackTrace) =>
                    const Center(child: Icon(Icons.person, size: 100, color: Colors.grey)), // 图片加载失败时的占位符
                  )
                      : const Center(child: Icon(Icons.person, size: 100, color: Colors.grey)), // 没有图片时的占位符
                  // 添加一个渐变层，用于改善文字可读性
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.5), // 底部半透明黑色
                          ],
                          stops: const [0.6, 1.0], // 渐变从60%处开始，到底部完全变黑
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottom: TabBar(
              controller: _tabController, // 绑定 TabController
              tabs: const [
                Tab(text: '歌曲'), // 第一个 Tab：歌曲
                Tab(text: '专辑'), // 第二个 Tab：专辑
              ],
              labelColor: Colors.white, // 选中标签文字颜色
              unselectedLabelColor: Colors.white70, // 未选中标签文字颜色
              indicatorColor: Colors.blueAccent, // 指示器颜色
            ),
          ),
        ],
        // TabBarView 用于显示 Tab 对应的内容
        body: TabBarView(
          controller: _tabController, // 绑定 TabController
          children: [
            // 歌曲 Tab 的内容
            FutureBuilder<List<SongItem>>(
              future: _songsFuture, // 监听歌曲 Future
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator()); // 加载中显示加载指示器
                } else if (snapshot.hasError) {
                  return Center(child: Text('加载歌曲失败: ${snapshot.error}')); // 加载失败显示错误信息
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('未找到任何歌曲。')); // 没有数据时显示提示
                } else {
                  // 使用 ListView.builder 显示歌曲列表
                  return ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      return SongCard(song: snapshot.data![index]); // 传入 SongItem 作为 song
                    },
                  );
                }
              },
            ),
            // 专辑 Tab 的内容
            FutureBuilder<List<AlbumItem>>(
              future: _albumsFuture, // 监听专辑 Future
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator()); // 加载中显示加载指示器
                } else if (snapshot.hasError) {
                  return Center(child: Text('加载专辑失败: ${snapshot.error}')); // 加载失败显示错误信息
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('未找到任何专辑。')); // 没有数据时显示提示
                } else {
                  // 使用 GridView.builder 显示专辑列表，每行显示两张专辑
                  return GridView.builder(
                    padding: const EdgeInsets.all(8.0), // 网格内边距
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 每行两列
                      crossAxisSpacing: 8.0, // 列间距
                      mainAxisSpacing: 8.0, // 行间距
                      childAspectRatio: 0.7, // 子项宽高比，根据内容调整
                    ),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      return AlbumCard(album: snapshot.data![index]); // 传入专辑对象
                    },
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}