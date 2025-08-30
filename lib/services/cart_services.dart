// ignore_for_file: avoid_print, unused_import

import 'package:android_app/models/cart_models.dart';
import 'package:android_app/models/product_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreServices {
  final CollectionReference _cartRef =
      FirebaseFirestore.instance.collection("Cart");

  Future<List<Future<List<CartItem>>>> fetchCartItem() async {
    final snapshot = await _cartRef.get();
    print(
      snapshot.docs.map((doc) {
        return CartItem.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList(),
    );
    return snapshot.docs.map((doc) {
      return CartItem.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }

  Future<void> addCartItem(CartItem cart) async {
    final docRef = _cartRef.doc();
    cart.cartId = docRef.id;
    await docRef.set(cart.toMap());
  }
}
