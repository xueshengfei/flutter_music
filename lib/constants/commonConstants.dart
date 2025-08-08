class CommonConstants {
  // 使用 static const 声明常量
  static const String appName = 'MyMusicApp';

  // 定义 MusicPlaybackCard 的固定高度
  static const double musicCardHeight = 70.0; // 与 MusicPlaybackCard 中的高度保持一致

  // 常量 Map 或 List
  static const Map<String, String> errorMessages = {
    'network': 'Network error occurred',
    'timeout': 'Request timed out',
  };

  static const List<String> supportedLanguages = ['en', 'zh', 'es'];
}

enum RvcOperation { modelChange, inference }