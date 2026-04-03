// lib/models/profile_image.dart

class ProfileImage {
  final String? imageUrl;
  final String? localPath;
  final bool hasImage;
  final DateTime? updatedAt;

  const ProfileImage({
    this.imageUrl,
    this.localPath,
    this.hasImage = false,
    this.updatedAt,
  });

  // ✅ من URL
  factory ProfileImage.fromUrl(String url) {
    return ProfileImage(
      imageUrl: url,
      hasImage: url.isNotEmpty,
      updatedAt: DateTime.now(),
    );
  }

  // ✅ من مسار محلي (للمعاينة قبل الرفع)
  factory ProfileImage.fromLocal(String path) {
    return ProfileImage(
      localPath: path,
      hasImage: true,
      updatedAt: DateTime.now(),
    );
  }

  // ✅ من JSON من الـ API
  factory ProfileImage.fromJson(Map<String, dynamic> json) {
    final url = json['imageUrl']?.toString() ??
        json['url']?.toString() ??
        json['profileImage']?.toString() ??
        '';

    final updatedAt = json['updatedAt'] != null
        ? DateTime.tryParse(json['updatedAt'].toString())
        : DateTime.now();

    return ProfileImage(
      imageUrl: url,
      hasImage: url.isNotEmpty,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imageUrl': imageUrl,
      'localPath': localPath,
      'hasImage': hasImage,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
