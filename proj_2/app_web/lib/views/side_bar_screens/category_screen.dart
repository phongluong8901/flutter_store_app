import 'dart:typed_data';
import 'package:app_web/views/side_bar_screens/widgets/category_list_wdiget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class CategoryScreen extends StatefulWidget {
  static const String id = 'category-screen';
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _categoryController = TextEditingController();

  Uint8List? _image;
  String? fileName;

  // --- LOGIC TÁCH RIÊNG ---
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
        "folder": "Home/store_app/categories",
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

  Future<bool> uploadCategoryToFirestore(String name, String imageUrl) async {
    try {
      await FirebaseFirestore.instance.collection('categories').add({
        'categoryName': name.trim(),
        'categoryImage': imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint("Lỗi Firestore: $e");
      return false;
    }
  }

  // --- UI ---
  Future<void> pickImage() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );
    if (result != null) {
      setState(() {
        _image = result.files.first.bytes;
        fileName = result.files.first.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          const Text(
            'Categories',
            style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
          ),
          const Divider(color: Colors.grey),
          Row(
            children: [
              Column(
                children: [
                  Container(
                    height: 140,
                    width: 150,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade500,
                      border: Border.all(color: Colors.grey.shade800),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _image != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(_image!, fit: BoxFit.cover),
                          )
                        : const Center(child: Text('Upload Image')),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ElevatedButton(
                      onPressed: pickImage,
                      child: const Text('Select Image'),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 30),
              SizedBox(
                width: 150,
                child: TextFormField(
                  controller: _categoryController,
                  validator: (value) => value!.isEmpty ? 'Enter name' : null,
                  decoration: const InputDecoration(labelText: 'Category Name'),
                ),
              ),
              const SizedBox(width: 30),
              TextButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate() && _image != null) {
                    EasyLoading.show(
                      status: 'Uploading...',
                    ); // Bật loading của EasyLoading

                    String safeName =
                        fileName?.replaceAll(RegExp(r'[^a-zA-Z0-9.]'), '_') ??
                        'img.jpg';
                    String? imageUrl = await uploadImageToCloudinary(
                      _image!,
                      safeName,
                    );

                    if (imageUrl != null) {
                      bool isSaved = await uploadCategoryToFirestore(
                        _categoryController.text,
                        imageUrl,
                      );
                      EasyLoading.dismiss(); // Tắt loading

                      if (isSaved) {
                        _categoryController.clear();
                        setState(() {
                          _image = null;
                          fileName = null;
                        });
                        EasyLoading.showSuccess('Đã lưu thành công!');
                      } else {
                        EasyLoading.showError('Lỗi Firestore!');
                      }
                    } else {
                      EasyLoading.dismiss();
                      EasyLoading.showError('Lỗi upload ảnh!');
                    }
                  } else if (_image == null) {
                    EasyLoading.showInfo('Vui lòng chọn ảnh!');
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
          CategoryListWdiget(),
        ],
      ),
    );
  }
}
