import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:ohos_music/services/rvc/GetPthList.dart';
import 'dart:async';
import '../constants/ApiConstants.dart';
import '../constants/commonConstants.dart';
import '../models/RvcModel.dart';
import '../providers/current_song_provider.dart';
import '../services/rvc/merge.dart';
import '../services/rvc/uvr.dart';
import '../services/rvc/web_socket_manager.dart';
// ----------------------------------------------------
// RvcViewModel (Refactored to Dart)
// ----------------------------------------------------

/// 接口，定义了推理结果的结构
class RvcApiResult {
  final bool success;
  final String outputPath;
  final String? error;

  RvcApiResult({required this.success, required this.outputPath, this.error});
}

/// RVC 转换逻辑的 ViewModel
class RvcViewModel with ChangeNotifier {
  // --- 状态变量 ---
  final RvcModel model = RvcModel();
  List<String> _availableModels = [];
  bool _isLoading = false;
  String? _lastError;
  String _selectedModel = "请选择模型";
  RvcApiResult? _inferenceResult;
  String _curStatus = '开始转换';
  String _completedAudio = '';
  String? _instrumentalPath; // 存储伴奏路径，以便在WebSocket回调中使用
  bool _isComPeleteMerge = false;
  bool get isCompleteMerge => _isComPeleteMerge;
  RvcOperation? _currentOperation;
  // --- 私有依赖 ---
  late final WebSocketManager _wsManager;

  // --- Getter ---
  List<String> get availableModels => _availableModels;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;
  String get selectedModel => _selectedModel;
  RvcApiResult? get inferenceResult => _inferenceResult;
  String get curStatus => _curStatus;
  String get completedAudio => _completedAudio;

  setVcTransform(int value){
    this.model.vcTransform =value;
    notifyListeners();
  }
  setResampleSr(value){
    this.model.resampleSr =value;
    notifyListeners();
  }
  setRmsMixRate(value){
    this.model.rmsMixRate =value;
    notifyListeners();
  }
  setProtect(value){
    this.model.protect =value;
    notifyListeners();
  }
  setFilterRadius(value){
    this.model.filterRadius =value;
    notifyListeners();
  }
  setIndexRate(value){
    this.model.indexRate =value;
    notifyListeners();
  }



  RvcViewModel() {
    _wsManager = WebSocketManager('ws://${ApiConstants.baseIPV4}:7897/queue/join');
    _setupWebSocketListeners();
    initModelList(); // 构造函数中初始化模型列表
  }

  /// 设置 WebSocket 事件监听器，当事件发生时更新状态并通知 UI
  /// 设置 WebSocket 事件监听器，当事件发生时更新状态并通知 UI
  void _setupWebSocketListeners() {
    // 连接状态变化
    _wsManager.onConnectionChange.listen( (isConnected) {
      if (!isConnected) {
        _isLoading = false;
        _curStatus = '已断开服务器连接';
        debugPrint('[RvcViewModel] WebSocket 已断开');
        notifyListeners();
      } else {
        debugPrint('[RvcViewModel] WebSocket 已连接');
      }
    });

    // 处理开始
    _wsManager.onProcessStart.listen((_) {
      if (_currentOperation != RvcOperation.inference) return;
      _isLoading = true;
      _curStatus = '处理开始...';
      debugPrint('[RvcViewModel] 推理开始');
      notifyListeners();
    });

    // 处理完成 —— 注意 msg 类型是 ProcessCompletedMessage
    _wsManager.onProcessCompleted.listen((ProcessCompletedMessage msg) async {
      if (_currentOperation != RvcOperation.inference) return;

      // 先更新 UI 状态
      _isLoading = false;
      _curStatus = '推理完成，准备合并音频...';
      debugPrint('[RvcViewModel] 收到 process_completed');
      notifyListeners();

      // 检查推理是否成功
      if (!msg.success) {
        _lastError = '推理过程返回失败标志';
        _inferenceResult = RvcApiResult(success: false, outputPath: '', error: _lastError);
        debugPrint('[RvcViewModel] 推理失败：msg.success == false');
        notifyListeners();
        return;
      }

      // 从 ProcessCompletedMessage 提取推理后的人声文件路径（使用你现有的 helper）
      final inferredVocalPath = WebSocketManager.extractVocalPath(msg);
      debugPrint('[RvcViewModel] 推理后人声路径: $inferredVocalPath');

      if (inferredVocalPath.isEmpty) {
        _lastError = '未在 process_completed 中找到推理后的人声文件路径';
        _inferenceResult = RvcApiResult(success: false, outputPath: '', error: _lastError);
        debugPrint('[RvcViewModel] 错误：推理结果中没有文件路径');
        notifyListeners();
        return;
      }

      // 检查伴奏路径是否存在
      if (_instrumentalPath == null || _instrumentalPath!.isEmpty) {
        _lastError = '伴奏路径丢失，无法合并';
        _inferenceResult = RvcApiResult(success: false, outputPath: '', error: _lastError);
        debugPrint('[RvcViewModel] 错误：伴奏路径为空');
        notifyListeners();
        return;
      }

      // 调用合并服务（网络请求），并处理结果
      try {
        _curStatus = '合并音频中...';
        debugPrint('[RvcViewModel] 开始调用合并接口，vocal=$inferredVocalPath instrument=$_instrumentalPath');
        notifyListeners();

        final mergeResult = await MergeService.fetchMergeAudioUrl(
          vocalPath: inferredVocalPath,
          instrumentalPath: _instrumentalPath!,
        );

        final playUrl = mergeResult.playUrl.startsWith('http')
            ? mergeResult.playUrl
            : '${ApiConstants.baseIPV4}${mergeResult.playUrl}';

        _curStatus = '合并完成';
        _completedAudio = playUrl;
        _inferenceResult = RvcApiResult(success: true, outputPath: playUrl);
        debugPrint('[RvcViewModel] 合并完成，播放地址：$playUrl');
        // Todo 当 _isCompleteMerge  显示 MusicPlaybackCard 播放音乐
        // 1. 获取 CurrentSongProvider 的实例
        //    确保你的 CurrentSongProvider 已经通过 Get.put() 在应用启动时注入。
        final currentSongProvider = Get.find<CurrentSongProvider>();

        // 2. 调用 CurrentSongProvider 的 playSong 方法
        currentSongProvider.playSongFromUrl(playUrl, "AI转换歌曲","AI");

        // 4. 更新状态，通知UI显示 MusicPlaybackCard
        _isComPeleteMerge = true;
      } catch (e) {
        _curStatus = '合并失败';
        _lastError = '合并音频失败: ${e.toString()}';
        _inferenceResult = RvcApiResult(success: false, outputPath: '', error: _lastError);
        debugPrint('[RvcViewModel] 合并接口异常: $e');
      } finally {
        // 关闭 websocket（WebSocketManager._handleProcessCompleted 里也关闭了，双关也安全）
        _wsManager.close();
        notifyListeners();
      }
    });

    // 处理错误
    _wsManager.onError.listen((error) {
      _isLoading = false;
      _lastError = error;
      _curStatus = '发生错误';
      debugPrint('[RvcViewModel] WebSocket 错误: $error');
      notifyListeners();
    });
  }



  /// 启动完整的音频处理流程
  Future<void> startProcessing(String audioFile) async {
    _currentOperation = RvcOperation.inference; // 标记为推理操作
    _curStatus = "正在进行人声分离...";
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      final separationResult = await UvrService.vocalSeparation(audioFile: audioFile);
      if (separationResult == null || !separationResult.result.contains('Success')) {
        print( "人声分离失败");
        throw Exception("人声分离失败或无效结果");
      }

      debugPrint("人声分离成功");
      _curStatus = "人声分离成功，开始推理...";
      model.filePath = separationResult.outputFiles.vocal;
      _instrumentalPath = separationResult.outputFiles.instrumental;

      await _startInference();

    } catch (e) {
      _curStatus = "处理流程中出现异常";
      _lastError = "执行过程中发生错误：${e.toString()}";
      print(_lastError);
      _isLoading = false;
      notifyListeners();
    }
  }
  /// (私有方法) 启动推理，发送 WebSocket 消息
  Future<void> _startInference() async {
    if (model.modelChoose.isEmpty || model.filePath.isEmpty) {
      throw Exception("模型和文件路径必须设置");
    }

    _wsManager.setFnIndex(2);
    _wsManager.connect();

    final params = {
      'fn_index': 2,
      'data': [
        0,                              // spk_item
        model.filePath,                 // input_audio0
        model.vcTransform,              // vc_transform0
        null,                           // f0_file
        model.f0Method,                 // f0method0
        "",                             // file_index1
        "",                             // file_index2
        model.indexRate,                // index_rate1
        model.filterRadius,             // filter_radius0
        model.resampleSr,               // resample_sr0
        model.rmsMixRate,               // rms_mix_rate0
        model.protect                   // protect0
      ],
      'session_hash': _wsManager.sessionHash
    };

    _wsManager.setSendData(jsonEncode(params));

    debugPrint('开始推理的参数: ${jsonEncode(params)}');
    notifyListeners();
  }
  /// 获取模型列表
  Future<void> initModelList() async {
    try {
      _availableModels = await GetPthListService.fetchModelList();
      if (_availableModels.isNotEmpty) {
        _selectedModel = _availableModels.first;
        model.modelChoose = _selectedModel;
        changePth();
      }
    } catch (e) {
      _lastError = "模型列表加载失败：${e.toString()}";
    }
    notifyListeners();
  }

  /// 选择模型，并触发 PTH 更新
  void setSelectedModel(String value) {
    if (_selectedModel == value) return;
    _currentOperation = RvcOperation.modelChange; // 标记为模型切换操作
    _selectedModel = value;
    model.modelChoose = value;
    changePth();
    notifyListeners();
  }

  /// 改变 PTH，发送 WebSocket 消息
  void changePth() {
    _wsManager.setFnIndex(5);
    final params = {
      'fn_index': 5,
      'data': [
        model.modelChoose,
        0.33,
        0.33
      ],
      'session_hash': _wsManager.sessionHash,
    };
    _wsManager.setSendData(jsonEncode(params));

    if (_wsManager.isConnected) {
      _wsManager.close();
    }
    _wsManager.connect();
    notifyListeners();
  }


}
