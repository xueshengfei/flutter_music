
import 'UserData.dart';
import 'ArtistData.dart';

class AlbumDetailItem {
  final String name; // 专辑名称
  final String serverId; // 服务器ID
  final String id; // 专辑ID
  final String etag; // Etag
  final DateTime dateCreated; // 创建日期
  final bool canDelete; // 是否可删除
  final bool canDownload; // 是否可下载
  final String sortName; // 排序名称
  final DateTime premiereDate; // 首映日期
  final List<String> externalUrls; // 外部链接
  final String path; // 文件路径
  final bool enableMediaSourceDisplay; // 是否显示媒体源
  final String? channelId; // 频道ID（可能为空）
  final List<String> taglines; // 标语
  final List<String> genres; // 流派
  final int cumulativeRunTimeTicks; // 累计运行时长
  final int runTimeTicks; // 运行时长
  final String playAccess; // 播放权限
  final int productionYear; // 发行年份
  final List<String> remoteTrailers; // 远程预告片
  final Map<String, String> providerIds; // 提供者ID
  final bool isFolder; // 是否为文件夹
  final String parentId; // 父ID
  final String type; // 类型
  final List<String> people; // 人物
  final List<String> studios; // 工作室
  final List<String> genreItems; // 流派项
  final String parentBackdropItemId; // 父级背景图片ID
  final List<String> parentBackdropImageTags; // 父级背景图片标签
  final int localTrailerCount; // 本地预告片数量
  final UserData userData; // 用户数据
  final int recursiveItemCount; // 递归项目计数
  final int childCount; // 子项数量
  final int specialFeatureCount; // 特别功能数量
  final String displayPreferencesId; // 显示偏好ID
  final List<String> tags; // 标签
  final double primaryImageAspectRatio; // 主图宽高比
  final List<String> artists; // 艺术家列表
  final List<ArtistData> artistItems; // 艺术家详细信息
  final String albumArtist; // 专辑艺术家
  final List<ArtistData> albumArtists; // 专辑艺术家详细信息
  final Map<String, String> imageTags; // 图片标签
  final List<String> backdropImageTags; // 背景图片标签
  final Map<String, Map<String, String>> imageBlurHashes; // 图片模糊哈希
  final String locationType; // 位置类型
  final List<String> lockedFields; // 锁定字段
  final bool lockData; // 是否锁定数据

  AlbumDetailItem({
    required this.name,
    required this.serverId,
    required this.id,
    required this.etag,
    required this.dateCreated,
    required this.canDelete,
    required this.canDownload,
    required this.sortName,
    required this.premiereDate,
    required this.externalUrls,
    required this.path,
    required this.enableMediaSourceDisplay,
    this.channelId,
    required this.taglines,
    required this.genres,
    required this.cumulativeRunTimeTicks,
    required this.runTimeTicks,
    required this.playAccess,
    required this.productionYear,
    required this.remoteTrailers,
    required this.providerIds,
    required this.isFolder,
    required this.parentId,
    required this.type,
    required this.people,
    required this.studios,
    required this.genreItems,
    required this.parentBackdropItemId,
    required this.parentBackdropImageTags,
    required this.localTrailerCount,
    required this.userData,
    required this.recursiveItemCount,
    required this.childCount,
    required this.specialFeatureCount,
    required this.displayPreferencesId,
    required this.tags,
    required this.primaryImageAspectRatio,
    required this.artists,
    required this.artistItems,
    required this.albumArtist,
    required this.albumArtists,
    required this.imageTags,
    required this.backdropImageTags,
    required this.imageBlurHashes,
    required this.locationType,
    required this.lockedFields,
    required this.lockData,
  });

  factory AlbumDetailItem.fromJson(Map<String, dynamic> json) {
    return AlbumDetailItem(
      name: json['Name'] as String,
      serverId: json['ServerId'] as String,
      id: json['Id'] as String,
      etag: json['Etag'] as String,
      dateCreated: DateTime.parse(json['DateCreated'] as String),
      canDelete: json['CanDelete'] as bool,
      canDownload: json['CanDownload'] as bool,
      sortName: json['SortName'] as String,
      premiereDate: DateTime.parse(json['PremiereDate'] as String),
      externalUrls: List<String>.from(json['ExternalUrls'] as List),
      path: json['Path'] as String,
      enableMediaSourceDisplay: json['EnableMediaSourceDisplay'] as bool,
      channelId: json['ChannelId'] as String?,
      taglines: List<String>.from(json['Taglines'] as List),
      genres: List<String>.from(json['Genres'] as List),
      cumulativeRunTimeTicks: json['CumulativeRunTimeTicks'] as int,
      runTimeTicks: json['RunTimeTicks'] as int,
      playAccess: json['PlayAccess'] as String,
      productionYear: json['ProductionYear'] as int,
      remoteTrailers: List<String>.from(json['RemoteTrailers'] as List),
      providerIds: Map<String, String>.from(json['ProviderIds'] as Map),
      isFolder: json['IsFolder'] as bool,
      parentId: json['ParentId'] as String,
      type: json['Type'] as String,
      people: List<String>.from(json['People'] as List),
      studios: List<String>.from(json['Studios'] as List),
      genreItems: List<String>.from(json['GenreItems'] as List),
      parentBackdropItemId: json['ParentBackdropItemId'] as String,
      parentBackdropImageTags: List<String>.from(json['ParentBackdropImageTags'] as List),
      localTrailerCount: json['LocalTrailerCount'] as int,
      userData: UserData.fromJson(json['UserData'] as Map<String, dynamic>),
      recursiveItemCount: json['RecursiveItemCount'] as int,
      childCount: json['ChildCount'] as int,
      specialFeatureCount: json['SpecialFeatureCount'] as int,
      displayPreferencesId: json['DisplayPreferencesId'] as String,
      tags: List<String>.from(json['Tags'] as List),
      primaryImageAspectRatio: json['PrimaryImageAspectRatio'] as double,
      artists: List<String>.from(json['Artists'] as List),
      artistItems: (json['ArtistItems'] as List)
          .map((item) => ArtistData.fromJson(item as Map<String, dynamic>))
          .toList(),
      albumArtist: json['AlbumArtist'] as String,
      albumArtists: (json['AlbumArtists'] as List)
          .map((item) => ArtistData.fromJson(item as Map<String, dynamic>))
          .toList(),
      imageTags: Map<String, String>.from(json['ImageTags'] as Map),
      backdropImageTags: List<String>.from(json['BackdropImageTags'] as List),
      imageBlurHashes: (json['ImageBlurHashes'] as Map)
          .map((key, value) => MapEntry(key, Map<String, String>.from(value))),
      locationType: json['LocationType'] as String,
      lockedFields: List<String>.from(json['LockedFields'] as List),
      lockData: json['LockData'] as bool,
    );
  }
}