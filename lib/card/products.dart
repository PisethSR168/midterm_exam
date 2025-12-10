import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:midterm_exam/app_colors.dart';
import 'package:midterm_exam/app_url.dart';
import 'package:midterm_exam/model/product.dart';

class Products extends StatefulWidget {
  const Products({super.key});

  @override
  State<Products> createState() => _ProductsState();
}

class _ProductsState extends State<Products> {
  File? _image;
  Uint8List? _webImage;

  final _keyForm = GlobalKey<FormState>();
  Future<List<Product>>? _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = _fetchProducts();
  }

  // Choose correct base URL depending on device
  String get apiBaseUrl =>
      kIsWeb ? AppUrl.url.replaceAll("10.0.2.2", "127.0.0.1") : AppUrl.url;

  Future<List<Product>> _fetchProducts() async {
    final url = Uri.parse("${apiBaseUrl}product/get_product.php");
    final response = await http.get(url);

    final body = jsonDecode(response.body);

    if (body['status'] == 'success') {
      return (body['data'] as List)
          .map((e) => Product.fromJson(e))
          .toList();
    } else {
      throw Exception(body['message']);
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      if (kIsWeb) {
        _webImage = await picked.readAsBytes();
      } else {
        _image = File(picked.path);
      }
      setState(() {});
    }
  }

  Future<void> addProduct(String name, String category, String desc,
      String qty, String price) async {
    EasyLoading.show(status: "Saving...");

    String? imgBase64;
    if (_webImage != null) {
      imgBase64 = base64Encode(_webImage!);
    } else if (_image != null) {
      imgBase64 = base64Encode(await _image!.readAsBytes());
    }

    final url = Uri.parse("${apiBaseUrl}product/add_product.php");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "product_name": name,
        "category": category,
        "description": desc,
        "qty": int.tryParse(qty) ?? 0,
        "unit_price": double.tryParse(price) ?? 0.0,
        "status": "1",
        if (imgBase64 != null) "image_base64": imgBase64,
      }),
    );

    EasyLoading.dismiss();

    final body = jsonDecode(response.body);

    if (body['status'] == 'success') {
      EasyLoading.showSuccess(body['message']);
      setState(() {
        _image = null;
        _webImage = null;
        _productsFuture = _fetchProducts();
      });
      if (mounted) Navigator.pop(context);
    } else {
      EasyLoading.showError(body['message']);
    }
  }

  Future<void> _deleteProduct(int productId) async {
    EasyLoading.show(status: "Deleting...");
    try {
      final url = Uri.parse("${apiBaseUrl}product/delete_product.php");

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"product_id": productId}),
      );

      final res = jsonDecode(response.body);

      if (res["status"] == "success") {
        EasyLoading.showSuccess("Deleted");
        setState(() {
          _productsFuture = _fetchProducts();
        });
      } else {
        EasyLoading.showError(res["message"] ?? "Unknown error occurred");
      }
    } catch (e) {
      EasyLoading.showError("Error: $e");
    } finally {
      EasyLoading.dismiss();
    }
  }

  Future<void> updateProduct(
    int productId,
    String name,
    String category,
    String desc,
    String qty,
    String price,
    String stat,
    File? image, {
    Uint8List? webImage,
  }) async {
    EasyLoading.show(status: "Updating...");

    try {
      final baseUrl = kIsWeb
          ? AppUrl.url.replaceAll('10.0.2.2', '127.0.0.1')
          : AppUrl.url;

      final uri = Uri.parse("${baseUrl}product/update_product.php");

      String? imageBase64;

      if (webImage != null) {
        imageBase64 = base64Encode(webImage);
      } else if (image != null) {
        final bytes = await image.readAsBytes();
        imageBase64 = base64Encode(bytes);
      }

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "product_id": productId,
          "product_name": name,
          "category": category,
          "description": desc,
          "qty": qty,
          "unit_price": price,
          "status": stat,
          if (imageBase64 != null)
            "image_base64": "data:image/jpeg;base64,$imageBase64"
        }),
      );

      final res = jsonDecode(response.body);

      if (res["status"] == "success") {
        EasyLoading.showSuccess("Updated!");
        if (mounted) Navigator.pop(context);
        setState(() {
          _productsFuture = _fetchProducts();
        });
      } else {
        EasyLoading.showError(res["message"]);
      }
    } catch (e) {
      EasyLoading.showError("Error: $e");
    } finally {
      EasyLoading.dismiss();
    }
  }

  void openAddProductDialog() {
    final name = TextEditingController();
    final category = TextEditingController();
    final desc = TextEditingController();
    final qty = TextEditingController();
    final price = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Form(
          key: _keyForm,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "New Product",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),

                // IMAGE PICKER BOX
                GestureDetector(
                  onTap: pickImage,
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    color: Colors.grey.shade300,
                    child: _image != null
                        ? Image.file(_image!, fit: BoxFit.cover)
                        : _webImage != null
                            ? Image.memory(_webImage!, fit: BoxFit.cover)
                            : const Icon(Icons.camera_alt, size: 50),
                  ),
                ),

                const SizedBox(height: 15),

                TextFormField(
                  controller: name,
                  validator: (v) => v!.isEmpty ? "Required" : null,
                  decoration: const InputDecoration(
                      labelText: "Product Name", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: category,
                  validator: (v) => v!.isEmpty ? "Required" : null,
                  decoration: const InputDecoration(
                      labelText: "Category", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: desc,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: "Description", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: qty,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: "Qty", border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: price,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                            labelText: "Price", border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                ElevatedButton.icon(
                  icon: const Icon(Icons.add_box_rounded),
                  label: const Text("Add Product"),
                  onPressed: () {
                    if (_keyForm.currentState!.validate()) {
                      addProduct(
                        name.text,
                        category.text,
                        desc.text,
                        qty.text,
                        price.text,
                      );
                    }
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _editProductDialog(BuildContext context, Product product) {
    final nameController = TextEditingController(text: product.productName);
    final categoryController = TextEditingController(text: product.category);
    final descController = TextEditingController(text: product.description);
    final qtyController = TextEditingController(text: product.qty.toString());
    final priceController =
        TextEditingController(text: product.unitPrice.toString());

    _image = null; // New upload
    _webImage = null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Form(
            key: _keyForm,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Edit Product",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),

                  // IMAGE PREVIEW
                  GestureDetector(
                    onTap: pickImage,
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      color: AppColors.grey,
                      child: _image != null
                          ? Image.file(_image!, fit: BoxFit.cover)
                          : _webImage != null
                              ? Image.memory(_webImage!, fit: BoxFit.cover)
                              : product.productImage != null
                                  ? Image.network(
                                      '${apiBaseUrl}product/images/${product.productImage!}',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.broken_image),
                                    )
                                  : const Icon(Icons.camera_alt),
                    ),
                  ),

                  const SizedBox(height: 15),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                        labelText: 'Product Name', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: categoryController,
                    decoration: const InputDecoration(
                        labelText: 'Category', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: descController,
                    decoration: const InputDecoration(
                        labelText: 'Description', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: qtyController,
                          decoration:
                              const InputDecoration(labelText: 'Quantity'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: priceController,
                          decoration: const InputDecoration(labelText: 'Price'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: () {
                      updateProduct(
                        product.productId,
                        nameController.text,
                        categoryController.text,
                        descController.text,
                        qtyController.text,
                        priceController.text,
                        "active",
                        _image,
                        webImage: _webImage,
                      );
                    },
                    child: const Text("Update Product"),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_rounded),
            onPressed: openAddProductDialog,
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No products found"));
          }

          final products = snapshot.data!;

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, i) {
              final p = products[i];

              final imageUrl =
                  (p.productImage != null && p.productImage!.isNotEmpty)
                      ? '${apiBaseUrl}product/images/${p.productImage}'
                  : null;

              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.broken_image,
                                  color: Colors.red, size: 40),
                        )
                      : const Icon(Icons.image_not_supported, size: 40),
                ),
                title: Text(p.productName),
                subtitle: Text(p.category),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit, color: Theme.of(context).primaryColor),
                      onPressed: () => _editProductDialog(context, p),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete,
                          color: Theme.of(context).colorScheme.error),
                      onPressed: () => _deleteProduct(p.productId),
                    ),
                    const SizedBox(width: 5),
                    Text("\$${p.unitPrice.toStringAsFixed(2)}"),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
