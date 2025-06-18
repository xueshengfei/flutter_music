// 歌曲数据模型

import 'package:ohos_music/models/base.dart';

import 'ArtistData.dart';
import 'MediaSource.dart';
import 'MediaStream.dart';
import 'UserData.dart';

class SongDetailItem extends BaseItem {
  final String etag; // 实体标签，用于缓存验证
  final DateTime dateCreated; // 创建日期
  final bool canDelete; // 是否可删除
  final bool canDownload; // 是否可下载
  final String sortName; // 排序名称
  final DateTime premiereDate; // 首映日期
  final List<MediaSource> mediaSources; // 媒体源列表
  final String path; // 文件路径
  final bool enableMediaSourceDisplay; // 是否启用媒体源显示
  final List<String> taglines; // 标语列表
  final List<String> genres; // 流派列表
  final int runTimeTicks; // 运行时长（以ticks为单位）
  final String playAccess; // 播放权限
  final int productionYear; // 制作年份
  final int? indexNumber; // 索引号
  final int? parentIndexNumber; // 父索引号
  final List<dynamic> remoteTrailers; // 远程预告片列表
  final Map<String, dynamic> providerIds; // 提供者ID
  // type 字段已在 BaseItem 中定义，此处无需重复
  final List<dynamic> people; // 相关人物
  final List<dynamic> studios; // 工作室列表
  final List<dynamic> genreItems; // 流派项列表
  final String? parentBackdropItemId; // 父背景图ID
  final List<String> parentBackdropImageTags; // 父背景图标签列表
  final int localTrailerCount; // 本地预告片数量
  final int specialFeatureCount; // 特别功能数量
  final String displayPreferencesId; // 显示偏好ID
  final List<dynamic> tags; // 标签列表
  final List<String> artists; // 艺术家名称列表
  final List<ArtistData> artistItems; // 艺术家数据列表
  final String album; // 专辑名称
  final String albumId; // 专辑ID
  final String albumPrimaryImageTag; // 专辑主图片标签
  final String albumArtist; // 专辑艺术家名称
  final List<ArtistData> albumArtists; // 专辑艺术家数据列表
  final List<MediaStream> mediaStreams; // 媒体流列表

  // locationType 和 mediaType 字段已在 BaseItem 中定义，此处无需重复
  final List<dynamic> lockedFields; // 锁定字段
  final bool lockData; // 是否锁定数据

  SongDetailItem({
    // BaseItem 的字段
    required String name,
    required String serverId,
    required String id,
    String? channelId,
    required bool isFolder,
    required String type, // 确保此处的 type 传递给 BaseItem
    String? collectionType,
    Map<String, String>? imageTags,
    List<String>? backdropImageTags,
    Map<String, Map<String, String>>? imageBlurHashes,
    required String locationType, // 确保此处的 locationType 传递给 BaseItem
    required String mediaType, // 确保此处的 mediaType 传递给 BaseItem
    UserData? userData,
    double? primaryImageAspectRatio,

    // SongDetailItem 自身的字段
    required this.etag,
    required this.dateCreated,
    required this.canDelete,
    required this.canDownload,
    required this.sortName,
    required this.premiereDate,
    required this.mediaSources,
    required this.path,
    required this.enableMediaSourceDisplay,
    required this.taglines,
    required this.genres,
    required this.runTimeTicks,
    required this.playAccess,
    required this.productionYear,
    this.indexNumber,
    this.parentIndexNumber,
    required this.remoteTrailers,
    required this.providerIds,
    required this.people,
    required this.studios,
    required this.genreItems,
    this.parentBackdropItemId,
    required this.parentBackdropImageTags,
    required this.localTrailerCount,
    required this.specialFeatureCount,
    required this.displayPreferencesId,
    required this.tags,
    required this.artists,
    required this.artistItems,
    required this.album,
    required this.albumId,
    required this.albumPrimaryImageTag,
    required this.albumArtist,
    required this.albumArtists,
    required this.mediaStreams,
    required this.lockedFields,
    required this.lockData,
  }) : super(
    name: name,
    serverId: serverId,
    id: id,
    channelId: channelId,
    isFolder: isFolder,
    type: type,
    collectionType: collectionType,
    imageTags: imageTags,
    backdropImageTags: backdropImageTags,
    imageBlurHashes: imageBlurHashes,
    locationType: locationType,
    mediaType: mediaType,
    userData: userData,
    primaryImageAspectRatio: primaryImageAspectRatio,
  );

  factory SongDetailItem.fromJson(Map<String, dynamic> json) {
    return SongDetailItem(
      // BaseItem 的字段
      name: json['Name'] as String,
      serverId: json['ServerId'] as String,
      id: json['Id'] as String,
      channelId: json['ChannelId'] as String?,
      isFolder: json['IsFolder'] as bool? ?? false,
      type: json['Type'] as String,
      collectionType: json['CollectionType'] as String?,
      imageTags: (json['ImageTags'] is Map)
          ? Map<String, String>.from(json['ImageTags'])
          : null,
      backdropImageTags: (json['BackdropImageTags'] is List)
          ? List<String>.from(json['BackdropImageTags'])
          : null,
      imageBlurHashes: (json['ImageBlurHashes'] is Map)
          ? (json['ImageBlurHashes'] as Map).map((key, value) =>
          MapEntry(key as String, Map<String, String>.from(value)))
          : null,
      locationType: json['LocationType'] as String,
      mediaType: json['MediaType'] as String,
      userData: json['UserData'] != null
          ? UserData.fromJson(json['UserData'] as Map<String, dynamic>)
          : null,
      primaryImageAspectRatio: json['PrimaryImageAspectRatio'] as double?,

      // SongDetailItem 自身的字段
      etag: json['Etag'],
      dateCreated: DateTime.parse(json['DateCreated']),
      canDelete: json['CanDelete'],
      canDownload: json['CanDownload'],
      sortName: json['SortName'],
      premiereDate: DateTime.parse(json['PremiereDate']),
      mediaSources: List<MediaSource>.from(
          json['MediaSources'].map((x) => MediaSource.fromJson(x))),
      path: json['Path'],
      enableMediaSourceDisplay: json['EnableMediaSourceDisplay'],
      taglines: List<String>.from(json['Taglines']),
      genres: List<String>.from(json['Genres']),
      runTimeTicks: json['RunTimeTicks'],
      playAccess: json['PlayAccess'],
      productionYear: json['ProductionYear'],
      indexNumber: json['IndexNumber'],
      parentIndexNumber: json['ParentIndexNumber'],
      remoteTrailers: List<dynamic>.from(json['RemoteTrailers']),
      providerIds: Map<String, dynamic>.from(json['ProviderIds']),
      people: List<dynamic>.from(json['People']),
      studios: List<dynamic>.from(json['Studios']),
      genreItems: List<dynamic>.from(json['GenreItems']),
      parentBackdropItemId: json['ParentBackdropItemId'],
      parentBackdropImageTags:
      List<String>.from(json['ParentBackdropImageTags']),
      localTrailerCount: json['LocalTrailerCount'],
      specialFeatureCount: json['SpecialFeatureCount'],
      displayPreferencesId: json['DisplayPreferencesId'],
      tags: List<dynamic>.from(json['Tags']),
      artists: List<String>.from(json['Artists']),
      artistItems: List<ArtistData>.from(
          json['ArtistItems'].map((x) => ArtistData.fromJson(x))),
      album: json['Album'],
      albumId: json['AlbumId'],
      albumPrimaryImageTag: json['AlbumPrimaryImageTag'],
      albumArtist: json['AlbumArtist'],
      albumArtists: List<ArtistData>.from(
          json['AlbumArtists'].map((x) => ArtistData.fromJson(x))),
      mediaStreams: List<MediaStream>.from(
          json['MediaStreams'].map((x) => MediaStream.fromJson(x))),
      lockedFields: List<dynamic>.from(json['LockedFields']),
      lockData: json['LockData'],
    );
  }


}