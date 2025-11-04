import '../../models/AlbumItem.dart';

class AlbumResponse {
  final List<AlbumItem> items; // 专辑列表
  final int totalRecordCount; // 总记录数
  final int startIndex; // 起始索引

  AlbumResponse({
    required this.items,
    required this.totalRecordCount,
    required this.startIndex,
  });

  factory AlbumResponse.fromJson(Map<String, dynamic> json) {
    return AlbumResponse(
      items: (json['Items'] as List)
          .map((item) => AlbumItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalRecordCount: json['TotalRecordCount'] as int,
      startIndex: json['StartIndex'] as int,
    );
  }
}