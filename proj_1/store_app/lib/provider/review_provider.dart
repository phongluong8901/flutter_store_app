import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> submitReview({
    required String productId,
    required String buyerId,
    required String fullName,
    required double newRating,
    required String reviewText,
    required bool isEditing,
    String? docId,
    double? oldRating,
  }) async {
    state = true; // Bật loading
    final firestore = FirebaseFirestore.instance;

    try {
      await firestore.runTransaction((transaction) async {
        final productRef = firestore.collection('products').doc(productId);
        final reviewRef = firestore.collection('productReviews');

        DocumentSnapshot doc = await transaction.get(productRef);

        // 1. Kiểm tra sự tồn tại của document và lấy dữ liệu an toàn
        Map<String, dynamic> data = (doc.exists && doc.data() != null)
            ? doc.data() as Map<String, dynamic>
            : {};

        // 2. Sử dụng .containsKey hoặc toán tử ?? để tránh lỗi "field does not exist"
        double currentAvg = (data['average_rating'] ?? 0.0).toDouble();
        int currentCount = (data['rating_count'] ?? 0).toInt();

        double nextAvg;
        int nextCount;

        if (isEditing && docId != null && oldRating != null) {
          nextCount = currentCount > 0 ? currentCount : 1;
          // Tính toán lại trung bình khi sửa
          nextAvg =
              ((currentAvg * currentCount) - oldRating + newRating) / nextCount;

          transaction.update(reviewRef.doc(docId), {
            'rating': newRating,
            'review': reviewText,
            'timeStamp': FieldValue.serverTimestamp(),
          });
        } else {
          // Tính toán khi tạo mới
          nextCount = currentCount + 1;
          nextAvg = ((currentAvg * currentCount) + newRating) / nextCount;

          transaction.set(reviewRef.doc(), {
            'productId': productId,
            'buyerId': buyerId,
            'fullName': fullName,
            'rating': newRating,
            'review': reviewText,
            'timeStamp': FieldValue.serverTimestamp(),
          });
        }

        // 3. Cập nhật vào document sản phẩm
        transaction.update(productRef, {
          'average_rating': double.parse(nextAvg.toStringAsFixed(1)),
          'rating_count': nextCount,
        });
      });
    } catch (e) {
      // Có thể log lỗi hoặc rethrow để UI bắt được
      rethrow;
    } finally {
      state = false; // Tắt loading
    }
  }
}

final reviewProvider = NotifierProvider<ReviewNotifier, bool>(
  () => ReviewNotifier(),
);
