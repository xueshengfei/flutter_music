import 'UserData.dart';

class BaseItem {
  final String name;
  final String serverId;
  final String id;
  final String? channelId; // 保持可空，因为 JSON 中可能为 null
  final bool isFolder; // 仍然是 bool 类型，但在构造时处理了 null 的情况
  final String type;
  final String? collectionType; // 保持可空
  final Map<String, String>? imageTags;
  final List<String>? backdropImageTags;
  final Map<String, Map<String, String>>? imageBlurHashes;
  final String locationType;
  final String mediaType;
  final UserData? userData;
  // 新增一个主图片宽高比字段，因为列表项的JSON中也包含它
  final double? primaryImageAspectRatio;

  BaseItem({
    required this.name,
    required this.serverId,
    required this.id,
    this.channelId,
    required this.isFolder,
    required this.type,
    this.collectionType,
    this.imageTags,
    this.backdropImageTags,
    this.imageBlurHashes,
    required this.locationType,
    required this.mediaType,
    this.userData,
    this.primaryImageAspectRatio, // 在构造函数中添加
  });

  factory BaseItem.fromJson(Map<String, dynamic> json) {
    return BaseItem(
      name: json['Name'] as String,
      serverId: json['ServerId'] as String,
      id: json['Id'] as String,
      channelId: json['ChannelId'] as String?,

      // -- 这里是关键修改 --
      // 先尝试将它作为可空的 bool? 解析，如果结果是 null (即字段不存在或值为null),
      // 则使用 '??' (空值合并运算符) 提供默认值 false。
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
      // 同样地，为 PrimaryImageAspectRatio 提供健壮的解析
      primaryImageAspectRatio: (json['PrimaryImageAspectRatio'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'ServerId': serverId,
      'Id': id,
      'ChannelId': channelId,
      'IsFolder': isFolder,
      'Type': type,
      'CollectionType': collectionType,
      'ImageTags': imageTags,
      'BackdropImageTags': backdropImageTags,
      'ImageBlurHashes': imageBlurHashes?.map((key, innerMap) =>
          MapEntry(key, Map<String, String>.from(innerMap))),
      'LocationType': locationType,
      'MediaType': mediaType,
      'UserData': userData?.toJson(),
      'PrimaryImageAspectRatio': primaryImageAspectRatio,
    };
  }
}

class ExternalUrl {
  final String name; // 外部链接名称
  final String url; // 外部链接 URL

  ExternalUrl({required this.name, required this.url});

  // 从 JSON 映射初始化
  factory ExternalUrl.fromJson(Map<String, dynamic> json) {
    return ExternalUrl(
      name: json['Name'] as String,
      url: json['Url'] as String,
    );
  }

  // 转换为 JSON 映射
  Map<String, dynamic> toJson() {
    return {
      'Name': name,
      'Url': url,
    };
  }
}