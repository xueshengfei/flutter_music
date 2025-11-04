import '../../models/SongItem.dart';

class SongResponse {
  final List<SongItem> items; // 歌曲列表
  final int totalRecordCount; // 总记录数
  final int startIndex; // 起始索引

  SongResponse({
    required this.items,
    required this.totalRecordCount,
    required this.startIndex,
  });

  factory SongResponse.fromJson(Map<String, dynamic> json) {
    return SongResponse(
      items: (json['Items'] as List)
          .map((item) => SongItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalRecordCount: json['TotalRecordCount'] as int,
      startIndex: json['StartIndex'] as int,
    );
  }
}
