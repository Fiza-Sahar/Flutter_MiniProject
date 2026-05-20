import 'package:flutter/material.dart';
import 'package:get/get.dart'; // IMPORTING GETX FOR EASY NAVIGATION
import '../../services/db_service.dart';
import '../../models/product_model.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data'; 
import '../../widgets/base64_image_widget.dart';

class EditProductScreen extends StatefulWidget {
  final ProductModel product;

  EditProductScreen({required this.product});

  @override
  _EditProductScreenState createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  // FORM CONTROLLERS
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _descController;
  
  final DbService _dbService = DbService();
  
  Uint8List? _selectedImageBytes;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // FILL FIELDS WITH EXISTING PRODUCT DATA
    _nameController = TextEditingController(text: widget.product.name);
    _priceController = TextEditingController(text: widget.product.price.toString());
    _descController = TextEditingController(text: widget.product.description);
  }

  // PICK A NEW IMAGE IF NEEDED
  void _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 500,
      imageQuality: 50, 
    );
    
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() { 
        _selectedImageBytes = bytes; 
      });
    }
  }

  // UPDATE PRODUCT IN FIREBASE
  void _updateProduct() async {
    // 1. VALIDATE DATA
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
      Get.snackbar("Error", "Name and Price cannot be empty");
      return;
    }
    
    setState(() { _isLoading = true; });
    
    try {
      // 2. CREATE UPDATED PRODUCT OBJECT
      final updatedProduct = ProductModel(
        id: widget.product.id,
        name: _nameController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        description: _descController.text.trim(),
        imageUrl: widget.product.imageUrl, // Old image kept if new one not picked
      );
      
      // 3. SEND TO DATABASE
      await _dbService.updateProduct(widget.product.id, updatedProduct, _selectedImageBytes);
      
      // 4. GO BACK AND SHOW SUCCESS
      Get.back();
      Get.snackbar(
        "Updated", 
        "Product details changed successfully!",
        backgroundColor: Colors.blueAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM
      );
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
    
    setState(() { _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Product")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 5,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // SHOW NEWLY PICKED IMAGE OR OLD EXISTING IMAGE
                _selectedImageBytes != null 
                    ? Image.memory(_selectedImageBytes!, height: 150) 
                    : (widget.product.imageUrl.isNotEmpty 
                        ? Base64ImageWidget(base64String: widget.product.imageUrl, height: 150, fit: BoxFit.cover)
                        : Container(height: 150, color: Colors.grey[300], child: Center(child: Text("No Image Selected")))),
                
                SizedBox(height: 10),
                TextButton.icon(
                  icon: Icon(Icons.image),
                  onPressed: _pickImage, 
                  label: Text("Change Image", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
                ),
                SizedBox(height: 20),
                
                // DATA INPUTS
                TextField(controller: _nameController, decoration: InputDecoration(labelText: "Product Name")),
                SizedBox(height: 16),
                TextField(controller: _priceController, decoration: InputDecoration(labelText: "Price"), keyboardType: TextInputType.number),
                SizedBox(height: 16),
                TextField(controller: _descController, decoration: InputDecoration(labelText: "Description"), maxLines: 3),
                
                SizedBox(height: 30),
                
                // UPDATE BUTTON
                _isLoading 
                  ? CircularProgressIndicator() 
                  : SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                        onPressed: _updateProduct,
                        child: Text("UPDATE PRODUCT", style: TextStyle(letterSpacing: 1.2)),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
