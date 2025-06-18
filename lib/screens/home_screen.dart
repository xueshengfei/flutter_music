// 文件路径: lib/screens/home_screen.dart

import 'package:flutter/material.dart';
// 导入专辑列表页面
import 'package:ohos_music/screens/page/Album_List_Page.dart';
import 'package:ohos_music/screens/page/artist_list_page.dart';
// 导入搜索代理
import 'package:ohos_music/screens/song_search_delegate.dart';
// 导入歌曲列表页面
import 'page/song_page.dart';

// HomeScreen 是一个有状态的组件，因为它需要管理 TabController
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// _HomeScreenState 混合了 SingleTickerProviderStateMixin 以提供 vsync 给 TabController
class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  // Tab 控制器，用于同步 TabBar 和 TabBarView
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // 初始化 TabController，长度为4，表示有4个Tab
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    // 在组件销毁时，也要销毁 TabController 以释放资源
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 顶部应用栏
      appBar: AppBar(
        // 应用标题
        title: const Text('音乐App'),
        // 右侧操作按钮
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // 点击时显示搜索页面
              showSearch(context: context, delegate: SongSearchDelegate());
            },
          ),
        ],
        // AppBar 的底部通常用来放置 TabBar
        bottom: TabBar(
          // 绑定 TabController
          controller: _tabController,
          // isScrollable: true, // 如果Tab标签很多，可以设置为 true 使其可以滚动
          // 定义每个 Tab 的显示内容
          tabs: const [
            Tab(text: '歌曲'),
            Tab(text: '专辑'),
            Tab(text: '歌手'),
            Tab(text: '播放列表'),
          ],
        ),
      ),
      // 主体内容区域，使用 TabBarView 来实现可滑动的页面切换
      body: TabBarView(
        // 绑定同一个 TabController
        controller: _tabController,
        // 每个 Tab 对应的页面内容
        children: [
          // **歌曲列表 Tab 的内容**
          // CustomScrollView 用于构建复杂的滚动视图，其子项必须是 Sliver 类型
          CustomScrollView(
            slivers: [
              SongListPage(), // SongListPage 应该是一个返回 Sliver 的 Widget
            ],
          ),

          // **专辑列表 Tab 的内容**
          // 这里同样使用 CustomScrollView，因为 AlbumListPage 将返回一个 SliverGrid
          CustomScrollView(
            slivers: [
              AlbumListPage(), // AlbumListPage 返回的是 Sliver，所以可以直接放在这里
            ],
          ),
              ArtistListPage(), // AlbumListPage 返回的是 Sliver，所以可以直接放在这里

          // **播放列表 Tab 的内容** (占位符)
          const Center(child: Text('播放列表内容')),
        ],
      ),
    );
  }
}