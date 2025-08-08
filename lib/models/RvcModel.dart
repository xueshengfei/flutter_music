class RvcModel {
  // 推理音色 (Inference timbre)
  String modelChoose;
  // 变调 (Pitch shift)
  double vcTransform;
  // 输入待处理音频文件路径(默认是正确格式示例) (Input audio file path (default is a correct format example))
  String filePath;
  // 选择音高提取算法,输入歌声可用pm提速,harvest低音好但巨慢无比,crepe效果好但吃GPU,rmvpe效果最好且微吃GPU
  // (Select pitch extraction algorithm, pm can speed up for singing, harvest is good for bass but very slow,
  // crepe has good effect but consumes GPU, rmvpe has best effect and slightly consumes GPU)
  String f0Method;
  // 后处理重采样至最终采样率，0为不进行重采样 (Post-processing resample to final sample rate, 0 means no resampling)
  int resampleSr;
  // 输入源音量包络替换输出音量包络融合比例，越靠近1越使用输出包络
  // (Input source volume envelope replacement output volume envelope fusion ratio, closer to 1 means more use of output envelope)
  double rmsMixRate;
  // 保护清辅音和呼吸声，防止电音撕裂等artifact，拉满0.5不开启，调低加大保护力度但可能降低索引效果
  // (Protect unvoiced consonants and breath sounds, prevent electronic sound tearing and other artifacts.
  // Full 0.5 means not enabled, lower value increases protection but may reduce indexing effect)
  double protect;
  // >=3则使用对harvest音高识别的结果使用中值滤波，数值为滤波半径，使用可以削弱哑音
  // (If >=3, median filtering is used for harvest pitch recognition results, value is filter radius,
  // use can weaken mute sound)
  int filterRadius;
  // 检索特征占比 (Retrieval feature ratio)
  double indexRate;

  RvcModel({
    this.modelChoose = '',
    this.vcTransform = 0.0,
    this.filePath = 'E:\\AI play\\UVR5_outPut\\1_知我（和青山&nbsp;奏江河）-安恒_(Vocals).mp3',
    this.f0Method = 'rmvpe',
    this.resampleSr = 0,
    this.rmsMixRate = 0.25,
    this.protect = 0.33,
    this.filterRadius = 3,
    this.indexRate = 0.75,
  });

  /// 打印当前模型配置信息，用于调试
  /// (Print current model configuration information, for debugging)
  void printModelInfo() {
    print("=== RvcModel 当前配置 ===");
    print("推理音色 (modelChoose): $modelChoose");
    print("变调 (vcTransform): $vcTransform");
    print("音频文件路径 (filePath): $filePath");
    print("音高提取算法 (f0Method): $f0Method");
    print("重采样率 (resampleSr): $resampleSr");
    print("音量融合比例 (rmsMixRate): $rmsMixRate");
    print("清辅音保护 (protect): $protect");
    print("滤波半径 (filterRadius): $filterRadius");
    print("检索特征占比 (indexRate): $indexRate");
    print("=========================");
  }
}