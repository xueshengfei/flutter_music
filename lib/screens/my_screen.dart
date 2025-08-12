import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ohos_music/app/route.dart';

class MyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 用户信息卡片
            _buildUserCard(),
            const SizedBox(height: 20),

            // 功能按钮列表
            Expanded(
              child: ListView(
                children: [
                  // 历史记录按钮
                  _buildListTile(
                    icon: Icons.history,
                    title: '播放历史',
                    onTap: () => Get.toNamed(AppRoutes.historyPage),
                  ),

                  // 预留收藏按钮
                  _buildListTile(
                    icon: Icons.favorite_border,
                    title: '我的收藏',
                    onTap: () {
                      // TODO: 实现收藏功能
                      Get.snackbar('提示', '收藏功能即将上线');
                    },
                  ),

                  // 其他预留功能按钮
                  _buildListTile(
                    icon: Icons.settings,
                    title: '设置',
                    onTap: () {
                      // TODO: 实现设置功能
                      Get.snackbar('提示', '设置功能即将上线');
                    },
                  ),

                  _buildListTile(
                    icon: Icons.help_outline,
                    title: '帮助与反馈',
                    onTap: () {
                      // TODO: 实现帮助功能
                      Get.snackbar('提示', '帮助功能即将上线');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 用户信息卡片
  Widget _buildUserCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              backgroundImage: NetworkImage('https://via.placeholder.com/150'),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '音乐爱好者',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'VIP会员',
                  style: TextStyle(
                    color: Colors.amber[700],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                // TODO: 实现编辑资料功能
                Get.snackbar('提示', '编辑资料功能即将上线');
              },
            ),
          ],
        ),
      ),
    );
  }

  // 列表项组件
  Widget _buildListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}