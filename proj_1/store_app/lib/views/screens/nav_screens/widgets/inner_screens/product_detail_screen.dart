import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:store_app/provider/cart_provider.dart';
import 'package:store_app/provider/favorite_provider.dart';
import 'package:store_app/views/screens/nav_screens/cart_screen.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final dynamic productData;
  const ProductDetailScreen({required this.productData, super.key});

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final _cartProvider = ref.read(cartProvider.notifier);
    // 1. Dùng ref.watch để lắng nghe thay đổi của state
    final favoriteItems = ref.watch(favoriteProvider);

    // 2. Dùng ref.read chỉ cho notifier (để gọi hàm)
    final _favoriteProvider = ref.read(favoriteProvider.notifier);

    // 1. Chuyển đổi dữ liệu sang Map an toàn
    final Map<String, dynamic> data = (widget.productData is Map)
        ? widget.productData as Map<String, dynamic>
        : (widget.productData.data() as Map<String, dynamic>);

    // Lấy giá trị an toàn, nếu không có field thì trả về 0 hoặc 0.0
    final double rating =
        (data.containsKey('ratingAverage') ? data['ratingAverage'] : 0.0)
            .toDouble();
    final int count =
        (data.containsKey('ratingCount') ? data['ratingCount'] : 0).toInt();
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Product Detail',
              textAlign: TextAlign.center,
              style: GoogleFonts.lato(
                color: const Color(0xFF363330),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Row(
              children: [
                // --- Nút Cart (Mới) ---
                IconButton(
                  onPressed: () {
                    // Chuyển hướng tới trang Giỏ hàng của bạn (ví dụ: CartScreen)
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CartScreen()),
                    );
                  },
                  icon: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () {
                    final id = widget.productData['productId'];
                    final productName = widget.productData['productName'];
                    final isFavorite = favoriteItems.containsKey(id);

                    if (isFavorite) {
                      _favoriteProvider.removeItem(id);
                    } else {
                      _favoriteProvider.addProductToFavorite(
                        productName: productName,
                        productId: id,
                        imageUrl: widget.productData['productImage'],
                        productPrice: widget.productData['productPrice'],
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
                        widget.productData['productId'],
                      )
                      ? Icon(Icons.favorite, color: Colors.red)
                      : Icon(Icons.favorite_border, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 260,
                height: 274,
                clipBehavior: Clip.hardEdge,
                decoration: const BoxDecoration(),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      child: Container(
                        width: 260,
                        height: 260,
                        decoration: BoxDecoration(
                          color: const Color(0XFFD8DDFF),
                          borderRadius: BorderRadius.circular(130),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 22,
                      top: 0,
                      child: Container(
                        width: 216,
                        height: 274,
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          color: const Color(0xFF9CA88F),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: SizedBox(
                          height: 300,
                          child: PageView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount:
                                widget.productData['productImage'].length,
                            itemBuilder: (context, index) {
                              return Image.network(
                                widget.productData['productImage'][index],
                                width: 198,
                                height: 225,
                                fit: BoxFit.cover,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.productData['productName'],
                    style: GoogleFonts.roboto(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: const Color(0xFF3C55EF),
                    ),
                  ),
                  Text(
                    "\$${widget.productData['productPrice'].toStringAsFixed(2)}",
                    style: GoogleFonts.roboto(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: const Color(0xFF3C55EF),
                    ),
                  ),
                ],
              ),
            ),
            // Thay thế đoạn hiển thị Rating cũ bằng đoạn này:
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 4.0,
              ),
              child: Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    rating.toStringAsFixed(1),
                    style: GoogleFonts.lato(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "($count reviews)",
                    style: GoogleFonts.lato(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                widget.productData['category'],
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    'Size: ',
                    style: GoogleFonts.lato(
                      color: const Color(0xFF343434),
                      fontSize: 16,
                      letterSpacing: 1.6,
                    ),
                  ),
                ),
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal, // Đã sửa: cuộn ngang
                      itemCount: widget.productData['productSize'].length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: InkWell(
                            onTap: () {},
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF126881), // Đã sửa mã màu
                                borderRadius: BorderRadius.circular(5),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: Center(
                                child: Text(
                                  widget.productData['productSize'][index],
                                  style: GoogleFonts.lato(color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About',
                    style: GoogleFonts.lato(
                      color: Color(0xFF363330),
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(widget.productData['description']),
                ],
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0), // Tạo khoảng cách với mép màn hình
        child: InkWell(
          onTap: () {
            // Xử lý sự kiện thêm vào giỏ hàng
            _cartProvider.addProductToCart(
              productName: widget.productData['productName'],
              productPrice: widget.productData['productPrice'],
              categoryName: widget.productData['category'],
              imageUrl: widget.productData['productImage'],
              quantity: 1,
              instock: widget.productData['quantity'],
              productId: widget.productData['productId'],
              productSize: '',
              discount: widget.productData['discount'],
              description: widget.productData['description'],
            );

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                margin: EdgeInsets.all(15),
                behavior: SnackBarBehavior.floating,
                content: Text(widget.productData['productName']),
              ),
            );
          },
          child: Container(
            width: double.infinity, // Tự động kéo dài theo chiều ngang
            height: 50, // Đã tăng từ 4 lên 50 để nhìn thấy nút
            decoration: BoxDecoration(
              color: const Color(0xFF3B54EE),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: Text(
                'Add To Cart',
                style: GoogleFonts.lato(
                  color: Colors.white,
                  fontSize: 16, // Tăng font size cho dễ đọc
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
