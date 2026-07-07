import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class BannerListWidget extends StatelessWidget {
  // 1. Đổi collection thành 'banners'
  final Stream<QuerySnapshot> _bannersStream = FirebaseFirestore.instance
      .collection('banners')
      .snapshots();

  BannerListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _bannersStream,
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.hasError) {
          return const Text('Something went wrong');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        return GridView.builder(
          shrinkWrap: true,
          itemCount: snapshot.data!.docs.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            final bannerData = snapshot.data!.docs[index];

            return Column(
              children: [
                // 2. Đổi field thành 'image'
                Image.network(
                  bannerData['image'],
                  height: 100,
                  width: 100,
                  fit: BoxFit.cover, // Thêm fit để ảnh hiển thị đẹp hơn
                ),
                // 3. Đã xóa phần hiển thị Text tên vì banner thường không cần
              ],
            );
          },
        );
      },
    );
  }
}
