import 'dart:math'; // 数学计算库，用于min/max等计算
import 'package:flutter/material.dart'; // Flutter Material组件库

/// 自定义进度条组件
/// 显示音频播放进度、缓冲进度，并支持拖动控制
/// 针对移动端优化了触摸区域和显示效果
class SeekBar extends StatefulWidget {
  final Duration duration;          // 音频总时长
  final Duration position;         // 当前播放位置
  final Duration bufferedPosition; // 缓冲位置
  final ValueChanged<Duration>? onChanged;  // 拖动进度条时的回调
  final ValueChanged<Duration>? onChangeEnd; // 拖动结束时的回调
  final bool showRemaining;        // 是否显示剩余时间（移动端通常显示）

  const SeekBar({
    Key? key,
    required this.duration,
    required this.position,
    required this.bufferedPosition,
    this.onChanged,
    this.onChangeEnd,
    this.showRemaining = true,     // 移动端默认显示剩余时间
  }) : super(key: key);

  @override
  SeekBarState createState() => SeekBarState();
}

class SeekBarState extends State<SeekBar> {
  double? _dragValue; // 拖动时的临时值，用于记录拖动过程中的位置
  late SliderThemeData _sliderThemeData; // 滑块主题配置

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 初始化滑块主题，针对移动端优化触摸区域
    _sliderThemeData = SliderTheme.of(context).copyWith(
      trackHeight: 2.0,
      thumbShape: const RoundSliderThumbShape(
        enabledThumbRadius: 8.0,    // 增大触摸区域
        //pressedThumbRadius: 10.0,   // 按下时更大
      ),
      overlayShape: const RoundSliderOverlayShape(
        overlayRadius: 16.0,        // 增大水波纹效果
      ),
      activeTrackColor: Theme.of(context).colorScheme.primary,
      inactiveTrackColor: Colors.grey.shade300,
    );
  }

  @override
  Widget build(BuildContext context) {
    // 使用Stack叠加两个滑块实现播放进度和缓冲进度显示
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0), // 增加左右边距
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 进度条部分
          Stack(
            children: [
              // 底层滑块 - 显示缓冲进度(灰色背景+蓝色缓冲条)
              SliderTheme(
                data: _sliderThemeData.copyWith(
                  thumbShape:  HiddenThumbComponentShape(), // 隐藏滑块指示器
                  activeTrackColor: Colors.blue.shade100.withOpacity(0.3),  // 缓冲部分颜色(半透明蓝色)
                ),
                child: ExcludeSemantics(
                  child: Slider(
                    min: 0.0,
                    max: widget.duration.inMilliseconds.toDouble(),
                    value: min(widget.bufferedPosition.inMilliseconds.toDouble(),
                        widget.duration.inMilliseconds.toDouble()),
                    onChanged: (value) {
                      setState(() {
                        _dragValue = value;
                      });
                      if (widget.onChanged != null) {
                        widget.onChanged!(Duration(milliseconds: value.round()));
                      }
                    },
                    onChangeEnd: (value) {
                      if (widget.onChangeEnd != null) {
                        widget.onChangeEnd!(Duration(milliseconds: value.round()));
                      }
                      _dragValue = null;
                    },
                  ),
                ),
              ),

              // 上层滑块 - 显示播放进度(透明背景+主题色进度条)
              SliderTheme(
                data: _sliderThemeData.copyWith(
                  inactiveTrackColor: Colors.transparent,
                ),
                child: Slider(
                  min: 0.0,
                  max: widget.duration.inMilliseconds.toDouble(),
                  value: min(_dragValue ?? widget.position.inMilliseconds.toDouble(),
                      widget.duration.inMilliseconds.toDouble()),
                  onChanged: (value) {
                    setState(() {
                      _dragValue = value;
                    });
                    if (widget.onChanged != null) {
                      widget.onChanged!(Duration(milliseconds: value.round()));
                    }
                  },
                  onChangeEnd: (value) {
                    if (widget.onChangeEnd != null) {
                      widget.onChangeEnd!(Duration(milliseconds: value.round()));
                    }
                    _dragValue = null;
                  },
                ),
              ),
            ],
          ),

          // 时间显示行（移动端通常放在进度条下方）
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 当前时间（左对齐）
                Text(
                  _formatDuration(widget.position),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12.0, // 移动端使用稍小的字体
                  ),
                ),
                // 剩余时间/总时间（右对齐）
                Text(
                  widget.showRemaining
                      ? '-${_formatDuration(_remaining)}'
                      : _formatDuration(widget.duration),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 计算剩余时间
  Duration get _remaining => widget.duration - widget.position;

  /// 格式化时间为 MM:SS 或 HH:MM:SS
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    return hours > 0
        ? '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}'
        : '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }
}

/// 隐藏滑块形状的自定义实现
class HiddenThumbComponentShape extends SliderComponentShape {
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => Size.zero;

  @override
  void paint(
      PaintingContext context,
      Offset center, {
        required Animation<double> activationAnimation,
        required Animation<double> enableAnimation,
        required bool isDiscrete,
        required TextPainter labelPainter,
        required RenderBox parentBox,
        required SliderThemeData sliderTheme,
        required TextDirection textDirection,
        required double value,
        required double textScaleFactor,
        required Size sizeWithOverflow,
      }) {}
}

/// 播放位置数据类
class PositionData {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  PositionData(this.position, this.bufferedPosition, this.duration);
}

/// 显示滑块对话框的工具函数（针对移动端优化）
void showSliderDialog({
  required BuildContext context,
  required String title,
  required int divisions,
  required double min,
  required double max,
  String valueSuffix = '',
  required double value,
  required Stream<double> stream,
  required ValueChanged<double> onChanged,
}) {
  showModalBottomSheet<void>(
    context: context,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          StreamBuilder<double>(
            stream: stream,
            builder: (context, snapshot) {
              final displayValue = snapshot.data ?? value;
              return Column(
                children: [
                  Text(
                    '${displayValue.toStringAsFixed(1)}$valueSuffix',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Slider(
                    divisions: divisions,
                    min: min,
                    max: max,
                    value: displayValue,
                    onChanged: onChanged,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    ),
  );
}

/// 平台兼容方法
T? ambiguate<T>(T? value) => value;