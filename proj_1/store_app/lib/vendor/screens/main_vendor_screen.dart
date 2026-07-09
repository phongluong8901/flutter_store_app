import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:store_app/vendor/screens/bottomNavigationBar/earnings_screen.dart';
import 'package:store_app/vendor/screens/bottomNavigationBar/edit_product_screen.dart';
import 'package:store_app/vendor/screens/bottomNavigationBar/upload_product_screen.dart';
import 'package:store_app/vendor/screens/bottomNavigationBar/vendor_profile_screen.dart';

class MainVendorScreen extends StatefulWidget {
  const MainVendorScreen({super.key});

  @override
  State<MainVendorScreen> createState() => _MainVendorScreenState();
}

class _MainVendorScreenState extends State<MainVendorScreen> {
  int _pageIndex = 0; // Thêm biến để quản lý tab hiện tại

  List<Widget> _pages = [
    EarningsScreen(),
    UploadProductScreen(),
    EditProductScreen(),
    VendorProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _pageIndex, // Cập nhật vị trí hiện tại
        onTap: (value) {
          setState(() {
            _pageIndex = value;
          });
        },
        type: BottomNavigationBarType
            .fixed, // Quan trọng để hiển thị màu nền rõ ràng
        backgroundColor: Colors.white, // Màu nền của thanh
        selectedItemColor: Colors.purple, // Màu icon khi chọn
        unselectedItemColor: Colors.grey, // Màu icon khi không chọn
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.money_dollar),
            label: 'Earning',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.upload_circle),
            label: 'Upload',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.edit), label: 'Edit'),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person),
            label: 'Profile',
          ),
        ],
      ),
      body: _pages[_pageIndex],
    );
  }
}
