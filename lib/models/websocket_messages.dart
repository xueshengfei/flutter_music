// import 'package:json_annotation/json_annotation.dart';
//
// // 这行是关键，它告诉 Dart 编译器去查找生成的代码
// part 'websocket_messages.g.dart';
//
// // 基础WebSocket消息接口
// @JsonSerializable()
// class WebSocketMessage {
//   // 消息内容
//   String msg;
//   // 额外数据，替代 [key: string]: any
//   Map<String, dynamic>? extra;
//
//   WebSocketMessage({
//     required this.msg,
//     this.extra,
//   });
//
//   // 使用生成的 fromJson 方法
//   factory WebSocketMessage.fromJson(Map<String, dynamic> json) => _$WebSocketMessageFromJson(json);
//
//   // 使用生成的 toJson 方法
//   Map<String, dynamic> toJson() => _$WebSocketMessageToJson(this);
// }
//
// // 哈希消息类型
// @JsonSerializable()
// class HashMessage extends WebSocketMessage {
//   // 会话哈希
//   @JsonKey(name: 'session_hash') // 映射 JSON 字段名
//   String sessionHash;
//   // 函数索引
//   @JsonKey(name: 'fn_index')
//   int fnIndex;
//
//   HashMessage({
//     required String msg,
//     Map<String, dynamic>? extra,
//     required this.sessionHash,
//     required this.fnIndex,
//   }) : super(msg: msg, extra: extra);
//
//   // 使用生成的 fromJson 方法
//   factory HashMessage.fromJson(Map<String, dynamic> json) => _$HashMessageFromJson(json);
//
//   // 使用生成的 toJson 方法
//   @override
//   Map<String, dynamic> toJson() => _$HashMessageToJson(this);
// }
//
// // 估算消息类型
// @JsonSerializable()
// class EstimationMessage extends WebSocketMessage {
//   // 排名
//   int rank;
//   // 队列大小
//   @JsonKey(name: 'queue_size')
//   int queueSize;
//   // 平均事件处理时间
//   @JsonKey(name: 'avg_event_process_time')
//   double avgEventProcessTime;
//   // 平均事件并发处理时间
//   @JsonKey(name: 'avg_event_concurrent_process_time')
//   double avgEventConcurrentProcessTime;
//   // 排名预计时间
//   @JsonKey(name: 'rank_eta')
//   double rankEta;
//   // 队列预计时间
//   @JsonKey(name: 'queue_eta')
//   double queueEta;
//
//   EstimationMessage({
//     required String msg,
//     Map<String, dynamic>? extra,
//     required this.rank,
//     required this.queueSize,
//     required this.avgEventProcessTime,
//     required this.avgEventConcurrentProcessTime,
//     required this.rankEta,
//     required this.queueEta,
//   }) : super(msg: msg, extra: extra);
//
//   // 从 JSON 创建实例
//   factory EstimationMessage.fromJson(Map<String, dynamic> json) => _$EstimationMessageFromJson(json);
//
//   // 转换为 JSON
//   @override
//   Map<String, dynamic> toJson() => _$EstimationMessageToJson(this);
// }
//
// // 文件输出类型
// @JsonSerializable()
// class FileOutput {
//   // 文件名
//   String name;
//   // 数据 (通常为 null，表示文件路径)
//   dynamic data; // 对应 TypeScript 的 null
//   // 是否为文件
//   @JsonKey(name: 'is_file')
//   bool isFile;
//
//   FileOutput({
//     required this.name,
//     this.data, // 允许为 null
//     required this.isFile,
//   });
//
//   // 从 JSON 创建实例
//   factory FileOutput.fromJson(Map<String, dynamic> json) => _$FileOutputFromJson(json);
//
//   // 转换为 JSON
//   Map<String, dynamic> toJson() => _$FileOutputToJson(this);
// }
//
// // 处理完成消息类型
// @JsonSerializable()
// class ProcessCompletedMessage extends WebSocketMessage {
//   // 是否成功
//   bool success;
//   // 输出数据
//   OutputData output;
//
//   ProcessCompletedMessage({
//     required String msg,
//     Map<String, dynamic>? extra,
//     required this.success,
//     required this.output,
//   }) : super(msg: msg, extra: extra);
//
//   // 从 JSON 创建实例
//   factory ProcessCompletedMessage.fromJson(Map<String, dynamic> json) => _$ProcessCompletedMessageFromJson(json);
//
//   // 转换为 JSON
//   @override
//   Map<String, dynamic> toJson() => _$ProcessCompletedMessageToJson(this);
// }
//
// // 输出数据结构
// @JsonSerializable()
// class OutputData {
//   // 数据数组，可以是字符串或 FileOutput 类型
//   // 使用 @JsonConverter 来处理 List<dynamic> 中混合类型的情况
//   @_DataConverter()
//   List<dynamic> data; // 使用 dynamic 来表示 String | FileOutput
//   // 是否正在生成
//   @JsonKey(name: 'is_generating')
//   bool isGenerating;
//   // 持续时间
//   double duration;
//   // 平均持续时间
//   @JsonKey(name: 'average_duration')
//   double averageDuration;
//
//   OutputData({
//     required this.data,
//     required this.isGenerating,
//     required this.duration,
//     required this.averageDuration,
//   });
//
//   // 从 JSON 创建实例
//   factory OutputData.fromJson(Map<String, dynamic> json) => _$OutputDataFromJson(json);
//
//   // 转换为 JSON
//   Map<String, dynamic> toJson() => _$OutputDataToJson(this);
// }
//
// // 自定义转换器，用于处理 OutputData 中的 List<dynamic>
// class _DataConverter implements JsonConverter<List<dynamic>, List<dynamic>> {
//   const _DataConverter();
//
//   @override
//   List<dynamic> fromJson(List<dynamic> json) {
//     return json.map((item) {
//       if (item is String) {
//         return item;
//       } else if (item is Map<String, dynamic> && item.containsKey('is_file')) {
//         return FileOutput.fromJson(item);
//       }
//       return item; // Fallback for unexpected types
//     }).toList();
//   }
//
//   @override
//   List<dynamic> toJson(List<dynamic> object) {
//     return object.map((item) {
//       if (item is FileOutput) {
//         return item.toJson();
//       }
//       return item;
//     }).toList();
//   }
// }
//
// // 发送数据消息类型
// @JsonSerializable()
// class SendDataMessage extends WebSocketMessage {
//   // 函数索引
//   @JsonKey(name: 'fn_index')
//   int fnIndex;
//   // 会话哈希
//   @JsonKey(name: 'session_hash')
//   String sessionHash;
//   // 发送的数据数组
//   List<dynamic> data; // 使用 dynamic 替代 unknown[]
//
//   SendDataMessage({
//     required String msg,
//     Map<String, dynamic>? extra,
//     required this.fnIndex,
//     required this.sessionHash,
//     required this.data,
//   }) : super(msg: msg, extra: extra);
//
//   // 从 JSON 创建实例
//   factory SendDataMessage.fromJson(Map<String, dynamic> json) => _$SendDataMessageFromJson(json);
//
//   // 转换为 JSON
//   @override
//   Map<String, dynamic> toJson() => _$SendDataMessageToJson(this);
// }
