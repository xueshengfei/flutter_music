// 文件路径: lib/widgets/album_card.dart

import 'package:flutter/material.dart';
import 'package:ohos_music/Response/ArtistResponse.dart';
import 'package:ohos_music/constants/ApiConstants.dart'; // 确保 API 常量导入路径正确
import 'package:ohos_music/models/ArtistDetailItem.dart';
import 'package:ohos_music/models/base.dart';
import 'package:ohos_music/utils/image.dart';
import '../app/route.dart';
import '../models/AlbumItem.dart';
import '../models/ArtistItem.dart'; // 确保 AlbumItem 模型导入路径正确

class ArtistCard extends StatelessWidget {
  final ArtistItem? artist;

  const ArtistCard({Key? key, this.artist}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (artist == null) {
      return Container();
    }

    final String? imageUrl = getImageUrl(this.artist);

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      child: InkWell(
        onTap: () {
          // *** 关键修改在这里 ***
          // 确保 artist 不为 null 且是 ArtistItem 类型
          if (artist != null) {
            Navigator.pushNamed(
              context,
              AppRoutes.artistDetailPage,
              arguments: artist, // 将当前的 artist 对象作为参数传递
            );
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: imageUrl != null
                  ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.broken_image, size: 80, color: Colors.grey),
              )
                  : const Icon(Icons.album, size: 80, color: Colors.grey),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    artist!.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4.0),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}