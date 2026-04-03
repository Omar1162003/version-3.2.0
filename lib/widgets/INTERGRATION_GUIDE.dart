// ============================================================
// ADD THESE CHANGES TO THE FOLLOWING EXISTING FILES:
// 1. pubspec.yaml   – add packages
// 2. android/app/src/main/AndroidManifest.xml – add permissions
// 3. ios/Runner/Info.plist – add permissions (iOS only)
// 4. lib/main.dart – register new providers
// 5. lib/core/api/api_service.dart – add new API functions
// 6. lib/features/profile/profile_tab.dart – use ProfileImagePicker
// 7. lib/widgets/book_details_sheet.dart – add Reviews button
// ============================================================

// ──────────────────────────────────────────────────────────────
// 1. pubspec.yaml  (add under "dependencies:")
// ──────────────────────────────────────────────────────────────
/*
  image_picker: ^1.1.2
  permission_handler: ^11.3.1
  cached_network_image: ^3.3.1
*/
// Then run: flutter pub get

// ──────────────────────────────────────────────────────────────
// 2. android/app/src/main/AndroidManifest.xml
//    Add inside <manifest> (before <application>)
// ──────────────────────────────────────────────────────────────
/*
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.CAMERA"/>

<!-- For image_picker file provider (add inside <application>) -->
<provider
    android:name="androidx.core.content.FileProvider"
    android:authorities="${applicationId}.fileprovider"
    android:exported="false"
    android:grantUriPermissions="true">
    <meta-data
         android:name="android.support.FILE_PROVIDER_PATHS"
         android:resource="@xml/file_paths"/>
</provider>
*/

// ──────────────────────────────────────────────────────────────
// 3. ios/Runner/Info.plist  (add inside <dict>)
// ──────────────────────────────────────────────────────────────
/*
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to your photo library to set a profile picture.</string>
<key>NSCameraUsageDescription</key>
<string>We need camera access to take a profile picture.</string>
*/

// ──────────────────────────────────────────────────────────────
// 4. lib/main.dart
//    a) Add imports after the last existing import:
// ──────────────────────────────────────────────────────────────
/*
import 'providers/profile_provider.dart';
import 'providers/review_provider.dart';
*/
//    b) Add inside MultiProvider.providers list, after RoomProvider:
/*
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
*/

// ──────────────────────────────────────────────────────────────
// 5. lib/core/api/api_service.dart
//    a) Add import at the very top (after existing imports):
//       import 'dart:io';
//    b) Add all functions below BEFORE the closing } of ApiService
// ──────────────────────────────────────────────────────────────

// ================= UPLOAD PROFILE IMAGE =================
// static Future<ProfileImage> uploadProfileImage(
//     String userId, String imagePath) async {
//   final url = Uri.parse('$baseUrl/User/$userId/profile-image');
//   final headers = await authHeaders();
//
//   print('📤 UPLOAD PROFILE IMAGE: userId=$userId');
//
//   // Remove Content-Type so multipart sets its own boundary
//   final multipartHeaders = Map<String, String>.from(headers)
//     ..remove('Content-Type');
//
//   final request = http.MultipartRequest('POST', url)
//     ..headers.addAll(multipartHeaders)
//     ..files.add(await http.MultipartFile.fromPath('image', imagePath));
//
//   final streamed = await request.send().timeout(timeout);
//   final response = await http.Response.fromStream(streamed);
//
//   print('📥 UPLOAD PROFILE IMAGE STATUS: ${response.statusCode}');
//   print('📥 UPLOAD PROFILE IMAGE BODY: ${response.body}');
//
//   if (response.statusCode == 200 || response.statusCode == 201) {
//     final data = jsonDecode(response.body);
//     // Adapt the key names to match your backend response
//     return ProfileImage.fromJson(data['profileImage'] ?? data);
//   } else {
//     final data = jsonDecode(response.body);
//     throw ApiException(data['message'] ?? 'Failed to upload profile image');
//   }
// }

// ─── Paste the actual runnable code below (no comment markers): ───────────

// import 'dart:io'; // ADD THIS IMPORT AT THE TOP OF api_service.dart

// Add these imports at the top of api_service.dart too:
// import '../../models/profile_image.dart';
// import '../../models/review.dart';

// ══════════════════════════════════════════════════════════════
// COPY EVERYTHING BELOW INTO api_service.dart BEFORE THE LAST }
// ══════════════════════════════════════════════════════════════

/*

// ================= UPLOAD PROFILE IMAGE =================
  static Future<ProfileImage> uploadProfileImage(
      String userId, String imagePath) async {
    final url = Uri.parse('$baseUrl/User/$userId/profile-image');
    final hdrs = await authHeaders();

    print('📤 UPLOAD PROFILE IMAGE: userId=$userId path=$imagePath');

    final multipartHeaders = Map<String, String>.from(hdrs)
      ..remove('Content-Type');

    final request = http.MultipartRequest('POST', url)
      ..headers.addAll(multipartHeaders)
      ..files.add(await http.MultipartFile.fromPath('image', imagePath));

    final streamed = await request.send().timeout(timeout);
    final response = await http.Response.fromStream(streamed);

    print('📥 UPLOAD PROFILE IMAGE STATUS: ${response.statusCode}');
    print('📥 UPLOAD PROFILE IMAGE BODY: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return ProfileImage.fromJson(data['profileImage'] ?? data);
    } else {
      final data = jsonDecode(response.body);
      throw ApiException(data['message'] ?? 'Failed to upload profile image');
    }
  }

// ================= GET PROFILE IMAGE =================
  static Future<ProfileImage?> getProfileImage(String userId) async {
    final url = Uri.parse('$baseUrl/User/$userId/profile-image');

    print('🖼️ GET PROFILE IMAGE: userId=$userId');

    final response = await http
        .get(url, headers: await authHeaders())
        .timeout(timeout);

    print('📥 GET PROFILE IMAGE STATUS: ${response.statusCode}');
    print('📥 GET PROFILE IMAGE BODY: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return ProfileImage.fromJson(data['profileImage'] ?? data);
    } else if (response.statusCode == 404) {
      return null; // No profile image set yet
    } else {
      final data = jsonDecode(response.body);
      throw ApiException(data['message'] ?? 'Failed to get profile image');
    }
  }

// ================= DELETE PROFILE IMAGE =================
  static Future<void> deleteProfileImage(String userId) async {
    final url = Uri.parse('$baseUrl/User/$userId/profile-image');

    print('🗑️ DELETE PROFILE IMAGE: userId=$userId');

    final response = await http
        .delete(url, headers: await authHeaders())
        .timeout(timeout);

    print('📥 DELETE PROFILE IMAGE STATUS: ${response.statusCode}');

    if (response.statusCode != 200 && response.statusCode != 204) {
      final data = jsonDecode(response.body);
      throw ApiException(data['message'] ?? 'Failed to delete profile image');
    }
  }

// ================= ADD REVIEW =================
  static Future<Review> addReview(
      String bookId, int rating, String comment) async {
    final url = Uri.parse('$baseUrl/Books/$bookId/reviews');

    print('➕ ADD REVIEW: bookId=$bookId rating=$rating');

    final response = await http
        .post(
          url,
          headers: await authHeaders(),
          body: jsonEncode({'rating': rating, 'comment': comment}),
        )
        .timeout(timeout);

    print('📥 ADD REVIEW STATUS: ${response.statusCode}');
    print('📥 ADD REVIEW BODY: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Review.fromJson(data['review'] ?? data);
    } else {
      final data = jsonDecode(response.body);
      throw ApiException(data['message'] ?? 'Failed to add review');
    }
  }

// ================= GET BOOK REVIEWS =================
  static Future<List<Review>> getBookReviews(String bookId) async {
    final url = Uri.parse('$baseUrl/Books/$bookId/reviews');

    print('📋 GET BOOK REVIEWS: bookId=$bookId');

    final response = await http
        .get(url, headers: await authHeaders())
        .timeout(timeout);

    print('📥 GET REVIEWS STATUS: ${response.statusCode}');
    print('📥 GET REVIEWS BODY: ${response.body}');

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      List list;
      if (decoded is List) {
        list = decoded;
      } else {
        list = decoded['reviews'] ?? [];
      }
      return list.map((e) => Review.fromJson(e)).toList();
    } else {
      throw ApiException('Failed to load reviews (${response.statusCode})');
    }
  }

// ================= UPDATE REVIEW =================
  static Future<Review> updateReview(
      String reviewId, int rating, String comment) async {
    final url = Uri.parse('$baseUrl/Reviews/$reviewId');

    print('✏️ UPDATE REVIEW: reviewId=$reviewId rating=$rating');

    final response = await http
        .put(
          url,
          headers: await authHeaders(),
          body: jsonEncode({'rating': rating, 'comment': comment}),
        )
        .timeout(timeout);

    print('📥 UPDATE REVIEW STATUS: ${response.statusCode}');
    print('📥 UPDATE REVIEW BODY: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Review.fromJson(data['review'] ?? data);
    } else {
      final data = jsonDecode(response.body);
      throw ApiException(data['message'] ?? 'Failed to update review');
    }
  }

// ================= DELETE REVIEW =================
  static Future<void> deleteReview(String reviewId) async {
    final url = Uri.parse('$baseUrl/Reviews/$reviewId');

    print('🗑️ DELETE REVIEW: reviewId=$reviewId');

    final response = await http
        .delete(url, headers: await authHeaders())
        .timeout(timeout);

    print('📥 DELETE REVIEW STATUS: ${response.statusCode}');

    if (response.statusCode != 200 && response.statusCode != 204) {
      final data = jsonDecode(response.body);
      throw ApiException(data['message'] ?? 'Failed to delete review');
    }
  }

// ================= GET AVERAGE RATING =================
  static Future<double> getAverageRating(String bookId) async {
    final url = Uri.parse('$baseUrl/Books/$bookId/reviews/average');

    print('⭐ GET AVG RATING: bookId=$bookId');

    final response = await http
        .get(url, headers: await authHeaders())
        .timeout(timeout);

    print('📥 GET AVG RATING STATUS: ${response.statusCode}');
    print('📥 GET AVG RATING BODY: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final avg = data['averageRating'] ?? data['average'] ?? data['rating'] ?? 0.0;
      return (avg as num).toDouble();
    } else {
      return 0.0; // Non-fatal fallback
    }
  }

*/
// ══════════════════════════════════════════════════════════════

// ──────────────────────────────────────────────────────────────
// 6. lib/features/profile/profile_tab.dart
//    a) Add import at top (after existing imports):
/*
import '../../widgets/profile_image_picker.dart';
*/
//    b) Replace lines 51-62 (the CircleAvatar block) with:
/*
              ProfileImagePicker(user: user),
*/
// ──────────────────────────────────────────────────────────────

// ──────────────────────────────────────────────────────────────
// 7. lib/widgets/book_details_sheet.dart
//    a) Add import at top (after existing imports):
/*
import '../features/review/review_screen.dart';
*/
//    b) Inside the bottom Container's SafeArea > Column,
//       AFTER the existing ElevatedButton add:
/*
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReviewScreen(book: widget.book),
                    ),
                  ),
                  icon: const Icon(Icons.rate_review_outlined),
                  label: const Text('Reviews & Ratings'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
*/
// ──────────────────────────────────────────────────────────────
