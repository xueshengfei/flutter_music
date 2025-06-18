// 获取图片 URL
 import 'package:ohos_music/models/base.dart';

import '../constants/ApiConstants.dart';


String? getImageUrl(BaseItem? item) { // 参数改为可空
 if (item == null) {
  return null; // 如果传入null，直接返回null
 }
 // 这里的 item 现在是非空的 BaseItem
 if (item.imageTags != null && item.imageTags!['Primary'] != null) {
  return '${ApiConstants.JELLYFIN_BASE_URL}/Items/${item.id}/Images/Primary?tag=${item.imageTags!['Primary']}';
 }
 return null;
}