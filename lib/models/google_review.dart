class GoogleReview {
  final String authorName;
  final double rating;
  final String text;
  final String relativeTime;
  final String? avatarUrl;

  const GoogleReview({
    required this.authorName,
    required this.rating,
    required this.text,
    required this.relativeTime,
    this.avatarUrl,
  });

  factory GoogleReview.fromJson(Map<String, dynamic> json) {
    final authorAttr = json['authorAttribution'];
    final originalText = json['originalText'];
    final textField = json['text'];

    final String name =
        (json['author_name'] as String?) ??
        (authorAttr is Map<String, dynamic>
            ? authorAttr['displayName'] as String?
            : null) ??
        'Cliente verificado';

    final String comment =
        (textField is String ? textField : null) ??
        (textField is Map<String, dynamic> ? textField['text'] as String? : null) ??
        (originalText is Map<String, dynamic>
            ? originalText['text'] as String?
            : null) ??
        (json['comment'] as String?) ??
        '';

    final String timeDesc =
        (json['relative_time_description'] as String?) ??
        (json['relativePublishTimeDescription'] as String?) ??
        (json['relative_time'] as String?) ??
        'Reciente';

    final String? rawAvatar =
        (json['avatar_url'] as String?) ??
        (json['profile_photo_url'] as String?) ??
        (authorAttr is Map<String, dynamic>
            ? authorAttr['photoUri'] as String?
            : null);
    final String? cleanAvatar =
        (rawAvatar != null && rawAvatar.trim().isNotEmpty)
            ? rawAvatar.trim()
            : null;

    final num rawRating = (json['rating'] as num?) ?? 5;

    return GoogleReview(
      authorName: name,
      rating: rawRating.toDouble().clamp(1.0, 5.0),
      text: comment,
      relativeTime: timeDesc,
      avatarUrl: cleanAvatar,
    );
  }
}
