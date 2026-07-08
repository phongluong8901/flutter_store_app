import 'package:flutter_riverpod/legacy.dart';
import 'package:store_app/models/cart_models.dart';

final cartProvider =
    StateNotifierProvider<CartNotifier, Map<String, CartModel>>((ref) {
      return CartNotifier();
    });

class CartNotifier extends StateNotifier<Map<String, CartModel>> {
  CartNotifier() : super({});

  void addProductToCart({
    required final String productName,
    required final int productPrice,
    required final String categoryName,
    required final List imageUrl,
    required final int quantity,
    required final int instock,
    required final String productId,
    required final String productSize,
    required final int discount,
    required final String description,
  }) {
    if (state.containsKey(productId)) {
      state = {
        ...state,
        productId: CartModel(
          productName: state[productId]!.productName,
          productPrice: state[productId]!.productPrice,
          categoryName: state[productId]!.categoryName,
          imageUrl: state[productId]!.imageUrl,
          quantity: state[productId]!.quantity + 1,
          instock: state[productId]!.instock,
          productId: state[productId]!.productId,
          productSize: state[productId]!.productSize,
          discount: state[productId]!.discount,
          description: state[productId]!.description,
        ),
      };
    } else {
      state = {
        ...state,
        productId: CartModel(
          productName: productName,
          productPrice: productPrice,
          categoryName: categoryName,
          imageUrl: imageUrl,
          quantity: quantity,
          instock: instock,
          productId: productId,
          productSize: productSize,
          discount: discount,
          description: description,
        ),
      };
    }
  }

  //function to remove item from cart
  void removeItem(String productId) {
    state.remove(productId);
    //notifi listerner that the satet has changed
    state = {...state};
  }

  //fuction to increase cart item
  void incrementItem(String productId) {
    if (state.containsKey(productId)) {
      state[productId]!.quantity++;
    }
    //notify listener that the state has changed
    state = {...state};
  }

  //function to decrement
  void decrementItem(String productId) {
    if (state.containsKey(productId)) {
      state[productId]!.quantity--;
    }
    //notify listener that the state has changed
    state = {...state};
  }

  double calculateTotalAmount() {
    double totalAmount = 0.0;
    state.forEach((productId, cartItem) {
      totalAmount += cartItem.quantity * cartItem.discount;
    });

    return totalAmount;
  }

  void clearCart() {
    state = {}; // Hoặc logic xóa state của bạn
  }

  Map<String, CartModel> get getCartItem => state;
}

// 2. CartNotifier (Người quản lý giỏ hàng)
// Đây là nơi chứa logic (nghiệp vụ). Nó sử dụng Riverpod để quản lý trạng thái (state) của giỏ hàng.

// Logic của addProductToCart:
// state: Là một Map<String, CartModel>. Tại sao dùng Map? Vì nó giúp tìm kiếm sản phẩm cực nhanh bằng productId (Key).

// if (state.containsKey(productId)):

// Người quản lý kiểm tra: "Sản phẩm này đã có trong giỏ chưa?".

// Nếu Có: Hiện tại đoạn code của bạn đang chép lại y nguyên dữ liệu cũ. Lỗi logic ở đây: Thông thường bạn cần tăng quantity (số lượng) lên +1 thay vì giữ nguyên.

// else:

// Nếu Chưa có: Người quản lý tạo ra một đối tượng CartModel mới và đưa nó vào state.

// ...state: Đây là toán tử Spread, nó giúp giữ lại tất cả các sản phẩm đã có trước đó trong giỏ hàng và thêm sản phẩm mới vào danh sách.

//---
// Nếu bạn không sử dụng ...state (toán tử spread), bạn sẽ làm mất toàn bộ các sản phẩm đã có trong giỏ hàng trước đó.

//---
// Trong lập trình giỏ hàng, việc cộng +1 ở dòng quantity: state[productId]!.quantity + 1 đóng vai trò cực kỳ quan trọng để cập nhật số lượng sản phẩm.

// Hãy tưởng tượng hành động "Thêm vào giỏ hàng" (Add to Cart) có hai tình huống khác nhau dựa trên việc sản phẩm đã có trong giỏ hay chưa:

// 1. Tình huống: Sản phẩm chưa có trong giỏ
// Khi bạn thêm một sản phẩm hoàn toàn mới vào giỏ, ta khởi tạo số lượng (quantity) là 1 (hoặc số lượng người dùng chọn). Lúc này dữ liệu là một "bản ghi" hoàn toàn mới trong Map.

// 2. Tình huống: Sản phẩm ĐÃ CÓ trong giỏ (Tại sao lại +1?)
// Nếu người dùng nhấn nút "Add to Cart" một lần nữa cho cùng một sản phẩm (cùng productId), logic của chúng ta cần thực hiện hành động "Tăng số lượng" thay vì tạo ra một sản phẩm trùng lặp.

// state[productId]: Truy cập vào đối tượng sản phẩm hiện tại đang nằm trong giỏ.

// !.quantity: Lấy ra con số số lượng hiện tại (ví dụ: đang có 2 cái).

// + 1: Cộng thêm 1 vào con số đó (trở thành 3 cái).

// Nếu không có +1 thì sao?
// Nếu bạn bỏ qua việc cộng +1 (hoặc để nguyên như code cũ của bạn là gán lại y hệt giá trị cũ), thì dù người dùng có nhấn "Thêm vào giỏ" 10 lần đi nữa, số lượng sản phẩm trong giỏ vẫn chỉ dừng lại ở mức 1.
