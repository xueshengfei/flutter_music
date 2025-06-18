// lib/models/SongLyrics.dart
class LyricLine {
  final String text;
  final Duration start;

  LyricLine({required this.text, required this.start});

  factory LyricLine.fromJson(Map<String, dynamic> json) {
    // 安全地处理 'Start' 字段：
    // 使用 as int? 允许它为 null。
    // 然后使用 ?? 0 如果 rawStart 是 null，就用 0 作为默认值，这样就不会报错。
    final int? rawStart = json['Start'] as int?;
    final int startMicroseconds = (rawStart ?? 0) ~/ 10;

    // 安全地处理 'Text' 字段：
    // 使用 as String? 允许它为 null。
    // 然后使用 ?? '' 如果 textContentRaw 是 null，就用空字符串 '' 作为默认值。
    final String textContent = (json['Text'] as String?) ?? '';

    return LyricLine(
      text: textContent,
      start: Duration(microseconds: startMicroseconds),
    );
  }
}