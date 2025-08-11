import 'MediaStream.dart';

class MediaSource {
  final String protocol; // 媒体源协议类型 (File/Https)
  final String id; // 唯一标识符
  final String path; // 文件系统路径或URL
  final String type; // 媒体源类型 (Default/LiveTV)
  final String container; // 容器格式 (wav/mp4等)
  final int size; // 文件大小（字节）
  final String name; // 显示名称
  final bool isRemote; // 是否为远程资源
  final String eTag; // 内容校验标识
  final int? runTimeTicks; // 媒体时长（100纳秒为单位）
  final bool readAtNativeFramerate; // 是否按原生帧率读取
  final bool ignoreDts; // 是否忽略DTS时间戳
  final bool ignoreIndex; // 是否忽略索引
  final bool genPtsInput; // 是否生成PTS输入
  final bool supportsTranscoding; // 是否支持转码
  final bool supportsDirectStream; // 是否支持直接串流
  final bool supportsDirectPlay; // 是否支持直接播放
  final bool isInfiniteStream; // 是否为无限流（直播流）
  final bool requiresOpening; // 是否需要特殊开启处理
  final bool requiresClosing; // 是否需要特殊关闭处理
  final bool requiresLooping; // 是否需要循环播放
  final bool supportsProbing; // 是否支持媒体探测
  final List<MediaStream> mediaStreams; // 媒体流列表
  final List<dynamic> mediaAttachments; // 媒体附件列表
  final List<dynamic> formats; // 支持格式列表
  final int bitrate; // 总比特率（bps）
  final Map<String, dynamic> requiredHttpHeaders; // 所需HTTP头
  final String? transcodingSubProtocol; // 转码子协议（新增字段）
  final int? defaultAudioStreamIndex; // 默认音轨索引
  final bool hasSegments; // 是否分段媒体（新增字段）
  final bool useMostCompatibleTranscodingProfile; // 使用兼容性最佳配置（新增字段）

  MediaSource({
    required this.protocol,
    required this.id,
    required this.path,
    required this.type,
    required this.container,
    required this.size,
    required this.name,
    required this.isRemote,
    required this.eTag,
    required this.runTimeTicks,
    required this.readAtNativeFramerate,
    required this.ignoreDts,
    required this.ignoreIndex,
    required this.genPtsInput,
    required this.supportsTranscoding,
    required this.supportsDirectStream,
    required this.supportsDirectPlay,
    required this.isInfiniteStream,
    required this.requiresOpening,
    required this.requiresClosing,
    required this.requiresLooping,
    required this.supportsProbing,
    required this.mediaStreams,
    required this.mediaAttachments,
    required this.formats,
    required this.bitrate,
    required this.requiredHttpHeaders,
    this.transcodingSubProtocol,
    this.defaultAudioStreamIndex,
    required this.hasSegments,  // 新增字段
    required this.useMostCompatibleTranscodingProfile,  // 新增字段
  });

  factory MediaSource.fromJson(Map<String, dynamic> json) {
    return MediaSource(
      protocol: json['Protocol'],
      id: json['Id'],
      path: json['Path'],
      type: json['Type'],
      container: json['Container'],
      size: json['Size'],
      name: json['Name'],
      isRemote: json['IsRemote'],
      eTag: json['ETag'],
      runTimeTicks: json['RunTimeTicks'],
      readAtNativeFramerate: json['ReadAtNativeFramerate'],
      ignoreDts: json['IgnoreDts'],
      ignoreIndex: json['IgnoreIndex'],
      genPtsInput: json['GenPtsInput'],
      supportsTranscoding: json['SupportsTranscoding'],
      supportsDirectStream: json['SupportsDirectStream'],
      supportsDirectPlay: json['SupportsDirectPlay'],
      isInfiniteStream: json['IsInfiniteStream'],
      requiresOpening: json['RequiresOpening'],
      requiresClosing: json['RequiresClosing'],
      requiresLooping: json['RequiresLooping'],
      supportsProbing: json['SupportsProbing'],
      mediaStreams: List<MediaStream>.from(
          json['MediaStreams'].map((x) => MediaStream.fromJson(x))),
      mediaAttachments: List<dynamic>.from(json['MediaAttachments']),
      formats: List<dynamic>.from(json['Formats']),
      bitrate: json['Bitrate'],
      requiredHttpHeaders: Map<String, dynamic>.from(json['RequiredHttpHeaders']),
      transcodingSubProtocol: json['TranscodingSubProtocol'],
      defaultAudioStreamIndex: json['DefaultAudioStreamIndex'],
      hasSegments: json['HasSegments'] ?? false,  // 新增字段
      useMostCompatibleTranscodingProfile: json['UseMostCompatibleTranscodingProfile'] ?? false,  // 新增字段
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Protocol': protocol,
      'Id': id,
      'Path': path,
      'Type': type,
      'Container': container,
      'Size': size,
      'Name': name,
      'IsRemote': isRemote,
      'ETag': eTag,
      'RunTimeTicks': runTimeTicks,
      'ReadAtNativeFramerate': readAtNativeFramerate,
      'IgnoreDts': ignoreDts,
      'IgnoreIndex': ignoreIndex,
      'GenPtsInput': genPtsInput,
      'SupportsTranscoding': supportsTranscoding,
      'SupportsDirectStream': supportsDirectStream,
      'SupportsDirectPlay': supportsDirectPlay,
      'IsInfiniteStream': isInfiniteStream,
      'RequiresOpening': requiresOpening,
      'RequiresClosing': requiresClosing,
      'RequiresLooping': requiresLooping,
      'SupportsProbing': supportsProbing,
      'MediaStreams': mediaStreams.map((x) => x.toJson()).toList(),
      'MediaAttachments': mediaAttachments,
      'Formats': formats,
      'Bitrate': bitrate,
      'RequiredHttpHeaders': requiredHttpHeaders,
      'TranscodingSubProtocol': transcodingSubProtocol,
      'DefaultAudioStreamIndex': defaultAudioStreamIndex,
      'HasSegments': hasSegments,  // 新增字段
      'UseMostCompatibleTranscodingProfile': useMostCompatibleTranscodingProfile,  // 新增字段
    };
  }
}