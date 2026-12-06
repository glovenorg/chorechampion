class Kid {
  final String id;
  final String nickname;
  final String avatar; // Asset path or emoji
  int stars;

  Kid({required this.id, required this.nickname, required this.avatar, this.stars = 0});
}
