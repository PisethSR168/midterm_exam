import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midterm_exam/app_colors.dart';
import 'package:http/http.dart' as http;
import 'package:midterm_exam/app_url.dart';
import 'package:midterm_exam/model/category.dart';

class Categories extends StatefulWidget {
  const Categories({super.key});

  @override
  State<Categories> createState() => _CategoriesState();
}

class _CategoriesState extends State<Categories> {
  final _keyForm = GlobalKey<FormState>();
  File? _image;

  Future<void> _pickerImage() async {
    final imagePicker = ImagePicker();
    final image = await imagePicker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _image = File(image.path);
      });
    }
  }

  Future<void> addCategory(String name, String desc, File? image) async {
    EasyLoading.show();
    await Future.delayed(Duration(seconds: 1));
    var uri = Uri.parse("${AppUrl.url}categories/add_category.php");
    var request = http.MultipartRequest('POST', uri);
    request.fields['category_name_new'] = name;
    request.fields['desc_name'] = desc;
    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    var response = await request.send();
    if (response.statusCode == 200) {
      final res = await http.Response.fromStream(response);
      final msg = jsonDecode(res.body);
      if (msg['success'] == 1) {
        EasyLoading.showSuccess("${msg['msg_success']}");
        if (!mounted) return;
        Navigator.pop(context);
        _image = null;
      } else {
        EasyLoading.showError("${msg['msg_error']}");
      }
    } else {
      EasyLoading.showError('Failed to send request to server.');
    }
  }

  //show category
  Future<List<Category>> getCategory() async {
    EasyLoading.show();
    await Future.delayed(Duration(seconds: 1));
    var uri = Uri.parse("${AppUrl.url}categories/get_category.php");
    var response = await http.get(uri);
    List list = jsonDecode(response.body);
    EasyLoading.dismiss();
    return list.map((data) => Category.fromJson(data)).toList();
  }

  //add category

  void _addCategoryDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final descController = TextEditingController();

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
                  child:
                      Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                    Text(
                      'New Category',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => _pickerImage(),
                      child:
                          //condition ? expr1 : expr2;
                          _image == null
                              ? Container(
                                  height: 150,
                                  width: double.infinity,
                                  color: AppColors.grey,
                                  child:
                                      Icon(Icons.camera_alt_rounded, size: 55),
                                )
                              : Image.file(
                                  _image!,
                                  height: 150,
                                  fit: BoxFit.cover,
                                ),
                    ),
                    SizedBox(height: 15),
                    TextFormField(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required category name!';
                        }
                        return null;
                      },
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Category Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 15),
                    TextFormField(
                      maxLines: 3,
                      controller: descController,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton.icon(
                        onPressed: () {
                          if (_keyForm.currentState!.validate()) {
                            String name = nameController.text;
                            String desc = descController.text;
                            addCategory(name, desc, _image);
                          }
                        },
                        icon:
                            Icon(Icons.add_box_rounded, color: AppColors.white),
                        label: Text(
                          'Add Category',
                          style: TextStyle(color: AppColors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                            maximumSize: Size(double.infinity, 55),
                            backgroundColor: AppColors.bgColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ))),
                    SizedBox(height: 20),
                  ]),
                )),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
              onPressed: () => _addCategoryDialog(context),
              icon: Icon(Icons.add_box_rounded)),
        ],
      ),
      body: FutureBuilder(
        future: getCategory(),
        builder: (context, data) {
          if (!data.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          final categories = data.data!;
          return ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return ListTile(
                  title: Text(category.categoryname),
                  subtitle: Text(category.description),
                );
              });
        },
      ),
    );
  }
}
