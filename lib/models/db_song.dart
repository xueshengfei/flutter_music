// db_song.dart
import 'dart:convert';

import 'SongItem.dart';

class DbSong {
  String id;
  String context;

  DbSong({
    required this.id,
    required this.context,
  });

  factory DbSong.fromSongItem(SongItem songItem) {
    return DbSong(
      id: songItem.id,
      context: songItem.toJson().toString(),
    );
  }

  SongItem toSongItem() {
    return SongItem.fromJson(json.decode(context));
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'context': context,
    };
  }

  factory DbSong.fromMap(Map<String, dynamic> map) {
    return DbSong(
      id: map['id'],
      context: map['context'],
    );
  }
}