import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';
import '../services/firebase_service.dart';

class CustomerRepository {
  final CollectionReference _customers =
      FirebaseService.customers;

  // 1️⃣ Thêm customer (3đ)
  Future<void> addCustomer(CustomerModel customer) async {
    await _customers.doc(customer.id).set(customer.toMap());
  }

  // 2️⃣ Lấy customer theo ID (2đ)
  Future<CustomerModel?> getCustomerById(String id) async {
    final doc = await _customers.doc(id).get();
    if (!doc.exists) return null;
    return CustomerModel.fromMap(
        doc.id, doc.data() as Map<String, dynamic>);
  }

  // 3️⃣ Lấy tất cả customers (2đ)
  Future<List<CustomerModel>> getAllCustomers() async {
    final snapshot = await _customers.get();
    return snapshot.docs
        .map((doc) => CustomerModel.fromMap(
            doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }

  // 4️⃣ Cập nhật customer (3đ)
  Future<void> updateCustomer(
      String id, Map<String, dynamic> data) async {
    await _customers.doc(id).update(data);
  }

  // 5️⃣ Cập nhật loyalty points (2đ)
  Future<void> updateLoyaltyPoints(
      String customerId, int points) async {
    await _customers.doc(customerId).update({
      'loyaltyPoints': FieldValue.increment(points),
    });
  }
}
