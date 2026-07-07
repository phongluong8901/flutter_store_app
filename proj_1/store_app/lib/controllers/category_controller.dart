import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:store_app/models/category_models.dart';

class CategoryController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  RxList<CategoryModel> categories = <CategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _fetchCategories();
  }

  void _fetchCategories() {
    _firestore.collection('categories').snapshots().listen((
      QuerySnapshot querySnapshot,
    ) {
      categories.assignAll(
        querySnapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;

          return CategoryModel(
            categoryName: data['categoryName'],
            categoryImage: data['categoryImage'],
          );
        }).toList(),
      );
    });
  }
}


// // Import thư viện Firestore để kết nối database
// import 'package:cloud_firestore/cloud_firestore.dart';
// // Import thư viện GetX để quản lý trạng thái
// import 'package:get/get.dart';
// // Import model dữ liệu của bạn
// import 'package:store_app/models/category_models.dart';

// // Khai báo Controller kế thừa từ GetxController (giúp quản lý vòng đời)
// class CategoryController extends GetxController {
  
//   // Khởi tạo instance của Firestore để truy vấn dữ liệu
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
//   // Tạo danh sách phản ứng (Observable). Khi dữ liệu trong này thay đổi, UI sẽ tự cập nhật
//   RxList<CategoryModel> categories = <CategoryModel>[].obs;

//   // Hàm này tự động chạy khi Controller được nạp vào bộ nhớ
//   @override
//   void onInit() {
//     super.onInit();
//     // Gọi hàm lấy dữ liệu ngay khi khởi tạo
//     _fetchCategories();
//   }

//   // Hàm thực hiện lấy dữ liệu từ Firebase
//   void _fetchCategories() {
//     // Lắng nghe dữ liệu thời gian thực từ collection 'categories' trên Firestore
//     _firestore.collection('categories').snapshots().listen((
//       QuerySnapshot querySnapshot,
//     ) {
//       // .assignAll dùng để thay thế toàn bộ danh sách cũ bằng danh sách mới
//       categories.assignAll(
//         // Duyệt qua từng tài liệu (doc) trong danh sách nhận được từ Firestore
//         querySnapshot.docs.map((doc) {
//           // Ép kiểu dữ liệu của doc về dạng Map để dễ truy xuất
//           final data = doc.data() as Map<String, dynamic>;

//           // Chuyển đổi dữ liệu thô từ Firestore thành đối tượng CategoryModel
//           return CategoryModel(
//             categoryName: data['categoryName'],
//             categoryImage: data['categoryImage'],
//           );
//         }).toList(), // Chuyển kết quả map thành một List
//       );
//     });
//   }
// }