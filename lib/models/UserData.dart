 class UserData {
  final int playbackPositionTicks;
  final int playCount;
  final bool isFavorite;
  final bool played;
  final String key;

  UserData({
    required this.playbackPositionTicks,
    required this.playCount,
    required this.isFavorite,
    required this.played,
    required this.key,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      playbackPositionTicks: json['PlaybackPositionTicks'],
      playCount: json['PlayCount'],
      isFavorite: json['IsFavorite'],
      played: json['Played'],
      key: json['Key'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'PlaybackPositionTicks': playbackPositionTicks,
      'PlayCount': playCount,
      'IsFavorite': isFavorite,
      'Played': played,
      'Key': key,
    };
  }
}