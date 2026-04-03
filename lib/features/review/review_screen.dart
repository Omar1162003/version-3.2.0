// lib/features/review/review_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/review_provider.dart';
import 'rating_stars.dart';

class ReviewScreen extends StatefulWidget {
  final String bookId;
  final String bookTitle;
  final String? existingReviewId;
  final int? existingRating;
  final String? existingComment;

  const ReviewScreen({
    super.key,
    required this.bookId,
    required this.bookTitle,
    this.existingReviewId,
    this.existingRating,
    this.existingComment,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late int _rating;
  final TextEditingController _commentController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _rating = widget.existingRating ?? 0;
    if (widget.existingComment != null) {
      _commentController.text = widget.existingComment!;
    }
  }

  Future<void> _submitReview() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating')),
      );
      return;
    }

    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a comment')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final reviewProvider = Provider.of<ReviewProvider>(context, listen: false);
    bool success;

    if (widget.existingReviewId != null) {
      success = await reviewProvider.updateReview(
        widget.existingReviewId!,
        _rating,
        _commentController.text.trim(),
      );
    } else {
      success = await reviewProvider.addReview(
        widget.bookId,
        _rating,
        _commentController.text.trim(),
      );
    }

    if (mounted) {
      setState(() => _isLoading = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingReviewId != null
                  ? 'Review updated successfully'
                  : 'Review added successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(reviewProvider.error ?? 'Failed to submit review'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingReviewId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Review' : 'Write a Review'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      widget.bookTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'How would you rate this book?',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    // ✅ استخدم size وليس starSize
                    RatingStars(
                      rating: _rating,
                      size: 40, // ✅ تم التصحيح
                      onRatingChanged: (value) {
                        setState(() => _rating = value);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Review',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _commentController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: 'Write your thoughts about this book...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitReview,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(isEdit ? 'Update Review' : 'Submit Review'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
