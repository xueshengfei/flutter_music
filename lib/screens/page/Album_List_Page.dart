// 文件路径: lib/screens/page/Album_List_Page.dart

import 'package:flutter/material.dart';
import 'package:ohos_music/services/Jellyfin_api.dart'; // 确保 API 服务导入路径正确
import '../../models/AlbumItem.dart'; // 确保 AlbumItem 模型导入路径正确
import '../../widgets/album_card.dart'; // 确保 album_card 组件导入路径正确

// AlbumListPage 是一个有状态组件，负责获取和显示专辑数据
class AlbumListPage extends StatefulWidget {
  const AlbumListPage({super.key});

  @override
  State<AlbumListPage> createState() => _AlbumListPageState();
}

// _AlbumListPageState 混合了 AutomaticKeepAliveClientMixin 来保持 Tab 切换时的页面状态
class _AlbumListPageState extends State<AlbumListPage>
    with AutomaticKeepAliveClientMixin {
  // 存储从 API 获取的专辑列表
  List<AlbumItem> _albumList = [];
  // 标记当前是否正在加载数据
  bool _isLoading = true;

  // 返回 true 来保持状态。当用户切换到其他 Tab 再切回来时，列表不会重新加载
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // 组件初始化时，开始加载专辑数据
    _loadAlbums();
  }

  // 异步方法，用于从 Jellyfin API 获取专辑列表
  Future<void> _loadAlbums() async {
    try {
      // 检查组件是否还在树上，如果不在则不更新状态
      if (mounted) {
        setState(() => _isLoading = true);
      }
      final albums = await JeLlyFinApi.getAlbumList(
        sortBy: 'SortName',
        sortOrder: 'Ascending',
        includeItemTypes: 'MusicAlbum',
        recursive: true,
        fields: 'PrimaryImageAspectRatio,SortName,AlbumArtist,MediaSources',
        imageTypeLimit: 1,
        enableImageTypes: 'Primary,Backdrop,Banner,Thumb',
        startIndex: 0,
        limit: 100, // 可以根据需要实现分页加载
      );
      // 再次检查组件是否还在树上，防止在异步操作完成后组件已被销毁
      if (mounted) {
        setState(() {
          _albumList = albums.items;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('加载专辑时出错: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        // 如果出错，在页面底部显示一个提示条
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载专辑失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 调用 super.build(context) 是使用 AutomaticKeepAliveClientMixin 的要求
    super.build(context);

    // 如果正在加载中，显示一个 Sliver 化的加载指示器
    if (_isLoading) {
      // SliverToBoxAdapter 可以将一个普通的 "盒子" 组件（如 Center）转换成 Sliver
      return const SliverToBoxAdapter(
        child: Center(
          // 为了更好的视觉效果，给加载圈上下一些间距
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 50.0),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
    // 如果加载完成但列表为空，显示提示信息
    else if (_albumList.isEmpty) {
      return const SliverToBoxAdapter(
        child: Center(child: Text('暂无专辑')),
      );
    }
    // 如果加载完成且有数据，显示专辑网格
    else {
      // SliverPadding 用于给 Sliver 组件添加内边距
      return SliverPadding(
        padding: const EdgeInsets.all(12.0),
        // 使用 SliverGrid 来构建网格布局
        sliver: SliverGrid(
          // gridDelegate 控制网格的布局方式
          // 使用 SliverGridDelegateWithMaxCrossAxisExtent 实现响应式布局
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            // 设置每个网格项在交叉轴（横轴）上的最大宽度。
            // Flutter 会根据屏幕总宽度和这个最大宽度，自动计算出合适的列数。
            // 调整这个值可以改变卡片的大小和每行的数量。
            maxCrossAxisExtent: 180.0,

            // 子项的宽高比。例如 0.8 表示高度是宽度的 0.8 倍。
            childAspectRatio: 0.8,

            // 网格项在横轴方向上的间距
            crossAxisSpacing: 12.0,

            // 网格项在主轴（纵轴）方向上的间距
            mainAxisSpacing: 12.0,
          ),
          // SliverChildBuilderDelegate 用于高效地构建列表项，类似于 ListView.builder
          delegate: SliverChildBuilderDelegate(
                (context, index) {
              // 为列表中的每个专辑数据创建一个 AlbumCard
              return AlbumCard(album: _albumList[index]);
            },
            // 告诉 SliverGrid 总共有多少个项
            childCount: _albumList.length,
          ),
        ),
      );
    }
  }
}