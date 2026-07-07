import 'dart:typed_data';
import 'package:app_web/views/side_bar_screens/widgets/banner_list_widget.dart'; // Giả sử bạn đổi tên file widget
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class UploadBannerScreen extends StatefulWidget {
  static const String id = 'banner-screen';
  const UploadBannerScreen({super.key});

  @override
  State<UploadBannerScreen> createState() => _UploadBannerScreenState();
}

class _UploadBannerScreenState extends State<UploadBannerScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  // Banner thường không có tên (Name), nhưng nếu bạn cần lưu thông tin phụ thì giữ lại
  final TextEditingController _bannerController = TextEditingController();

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
        // ĐỔI FOLDER SANG BANNERS
        "folder": "Home/store_app/banners",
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

  Future<bool> uploadBannerToFirestore(String imageUrl) async {
    try {
      // ĐỔI COLLECTION SANG 'banners'
      await FirebaseFirestore.instance.collection('banners').add({
        'image': imageUrl, // Tên field trong DB của bạn là 'image'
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
            'Banners',
            style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
          ),
          const Divider(color: Colors.grey),
          Row(
            children: [
              // Khu vực chọn ảnh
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
                        : const Center(child: Text('Upload Banner')),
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
              // Nút Save
              TextButton(
                onPressed: () async {
                  if (_image != null) {
                    EasyLoading.show(status: 'Uploading...');

                    String safeName =
                        fileName?.replaceAll(RegExp(r'[^a-zA-Z0-9.]'), '_') ??
                        'banner.jpg';
                    String? imageUrl = await uploadImageToCloudinary(
                      _image!,
                      safeName,
                    );

                    if (imageUrl != null) {
                      bool isSaved = await uploadBannerToFirestore(imageUrl);
                      EasyLoading.dismiss();

                      if (isSaved) {
                        setState(() {
                          _image = null;
                          fileName = null;
                        });
                        EasyLoading.showSuccess('Banner đã lưu!');
                      } else {
                        EasyLoading.showError('Lỗi lưu Firestore!');
                      }
                    } else {
                      EasyLoading.dismiss();
                      EasyLoading.showError('Lỗi upload ảnh!');
                    }
                  } else {
                    EasyLoading.showInfo('Vui lòng chọn ảnh!');
                  }
                },
                child: const Text('Save Banner'),
              ),
            ],
          ),
          // Bạn nhớ tạo file BannerListWidget để hiển thị danh sách mới
          BannerListWidget(),
        ],
      ),
    );
  }
}
