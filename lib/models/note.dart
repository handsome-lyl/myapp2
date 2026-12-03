/// 单页笔记的数据模型。
///
/// 正文 [content] 中图片以 `![imgN]` 占位，N 为 [images] 中的下标；
/// [images] 存图片引用：IO 平台为本地文件路径，Web 平台为 base64 data URI。
class Note {
  Note({
    required this.id,
    required this.title,
    this.content = '',
    List<String>? images,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : images = images ?? <String>[],
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final String id;
  String title;
  String content;
  final List<String> images;
  final DateTime createdAt;
  DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'content': content,
      'images': images,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      images:
          (json['images'] as List<dynamic>?)
              ?.map((dynamic e) => e as String)
              .toList() ??
          <String>[],
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }
}
