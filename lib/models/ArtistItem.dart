import 'UserData.dart';
import 'base.dart';

class ArtistItem extends BaseItem {
  final String sortName;
  final int runTimeTicks;

  ArtistItem({
    // 调用父类 BaseItem 的构造函数
    required super.name,
    required super.serverId,
    required super.id,
    required super.isFolder,
    required super.type,
    required super.locationType,
    required super.mediaType,

    // 可选参数可以保留为可空
    super.channelId,
    super.collectionType,
    super.imageTags,
    super.backdropImageTags,
    super.imageBlurHashes,
    super.userData,
    super.primaryImageAspectRatio,

    // 子类自己的字段
    required this.sortName,
    required this.runTimeTicks,
  }) : super(); // 这里必须写 : super();

  factory ArtistItem.fromJson(Map<String, dynamic> json) {
    return ArtistItem(
      name: json['Name'] as String,
      serverId: json['ServerId'] as String,
      id: json['Id'] as String,
      isFolder: json['IsFolder'] as bool? ?? false,
      type: json['Type'] as String,
      locationType: json['LocationType'] as String,
      mediaType: json['MediaType'] as String,

      channelId: json['ChannelId'] as String?,
      collectionType: json['CollectionType'] as String?,
      imageTags: (json['ImageTags'] as Map<String, dynamic>?)
          ?.map((key, value) => MapEntry(key, value.toString())),
      backdropImageTags: (json['BackdropImageTags'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      imageBlurHashes: (json['ImageBlurHashes'] as Map<String, dynamic>?)
          ?.map((key, value) => MapEntry(
        key,
        (value as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, v.toString())),
      )),
      userData: json['UserData'] != null
          ? UserData.fromJson(json['UserData'] as Map<String, dynamic>)
          : null,
      primaryImageAspectRatio: (json['PrimaryImageAspectRatio'] as num?)?.toDouble(),

      sortName: json['SortName'] as String,
      runTimeTicks: json['RunTimeTicks'] as int,
    );
  }


}