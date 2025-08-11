// 文件路径: lib/screens/page/artist_List_Page.dart

import 'package:flutter/material.dart';
import 'package:ohos_music/constants/commonConstants.dart';
import 'package:ohos_music/services/Jellyfin_api.dart';
import '../../models/ArtistItem.dart';
import '../../widgets/artist_card.dart';

class ArtistListPage extends StatefulWidget {
  const ArtistListPage({super.key});

  @override
  State<ArtistListPage> createState() => _ArtistListPageState();
}

class _ArtistListPageState extends State<ArtistListPage>
    with AutomaticKeepAliveClientMixin {
  List<ArtistItem> _artistList = [];
  bool _isLoading = true;
  int _totalCount = 0;
  int _currentPage = 1;
  final int _limit = 54;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadArtists();
  }

  Future<void> _loadArtists() async {
    try {
      if (mounted) {
        setState(() => _isLoading = true);
      }

      final int startIndex = (_currentPage - 1) * _limit;

      final artistsResponse = await JeLlyFinApi.getArtistList(
        sortBy: 'SortName',
        sortOrder: 'Ascending',
        recursive: true,
        fields: 'PrimaryImageAspectRatio,SortName,AlbumArtist,MediaSources',
        imageTypeLimit: 1,
        enableImageTypes: 'Primary,Backdrop,Banner,Thumb',
        startIndex: startIndex,
        limit: _limit,
      );

      if (mounted) {
        setState(() {
          _artistList = artistsResponse.items;
          _isLoading = false;
          _totalCount = artistsResponse.totalRecordCount;
        });
      }
    } catch (e) {
      print('加载歌手时出错: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('加载歌手失败: $e')),
          );
        });
      }
    }
  }

  int get _totalPages {
    if (_totalCount == 0) return 1;
    return (_totalCount / _limit).ceil();
  }

  void _goToPreviousPage() {
    if (_currentPage > 1) {
      setState(() {
        _currentPage--;
      });
      _loadArtists();
    }
  }

  void _goToNextPage() {
    if (_currentPage < _totalPages) {
      setState(() {
        _currentPage++;
      });
      _loadArtists();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // 计算底部需要填充的总高度：
    // 只包括系统安全区域（如iPhone手势条）和 BottomNavigationBar高度 + MusicPlaybackCard高度。
    // 因为分页控件现在将作为 Sliver 包含在 CustomScrollView 内部，它的垂直填充将是其自身的一部分，
    // 我们不再需要单独加上这 16.0，因为 SliverToBoxAdapter 已经为它和下方的音乐卡片预留了总空间。
    final double totalBottomSpace = MediaQuery.of(context).padding.bottom +
        kBottomNavigationBarHeight + // 底部导航栏高度
        CommonConstants.musicCardHeight; // 音乐卡片高度

    // 注意：分页控件的实际高度（包括其自身的 Padding）需要被考虑在 CustomScrollView 的滚动范围内。
    // 如果分页控件的高度不固定，这会稍微复杂一些。但如果它像现在这样固定高度，
    // 我们可以直接让 totalBottomSpace 包含所有固定遮挡物的高度。

    return CustomScrollView( // 直接返回 CustomScrollView，不再包裹 Column
      slivers: [
        if (_isLoading)
          const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 50.0),
                child: CircularProgressIndicator(),
              ),
            ),
          )
        else if (_artistList.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                // 此时，只需要为“暂无歌手”预留 totalBottomSpace
                padding: EdgeInsets.only(bottom: totalBottomSpace),
                child: const Text('暂无歌手'),
              ),
            ),
          )
        else // 显示数据列表
          SliverPadding(
            padding: const EdgeInsets.all(12.0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180.0,
                childAspectRatio: 0.8,
                crossAxisSpacing: 12.0,
                mainAxisSpacing: 12.0,
              ),
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  return ArtistCard(artist: _artistList[index]);
                },
                childCount: _artistList.length,
              ),
            ),
          ),

        // ===========================================
        // 关键修改：将分页控件作为 SliverToBoxAdapter 放置到 CustomScrollView 内部
        // ===========================================
        if (_totalCount > 0 && !_isLoading) // 只有当有数据且不是加载中时才显示分页控件
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _currentPage > 1 ? _goToPreviousPage : null,
                  ),
                  Text('第 $_currentPage / $_totalPages 页 (共 $_totalCount 位歌手)'),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: _currentPage < _totalPages ? _goToNextPage : null,
                  ),
                ],
              ),
            ),
          ),

        // 最后，添加一个 SliverToBoxAdapter 来提供最底部的空白填充，
        // 确保分页控件和列表末尾不会被音乐卡片和底部导航栏遮挡。
        SliverToBoxAdapter(
          child: SizedBox(height: totalBottomSpace),
        ),
      ],
    );
  }
}