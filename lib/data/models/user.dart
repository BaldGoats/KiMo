/// 用户模型
class User {
  final String id;
  final String? phone; // 预留字段，当前版本不显示
  final String nickname;
  final String? avatar;
  final String? bio;
  final String? mbti; // MBTI类型（如：INTJ, ENFP等）
  final DateTime createdAt;
  final DateTime updatedAt;
  
  User({
    required this.id,
    this.phone,
    required this.nickname,
    this.avatar,
    this.bio,
    this.mbti,
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      phone: json['phone'] as String?,
      nickname: json['nickname'] as String,
      avatar: json['avatar'] as String?,
      bio: json['bio'] as String?,
      mbti: json['mbti'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'nickname': nickname,
      'avatar': avatar,
      'bio': bio,
      'mbti': mbti,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
  
  User copyWith({
    String? id,
    String? phone,
    String? nickname,
    String? avatar,
    String? bio,
    String? mbti,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      nickname: nickname ?? this.nickname,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      mbti: mbti ?? this.mbti,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

