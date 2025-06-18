import 'MediaStream.dart';

class MediaSource {
  final String protocol;
  final String id;
  final String path;
  final String type;
  final String container;
  final int size;
  final String name;
  final bool isRemote;
  final String eTag;
  final int runTimeTicks;
  final bool readAtNativeFramerate;
  final bool ignoreDts;
  final bool ignoreIndex;
  final bool genPtsInput;
  final bool supportsTranscoding;
  final bool supportsDirectStream;
  final bool supportsDirectPlay;
  final bool isInfiniteStream;
  final bool requiresOpening;
  final bool requiresClosing;
  final bool requiresLooping;
  final bool supportsProbing;
  final List<MediaStream> mediaStreams;
  final List<dynamic> mediaAttachments;
  final List<dynamic> formats;
  final int bitrate;
  final Map<String, dynamic> requiredHttpHeaders;
  final int? defaultAudioStreamIndex;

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
    this.defaultAudioStreamIndex,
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
      requiredHttpHeaders:
      Map<String, dynamic>.from(json['RequiredHttpHeaders']),
      defaultAudioStreamIndex: json['DefaultAudioStreamIndex'],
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
      'DefaultAudioStreamIndex': defaultAudioStreamIndex,
    };
  }
}