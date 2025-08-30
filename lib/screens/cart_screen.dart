// ignore_for_file: unused_local_variable, unused_import

import 'package:android_app/models/cart_models.dart';
import 'package:android_app/models/product_model.dart';
import 'package:android_app/providers/cart_provider.dart';
import 'package:android_app/screens/productlist_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final items = cart.cartItems.values.toList();
    print(items);
    return Scaffold(
        appBar: AppBar(
          title: Text("Cart"),
          actions: [
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                cart.clearCart();
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ProductListScreen()));
              },
            )
          ],
        ),
        body: items.isEmpty
            ? Center(
                child: Text("Cart is empty"),
              )
            : Column(
                children: [
                  Expanded(
                      child: ListView.builder(
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundImage: AssetImage(item.image),
                              ),
                              title: Text(item.name),
                              subtitle: Text(
                                item.price.toString(),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "totalPrice:${item.totalPrice}",
                                    style: TextStyle(fontSize: 10),
                                  ),
                                  Text(item.quantity.toString()),
                                  IconButton(
                                    onPressed: () {
                                      cart.addToCart(
                                        Product(
                                            id: item.id,
                                            name: item.name,
                                            price: item.price,
                                            image: item.image),
                                      );
                                    },
                                    icon: Icon(
                                      Icons.add,
                                      size: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          })),
                  Container(
                    margin: EdgeInsets.all(60),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      placeOrder(items, cart);
                    },
                    child: Text('PlaceOrder'),
                  ),
                  Text("TotalPrice:${cart.totalPrice}"),
                ],
              ));
  }

  Future<void> placeOrder(List<CartItem> items, CartProvider cart) async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    try {
      await firestore.collection('Cart').add({
        'createdAt': DateTime.now(),
        'items': items.map((item) => item.toMap()).toList(),
        'totalprice': cart.totalPrice,
      });

      // Clear cart or show success
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order placed successfully!')),
      );
    } catch (e) {
      print('Error placing order: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place order')),
      );
    }
  }
}
