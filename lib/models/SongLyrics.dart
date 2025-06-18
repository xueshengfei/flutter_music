// lib/models/LyricLine.dart
class LyricLine {
  final String text;
  final Duration start; // 使用 Duration 类型更方便处理时间

  LyricLine({required this.text, required this.start});

  factory LyricLine.fromJson(Map<String, dynamic> json) {
    return LyricLine(
      text: json['Text'] as String,
      // Jellyfin 的 Start 时间是 100 纳秒为单位，需要转换为 Duration
      // 100 纳秒 = 0.1 微秒
      start: Duration(microseconds: (json['Start'] as int) ~/ 10),
    );
  }
}