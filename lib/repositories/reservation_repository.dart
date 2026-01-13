import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reservation_model.dart';
import '../services/firebase_service.dart';

class ReservationRepository {
  final _reservations = FirebaseService.reservations;
  final _customers = FirebaseService.customers;
  final _menu = FirebaseService.menuItems;

  // 1️⃣ Đặt bàn (5đ)
  Future<String> createReservation(
    String customerId,
    Timestamp reservationDate,
    int numberOfGuests,
    String? specialRequests,
  ) async {
    final doc = _reservations.doc();

    await doc.set({
      'customerId': customerId,
      'reservationDate': reservationDate,
      'numberOfGuests': numberOfGuests,
      'tableNumber': null,
      'status': 'pending',
      'specialRequests': specialRequests,
      'orderItems': [],
      'subtotal': 0.0,
      'serviceCharge': 0.0,
      'discount': 0.0,
      'total': 0.0,
      'paymentMethod': null,
      'paymentStatus': 'pending',
      'createdAt': Timestamp.now(),
      'updatedAt': Timestamp.now(),
    });

    return doc.id;
  }

  // 2️⃣ Thêm món vào đơn (3đ)
  Future<void> addItemToReservation(
      String reservationId, String itemId, int quantity) async {
    final itemDoc = await _menu.doc(itemId).get();
    final itemData = itemDoc.data() as Map<String, dynamic>;

    if (itemData['isAvailable'] != true) {
      throw Exception('Món đã hết');
    }

    final price = (itemData['price'] as num).toDouble();
    final itemName = itemData['name'];

    final reservationRef = _reservations.doc(reservationId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(reservationRef);
      final data = snapshot.data() as Map<String, dynamic>;

      final List items = List.from(data['orderItems']);

      items.add({
        'itemId': itemId,
        'itemName': itemName,
        'quantity': quantity,
        'price': price,
      });

      final subtotal =
          items.fold<double>(0, (sum, i) => sum + i['price'] * i['quantity']);
      final serviceCharge = subtotal * 0.1;
      final total = subtotal + serviceCharge;

      transaction.update(reservationRef, {
        'orderItems': items,
        'subtotal': subtotal,
        'serviceCharge': serviceCharge,
        'total': total,
        'updatedAt': Timestamp.now(),
      });
    });
  }

  // 3️⃣ Xác nhận đặt bàn (2đ)
  Future<void> confirmReservation(
      String reservationId, String tableNumber) async {
    await _reservations.doc(reservationId).update({
      'status': 'confirmed',
      'tableNumber': tableNumber,
    });
  }

  // 4️⃣ Thanh toán (3đ – CỰC KỲ QUAN TRỌNG)
  Future<void> payReservation(
      String reservationId, String paymentMethod) async {
    final reservationRef = _reservations.doc(reservationId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(reservationRef);
      final data = snapshot.data() as Map<String, dynamic>;

      final customerId = data['customerId'];
      final total = (data['total'] as num).toDouble();

      final customerRef = _customers.doc(customerId);
      final customerSnap = await transaction.get(customerRef);
      final points = customerSnap['loyaltyPoints'] ?? 0;

      double discount = points * 1000.0;
      discount = discount > total * 0.5 ? total * 0.5 : discount;

      final newTotal = total - discount;
      final earnedPoints = (newTotal * 0.01).toInt();

      transaction.update(reservationRef, {
        'discount': discount,
        'total': newTotal,
        'paymentMethod': paymentMethod,
        'paymentStatus': 'paid',
        'status': 'completed',
      });

      transaction.update(customerRef, {
        'loyaltyPoints': points - (discount ~/ 1000) + earnedPoints,
      });
    });
  }

  // 5️⃣ Lấy đặt bàn (1đ)
  Future<List<ReservationModel>> getReservationsByCustomer(
      String customerId) async {
    final snapshot = await _reservations
        .where('customerId', isEqualTo: customerId)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return ReservationModel(
        id: doc.id,
        customerId: data['customerId'],
        reservationDate: data['reservationDate'],
        numberOfGuests: data['numberOfGuests'],
        tableNumber: data['tableNumber'],
        status: data['status'],
        specialRequests: data['specialRequests'],
        orderItems: [],
        subtotal: data['subtotal'],
        serviceCharge: data['serviceCharge'],
        discount: data['discount'],
        total: data['total'],
        paymentMethod: data['paymentMethod'],
        paymentStatus: data['paymentStatus'],
        createdAt: data['createdAt'],
        updatedAt: data['updatedAt'],
      );
    }).toList();
  }
}
