import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseFirestore firestore = FirebaseFirestore.instance;

  static CollectionReference customers =
      firestore.collection('customers');

  static CollectionReference menuItems =
      firestore.collection('menu_items');

  static CollectionReference reservations =
      firestore.collection('reservations');
}
