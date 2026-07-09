import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';

class OrderDetailScreen extends StatefulWidget {
  final dynamic orderData;

  const OrderDetailScreen({super.key, required this.orderData});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final TextEditingController _reviewController = TextEditingController();
  double rating = 0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  // --- HÀM TÁCH LOGIC XỬ LÝ ĐÁNH GIÁ ---
  Future<void> _submitReview({
    required bool isEditing,
    required String productId,
    String? docId,
    double? oldRating,
  }) async {
    final db = FirebaseFirestore.instance;
    final productRef = db.collection('products').doc(productId);
    final reviewRef = isEditing && docId != null
        ? db.collection('productReviews').doc(docId)
        : db.collection('productReviews').doc();

    await db.runTransaction((transaction) async {
      DocumentSnapshot productSnap = await transaction.get(productRef);
      if (!productSnap.exists) throw Exception("Sản phẩm không tồn tại");

      Map<String, dynamic> data = productSnap.data() as Map<String, dynamic>;
      double currentAvg = (data['ratingAverage'] ?? 0.0).toDouble();
      int currentCount = (data['ratingCount'] ?? 0).toInt();

      double newAvg;
      int newCount;

      if (isEditing) {
        newCount = currentCount;
        newAvg =
            ((currentAvg * currentCount) - (oldRating ?? 0.0) + rating) /
            (newCount > 0 ? newCount : 1);
        transaction.update(reviewRef, {
          'rating': rating,
          'review': _reviewController.text,
          'timeStamp': FieldValue.serverTimestamp(),
        });
      } else {
        newCount = currentCount + 1;
        newAvg = ((currentAvg * currentCount) + rating) / newCount;
        transaction.set(reviewRef, {
          'productId': productId,
          'fullName': widget.orderData['fullName'],
          'buyerId': FirebaseAuth.instance.currentUser!.uid,
          'rating': rating,
          'review': _reviewController.text,
          'timeStamp': FieldValue.serverTimestamp(),
        });
      }

      transaction.update(productRef, {
        'ratingAverage': newAvg,
        'ratingCount': newCount,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDelivered = widget.orderData['delivered'] ?? false;
    bool isProcessing = widget.orderData['processing'] ?? false;
    Color statusColor = isDelivered
        ? const Color(0xFF27AE60)
        : (isProcessing ? Colors.orange : Colors.redAccent);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: Text(
          'Order Details',
          style: GoogleFonts.lato(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  widget.orderData['productImage'],
                  fit: BoxFit.contain,
                  errorBuilder: (c, e, s) => const Icon(
                    Icons.image_not_supported,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildCard(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.orderData['productName'] ?? 'Product',
                        style: GoogleFonts.lato(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isDelivered
                            ? 'Delivered'
                            : (isProcessing ? 'Processing' : 'Cancelled'),
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildInfoRow(
                  Icons.category,
                  'Category',
                  widget.orderData['category'] ?? 'N/A',
                ),
                _buildInfoRow(
                  Icons.attach_money,
                  'Price',
                  '\$${(widget.orderData['price'] ?? 0.0).toStringAsFixed(2)}',
                ),
                _buildInfoRow(
                  Icons.shopping_bag,
                  'Quantity',
                  '${widget.orderData['quantity'] ?? 1}',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCard(
              children: [
                Row(
                  children: [
                    const Icon(Icons.local_shipping, color: Color(0xFF1532E7)),
                    const SizedBox(width: 8),
                    Text(
                      "Shipping Address",
                      style: GoogleFonts.lato(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Text(
                  widget.orderData['address'] ?? "No address provided.",
                  style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (isDelivered)
              FutureBuilder<QuerySnapshot>(
                future: FirebaseFirestore.instance
                    .collection('productReviews')
                    .where(
                      'productId',
                      isEqualTo: widget.orderData['productId'],
                    )
                    .where(
                      'buyerId',
                      isEqualTo: FirebaseAuth.instance.currentUser!.uid,
                    )
                    .get(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return const CircularProgressIndicator();
                  bool hasReviewed =
                      snapshot.hasData && snapshot.data!.docs.isNotEmpty;
                  return ElevatedButton(
                    onPressed: () {
                      if (hasReviewed) {
                        var doc = snapshot.data!.docs.first;
                        _showReviewDialog(
                          context,
                          isEditing: true,
                          data: doc.data() as Map<String, dynamic>,
                          docId: doc.id,
                        );
                      } else {
                        _showReviewDialog(context, isEditing: false);
                      }
                    },
                    child: Text(hasReviewed ? 'Edit Review' : 'Leave a Review'),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showReviewDialog(
    BuildContext context, {
    required bool isEditing,
    Map<String, dynamic>? data,
    String? docId,
  }) {
    if (isEditing && data != null) {
      rating = data['rating']?.toDouble() ?? 0.0;
      _reviewController.text = data['review'] ?? '';
    } else {
      rating = 0;
      _reviewController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Edit Your Review' : 'Leave a Review'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RatingBar.builder(
                    initialRating: rating,
                    minRating: 1,
                    itemSize: 30,
                    itemCount: 5,
                    itemBuilder: (context, _) =>
                        const Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (value) =>
                        setDialogState(() => rating = value),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _reviewController,
                    decoration: const InputDecoration(labelText: 'Review'),
                    maxLines: 3,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          setDialogState(() => _isSubmitting = true);
                          try {
                            await _submitReview(
                              isEditing: isEditing,
                              productId: widget.orderData['productId'],
                              docId: docId,
                              oldRating: data?['rating']?.toDouble(),
                            );
                            if (mounted) {
                              Navigator.pop(context);
                              setState(() {});
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Success!')),
                              );
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          } finally {
                            if (mounted)
                              setDialogState(() => _isSubmitting = false);
                          }
                        },
                  child: _isSubmitting
                      ? const CircularProgressIndicator()
                      : Text(isEditing ? 'Update' : 'Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.grey)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
