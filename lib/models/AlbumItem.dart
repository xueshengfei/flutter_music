import 'ArtistData.dart';
import 'UserData.dart';
import 'base.dart'; // 确保 base.dart 导入路径正确

class AlbumItem extends BaseItem {
  // 你提供的 JSON 中没有 'DateCreated' 字段，将其设为可空
  final DateTime? dateCreated;
  final String sortName;
  final DateTime premiereDate;
  final int runTimeTicks;
  final int productionYear;
  final String? parentBackdropItemId; // JSON 中可能为 null，保持可空
  final List<String>? parentBackdropImageTags; // JSON 中可能为 null，保持可空
  final int? childCount;
  final List<String>? artists; // JSON 中可能为 null，保持可空
  final List<ArtistData>? artistItems; // JSON 中可能为 null，保持可空
  final String albumArtist; // 如果 JSON 中为 null，提供 "" 默认值
  final List<ArtistData>? albumArtists; // JSON 中可能为 null，保持可空

  AlbumItem({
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
    this.dateCreated, // 设为可空
    required this.sortName,
    required this.premiereDate,
    required this.runTimeTicks,
    required this.productionYear,
    this.parentBackdropItemId,
    this.parentBackdropImageTags,
    this.childCount, // 设为可空
    this.artists,
    this.artistItems,
    required this.albumArtist, // 必须提供，若为 null 则为 ""
    this.albumArtists,
  });

  factory AlbumItem.fromJson(Map<String, dynamic> json) {
    // 强制转换为 String 的字段
    final String name = json['Name'] as String;
    final String serverId = json['ServerId'] as String;
    final String id = json['Id'] as String;
    final bool isFolder = json['IsFolder'] as bool;
    final String type = json['Type'] as String;
    final String locationType = json['LocationType'] as String;
    final String mediaType = json['MediaType'] as String;

    // 安全处理 UserData
    final UserData? userData = json['UserData'] != null
        ? UserData.fromJson(json['UserData'] as Map<String, dynamic>)
        : null;

    // 获取可能为 null 的 String 字段，并提供默认值 ""
    final String sortName = json['SortName'] as String? ?? "";
    final String albumArtist = json['AlbumArtist'] as String? ?? "";
    final String? parentBackdropItemId = json['ParentBackdropItemId'] as String?; // 保持可空

    // 获取 DateTime 字段，并提供默认值（这里使用 epoch start）
    final DateTime premiereDate = json['PremiereDate'] != null
        ? DateTime.parse(json['PremiereDate'] as String)
        : DateTime.fromMillisecondsSinceEpoch(0); // 提供一个默认日期

    // 获取 int 字段，并提供默认值
    final int runTimeTicks = json['RunTimeTicks'] as int? ?? 0;
    final int productionYear = json['ProductionYear'] as int? ?? 0;
    final int? childCount = json['ChildCount'] as int?; // 保持可空，因为 JSON 中没有

    // 获取 List<String> 字段，并确保其类型安全
    final List<String>? parentBackdropImageTags = (json['ParentBackdropImageTags'] is List)
        ? List<String>.from(json['ParentBackdropImageTags'])
        : null;
    final List<String>? artists = (json['Artists'] is List)
        ? List<String>.from(json['Artists'])
        : null;

    // 获取 List<ArtistItem> 字段，并确保其类型安全
    final List<ArtistData>? artistItems = (json['ArtistItems'] is List)
        ? (json['ArtistItems'] as List).map((item) => ArtistData.fromJson(item as Map<String, dynamic>)).toList()
        : null;
    final List<ArtistData>? albumArtists = (json['AlbumArtists'] is List)
        ? (json['AlbumArtists'] as List).map((item) => ArtistData.fromJson(item as Map<String, dynamic>)).toList()
        : null;


    return AlbumItem(
      // BaseItem fields (从上面解析的变量传递)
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

      // AlbumItem specific fields (从上面解析的变量传递)
      dateCreated: json['DateCreated'] != null ? DateTime.parse(json['DateCreated'] as String) : null, // 如果 JSON 中没有，保持为 null
      sortName: sortName,
      premiereDate: premiereDate,
      runTimeTicks: runTimeTicks,
      productionYear: productionYear,
      parentBackdropItemId: parentBackdropItemId,
      parentBackdropImageTags: parentBackdropImageTags,
      childCount: childCount, // 保持可空
      artists: artists,
      artistItems: artistItems,
      albumArtist: albumArtist,
      albumArtists: albumArtists,
    );
  }
}