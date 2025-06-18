// 文件路径: lib/widgets/album_card.dart

import 'package:flutter/material.dart';
import 'package:ohos_music/constants/ApiConstants.dart'; // 确保 API 常量导入路径正确
import '../app/route.dart';
import '../models/AlbumItem.dart'; // 确保 AlbumItem 模型导入路径正确

// AlbumCard 是一个无状态组件，因为它只负责显示数据，不维护自身状态
class AlbumCard extends StatelessWidget {
  // 接收一个可空的 AlbumItem 对象
  final AlbumItem? album;

  const AlbumCard({Key? key, this.album}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 如果传入的 album 数据为 null，则返回一个空的容器，避免后续代码出错
    if (album == null) {
      return Container();
    }

    // 构建专辑封面的 URL
    // 检查 imageTags 是否存在且包含 'Primary' 键
    final String? imageUrl = album!.imageTags != null && album!.imageTags!['Primary'] != null
        ? '${ApiConstants.JELLYFIN_BASE_URL}/Items/${album!.id}/Images/Primary?tag=${album!.imageTags!['Primary']}'
        : null; // 如果没有图片，则 imageUrl 为 null

    // 使用 Card 组件作为卡片的根容器，它自带圆角和阴影效果
    return Card(
      // clipBehavior 属性让图片在卡片的圆角边缘被平滑地裁剪
      clipBehavior: Clip.antiAlias,
      // elevation 控制卡片的阴影深度
      elevation: 4.0,
      // shape 定义卡片的形状，这里设置为8像素的圆角矩形
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      // InkWell包裹整个 Column，使整个卡片区域都可以响应点击事件并带有水波纹效果
      child: InkWell(
        onTap: () {
          // *** 关键修改在这里 ***
          // 确保 artist 不为 null 且是 ArtistItem 类型
          if (album != null) {
            Navigator.pushNamed(
              context,
              AppRoutes.albumDetailPage,
              arguments: album, // 将当前的 artist 对象作为参数传递
            );
          }
        },
        child: Column(
          // 让子组件在交叉轴（横向）上拉伸填充
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Expanded 让图片占据大部分可用垂直空间
            Expanded(
              child: imageUrl != null
              // 如果有图片URL，则使用 Image.network 加载网络图片
                  ? Image.network(
                imageUrl,
                // fit 属性让图片填充整个可用空间，可能会裁剪部分图片
                fit: BoxFit.cover,
                // errorBuilder 在图片加载失败时显示一个占位符图标
                errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.broken_image, size: 80, color: Colors.grey),
              )
              // 如果没有图片URL，则显示一个默认的专辑图标
                  : const Icon(Icons.album, size: 80, color: Colors.grey),
            ),
            // Padding 给卡片底部的文字信息添加一些内边距
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                // 文字内容左对齐
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // 显示专辑名称
                  Text(
                    album!.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold, // 粗体
                      fontSize: 16.0,
                    ),
                    maxLines: 1, // 最多显示一行
                    overflow: TextOverflow.ellipsis, // 超出部分显示省略号
                  ),
                  // 一个小的垂直间距
                  const SizedBox(height: 4.0),
                  // 显示专辑艺术家
                  Text(
                    // 使用空值合并运算符 '??' 来处理 albumArtist 可能为 null 的情况
                    album!.albumArtist ?? "未知艺术家",
                    style: TextStyle(
                      color: Colors.grey[600], // 稍浅的灰色
                      fontSize: 14.0,
                    ),
                    maxLines: 1, // 最多显示一行
                    overflow: TextOverflow.ellipsis, // 超出部分显示省略号
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}