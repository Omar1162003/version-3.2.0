// lib/models/review.dart

/// Represents a single book review / rating submitted by a user.
class Review {
  final String id;
  final String bookId;
  final String userId;
  final String userName;
  final int rating; // 1 – 5
  final String comment;
  final DateTime createdAt;
  final DateTime? updatedAt; // ✅ أضفنا هذا الحقل

  const Review({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.updatedAt, // ✅ أضفنا هذا
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    final id = json['_id']?.toString() ??
        json['id']?.toString() ??
        json['reviewId']?.toString() ??
        '';

    final bookId = json['bookId']?.toString() ?? json['book']?.toString() ?? '';

    final userId = json['userId']?.toString() ?? json['user']?.toString() ?? '';

    // Some APIs nest user info in a sub-object
    final userObj = json['user'];
    final userName = userObj is Map
        ? (userObj['name']?.toString() ??
            userObj['Name']?.toString() ??
            'Unknown')
        : (json['userName']?.toString() ??
            json['username']?.toString() ??
            'Unknown');

    final rating = (json['rating'] as num?)?.toInt() ?? 1;
    final comment = json['comment']?.toString() ??
        json['review']?.toString() ??
        json['text']?.toString() ??
        '';

    final createdAt = DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.tryParse(json['date']?.toString() ?? '') ??
        DateTime.now();

    // ✅ أضفنا معالجة updatedAt
    final updatedAt = json['updatedAt'] != null
        ? DateTime.tryParse(json['updatedAt'].toString())
        : null;

    return Review(
      id: id,
      bookId: bookId,
      userId: userId,
      userName: userName,
      rating: rating.clamp(1, 5),
      comment: comment,
      createdAt: createdAt,
      updatedAt: updatedAt, // ✅ أضفنا هذا
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookId': bookId,
        'userId': userId,
        'userName': userName,
        'rating': rating,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
        if (updatedAt != null)
          'updatedAt': updatedAt!.toIso8601String(), // ✅ أضفنا هذا
      };

  /// Returns a copy with updated fields for optimistic UI updates.
  Review copyWith({
    String? id,
    String? bookId,
    String? userId,
    String? userName,
    int? rating,
    String? comment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Review(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'Review(id: $id, bookId: $bookId, userId: $userId, rating: $rating)';
}
