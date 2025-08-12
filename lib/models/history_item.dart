// history_item.dart
class HistoryItem {
  final String songId;
  final DateTime playTime;
  final int playCount;

  HistoryItem({
    required this.songId,
    required this.playTime,
    this.playCount = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'song_id': songId,
      'play_time': playTime.toIso8601String(),
      'play_count': playCount,
    };
  }

  factory HistoryItem.fromMap(Map<String, dynamic> map) {
    return HistoryItem(
      songId: map['song_id'],
      playTime: DateTime.parse(map['play_time']),
      playCount: map['play_count'],
    );
  }
}