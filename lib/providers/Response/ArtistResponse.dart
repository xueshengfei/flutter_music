




import '../../models/ArtistItem.dart';

class ArtistResponse {
  final List<ArtistItem> items; // 艺术家列表
  final int totalRecordCount; // 总记录数
  final int startIndex; // 起始索引

  ArtistResponse({
    required this.items,
    required this.totalRecordCount,
    required this.startIndex,
  });

  factory ArtistResponse.fromJson(Map<String, dynamic> json) {
    return ArtistResponse(
      items: (json['Items'] as List)
          .map((item) => ArtistItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalRecordCount: json['TotalRecordCount'] as int,
      startIndex: json['StartIndex'] as int,
    );
  }
}