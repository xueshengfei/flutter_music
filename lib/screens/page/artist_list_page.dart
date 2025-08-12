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
  List<ArtistItem> _artistList = []; // 歌手列表
  bool _isLoading = true; // 加载状态
  int _totalCount = 0; // 歌手总数
  int _currentPage = 1; // 当前页码
  final int _limit = 54; // 每页歌手数量
  String? _selectedLetter; // 当前选中的首字母

  // 字母索引列表（A-Z + #）
  final List<String> _alphabet = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
    'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z', '#'
  ];

  @override
  bool get wantKeepAlive => true; // 保持页面状态

  @override
  void initState() {
    super.initState();
    _loadArtists(); // 初始化加载歌手
  }

  // 加载歌手数据，支持按首字母过滤
  Future<void> _loadArtists({String? letter}) async {
    try {
      if (mounted) {
        setState(() => _isLoading = true); // 开始加载
      }

      final int startIndex = (_currentPage - 1) * _limit; // 计算起始索引

      // 调用 Jellyfin API 获取歌手列表
      final artistsResponse = await JeLlyFinApi.getArtistList(
        sortBy: 'SortName',
        sortOrder: 'Ascending',
        recursive: true,
        fields: 'PrimaryImageAspectRatio,SortName,AlbumArtist,MediaSources',
        imageTypeLimit: 1,
        enableImageTypes: 'Primary,Backdrop,Banner,Thumb',
        startIndex: startIndex,
        limit: _limit,
        nameStartsWith: letter, // 按首字母过滤
      );

      if (mounted) {
        setState(() {
          _artistList = artistsResponse.items; // 更新歌手列表
          _isLoading = false; // 加载完成
          _totalCount = artistsResponse.totalRecordCount; // 更新总数
          _selectedLetter = letter; // 记录当前选中的字母
        });
      }
    } catch (e) {
      print('加载歌手时出错: $e'); // 打印错误日志
      if (mounted) {
        setState(() => _isLoading = false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('加载歌手失败: $e')), // 显示错误提示
          );
        });
      }
    }
  }

  // 计算总页数
  int get _totalPages {
    if (_totalCount == 0) return 1;
    return (_totalCount / _limit).ceil();
  }

  // 上一页
  void _goToPreviousPage() {
    if (_currentPage > 1) {
      setState(() {
        _currentPage--;
      });
      _loadArtists(letter: _selectedLetter); // 加载上一页数据
    }
  }

  // 下一页
  void _goToNextPage() {
    if (_currentPage < _totalPages) {
      setState(() {
        _currentPage++;
      });
      _loadArtists(letter: _selectedLetter); // 加载下一页数据
    }
  }

  // 点击字母索引
  void _onLetterTap(String letter) {
    setState(() {
      _currentPage = 1; // 重置到第一页
    });
    _loadArtists(letter: letter == '#' ? null : letter); // '#' 表示加载所有歌手
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // 计算底部填充高度（包括导航栏和音乐卡片）
    final double totalBottomSpace = MediaQuery.of(context).padding.bottom +
        kBottomNavigationBarHeight +
        CommonConstants.musicCardHeight;

    return Row(
      children: [
        // 歌手列表区域
        Expanded(
          child: CustomScrollView(
            slivers: [
              // 加载中显示进度条
              if (_isLoading)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 50.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                )
              // 没有歌手时显示提示
              else if (_artistList.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: totalBottomSpace),
                      child: const Text('暂无歌手'),
                    ),
                  ),
                )
              // 显示歌手网格
              else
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
                        return ArtistCard(artist: _artistList[index]); // 歌手卡片
                      },
                      childCount: _artistList.length,
                    ),
                  ),
                ),
              // 分页控件
              if (_totalCount > 0 && !_isLoading)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: _currentPage > 1 ? _goToPreviousPage : null, // 上一页按钮
                        ),
                        Text('第 $_currentPage / $_totalPages 页 (共 $_totalCount 位歌手)'), // 页码信息
                        IconButton(
                          icon: const Icon(Icons.arrow_forward),
                          onPressed: _currentPage < _totalPages ? _goToNextPage : null, // 下一页按钮
                        ),
                      ],
                    ),
                  ),
                ),
              // 底部填充
              SliverToBoxAdapter(
                child: SizedBox(height: totalBottomSpace),
              ),
            ],
          ),
        ),
        // 右侧字母索引
        Container(
          width: 40.0,
          color: Theme.of(context).scaffoldBackgroundColor,
          child: ListView.builder(
            itemCount: _alphabet.length,
            itemBuilder: (context, index) {
              final letter = _alphabet[index];
              return GestureDetector(
                onTap: () => _onLetterTap(letter), // 点击字母加载对应歌手
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Center(
                    child: Text(
                      letter,
                      style: TextStyle(
                        fontWeight: _selectedLetter == letter || (letter == '#' && _selectedLetter == null)
                            ? FontWeight.bold
                            : FontWeight.normal, // 高亮选中字母
                        color: _selectedLetter == letter || (letter == '#' && _selectedLetter == null)
                            ? Theme.of(context).primaryColor
                            : Colors.grey,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}