import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderListWidget extends StatelessWidget {
  const OrderListWidget({super.key});

  Widget orderDisplayData(Widget widget, int flex) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: widget,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Stream<QuerySnapshot> ordersStream = FirebaseFirestore.instance
        .collection('users')
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: ordersStream,
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.hasError) {
          return const Text('Something went wrong');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20.0),
            child: Text('Không có dữ liệu đơn hàng'),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final orderData = snapshot.data!.docs[index];
            final data = orderData.data() as Map<String, dynamic>;

            // Lấy dữ liệu an toàn
            final image = data.containsKey('productImage')
                ? data['productImage']
                : '';
            final name = data.containsKey('fullName')
                ? data['fullName']
                : 'No Name';
            final state = data.containsKey('state') ? data['state'] : '';
            final locality = data.containsKey('locality')
                ? data['locality']
                : '';
            final isDelivered = data.containsKey('delivered')
                ? data['delivered']
                : false;

            return Row(
              children: [
                // 1. Cột Image
                orderDisplayData(
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: image.isNotEmpty
                        ? Image.network(image, fit: BoxFit.cover)
                        : const Icon(Icons.image),
                  ),
                  1,
                ),
                // 2. Cột Name
                orderDisplayData(Text(name), 3),
                // 3. Cột Address
                orderDisplayData(Text("$state $locality"), 2),
                // 4. Cột Action (Delivered)
                orderDisplayData(
                  ElevatedButton(
                    onPressed: () async {
                      await FirebaseFirestore.instance
                          .collection('orders') // Đảm bảo đúng collection
                          .doc(orderData.id) // Dùng ID document
                          .update({"delivered": true, "processing": false});
                    },
                    child: Text(isDelivered ? 'Delivered' : 'Deliver'),
                  ),
                  1,
                ),
                // 5. Cột View More (Cancel)
                orderDisplayData(
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () async {
                      await FirebaseFirestore.instance
                          .collection('orders')
                          .doc(orderData.id)
                          .update({"processing": false});
                    },
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  3,
                ),
              ],
            );
          },
        );
      },
    );
  }
}
