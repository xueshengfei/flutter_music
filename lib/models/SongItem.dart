import 'ArtistData.dart';
import 'MediaSource.dart';
import 'UserData.dart';
import 'base.dart';

class SongItem extends BaseItem {
  final DateTime? dateCreated; // 创建日期
  final String? sortName; // 排序名称
  final DateTime? premiereDate; // 首映日期
  final List<MediaSource>? mediaSources; // 媒体源
  final int? runTimeTicks; // 运行时长
  final int? productionYear; // 发行年份
  final int? indexNumber; // 索引编号
  final int? parentIndexNumber; // 父索引编号
  final List<String>? artists; // 艺术家列表
  final List<ArtistData>? artistItems; // 艺术家详细信息
  final String? album; // 专辑名称
  final String? albumId; // 专辑ID
  final String? albumPrimaryImageTag; // 专辑主图标签
  final String? albumArtist; // 专辑艺术家
  final List<ArtistData>? albumArtists; // 专辑艺术家详细信息

  SongItem({
    // BaseItem fields are passed via super
    required super.name,
    required super.serverId,
    required super.id,
    super.channelId,
    required super.isFolder,
    required super.type,
    super.collectionType,
    super.imageTags,
    super.backdropImageTags,
    super.imageBlurHashes,
    required super.locationType,
    required super.mediaType,
    super.userData,

    // SongItem specific fields
    this.dateCreated,
    this.sortName,
    this.premiereDate,
    this.mediaSources,
    this.runTimeTicks,
    this.productionYear,
    this.indexNumber,
    this.parentIndexNumber,
    this.artists,
    this.artistItems,
    this.album,
    this.albumId,
    this.albumPrimaryImageTag,
    this.albumArtist,
    this.albumArtists,
  });

  factory SongItem.fromJson(Map<String, dynamic> json) {
    return SongItem(
      // BaseItem fields
      name: json['Name'],
      serverId: json['ServerId'],
      id: json['Id'],
      channelId: json['ChannelId'],
      isFolder: json['IsFolder'],
      type: json['Type'],
      collectionType: json['CollectionType'],
      imageTags: json['ImageTags'] != null ? Map<String, String>.from(json['ImageTags']) : null,
      backdropImageTags: json['BackdropImageTags'] != null ? List<String>.from(json['BackdropImageTags']) : null,
      imageBlurHashes: json['ImageBlurHashes'] != null
          ? Map<String, Map<String, String>>.from(
        (json['ImageBlurHashes'] as Map).map((key, value) => MapEntry(
          key,
          Map<String, String>.from(value),
        )),
      )
          : null,
      locationType: json['LocationType'],
      mediaType: json['MediaType'],
      userData: json['UserData'] != null ? UserData.fromJson(json['UserData']) : null,

      // SongItem specific fields
      dateCreated: json['DateCreated'] != null ? DateTime.parse(json['DateCreated'] as String) : null,
      sortName: json['SortName'] as String?,
      premiereDate: json['PremiereDate'] != null ? DateTime.parse(json['PremiereDate'] as String) : null,
      mediaSources: json['MediaSources'] != null ? (json['MediaSources'] as List).map((item) => MediaSource.fromJson(item as Map<String, dynamic>)).toList() : null,
      runTimeTicks: json['RunTimeTicks'] as int?,
      productionYear: json['ProductionYear'] as int?,
      indexNumber: json['IndexNumber'] as int?,
      parentIndexNumber: json['ParentIndexNumber'] as int?,
      artists: json['Artists'] != null ? List<String>.from(json['Artists'] as List) : null,
      artistItems: json['ArtistItems'] != null ? (json['ArtistItems'] as List).map((item) => ArtistData.fromJson(item as Map<String, dynamic>)).toList() : null,
      album: json['Album'] as String?,
      albumId: json['AlbumId'] as String?,
      albumPrimaryImageTag: json['AlbumPrimaryImageTag'] as String?,
      albumArtist: json['AlbumArtist'] as String?,
      albumArtists: json['AlbumArtists'] != null ? (json['AlbumArtists'] as List).map((item) => ArtistData.fromJson(item as Map<String, dynamic>)).toList() : null,
    );
  }
  @override
  Map<String, dynamic> toJson() {
    // 先获取 BaseItem 的 JSON 数据
    final baseJson = {
      'Name': name,
      'ServerId': serverId,
      'Id': id,
      'ChannelId': channelId,
      'IsFolder': isFolder,
      'Type': type,
      'CollectionType': collectionType,
      'ImageTags': imageTags,
      'BackdropImageTags': backdropImageTags,
      'ImageBlurHashes': imageBlurHashes,
      'LocationType': locationType,
      'MediaType': mediaType,
      'UserData': userData?.toJson(),
      'PrimaryImageAspectRatio': primaryImageAspectRatio,
    };

    // 添加 SongItem 特有的字段
    final songJson = {
      'DateCreated': dateCreated?.toIso8601String(),
      'SortName': sortName,
      'PremiereDate': premiereDate?.toIso8601String(),
      'MediaSources': mediaSources?.map((source) => source.toJson()).toList(),
      'RunTimeTicks': runTimeTicks,
      'ProductionYear': productionYear,
      'IndexNumber': indexNumber,
      'ParentIndexNumber': parentIndexNumber,
      'Artists': artists,
      'ArtistItems': artistItems?.map((artist) => artist.toJson()).toList(),
      'Album': album,
      'AlbumId': albumId,
      'AlbumPrimaryImageTag': albumPrimaryImageTag,
      'AlbumArtist': albumArtist,
      'AlbumArtists': albumArtists?.map((artist) => artist.toJson()).toList(),
    };

    // 合并两个 JSON 对象
    return {...baseJson, ...songJson};
  }
}