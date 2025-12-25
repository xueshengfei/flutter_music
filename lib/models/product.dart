// product.dart
import 'package:json_annotation/json_annotation.dart';

// 这一行非常重要，它告诉build_runner要为这个文件生成代码。
part 'product.g.dart';

/// 一个用于测试json_serializable的简单产品数据模型。
///
/// 使用`@JsonSerializable()`注解来启用代码生成。
@JsonSerializable()
class Product {
  /// 产品的唯一ID。
  final String id;

  /// 产品的名称。
  final String name;

  /// 产品的价格。
  final double price;

  /// 产品是否有货。
  final bool inStock;

  // 构造函数，用于创建Product实例。
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.inStock,
  });

  /// 工厂构造函数，用于从JSON映射中创建Product实例。
  /// build_runner会生成`_$ProductFromJson`的具体实现。
  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);

  /// 将Product实例序列化为JSON映射。
  /// build_runner会生成`_$ProductToJson`的具体实现。
  Map<String, dynamic> toJson() => _$ProductToJson(this);
}
