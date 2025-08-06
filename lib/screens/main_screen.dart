// # 主页面（包含Tab导航）

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../providers/current_song_provider.dart';
import '../widgets/MusicPlaybackCard.dart';
import 'home_screen.dart';
import 'my_screen.dart';

class MainScreen extends StatefulWidget {

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  // 获取 CurrentSongProvider 的实例，并使用 Get.find() 访问它
  final CurrentSongProvider currentSongProvider = Get.find<CurrentSongProvider>();
  static final List<Widget> _pages = <Widget>[
    HomeScreen(),
    MyScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '我的'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,

      ),

        // 在这里放置全局的音乐播放卡片
    bottomSheet:
    // Consumer<CurrentSongProvider>(
    //     builder: (context, currentSongProvider, child) {
    //   final song = currentSongProvider.currentPlayingSongItem;
    //   return song != null
    //       ? MusicPlaybackCard() // 只有当有歌曲时才显示卡片
    //       : SizedBox.shrink(); // 没有歌曲时，显示一个空的 widget
    // },
    // ),

    Obx(() {
        final song = currentSongProvider.currentPlayingSongItem;
        return song != null
            ? const MusicPlaybackCard() // 只有当有歌曲时才显示卡片
            : const SizedBox.shrink(); // 没有歌曲时，显示一个空的 widget
    })
    );
  }
}
