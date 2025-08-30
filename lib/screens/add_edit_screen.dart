// ignore_for_file: unused_field, unused_local_variable, dead_code, unused_label

import 'dart:io';

import 'package:android_app/models/product_model.dart';
import 'package:android_app/screens/productlist_screen.dart';
import 'package:android_app/services/product_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddEditScreen extends StatefulWidget {
  final Product? product;
  const AddEditScreen({super.key, this.product});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _namecontroller = TextEditingController();
  final TextEditingController _pricecontroller = TextEditingController();
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile =
        await _picker.pickImage(source: source, imageQuality: 80);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Wrap(
        children: [
          ListTile(
            leading: Icon(Icons.photo_library),
            title: Text("Pick from Gallery"),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: Icon(Icons.camera_alt),
            title: Text("Take a Photo"),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("All fields including image are required")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Upload image to Firebase Storage
      String fileName =
          "${DateTime.now().millisecondsSinceEpoch}_${_nameController.text}.jpg";
      Reference storageRef =
          FirebaseStorage.instance.ref().child("products").child(fileName);

      await storageRef.putFile(_imageFile!);
      String imageUrl = await storageRef.getDownloadURL();

      // Save product data in Firestore
      await FirebaseFirestore.instance.collection("products").add({
        "name": _nameController.text,
        "price": double.tryParse(_priceController.text) ?? 0,
        "imageUrl": imageUrl,
        "createdAt": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Product saved successfully!")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final productService = FirestoreServices();

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _idController.text = widget.product!.id.toString();
      _nameController.text = widget.product!.name.toString();
      _priceController.text = widget.product!.price.toString();
    }
  }

  Widget build(BuildContext context) {
    bool isEdit = widget.product != null;
    print(isEdit);
    return Scaffold(
      appBar: AppBar(
        title: isEdit ? Text("Edit Product") : Text("Add Product"),
        actions: [
          isEdit
              ? IconButton(
                  onPressed: () {
                    productService
                        .deleteProduct(widget.product!.productId.toString());
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ProductListScreen()));
                  },
                  icon: Icon(Icons.delete),
                )
              : Container(),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: _showImagePickerOptions,
              child: _imageFile != null
                  ? Image.file(_imageFile!,
                      height: 100, width: 100, fit: BoxFit.cover)
                  : Container(
                      height: 100,
                      width: 100,
                      color: Colors.blueGrey[200],
                      child: Icon(Icons.add_a_photo,
                          size: 100, color: Colors.grey[600]),
                    ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _namecontroller,
              decoration: InputDecoration(labelText: "Product Name"),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _pricecontroller,
              decoration: InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
            Spacer(),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _saveProduct,
                    child: Text("Save Product"),
                  ),
          ],
        ),
      ),
    );
    margin:
    EdgeInsets.all(20);
    child:
    Form(
      key: _formKey,
      child: Column(
        children: [
          isEdit
              ? CircleAvatar(
                  radius: 60,
                  backgroundImage: AssetImage(widget.product!.image),
                  backgroundColor: Colors.blueGrey,
                )
              : Container(),
          SizedBox(height: 30),
          TextFormField(
            controller: _idController,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              label: Text("id"),
            ),
          ),
          SizedBox(height: 20),
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              label: Text("Product Name"),
            ),
          ),
          SizedBox(height: 20),
          TextFormField(
            controller: _priceController,
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              label: Text("Product Price"),
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              saveProduct();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isEdit ? "Product updated" : "Product added"),
                  duration: Duration(seconds: 1),
                ),
              );
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => ProductListScreen()));
            },
            child: isEdit ? Text("Edit Product ") : Text("Add Product"),
          ),
        ],
      ),
    );
  }

  Future<void> saveProduct() async {
    if (_formKey.currentState!.validate()) {}

    final product = Product(
      id: _idController.text,
      name: _idController.text,
      image: (widget.product != null)
          ? widget.product!.image
          : "assets/images/jersey.jpg",
      price: double.parse(_priceController.text),
      productId: (widget.product != null) ? widget.product!.productId : '',
    );
    if (widget.product == null) {
      await productService.addProduct(product);
    } else {
      await productService.updateProduct(product);
    }
  }
}
