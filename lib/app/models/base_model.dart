abstract class BaseModel {
  final int? id;
  final String createdAt;
  final String updatedAt;

  BaseModel({
    this.id,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap();
  
  static T fromMap<T extends BaseModel>(Map<String, dynamic> map) {
    throw UnimplementedError('fromMap must be implemented by subclass');
  }
}
