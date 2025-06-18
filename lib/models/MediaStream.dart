// 媒体流模型
class MediaStream {
  final String codec; // 编码格式（如mp3, aac）
  final String timeBase; // 时间基准（如"1/44100"）
  final String displayTitle; // 显示标题（如歌曲名）
  final bool isInterlaced; // 是否为隔行扫描（视频相关）
  final String? channelLayout; // 声道布局（如stereo, 5.1）
  final int? bitRate; // 比特率（单位：bps）
  final int? bitDepth; // 位深度（音频或视频的位深）
  final int? channels; // 声道数（如2表示立体声）
  final int? sampleRate; // 采样率（音频，单位：Hz）
  final bool isDefault; // 是否为默认流
  final bool isForced; // 是否为强制流（如强制字幕）
  final String type; // 流类型（如audio, video, subtitle）
  final int index; // 流索引（在媒体文件中的序号）
  final bool isExternal; // 是否为外部流
  final bool isTextSubtitleStream; // 是否为文本字幕流
  final bool supportsExternalStream; // 是否支持外部流
  final int? level; // 编码级别（视频相关）
  final String? colorSpace; // 颜色空间（如yuv420p）
  final String? comment; // 备注信息
  final int? refFrames; // 参考帧数（视频相关）
  final int? height; // 视频高度（像素）
  final int? width; // 视频宽度（像素）
  final int? realFrameRate; // 真实帧率（视频，单位：fps）
  final String? profile; // 编码配置文件（如main, high）
  final String? aspectRatio; // 宽高比（如16:9）
  final String? pixelFormat; // 像素格式（如yuv420p）


  MediaStream({
    required this.codec,
    required this.timeBase,
    required this.displayTitle,
    required this.isInterlaced,
    this.channelLayout,
    this.bitRate,
    this.bitDepth,
    this.channels,
    this.sampleRate,
    required this.isDefault,
    required this.isForced,
    required this.type,
    required this.index,
    required this.isExternal,
    required this.isTextSubtitleStream,
    required this.supportsExternalStream,
    this.level,
    this.colorSpace,
    this.comment,
    this.refFrames,
    this.height,
    this.width,
    this.realFrameRate,
    this.profile,
    this.aspectRatio,
    this.pixelFormat,
  });

  factory MediaStream.fromJson(Map<String, dynamic> json) {
    return MediaStream(
      codec: json['Codec'],
      timeBase: json['TimeBase'],
      displayTitle: json['DisplayTitle'],
      isInterlaced: json['IsInterlaced'] ?? false,
      channelLayout: json['ChannelLayout'],
      bitRate: json['BitRate'],
      bitDepth: json['BitDepth'],
      channels: json['Channels'],
      sampleRate: json['SampleRate'],
      isDefault: json['IsDefault'] ?? false,
      isForced: json['IsForced'] ?? false,
      type: json['Type'],
      index: json['Index'],
      isExternal: json['IsExternal'] ?? false,
      isTextSubtitleStream: json['IsTextSubtitleStream'] ?? false,
      supportsExternalStream: json['SupportsExternalStream'] ?? false,
      level: json['Level'],
      colorSpace: json['ColorSpace'],
      comment: json['Comment'],
      refFrames: json['RefFrames'],
      height: json['Height'],
      width: json['Width'],
      realFrameRate: json['RealFrameRate'],
      profile: json['Profile'],
      aspectRatio: json['AspectRatio'],
      pixelFormat: json['PixelFormat'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Codec': codec,
      'TimeBase': timeBase,
      'DisplayTitle': displayTitle,
      'IsInterlaced': isInterlaced,
      'ChannelLayout': channelLayout,
      'BitRate': bitRate,
      'BitDepth': bitDepth,
      'Channels': channels,
      'SampleRate': sampleRate,
      'IsDefault': isDefault,
      'IsForced': isForced,
      'Type': type,
      'Index': index,
      'IsExternal': isExternal,
      'IsTextSubtitleStream': isTextSubtitleStream,
      'SupportsExternalStream': supportsExternalStream,
      'Level': level,
      'ColorSpace': colorSpace,
      'Comment': comment,
      'RefFrames': refFrames,
      'Height': height,
      'Width': width,
      'RealFrameRate': realFrameRate,
      'Profile': profile,
      'AspectRatio': aspectRatio,
      'PixelFormat': pixelFormat,
    };
  }
}