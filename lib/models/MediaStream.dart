// 媒体流模型
class MediaStream {
  final String? codec; // 编码格式 (pcm_s24le/mjpeg)
  final String? timeBase; // 时间基准 (1/48000)
  final String? videoRange; // 视频色彩范围 (SDR/HDR)
  final String? videoRangeType; // 视频范围类型规范
  final String? audioSpatialFormat; // 空间音频格式
  final String? localizedDefault; // 本地化默认标识
  final String? localizedExternal; // 本地化外部标识
  final String? displayTitle; // 显示标题
  final bool isInterlaced; // 是否隔行扫描
  final bool? isAVC; // 是否为AVC编码
  final String? channelLayout; // 声道布局 (stereo/5.1)
  final int? bitRate; // 比特率 (bps)
  final int? bitDepth; // 位深度
  final int? channels; // 声道数量
  final int? sampleRate; // 采样率 (Hz)
  final bool isDefault; // 是否为默认流
  final bool isForced; // 是否为强制流 (如强制字幕)
  final bool isHearingImpaired; // 是否服务于听力障碍
  final String type; // 流类型 (Audio/Video/Lyric)
  final int index; // 流索引序号
  final bool isExternal; // 是否为外部流
  final bool isTextSubtitleStream; // 是否为文本字幕
  final bool supportsExternalStream; // 是否支持外部流
  final int? level; // 编码级别
  final String? colorSpace; // 色彩空间 (bt470bg)
  final String? comment; // 附加注释
  final int? refFrames; // 参考帧数量
  final int? height; // 画面高度(像素)
  final int? width; // 画面宽度(像素)
  final double? realFrameRate; // 实际帧率
  final double? referenceFrameRate; // 参考帧率 (新增字段)
  final String? profile; // 编码配置档 (Baseline)
  final String? aspectRatio; // 宽高比 (16:9)
  final String? pixelFormat; // 像素格式 (yuvj420p)
  final bool? isAnamorphic; // 是否变形格式 (新增字段)
  final String? path; // 外部文件路径 (新增字段)

  MediaStream({
    this.codec,
    this.timeBase,
    required this.videoRange,  // 新增字段
    required this.videoRangeType,  // 新增字段
    required this.audioSpatialFormat,  // 新增字段
    this.localizedDefault,  // 新增字段
    this.localizedExternal,  // 新增字段
    this.displayTitle,
    required this.isInterlaced,
    this.isAVC,  // 新增字段
    this.channelLayout,
    this.bitRate,
    this.bitDepth,
    this.channels,
    this.sampleRate,
    required this.isDefault,
    required this.isForced,
    required this.isHearingImpaired,  // 新增字段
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
    this.referenceFrameRate,  // 新增字段
    this.profile,
    this.aspectRatio,
    this.pixelFormat,
    this.isAnamorphic,  // 新增字段
    this.path,  // 新增字段
  });

  factory MediaStream.fromJson(Map<String, dynamic> json) {
    return MediaStream(
      codec: json['Codec'],
      timeBase: json['TimeBase'],
      videoRange: json['VideoRange'] ?? 'Unknown',  // 新增字段
      videoRangeType: json['VideoRangeType'] ?? 'Unknown',  // 新增字段
      audioSpatialFormat: json['AudioSpatialFormat'] ?? 'None',  // 新增字段
      localizedDefault: json['LocalizedDefault'],  // 新增字段
      localizedExternal: json['LocalizedExternal'],  // 新增字段
      displayTitle: json['DisplayTitle'],
      isInterlaced: json['IsInterlaced'] ?? false,
      isAVC: json['IsAVC'],  // 新增字段
      channelLayout: json['ChannelLayout'],
      bitRate: json['BitRate'],
      bitDepth: json['BitDepth'],
      channels: json['Channels'],
      sampleRate: json['SampleRate'],
      isDefault: json['IsDefault'] ?? false,
      isForced: json['IsForced'] ?? false,
      isHearingImpaired: json['IsHearingImpaired'] ?? false,  // 新增字段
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
      realFrameRate: json['RealFrameRate']?.toDouble(),
      referenceFrameRate: json['ReferenceFrameRate']?.toDouble(),  // 新增字段
      profile: json['Profile'],
      aspectRatio: json['AspectRatio'],
      pixelFormat: json['PixelFormat'],
      isAnamorphic: json['IsAnamorphic'],  // 新增字段
      path: json['Path'],  // 新增字段
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Codec': codec,
      'TimeBase': timeBase,
      'VideoRange': videoRange,  // 新增字段
      'VideoRangeType': videoRangeType,  // 新增字段
      'AudioSpatialFormat': audioSpatialFormat,  // 新增字段
      'LocalizedDefault': localizedDefault,  // 新增字段
      'LocalizedExternal': localizedExternal,  // 新增字段
      'DisplayTitle': displayTitle,
      'IsInterlaced': isInterlaced,
      'IsAVC': isAVC,  // 新增字段
      'ChannelLayout': channelLayout,
      'BitRate': bitRate,
      'BitDepth': bitDepth,
      'Channels': channels,
      'SampleRate': sampleRate,
      'IsDefault': isDefault,
      'IsForced': isForced,
      'IsHearingImpaired': isHearingImpaired,  // 新增字段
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
      'ReferenceFrameRate': referenceFrameRate,  // 新增字段
      'Profile': profile,
      'AspectRatio': aspectRatio,
      'PixelFormat': pixelFormat,
      'IsAnamorphic': isAnamorphic,  // 新增字段
      'Path': path,  // 新增字段
    };
  }
}