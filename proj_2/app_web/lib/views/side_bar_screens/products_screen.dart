import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

class ProductsScreen extends StatefulWidget {
  static const String id = 'products-screen';
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _sizeController = TextEditingController();
  final List<String> _categoryList = [];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  String? selectedCategory;

  // we will uploading the values stored in this variables to the cloud firestore
  final List<Uint8List> _images = [];
  final List<String> _sizeList = [];
  String? productName;
  double? productPrice;
  late num discount;
  late num quantity;
  String? description;

  @override
  void initState() {
    super.initState();
    _getCategories();
    // Lắng nghe sự thay đổi của text để rebuild UI ngay lập tức
    _sizeController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _sizeController.dispose();
    super.dispose();
  }

  Future<void> chooseImage() async {
    final FilePickerResult? pickedImages = await FilePicker.pickFiles(
      allowMultiple: true,
      type: FileType.image,
      withData: true,
    );

    if (pickedImages != null) {
      setState(() {
        for (var file in pickedImages.files) {
          if (file.bytes != null) {
            _images.add(file.bytes!);
          }
        }
      });
    }
  }

  Future<void> _getCategories() async {
    QuerySnapshot querySnapshot = await _firestore
        .collection('categories')
        .get();
    for (var doc in querySnapshot.docs) {
      if (mounted) {
        setState(() {
          _categoryList.add(doc['categoryName']);
        });
      }
    }
  }

  // 1. Hàm upload từng ảnh lên Cloudinary
  Future<String?> uploadImageToCloudinary(
    Uint8List imageBytes,
    String name,
  ) async {
    const String cloudName = "detbxbjxd";
    const String uploadPreset = "store_upload";

    try {
      Dio dio = Dio();
      FormData formData = FormData.fromMap({
        "file": MultipartFile.fromBytes(imageBytes, filename: name),
        "upload_preset": uploadPreset,
        "folder": "Home/store_app/products", // Chỉnh folder thành products
      });

      const String url =
          "https://api.cloudinary.com/v1_1/$cloudName/image/upload";
      Response response = await dio.post(url, data: formData);

      if (response.statusCode == 200) {
        return response.data['secure_url'];
      }
    } catch (e) {
      debugPrint("Lỗi Cloudinary: $e");
    }
    return null;
  }

  // 2. Hàm chính để upload toàn bộ dữ liệu
  Future<void> uploadData() async {
    // 1. Validate form cơ bản
    if (!_formKey.currentState!.validate()) return;

    // 2. Validate dữ liệu phụ thuộc
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng chọn ít nhất một ảnh")),
      );
      return;
    }
    if (selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Vui lòng chọn danh mục")));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      List<String> imageUrls = [];

      // Duyệt qua danh sách ảnh và upload
      for (int i = 0; i < _images.length; i++) {
        String? url = await uploadImageToCloudinary(
          _images[i],
          'product_image_$i',
        );
        if (url != null) {
          imageUrls.add(url);
        }
      }

      // Kiểm tra xem có lấy được đủ link ảnh không
      if (imageUrls.isNotEmpty && imageUrls.length == _images.length) {
        final productId = const Uuid().v4();
        await FirebaseFirestore.instance
            .collection('products')
            .doc(productId)
            .set({
              'productId': productId,
              'productName': productName,
              'productPrice': productPrice,
              'productSize': _sizeList,
              'category': selectedCategory,
              'description': description,
              'discount': discount,
              'quantity': quantity,
              'productImage': imageUrls,
              'createdAt': FieldValue.serverTimestamp(),
            });

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Upload thành công!')));
          clearFields();
        }
      } else {
        throw Exception("Không thể upload một hoặc nhiều ảnh.");
      }
    } catch (e) {
      debugPrint("Lỗi upload: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text(
                'Product Information',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              TextFormField(
                onChanged: (value) {
                  productName = value;
                },
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'enter product name';
                  } else {
                    return null;
                  }
                },
                decoration: _inputDecoration('Enter Product Name'),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Flexible(
                    child: TextFormField(
                      onChanged: (value) {
                        productPrice = double.tryParse(value) ?? 0.0;
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'enter price name';
                        } else {
                          return null;
                        }
                      },
                      decoration: _inputDecoration('Enter Price'),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Flexible(child: builDropDowField()),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                onChanged: (value) {
                  quantity = double.tryParse(value) ?? 0.0;
                },
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'enter quantity name';
                  } else {
                    return null;
                  }
                },
                decoration: _inputDecoration('Quantity'),
              ),

              const SizedBox(height: 20),
              TextFormField(
                onChanged: (value) {
                  quantity = double.tryParse(value) ?? 0.0;
                },
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'enter price name';
                  } else {
                    return null;
                  }
                },
                decoration: _inputDecoration('Discount Price'),
              ),
              const SizedBox(height: 20),
              TextFormField(
                onChanged: (value) {
                  description = value;
                },
                maxLength: 800,
                maxLines: 4,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'enter description name';
                  } else {
                    return null;
                  }
                },
                decoration: _inputDecoration('Enter Discription'),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Flexible(
                    child: SizedBox(
                      width: 200,
                      child: TextFormField(
                        controller: _sizeController,
                        decoration: _inputDecoration('Add Size'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Nút chỉ sáng lên khi có chữ
                  ElevatedButton(
                    onPressed: _sizeController.text.isEmpty
                        ? null
                        : () {
                            setState(() {
                              _sizeList.add(_sizeController.text);
                              _sizeController.clear();
                            });
                          },
                    child: const Text('Add'),
                  ),
                ],
              ),
              if (_sizeList.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _sizeList.length,
                      itemBuilder: (context, index) {
                        return InkWell(
                          onTap: () {
                            setState(() {
                              _sizeList.removeAt(index);
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue.shade900,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                _sizeList[index],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              GridView.builder(
                itemCount: _images.length + 1,
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  return index == 0
                      ? Center(
                          child: IconButton(
                            onPressed: chooseImage,
                            icon: const Icon(Icons.add),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                          ),
                          child: Image.memory(
                            _images[index - 1],
                            fit: BoxFit.cover,
                          ),
                        );
                },
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: _isLoading
                    ? null // Nếu đang loading thì không cho bấm
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          setState(() {
                            _isLoading = true; // Bắt đầu loading
                          });

                          await uploadData(); // Gọi hàm upload đã xây dựng ở trên

                          // 2. Reset các trường sau khi upload xong
                          clearFields();

                          setState(() {
                            _isLoading = false; // Kết thúc loading
                          });

                          // Có thể thêm thông báo thành công ở đây
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Upload thành công!')),
                          );
                        } else {
                          print('bad status');
                        }
                      },
                child: Container(
                  width: MediaQuery.of(context).size.width - 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: _isLoading
                        ? Colors.grey
                        : Colors.blue, // Đổi màu khi đang loading
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Center(
                    child: _isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          ) // Hiển thị loading
                        : const Text(
                            'Upload Product',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Hàm hỗ trợ để code gọn hơn
  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey[200],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget builDropDowField() {
    return DropdownButtonFormField(
      decoration: _inputDecoration('Select category'),
      items: _categoryList.map((value) {
        return DropdownMenuItem(value: value, child: Text(value));
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedCategory = value as String?;
        });
      },
    );
  }

  void clearFields() {
    setState(() {
      _formKey.currentState!
          .reset(); // Reset trạng thái form (xóa lỗi validate)
      productName = null;
      productPrice = null;
      selectedCategory = null;
      _sizeList.clear();
      _images.clear();
      _sizeController.clear();
      // Reset các biến số khác nếu có
    });
  }
}
