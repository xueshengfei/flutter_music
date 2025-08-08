import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewModel/RvcViewModel.dart';


// 一个自定义音频播放器小部件的占位符。
// 请用您的实际实现替换它。
class MusicSample extends StatelessWidget {
  final String url;
  const MusicSample({Key? key, required this.url}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 这是一个占位符。您将在此处实现您的音频播放器UI。
    // 例如，使用像 just_audio 或 audioplayers 这样的包。
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('音频播放器', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('播放地址: $url', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_arrow, size: 32),
                SizedBox(width: 16),
                Expanded(
                  child: LinearProgressIndicator(value: 0.3), // 示例进度
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


// 歌声转换屏幕的根组件，是一个无状态组件。
class RVCPage extends StatelessWidget {
  const RVCPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 使用 ChangeNotifierProvider 来创建 ViewModel 并将其提供给子组件树。
    // 这是状态管理的入口点。
    return ChangeNotifierProvider(
      create: (_) => RvcViewModel(),
      child: const _SingConvertView(),
    );
  }
}

// 实际的视图实现，是一个有状态组件，以便管理生命周期。
class _SingConvertView extends StatefulWidget {
  const _SingConvertView({Key? key}) : super(key: key);

  @override
  _SingConvertViewState createState() => _SingConvertViewState();
}

// _SingConvertView 的状态管理类。
class _SingConvertViewState extends State<_SingConvertView> {
  // 为演示目的硬编码的音频文件路径。
  // 在实际应用中，您应该使用文件选择器来让用户选择文件。
  final String _audioFile = "E:\\Media\\music_all\\music\\周杰伦\\叶惠美\\你听得到.flac";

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
          // 使用 SingleChildScrollView 防止内容溢出屏幕
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildModelSelector(context, viewModel),
                  const SizedBox(height: 20),
                  _buildParameterControls(context, viewModel),
                  const SizedBox(height: 30),
                  _buildActionButtons(context, viewModel),
                  const SizedBox(height: 20),
                  _buildAudioPlayer(context, viewModel),
                ],
              ),
            ),
          ),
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
            viewModel.startProcessing(_audioFile);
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

  /// 构建音频播放器UI占位符。
  /// 仅当有可用的 `completedAudio` URL时，此小部件才会显示。
  Widget _buildAudioPlayer(BuildContext context, RvcViewModel viewModel) {
    // 检查 completedAudio URL 是否可用且不为空
    if (viewModel.completedAudio.isNotEmpty) {
      // 这是您的音频播放器占位符。
      // 当 viewModel.completedAudio 获得一个值时，此小部件将被构建。
      return MusicSample(url: viewModel.completedAudio);
    } else {
      // 如果没有音频URL，则返回一个空的容器。
      return const SizedBox.shrink();
    }
  }
}
