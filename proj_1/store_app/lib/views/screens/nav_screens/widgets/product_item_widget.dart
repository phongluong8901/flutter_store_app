import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:store_app/provider/favorite_provider.dart';
import 'package:store_app/views/screens/nav_screens/widgets/inner_screens/product_detail_screen.dart';

class ProductItemWidget extends ConsumerWidget {
  final dynamic productData;
  const ProductItemWidget({required this.productData, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latoStyle = GoogleFonts.lato;
    final favoriteItems = ref.watch(favoriteProvider);

    // 2. Dùng ref.read chỉ cho notifier (để gọi hàm)
    final _favoriteProvider = ref.read(favoriteProvider.notifier);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return ProductDetailScreen(productData: productData);
            },
          ),
        );
      },
      child: Container(
        width: 146,
        height: 245,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0f040828),
              spreadRadius: 0,
              offset: Offset(0, 18),
              blurRadius: 30,
            ),
          ],
        ),
        child: Stack(
          children: [
            // 1. CONTAINER CHỨA ẢNH (Đã căn giữa)
            Positioned(
              left: 9,
              top: 9,
              child: Container(
                width: 128,
                height: 108,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5C3),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Opacity(
                      opacity: 0.5,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF44F),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    CachedNetworkImage(
                      imageUrl: productData['productImage'][0],
                      width: 90,
                      height: 90,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
            ),

            // 2. CÁC THÔNG TIN TEXT
            Positioned(
              left: 7,
              top: 130,
              child: Text(
                productData['productName'] ?? 'No Name',
                style: latoStyle(
                  color: const Color(0xFF1E3354),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
            ),
            Positioned(
              left: 8,
              top: 155,
              child: Builder(
                builder: (context) {
                  // 1. CHUYỂN ĐỔI ĐÚNG CÁCH:
                  // Kiểm tra nếu là DocumentSnapshot thì gọi .data(), nếu đã là Map thì dùng luôn
                  final data = (productData is Map)
                      ? (productData as Map<String, dynamic>)
                      : (productData.data() as Map<String, dynamic>);

                  // 2. Kiểm tra key và lấy giá trị an toàn
                  final rawRating = data.containsKey('ratingAverage')
                      ? data['ratingAverage']
                      : 0.0;
                  final ratingValue = (rawRating ?? 0.0).toDouble();

                  // 3. Nếu không có đánh giá thì ẩn
                  if (ratingValue <= 0) return const SizedBox.shrink();

                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        ratingValue.toStringAsFixed(1),
                        style: latoStyle(
                          color: const Color(0xFF788E9D),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Positioned(
              left: 56,
              top: 155,
              child: Text(
                '500+ sold',
                style: latoStyle(color: const Color(0xFF788E9D), fontSize: 12),
              ),
            ),
            Positioned(
              left: 7,
              top: 177,
              child: Text(
                productData['category'] ?? 'No Category',
                style: latoStyle(
                  color: const Color(0xFF7F8E9D),
                  fontSize: 12,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            Positioned(
              left: 7,
              top: 207,
              child: Text(
                '\$${productData['discount'] ?? 0}',
                style: latoStyle(
                  color: const Color(0xFF1E3354),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            Positioned(
              left: 51,
              top: 210,
              child: Text(
                "\$${productData['productPrice'] ?? 0}",
                style: latoStyle(
                  color: Colors.grey,
                  fontSize: 16,
                  letterSpacing: 0.3,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ),

            Positioned(
              left: 104,
              top: 15,
              child: Container(
                width: 27,
                height: 27,
                decoration: BoxDecoration(
                  color: Color(0xFFFA634D),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x33FF2000),
                      spreadRadius: 0,
                      offset: Offset(0, 7),
                      blurRadius: 15,
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              right: 8,
              top: 8,
              child: IconButton(
                onPressed: () {
                  final id = productData['productId'];
                  final productName = productData['productName'];
                  final isFavorite = favoriteItems.containsKey(id);

                  if (isFavorite) {
                    _favoriteProvider.removeItem(id);
                  } else {
                    _favoriteProvider.addProductToFavorite(
                      productName: productName,
                      productId: id,
                      imageUrl: productData['productImage'],
                      productPrice: productData['productPrice'],
                    );
                  }

                  // Cập nhật thông báo cho phù hợp với hành động
                  ScaffoldMessenger.of(
                    context,
                  ).hideCurrentSnackBar(); // Đóng snackbar cũ nếu có
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      margin: const EdgeInsets.all(15),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(
                        seconds: 1,
                      ), // Giảm thời gian hiện để tránh làm phiền
                      content: Text(
                        isFavorite
                            ? '$productName add to Favorite'
                            : '$productName remove from Favorite',
                      ),
                    ),
                  );
                },
                icon:
                    _favoriteProvider.getFavoriteItem.containsKey(
                      productData['productId'],
                    )
                    ? Icon(Icons.favorite)
                    : Icon(Icons.favorite_border),
                color: Colors.white,
                iconSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
