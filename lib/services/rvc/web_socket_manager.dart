// src/services/rvc/web_socket_manager.dart

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

const String TAG = "[WebSocketManager]";

/// 定义 WebSocket 消息类型
abstract class WebSocketMessage {
  final String msg;
  WebSocketMessage({required this.msg});

  factory WebSocketMessage.fromJson(Map<String, dynamic> json) {
    if (json['msg'] == 'process_completed') {
      return ProcessCompletedMessage.fromJson(json);
    }
    return BaseMessage.fromJson(json);
  }
}

class BaseMessage extends WebSocketMessage {
  BaseMessage({required super.msg});

  factory BaseMessage.fromJson(Map<String, dynamic> json) {
    return BaseMessage(msg: json['msg']);
  }
}

class ProcessCompletedMessage extends WebSocketMessage {
  final bool success;
  final ProcessOutput output;

  ProcessCompletedMessage({
    required super.msg,
    required this.success,
    required this.output,
  });

  factory ProcessCompletedMessage.fromJson(Map<String, dynamic> json) {
    return ProcessCompletedMessage(
      msg: json['msg'],
      success: json['success'],
      output: ProcessOutput.fromJson(json['output']),
    );
  }
}

class ProcessOutput {
  final List<dynamic> data;
  final double duration;

  ProcessOutput({required this.data, required this.duration});

  factory ProcessOutput.fromJson(Map<String, dynamic> json) {
    return ProcessOutput(
      data: json['data'],
      duration: (json['duration'] as num).toDouble(),
    );
  }
}

class WebSocketManager {
  final String url;
  WebSocketChannel? _channel;
  int _reconnectAttempts = 0;
  final int _maxReconnectAttempts = 3;
  final Duration _reconnectInterval = const Duration(seconds: 5);
  final String _sessionHash = _generateSessionHash();

  String _sendData = '';
  int _fnIndex = 5;

  // 使用 StreamController 来管理事件回调，这是一种更强大的模式
  final _connectionChangeController = StreamController<bool>.broadcast();
  final _processStartController = StreamController<void>.broadcast();
  final _processCompletedController = StreamController<ProcessCompletedMessage>.broadcast();
  final _errorController = StreamController<String>.broadcast();

  // 暴露 Streams，外部可以监听这些事件
  Stream<bool> get onConnectionChange => _connectionChangeController.stream;
  Stream<void> get onProcessStart => _processStartController.stream;
  Stream<ProcessCompletedMessage> get onProcessCompleted => _processCompletedController.stream;
  Stream<String> get onError => _errorController.stream;

  bool get isConnected => _channel != null;
  String get sessionHash => _sessionHash;

  WebSocketManager(this.url);

  void connect() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _reconnectAttempts = 0; // 连接成功，重置重连次数
      _connectionChangeController.add(true);
      debugPrint('$TAG: 连接成功');

      _channel!.stream.listen(
            (data) {
          _handleMessage(data);
        },
        onDone: () {
          debugPrint('$TAG: 连接已关闭');
          _channel = null;
          _connectionChangeController.add(false);
          // _handleReconnect();
        },
        onError: (error) {
          debugPrint('$TAG: 发生错误: $error');
          _channel = null;
          _errorController.add(error.toString());
          _connectionChangeController.add(false);
          // _handleReconnect();
        },
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint('$TAG: 连接失败: $e');
      _errorController.add(e.toString());
      _connectionChangeController.add(false);
      //  _handleReconnect();
    }
  }

  void close() {
    _channel?.sink.close();
    _channel = null;
  }

  void setSendData(String data) {
    _sendData = data;
  }

  void setFnIndex(int fn) {
    _fnIndex = fn;
  }

  void _handleMessage(dynamic data) {
    try {
      final message = WebSocketMessage.fromJson(jsonDecode(data as String));
      debugPrint('$TAG: 服务器消息: ${message.msg}');

      switch (message.msg) {
        case 'send_hash':
          _sendHashMessage();
          break;
        case 'process_completed':
          _processCompletedController.add(message as ProcessCompletedMessage);
          _handleProcessCompleted(message);
          break;
        case 'send_data':
          _sendDataMessage();
          break;
        case 'process_starts':
          _processStartController.add(null);
          break;
        case 'estimation':
          debugPrint('$TAG: 收到推理进度/时间预估');
      // 你可以在这里解析 json['rank']、json['queue_size'] 等字段
        default:
          debugPrint('$TAG: 收到未知消息类型: ${message.msg}');
          break;
      }
    } catch (e) {
      debugPrint('$TAG: 消息解析错误: $e');
      _errorController.add('消息解析错误: $e');
    }
  }

  void _sendDataMessage() {
    if (isConnected) {
      debugPrint('$TAG: 客户端发送数据: $_sendData');
      _channel!.sink.add(_sendData);
    } else {
      debugPrint('$TAG: WebSocket 未连接，无法发送数据');
      _errorController.add('WebSocket 未连接，无法发送数据');
    }
  }

  void _handleProcessCompleted(ProcessCompletedMessage msg) {
    debugPrint('$TAG: 处理完成，耗时: ${msg.output.duration}s');
    msg.output.data.forEach((item) {
      if (item is String) {
        debugPrint('$TAG: 文本结果: ${item.trim()}');
      } else if (item is Map && item['is_file'] == true) {
        debugPrint('$TAG: 推理后的文件路径: ${item['name']}');
      }
    });

    close(); // 任务完成后关闭连接
  }

  void _sendHashMessage() {
    if (!isConnected) {
      debugPrint('$TAG: WebSocket 未连接，无法发送 hash 消息');
      _errorController.add('WebSocket 未连接，无法发送 hash 消息');
      return;
    }

    final msg = {
      'session_hash': _sessionHash,
      'fn_index': _fnIndex,
    };
    final jsonMsg = jsonEncode(msg);
    _channel!.sink.add(jsonMsg);
    debugPrint('$TAG: 客户端发送: $jsonMsg');
  }

  void _handleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      debugPrint('$TAG: 已达最大重连次数，停止重连');
      _errorController.add('已达最大重连次数');
      return;
    }
    _reconnectAttempts++;
    debugPrint('$TAG: 尝试重连 ($_reconnectAttempts/$_maxReconnectAttempts)');
    Future.delayed(_reconnectInterval, connect);
  }

  static String _generateSessionHash() {
    final random = Random();
    return random.nextDouble().toString().substring(2, 15);
  }

  static String extractVocalPath(ProcessCompletedMessage msg) {
    final vocalItem = msg.output.data.firstWhere(
          (item) => item is Map && item['is_file'] == true,
      orElse: () => null,
    );
    return vocalItem != null ? vocalItem['name'] : '';
  }
}

