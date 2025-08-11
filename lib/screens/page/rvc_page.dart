import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:provider/provider.dart';
import '../../providers/current_song_provider.dart';
import '../../viewModel/RvcViewModel.dart';
import '../../widgets/MusicPlaybackCard.dart';



// 歌声转换屏幕的根组件，是一个无状态组件。
class RVCPage extends StatelessWidget {
  final  String  path;
  const RVCPage({Key? key, required this.path}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 使用 ChangeNotifierProvider 来创建 ViewModel 并将其提供给子组件树。
    // 这是状态管理的入口点。
    return ChangeNotifierProvider(
      create: (_) => RvcViewModel(),
      child:  _SingConvertView(audioPath: path),
    );
  }
}

// 实际的视图实现，是一个有状态组件，以便管理生命周期。
class _SingConvertView extends StatefulWidget {
   final String audioPath;
  const _SingConvertView({Key? key,required this.audioPath}) : super(key: key);

  @override
  _SingConvertViewState createState() => _SingConvertViewState();
}

// _SingConvertView 的状态管理类。
class _SingConvertViewState extends State<_SingConvertView> {
  // 为演示目的硬编码的音频文件路径。
  // 在实际应用中，您应该使用文件选择器来让用户选择文件。

 // final String _audioFile = "E:\\Media\\music_all\\music\\周杰伦\\叶惠美\\你听得到.flac";
  final CurrentSongProvider currentSongProvider = Get.find<CurrentSongProvider>();
  String formatFilePath(String path) {
    return path.replaceAll(r'\', r'\\');
  }
  @override
  void initState() {
    super.initState();
    // 当小部件首次创建时，初始化模型列表。
    // 我们使用 addPostFrameCallback 来确保 context 在此时可用，避免在 build 方法执行前调用 Provider。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RvcViewModel>(context, listen: false).initModelList();

    });


  }

  @override
  Widget build(BuildContext context) {
    // 使用 Consumer 小部件来监听 ViewModel 中的更改。
    // 当 ViewModel 调用 notifyListeners() 时，此处的 builder 会重新执行，从而更新UI。
    return Consumer<RvcViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('AI 歌声转换'),
            backgroundColor: Colors.deepPurple.shade50,
            elevation: 1,
          ),
          //
          body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
        _buildModelSelector(context, viewModel),
        const SizedBox(height: 20),
        _buildParameterControls(context, viewModel),
        const SizedBox(height: 30),
        _buildActionButtons(context, viewModel),
        const SizedBox(height: 20),
        ],
        ),
            bottomSheet:
            Obx(() {
              final song = currentSongProvider.currentPlayingSongItem;
              return song != null
                  ? const MusicPlaybackCard() // 只有当有歌曲时才显示卡片
                  : const SizedBox.shrink(); // 没有歌曲时，显示一个空的 widget
            })

        );
      },
    );
  }

  /// 构建模型选择下拉菜单。
  Widget _buildModelSelector(BuildContext context, RvcViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('选择模型', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        // 如果模型列表不为空，则显示下拉菜单
        if (viewModel.availableModels.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: DropdownButton<String>(
              value: viewModel.selectedModel,
              isExpanded: true,
              underline: const SizedBox.shrink(), // 隐藏默认的下划线
              items: viewModel.availableModels.map((String model) {
                return DropdownMenuItem<String>(
                  value: model,
                  child: Text(model),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  viewModel.setSelectedModel(newValue);
                }
              },
            ),
          )
        else
        // 如果正在加载模型列表，则显示一个加载指示器
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }

  /// 构建用于参数调整的各种滑块。
  Widget _buildParameterControls(BuildContext context, RvcViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSliderControl(
          label: '变调 (整数, 半音数量)',
          value: viewModel.model.vcTransform.toDouble(),
          min: -12,
          max: 12,
          divisions: 24,
          onChanged: (value) => viewModel.setVcTransform(value.round()),
        ),
        _buildSliderControl(
          label: '后处理重采样率 (0 = 不重采样)',
          value: viewModel.model.resampleSr.toDouble(),
          min: 0,
          max: 48000,
          divisions: 48,
          onChanged: (value) => viewModel.setResampleSr(value.round()),
        ),
        _buildSliderControl(
          label: '音量包络融合比例',
          value: viewModel.model.rmsMixRate,
          min: 0,
          max: 1,
          divisions: 100,
          onChanged: (value) => viewModel.setRmsMixRate(value),
        ),
        _buildSliderControl(
          label: '清辅音保护 (0.5=禁用)',
          value: viewModel.model.protect,
          min: 0,
          max: 0.5,
          divisions: 50,
          onChanged: (value) => viewModel.setProtect(value),
        ),
        _buildSliderControl(
          label: '中值滤波半径 (>=3削弱哑音)',
          value: viewModel.model.filterRadius.toDouble(),
          min: 0,
          max: 7,
          divisions: 7,
          onChanged: (value) => viewModel.setFilterRadius(value.round()),
        ),
        _buildSliderControl(
          label: '索引占比',
          value: viewModel.model.indexRate,
          min: 0,
          max: 1,
          divisions: 100,
          onChanged: (value) => viewModel.setIndexRate(value),
        ),
      ],
    );
  }

  /// 一个创建带标签滑块的辅助小部件。
  Widget _buildSliderControl({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14)),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: value.toStringAsFixed(2),
          onChanged: onChanged,
        ),
      ],
    );
  }

  /// 构建主操作按钮以及状态/错误信息显示。
  Widget _buildActionButtons(BuildContext context, RvcViewModel viewModel) {
    return Column(
      children: [
        // 用于启动转换过程的主按钮
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          // 当正在加载时禁用按钮
          onPressed: viewModel.isLoading
              ? null
              : () {
            viewModel.startProcessing(formatFilePath(widget.audioPath));
          },
          // 根据是否正在加载显示不同的按钮内容
          child: viewModel.isLoading
              ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
              ),
              const SizedBox(width: 15),
              Text(viewModel.curStatus),
            ],
          )
              : Text(viewModel.curStatus),
        ),
        const SizedBox(height: 15),
        // 如果存在错误信息，则显示它
        if (viewModel.lastError != null)
          Text(
            viewModel.lastError!,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        // 转换成功后显示成功消息
        if (viewModel.inferenceResult?.success == true)
          const Text(
            '转换成功！',
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }


}
