import 'package:ohos_music/models/base.dart';
import 'UserData.dart';

class ArtistDetailItem extends BaseItem {
  final String etag;
  final DateTime dateCreated;
  final bool canDelete;
  final bool canDownload;
  final String sortName;
  final List<ExternalUrl> externalUrls;
  final String path;
  final bool enableMediaSourceDisplay;
  final List<String> taglines;
  final List<String> genres;
  final int runTimeTicks;
  final String playAccess;
  final List<String> remoteTrailers;
  final Map<String, String> providerIds;
  final String? parentId;
  final List<String> people;
  final List<String> studios;
  final List<String> genreItems;
  final int localTrailerCount;
  final int childCount;
  final int specialFeatureCount;
  final String displayPreferencesId;
  final List<String> tags;
  final double primaryImageAspectRatio;
  final List<String> lockedFields;
  final int songCount;
  final int albumCount;
  final int musicVideoCount;
  final bool lockData;

  ArtistDetailItem({
    required String name,
    required String serverId,
    required String id,
    String? channelId,
    required bool isFolder,
    required String type,
    String? collectionType,
    Map<String, String>? imageTags,
    List<String>? backdropImageTags,
    Map<String, Map<String, String>>? imageBlurHashes,
    required String locationType,
    required String mediaType,
    UserData? userData,
    required this.etag,
    required this.dateCreated,
    required this.canDelete,
    required this.canDownload,
    required this.sortName,
    required this.externalUrls,
    required this.path,
    required this.enableMediaSourceDisplay,
    required this.taglines,
    required this.genres,
    required this.runTimeTicks,
    required this.playAccess,
    required this.remoteTrailers,
    required this.providerIds,
    this.parentId,
    required this.people,
    required this.studios,
    required this.genreItems,
    required this.localTrailerCount,
    required this.childCount,
    required this.specialFeatureCount,
    required this.displayPreferencesId,
    required this.tags,
    required this.primaryImageAspectRatio,
    required this.lockedFields,
    required this.songCount,
    required this.albumCount,
    required this.musicVideoCount,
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
  );

  factory ArtistDetailItem.fromJson(Map<String, dynamic> json) {
    return ArtistDetailItem(
      name: json['Name'] as String,
      serverId: json['ServerId'] as String,
      id: json['Id'] as String,
      channelId: json['ChannelId'] as String?,
      isFolder: json['IsFolder'] as bool,
      type: json['Type'] as String,
      collectionType: json['CollectionType'] as String?,
      imageTags: (json['ImageTags'] is Map)
          ? Map<String, String>.from(json['ImageTags'])
          : null,
      backdropImageTags: (json['BackdropImageTags'] is List)
          ? List<String>.from(json['BackdropImageTags'])
          : null,
      imageBlurHashes: (json['ImageBlurHashes'] is Map)
          ? (json['ImageBlurHashes'] as Map)
          .map((key, value) => MapEntry(key, Map<String, String>.from(value)))
          : null,
      locationType: json['LocationType'] as String,
      mediaType: json['MediaType'] as String,
      userData: json['UserData'] != null
          ? UserData.fromJson(json['UserData'] as Map<String, dynamic>)
          : null,
      etag: json['Etag'] as String,
      dateCreated: DateTime.parse(json['DateCreated'] as String),
      canDelete: json['CanDelete'] as bool,
      canDownload: json['CanDownload'] as bool,
      sortName: json['SortName'] as String,
      externalUrls: (json['ExternalUrls'] as List)
          .map((item) => ExternalUrl.fromJson(item as Map<String, dynamic>))
          .toList(),
      path: json['Path'] as String,
      enableMediaSourceDisplay: json['EnableMediaSourceDisplay'] as bool,
      taglines: List<String>.from(json['Taglines'] as List),
      genres: List<String>.from(json['Genres'] as List),
      runTimeTicks: json['RunTimeTicks'] as int,
      playAccess: json['PlayAccess'] as String,
      remoteTrailers: List<String>.from(json['RemoteTrailers'] as List),
      providerIds: Map<String, String>.from(json['ProviderIds'] as Map),
      parentId: json['ParentId'] as String?,
      people: List<String>.from(json['People'] as List),
      studios: List<String>.from(json['Studios'] as List),
      genreItems: List<String>.from(json['GenreItems'] as List),
      localTrailerCount: json['LocalTrailerCount'] as int,
      childCount: json['ChildCount'] as int,
      specialFeatureCount: json['SpecialFeatureCount'] as int,
      displayPreferencesId: json['DisplayPreferencesId'] as String,
      tags: List<String>.from(json['Tags'] as List),
      primaryImageAspectRatio: json['PrimaryImageAspectRatio'] as double,
      lockedFields: List<String>.from(json['LockedFields'] as List),
      songCount: json['SongCount'] as int,
      albumCount: json['AlbumCount'] as int,
      musicVideoCount: json['MusicVideoCount'] as int,
      lockData: json['LockData'] as bool,
    );
  }
}