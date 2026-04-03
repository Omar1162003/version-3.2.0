// lib/core/api/api_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart'; // ✅ هذا السطر مهم جداً
import '../../models/book.dart';
import '../../models/profile_image.dart';
import '../../models/review.dart';

/// Custom exception for API errors with a user-friendly message.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String baseUrl =
      'https://graduation-project-one-xi.vercel.app/api';

  static const Duration timeout = Duration(seconds: 15);

  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

// ================= AUTH HEADERS =================
  static Future<Map<String, String>> authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token != null && token.isNotEmpty) {
      return {
        ...headers,
        "Authorization": "Bearer $token",
      };
    }

    return headers;
  }

// ================= LOGIN =================
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final url = Uri.parse('$baseUrl/User/login');

    final response = await http
        .post(
          url,
          headers: headers,
          body: jsonEncode({
            "email": email,
            "password": password,
          }),
        )
        .timeout(timeout);

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final token = data['token'];
      final user = data['user'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      return {"token": token, "user": user};
    } else {
      throw Exception(data['message'] ?? 'Login failed');
    }
  }

// ================= REGISTER =================
  static Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final url = Uri.parse('$baseUrl/User/register');

    final response = await http
        .post(
          url,
          headers: headers,
          body: jsonEncode({
            "Name": name,
            "Email": email,
            "password": password,
          }),
        )
        .timeout(timeout);

    final data = jsonDecode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final token = data['token'];
      final user = data['user'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      return {"token": token, "user": user};
    } else {
      throw Exception(data['message'] ?? 'Registration failed');
    }
  }

// ================= GET BOOKS =================
  static Future<List<Book>> getBooks() async {
    final url = Uri.parse('$baseUrl/Books');

    final response =
        await http.get(url, headers: await authHeaders()).timeout(timeout);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      List list;

      if (decoded is List) {
        list = decoded;
      } else {
        list = decoded['books'] ?? [];
      }

      return list.map((e) => Book.fromJson(e)).toList();
    } else {
      throw ApiException("Failed to load books (${response.statusCode})");
    }
  }

// ================= CHECKOUT BOOK =================
  static Future<void> checkoutBook(String userId, String bookId) async {
    final url = Uri.parse('$baseUrl/Books/$bookId/checkout');

    final response = await http
        .post(
          url,
          headers: await authHeaders(),
          body: jsonEncode({"userId": userId}),
        )
        .timeout(timeout);

    if (response.statusCode != 200 && response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw ApiException(data['message'] ?? 'Checkout failed');
    }
  }

// ================= RETURN BOOK =================
  static Future<void> returnBook(String userId, String bookId) async {
    final url = Uri.parse('$baseUrl/Books/$bookId/return');

    final response = await http
        .post(
          url,
          headers: await authHeaders(),
          body: jsonEncode({"userId": userId}),
        )
        .timeout(timeout);

    if (response.statusCode != 200 && response.statusCode != 201) {
      final data = jsonDecode(response.body);
      throw ApiException(data['message'] ?? 'Return failed');
    }
  }

// ================= PICK IMAGE FROM GALLERY =================
  static Future<String?> pickImageFromGallery() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    return image?.path;
  }

// ================= PICK IMAGE FROM CAMERA =================
  static Future<String?> pickImageFromCamera() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    return image?.path;
  }

// ================= GET PROFILE IMAGE =================
  static Future<ProfileImage?> getProfileImage(String userId) async {
    final url = Uri.parse('$baseUrl/User/$userId/profile-image');

    final response = await http
        .get(
          url,
          headers: await authHeaders(),
        )
        .timeout(timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return ProfileImage.fromJson(data);
    } else if (response.statusCode == 404) {
      return null;
    } else {
      throw ApiException('Failed to get profile image');
    }
  }

// ================= UPLOAD PROFILE IMAGE =================
  static Future<ProfileImage> uploadProfileImage(
      String userId, String imagePath) async {
    final url = Uri.parse('$baseUrl/User/$userId/profile-image');
    final headers = await authHeaders();

    final request = http.MultipartRequest('POST', url)
      ..headers.addAll(headers)
      ..files.add(await http.MultipartFile.fromPath('image', imagePath));

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(responseBody);
      return ProfileImage.fromJson(data);
    } else {
      throw ApiException('Failed to upload profile image');
    }
  }

// ================= DELETE PROFILE IMAGE =================
  static Future<void> deleteProfileImage(String userId) async {
    final url = Uri.parse('$baseUrl/User/$userId/profile-image');

    final response = await http
        .delete(
          url,
          headers: await authHeaders(),
        )
        .timeout(timeout);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw ApiException('Failed to delete profile image');
    }
  }

// ================= GET BOOK REVIEWS =================
  static Future<List<Review>> getBookReviews(String bookId) async {
    final url = Uri.parse('$baseUrl/Books/$bookId/reviews');

    final response = await http
        .get(
          url,
          headers: await authHeaders(),
        )
        .timeout(timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List list = data is List ? data : (data['reviews'] ?? []);
      return list.map((e) => Review.fromJson(e)).toList();
    } else {
      return [];
    }
  }

// ================= GET AVERAGE RATING =================
  static Future<double> getAverageRating(String bookId) async {
    final url = Uri.parse('$baseUrl/Books/$bookId/reviews/average');

    final response = await http
        .get(
          url,
          headers: await authHeaders(),
        )
        .timeout(timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final avg = data['averageRating'] ?? data['average'] ?? 0.0;
      return (avg as num).toDouble();
    } else {
      return 0.0;
    }
  }

// ================= ADD REVIEW =================
  static Future<Review> addReview(
      String bookId, int rating, String comment) async {
    final url = Uri.parse('$baseUrl/Books/$bookId/reviews');

    final response = await http
        .post(
          url,
          headers: await authHeaders(),
          body: jsonEncode({'rating': rating, 'comment': comment}),
        )
        .timeout(timeout);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Review.fromJson(data['review'] ?? data);
    } else {
      throw ApiException('Failed to add review');
    }
  }

// ================= UPDATE REVIEW =================
  static Future<Review> updateReview(
      String reviewId, int rating, String comment) async {
    final url = Uri.parse('$baseUrl/Reviews/$reviewId');

    final response = await http
        .put(
          url,
          headers: await authHeaders(),
          body: jsonEncode({'rating': rating, 'comment': comment}),
        )
        .timeout(timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Review.fromJson(data['review'] ?? data);
    } else {
      throw ApiException('Failed to update review');
    }
  }

// ================= DELETE REVIEW =================
  static Future<void> deleteReview(String reviewId) async {
    final url = Uri.parse('$baseUrl/Reviews/$reviewId');

    final response = await http
        .delete(
          url,
          headers: await authHeaders(),
        )
        .timeout(timeout);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw ApiException('Failed to delete review');
    }
  }
}
