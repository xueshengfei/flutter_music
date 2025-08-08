// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'websocket_messages.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// WebSocketMessage _$WebSocketMessageFromJson(Map<String, dynamic> json) =>
//     WebSocketMessage(
//       msg: json['msg'] as String,
//       extra: json['extra'] as Map<String, dynamic>?,
//     );
//
// Map<String, dynamic> _$WebSocketMessageToJson(WebSocketMessage instance) =>
//     <String, dynamic>{
//       'msg': instance.msg,
//       'extra': instance.extra,
//     };
//
// HashMessage _$HashMessageFromJson(Map<String, dynamic> json) => HashMessage(
//       msg: json['msg'] as String,
//       extra: json['extra'] as Map<String, dynamic>?,
//       sessionHash: json['session_hash'] as String,
//       fnIndex: (json['fn_index'] as num).toInt(),
//     );
//
// Map<String, dynamic> _$HashMessageToJson(HashMessage instance) =>
//     <String, dynamic>{
//       'msg': instance.msg,
//       'extra': instance.extra,
//       'session_hash': instance.sessionHash,
//       'fn_index': instance.fnIndex,
//     };
//
// EstimationMessage _$EstimationMessageFromJson(Map<String, dynamic> json) =>
//     EstimationMessage(
//       msg: json['msg'] as String,
//       extra: json['extra'] as Map<String, dynamic>?,
//       rank: (json['rank'] as num).toInt(),
//       queueSize: (json['queue_size'] as num).toInt(),
//       avgEventProcessTime: (json['avg_event_process_time'] as num).toDouble(),
//       avgEventConcurrentProcessTime:
//           (json['avg_event_concurrent_process_time'] as num).toDouble(),
//       rankEta: (json['rank_eta'] as num).toDouble(),
//       queueEta: (json['queue_eta'] as num).toDouble(),
//     );
//
// Map<String, dynamic> _$EstimationMessageToJson(EstimationMessage instance) =>
//     <String, dynamic>{
//       'msg': instance.msg,
//       'extra': instance.extra,
//       'rank': instance.rank,
//       'queue_size': instance.queueSize,
//       'avg_event_process_time': instance.avgEventProcessTime,
//       'avg_event_concurrent_process_time':
//           instance.avgEventConcurrentProcessTime,
//       'rank_eta': instance.rankEta,
//       'queue_eta': instance.queueEta,
//     };
//
// FileOutput _$FileOutputFromJson(Map<String, dynamic> json) => FileOutput(
//       name: json['name'] as String,
//       data: json['data'],
//       isFile: json['is_file'] as bool,
//     );
//
// Map<String, dynamic> _$FileOutputToJson(FileOutput instance) =>
//     <String, dynamic>{
//       'name': instance.name,
//       'data': instance.data,
//       'is_file': instance.isFile,
//     };
//
// ProcessCompletedMessage _$ProcessCompletedMessageFromJson(
//         Map<String, dynamic> json) =>
//     ProcessCompletedMessage(
//       msg: json['msg'] as String,
//       extra: json['extra'] as Map<String, dynamic>?,
//       success: json['success'] as bool,
//       output: OutputData.fromJson(json['output'] as Map<String, dynamic>),
//     );
//
// Map<String, dynamic> _$ProcessCompletedMessageToJson(
//         ProcessCompletedMessage instance) =>
//     <String, dynamic>{
//       'msg': instance.msg,
//       'extra': instance.extra,
//       'success': instance.success,
//       'output': instance.output,
//     };
//
// OutputData _$OutputDataFromJson(Map<String, dynamic> json) => OutputData(
//       data: const _DataConverter().fromJson(json['data'] as List),
//       isGenerating: json['is_generating'] as bool,
//       duration: (json['duration'] as num).toDouble(),
//       averageDuration: (json['average_duration'] as num).toDouble(),
//     );
//
// Map<String, dynamic> _$OutputDataToJson(OutputData instance) =>
//     <String, dynamic>{
//       'data': const _DataConverter().toJson(instance.data),
//       'is_generating': instance.isGenerating,
//       'duration': instance.duration,
//       'average_duration': instance.averageDuration,
//     };
//
// SendDataMessage _$SendDataMessageFromJson(Map<String, dynamic> json) =>
//     SendDataMessage(
//       msg: json['msg'] as String,
//       extra: json['extra'] as Map<String, dynamic>?,
//       fnIndex: (json['fn_index'] as num).toInt(),
//       sessionHash: json['session_hash'] as String,
//       data: json['data'] as List<dynamic>,
//     );
//
// Map<String, dynamic> _$SendDataMessageToJson(SendDataMessage instance) =>
//     <String, dynamic>{
//       'msg': instance.msg,
//       'extra': instance.extra,
//       'fn_index': instance.fnIndex,
//       'session_hash': instance.sessionHash,
//       'data': instance.data,
//     };
