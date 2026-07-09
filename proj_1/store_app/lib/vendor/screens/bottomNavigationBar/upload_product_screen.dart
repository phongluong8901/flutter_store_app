import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

class UploadProductScreen extends StatefulWidget {
  const UploadProductScreen({super.key});

  @override
  State<UploadProductScreen> createState() => _UploadProductScreenState();
}

class _UploadProductScreenState extends State<UploadProductScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _sizeController = TextEditingController();

  List<XFile> _imageFiles = [];
  List<String> _categoryList = [];
  List<String> _sizeList = [];
  String? _selectedCategory;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    final snapshot = await _firestore.collection('categories').get();
    setState(() {
      _categoryList = snapshot.docs
          .map((doc) => doc['categoryName'] as String)
          .toList();
    });
  }

  Future<void> _chooseImage() async {
    final List<XFile> picked = await _picker.pickMultiImage();
    if (picked.isNotEmpty) setState(() => _imageFiles.addAll(picked));
  }

  Widget _buildImage(XFile file) {
    if (kIsWeb) {
      return FutureBuilder<Uint8List>(
        future: file.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.hasData)
            return Image.memory(snapshot.data!, fit: BoxFit.cover);
          return const Center(child: CircularProgressIndicator());
        },
      );
    }
    return Image.file(File(file.path), fit: BoxFit.cover);
  }

  Future<String?> _uploadToCloudinary(XFile file) async {
    const String cloudName = "detbxbjxd";
    const String uploadPreset = "store_upload";
    Dio dio = Dio();
    try {
      dynamic fileData = kIsWeb ? await file.readAsBytes() : file.path;
      FormData formData = FormData.fromMap({
        "file": kIsWeb
            ? MultipartFile.fromBytes(fileData, filename: 'img.jpg')
            : await MultipartFile.fromFile(fileData),
        "upload_preset": uploadPreset,
      });
      Response response = await dio.post(
        "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
        data: formData,
      );
      return response.data['secure_url'];
    } catch (e) {
      return null;
    }
  }

  Future<void> _uploadProduct() async {
    if (!_formKey.currentState!.validate() ||
        _imageFiles.isEmpty ||
        _selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields!")));
      return;
    }
    setState(() => _isLoading = true);
    try {
      List<String> urls = [];
      for (var f in _imageFiles) {
        String? u = await _uploadToCloudinary(f);
        if (u != null) urls.add(u);
      }

      // GHI VÀO FIRESTORE ĐÚNG CẤU TRÚC BẠN YÊU CẦU
      String pid = const Uuid().v4();
      await _firestore.collection('products').doc(pid).set({
        'productId': pid,
        'productName': _nameController.text,
        'productPrice': int.parse(_priceController.text),
        'discount': int.parse(_discountController.text),
        'quantity': int.parse(_qtyController.text),
        'productSize': _sizeList, // Array
        'description': _descController.text,
        'category': _selectedCategory,
        'productImage': urls, // Array
        'createdAt': FieldValue.serverTimestamp(),
      });

      _formKey.currentState!.reset();
      setState(() {
        _imageFiles = [];
        _sizeList = [];
        _selectedCategory = null;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Upload Success!")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(title: const Text("Product Information")),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Grid ảnh
            Container(
              height: 150,
              decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                ),
                itemCount: _imageFiles.length + 1,
                itemBuilder: (c, i) => i == 0
                    ? InkWell(
                        onTap: _chooseImage,
                        child: const Icon(Icons.add_a_photo),
                      )
                    : _buildImage(_imageFiles[i - 1]),
              ),
            ),
            const SizedBox(height: 20),
            _buildTextField(_nameController, "productName"),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    _priceController,
                    "productPrice",
                    isNumber: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: _buildDropdown()),
              ],
            ),
            const SizedBox(height: 10),
            _buildTextField(_qtyController, "quantity", isNumber: true),
            const SizedBox(height: 10),
            _buildTextField(_discountController, "discount", isNumber: true),
            const SizedBox(height: 10),
            _buildTextField(_descController, "description", maxLines: 3),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(_sizeController, "Add productSize"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_sizeController.text.isNotEmpty)
                      setState(() {
                        _sizeList.add(_sizeController.text);
                        _sizeController.clear();
                      });
                  },
                  child: const Text("Add"),
                ),
              ],
            ),
            Wrap(children: _sizeList.map((s) => Chip(label: Text(s))).toList()),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _uploadProduct,
              child: const Text("SUBMIT"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
    int maxLines = 1,
  }) => TextFormField(
    controller: controller,
    maxLines: maxLines,
    keyboardType: isNumber ? TextInputType.number : TextInputType.text,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
  );
  Widget _buildDropdown() => DropdownButtonFormField<String>(
    decoration: const InputDecoration(
      labelText: "category",
      border: OutlineInputBorder(),
    ),
    items: _categoryList
        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
        .toList(),
    onChanged: (v) => setState(() => _selectedCategory = v),
  );
}
