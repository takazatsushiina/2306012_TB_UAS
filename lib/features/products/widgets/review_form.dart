import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/review_provider.dart';
import 'rating_stars.dart';

class ReviewForm extends StatefulWidget {
  final String productId;
  const ReviewForm({super.key, required this.productId});
  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  int _rating = 0;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih rating terlebih dahulu')));
      return;
    }
    final provider = context.read<ReviewProvider>();
    final success = await provider.submitReview(
      productId: widget.productId,
      rating: _rating,
      comment: _commentController.text.trim().isEmpty ? null : _commentController.text.trim(),
    );
    if (mounted) {
      if (success) {
        _commentController.clear();
        setState(() => _rating = 0);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ulasan berhasil ditambahkan!'), backgroundColor: AppColors.success));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.errorMessage ?? 'Gagal mengirim ulasan'), backgroundColor: AppColors.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReviewProvider>(
      builder: (_, review, __) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Beri Ulasan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            RatingStars(rating: _rating.toDouble(), size: 32, interactive: true, onRatingChanged: (r) => setState(() => _rating = r)),
            const SizedBox(height: 12),
            TextField(
              controller: _commentController,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Tulis komentar (opsional)...'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: review.isSubmitting ? null : _submit,
                child: review.isSubmitting
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Kirim Ulasan'),
              ),
            ),
          ],
        );
      },
    );
  }
}
