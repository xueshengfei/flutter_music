

/// 模型列表响应数据结构
class PthModelResponse {
  final List<String> models;
  final List<String> indexes;

  PthModelResponse({required this.models, required this.indexes});

  /// 从 JSON 数据创建 PthModelResponse 实例的工厂方法
  factory PthModelResponse.fromJson(Map<String, dynamic> json) {
    return PthModelResponse(
      models: List<String>.from(json['models']),
      indexes: List<String>.from(json['indexes']),
    );
  }
}

/// 文件链接响应数据结构
class FileLinkResponse {
  final String downloadUrl;
  final String fileName;
  final int fileSize;
  final String contentType;

  FileLinkResponse({
    required this.downloadUrl,
    required this.fileName,
    required this.fileSize,
    required this.contentType,
  });

  /// 从 JSON 数据创建 FileLinkResponse 实例的工厂方法
  factory FileLinkResponse.fromJson(Map<String, dynamic> json) {
    return FileLinkResponse(
      downloadUrl: json['download_url'],
      fileName: json['file_name'],
      fileSize: json['file_size'],
      contentType: json['content_type'],
    );
  }
}

