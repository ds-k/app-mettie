/// 게시판 카테고리. DB에는 name을 저장한다.
enum PostCategory {
  question,
  health,
  daily,
  info;

  static PostCategory parse(String? value) => PostCategory.values.firstWhere(
    (c) => c.name == value,
    orElse: () => PostCategory.daily,
  );
}

/// 신고 사유. DB에는 name을 저장한다.
enum ReportReason { spam, abuse, misinfo, other }

/// 커뮤니티 글. 작성자는 실명 대신 글을 쓸 때 고른 펫 이름으로 보여 준다.
class Post {
  final String id;
  final String authorId;
  final String petName;
  final String? petSpecies;
  final PostCategory category;
  final String title;
  final String body;
  final List<String> tags;
  final int likeCount;
  final int commentCount;
  final bool hidden;
  final DateTime createdAt;

  const Post({
    required this.id,
    required this.authorId,
    required this.petName,
    required this.category,
    required this.title,
    required this.body,
    required this.createdAt,
    this.petSpecies,
    this.tags = const [],
    this.likeCount = 0,
    this.commentCount = 0,
    this.hidden = false,
  });

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json['id'] as String,
    authorId: json['author_id'] as String,
    petName: json['pet_name'] as String,
    petSpecies: json['pet_species'] as String?,
    category: PostCategory.parse(json['category'] as String?),
    title: json['title'] as String,
    body: json['body'] as String,
    tags: (json['tags'] as List?)?.cast<String>() ?? const [],
    likeCount: json['like_count'] as int? ?? 0,
    commentCount: json['comment_count'] as int? ?? 0,
    hidden: json['hidden'] as bool? ?? false,
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
  );
}

class PostComment {
  final String id;
  final String postId;
  final String authorId;
  final String petName;
  final String body;
  final DateTime createdAt;

  const PostComment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.petName,
    required this.body,
    required this.createdAt,
  });

  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
    id: json['id'] as String,
    postId: json['post_id'] as String,
    authorId: json['author_id'] as String,
    petName: json['pet_name'] as String,
    body: json['body'] as String,
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
  );
}

/// 태그 입력을 정리한다: 띄어쓰기·쉼표로 나누고 # 제거, 중복 제거, 20자·5개까지.
List<String> parseTags(String input) {
  final out = <String>[];
  for (final raw in input.split(RegExp(r'[\s,]+'))) {
    final t = raw.replaceAll('#', '').trim();
    if (t.isEmpty || out.contains(t)) continue;
    out.add(t.length > 20 ? t.substring(0, 20) : t);
    if (out.length == 5) break;
  }
  return out;
}
