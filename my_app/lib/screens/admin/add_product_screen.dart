import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import '../../services/db_service.dart';
import '../../models/product_model.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data'; 

class AddProductScreen extends StatefulWidget {
  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  // FORM CONTROLLERS
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  
  final DbService _dbService = DbService();
  
  Uint8List? _selectedImageBytes;
  bool _isLoading = false;

  // PICK IMAGE FROM PHONE
  void _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 500, // Small width to save space
      imageQuality: 50, // Reduced quality for fast loading
    );
    
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() { 
        _selectedImageBytes = bytes; 
      });
    }
  }

  // SAVE NEW PRODUCT
  void _saveProduct() async {
    // 1. BASIC VALIDATION
    if (_nameController.text.isEmpty || _priceController.text.isEmpty || _selectedImageBytes == null) {
      Get.snackbar(
        "Missing Data", 
        "Please fill all fields and pick an image",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white
      );
      return;
    }
    
    setState(() { _isLoading = true; });
    
    try {
      // 2. PREPARE PRODUCT OBJECT
      final product = ProductModel(
        id: '',
        name: _nameController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        description: _descController.text.trim(),
        imageUrl: '',
      );
      
      // 3. UPLOAD TO DATABASE
      await _dbService.addProduct(product, _selectedImageBytes);
      
      // 4. SHOW SUCCESS AND GO BACK
      Get.back(); // GO BACK TO PREVIOUS SCREEN
      Get.snackbar(
        "Success", 
        "Product added successfully!",
        backgroundColor: Colors.green,
        colorText: Colors.white
      );
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
    
    setState(() { _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Product")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // IMAGE PREVIEW BOX
            _selectedImageBytes != null 
                ? Image.memory(_selectedImageBytes!, height: 150) 
                : Container(height: 150, color: Colors.grey[300], child: Center(child: Text("No Image Selected"))),
            
            TextButton(
              onPressed: _pickImage, 
              child: Text("Choose Image", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
            ),
            
            // INPUT FIELDS
            TextField(controller: _nameController, decoration: InputDecoration(labelText: "Product Name")),
            SizedBox(height: 16),
            TextField(controller: _priceController, decoration: InputDecoration(labelText: "Price"), keyboardType: TextInputType.number),
            SizedBox(height: 16),
            TextField(controller: _descController, decoration: InputDecoration(labelText: "Description"), maxLines: 3),
            
            SizedBox(height: 20),
            
            // SAVE BUTTON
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
  }
}
