// favorite_item.dart
class FavoriteItem {
  final String songId;
  final DateTime addTime;

  FavoriteItem({
    required this.songId,
    required this.addTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'song_id': songId,
      'add_time': addTime.toIso8601String(),
    };
  }

  factory FavoriteItem.fromMap(Map<String, dynamic> map) {
    return FavoriteItem(
      songId: map['song_id'],
      addTime: DateTime.parse(map['add_time']),
    );
  }
}