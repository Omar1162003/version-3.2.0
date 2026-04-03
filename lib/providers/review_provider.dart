// lib/providers/review_provider.dart
import 'package:flutter/material.dart';
import '../core/api/api_service.dart';
import '../models/review.dart';

class ReviewProvider extends ChangeNotifier {
  List<Review> _reviews = [];
  double _averageRating = 0.0;
  bool isLoading = false;
  bool isSubmitting = false;
  String? error;

  List<Review> get reviews => List.unmodifiable(_reviews);
  double get averageRating => _averageRating;
  int get reviewCount => _reviews.length;

// ================= LOAD REVIEWS =================
  Future<void> loadReviews(String bookId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final list = await ApiService.getBookReviews(bookId);
      _reviews = list;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

// ================= LOAD AVERAGE RATING =================
  Future<void> loadAverageRating(String bookId) async {
    try {
      final avg = await ApiService.getAverageRating(bookId);
      _averageRating = avg;
      notifyListeners();
    } catch (e) {
      // Non-fatal – keep previous value
    }
  }

// ================= LOAD BOTH =================
  Future<void> loadAll(String bookId) async {
    await Future.wait([
      loadReviews(bookId),
      loadAverageRating(bookId),
    ]);
  }

// ================= ADD REVIEW =================
  Future<bool> addReview(String bookId, int rating, String comment) async {
    isSubmitting = true;
    error = null;
    notifyListeners();

    try {
      final review = await ApiService.addReview(bookId, rating, comment);
      _reviews.insert(0, review);
      _recalcAverageLocally();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

// ================= UPDATE REVIEW =================
  Future<bool> updateReview(String reviewId, int rating, String comment) async {
    isSubmitting = true;
    error = null;
    notifyListeners();

    try {
      final updated = await ApiService.updateReview(reviewId, rating, comment);
      final index = _reviews.indexWhere((r) => r.id == reviewId);
      if (index != -1) {
        _reviews[index] = updated;
      }
      _recalcAverageLocally();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

// ================= DELETE REVIEW =================
  Future<bool> deleteReview(String reviewId) async {
    isSubmitting = true;
    error = null;
    notifyListeners();

    try {
      await ApiService.deleteReview(reviewId);
      _reviews.removeWhere((r) => r.id == reviewId);
      _recalcAverageLocally();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

// ================= CLEAR =================
  void clear() {
    _reviews = [];
    _averageRating = 0.0;
    error = null;
    notifyListeners();
  }

// ================= PRIVATE HELPERS =================
  void _recalcAverageLocally() {
    if (_reviews.isEmpty) {
      _averageRating = 0.0;
      return;
    }
    final sum = _reviews.fold<int>(0, (acc, r) => acc + r.rating);
    _averageRating = sum / _reviews.length;
  }
}
