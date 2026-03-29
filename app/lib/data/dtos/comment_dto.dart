import '../../model/comment/comment.dart';

class CommentDto {
  static const String artistIdKey = 'artistId';
  static const String messageKey = 'message';
  static const String createdAtKey = 'createdAt'; // epoch ms

  static Comment fromJson(String id, Map<String, dynamic> json) {
    assert(json[artistIdKey] is String);
    assert(json[messageKey] is String);
    assert(json[createdAtKey] is int);

    return Comment(
      id: id,
      artistId: json[artistIdKey],
      message: json[messageKey],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json[createdAtKey]),
    );
  }

  static Map<String, dynamic> toJson(Comment comment) {
    return {
      artistIdKey: comment.artistId,
      messageKey: comment.message,
      createdAtKey: comment.createdAt.millisecondsSinceEpoch,
    };
  }
}
