import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:midterm_exam/app_colors.dart';
import 'package:midterm_exam/model/contact.dart';

class Contacts extends StatefulWidget {
  const Contacts({super.key});

  @override
  State<Contacts> createState() => _ContactsState();
}

class _ContactsState extends State<Contacts> {
  final _keyForm = GlobalKey<FormState>();
  final FirebaseFirestore _firestoredb = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  //Method Stream

  Stream<List<Contact>> getContacts() {
    String uid = _auth.currentUser!.uid;
    return _firestoredb
        .collection('contacts')
        .where('createdby', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Contact.fromMap(doc.id, doc.data()))
            .toList());
  }

  Stream<List<Contact>> getFavoriteContacts() {
    String uid = _auth.currentUser!.uid;
    return _firestoredb
        .collection('contacts')
        .where('createdby', isEqualTo: uid)
        .where('isFavorite', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Contact.fromMap(doc.id, doc.data()))
            .toList());
  }

  // ... (Method deleteContact)
  Future<void> deleteContact(
      BuildContext context, String id, String name) async {
    final isDelete = await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Delete Contact"),
          content: Text("Are you sure you want to delete this contact: $name?"),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text("No")),
            TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text("Yes")),
          ],
        );
      },
    );
    if (isDelete == true) {
      EasyLoading.show(status: 'Deleting...');
      await Future.delayed(const Duration(seconds: 1));
      await _firestoredb.collection('contacts').doc(id).delete();
      EasyLoading.showSuccess("Contact deleted successfully");
    }
  }

  // ... (Method Favorite)
  Future<void> toggleFavorite(BuildContext context, Contact contact) async {
    EasyLoading.show(status: 'Updating...');
    await Future.delayed(const Duration(milliseconds: 500));
    bool newFavoriteStatus = !contact.isFavorite;

    await _firestoredb.collection('contacts').doc(contact.id).update({
      'isFavorite': newFavoriteStatus,
    });

    EasyLoading.showSuccess(
        newFavoriteStatus ? "Added to Favorites" : "Removed from Favorites");
  }

  // ... (Method AddContact)
  void _addContactDialog(BuildContext context) {
    final controllerFirstName = TextEditingController();
    final controllerLastName = TextEditingController();
    final controllerPhone = TextEditingController();
    final controllerCompany = TextEditingController();
    String? gender;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 20,
        ),
        child: Form(
          key: _keyForm,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  "New Contact",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'First Name is required';
                    }
                    return null;
                  },
                  controller: controllerFirstName,
                  decoration: InputDecoration(
                    labelText: 'First Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    prefixIcon: Icon(
                      Icons.person,
                      color: AppColors.bgColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Last Name is required';
                    }
                    return null;
                  },
                  controller: controllerLastName,
                  decoration: InputDecoration(
                    labelText: 'Last Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    prefixIcon: Icon(
                      Icons.person,
                      color: AppColors.bgColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: gender,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Gender is required';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: 'Gender',
                    prefixIcon: Icon(
                      Icons.transgender,
                      color: AppColors.bgColor,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: ["Male", "Female"].map((gen) {
                    return DropdownMenuItem<String>(
                      value: gen,
                      child: Text(gen),
                    );
                  }).toList(),
                  onChanged: (val) => gender = val!,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Phone is required';
                    }
                    return null;
                  },
                  controller: controllerPhone,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    prefixIcon: Icon(
                      Icons.phone,
                      color: AppColors.bgColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Company is required';
                    }
                    return null;
                  },
                  controller: controllerCompany,
                  decoration: InputDecoration(
                    labelText: 'Company Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    prefixIcon: Icon(
                      Icons.business,
                      color: AppColors.bgColor,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () async {
                    // Add contact logic here
                    if (_keyForm.currentState!.validate()) {
                      String userId = _auth.currentUser!.uid;
                      EasyLoading.show(status: 'Saving...');
                      await Future.delayed(const Duration(seconds: 1));
                      await _firestoredb.collection('contacts').add({
                        'first_name': controllerFirstName.text,
                        'last_name': controllerLastName.text,
                        'gender': gender,
                        'phone': controllerPhone.text,
                        'company': controllerCompany.text,
                        'createdby': userId,
                        'isFavorite': false, // បន្ថែម field ថ្មី
                        'created_at':
                            FieldValue.serverTimestamp(), // សម្រាប់ Recent
                      });
                      EasyLoading.showSuccess("Contact saved successfully");
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    }
                  },
                  icon: Icon(Icons.save, color: AppColors.white),
                  label: Text(
                    "Save",
                    style: TextStyle(color: AppColors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.bgColor,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ... (Method UpdateContact)
  void _updateContactDialog(BuildContext context, Contact contact) {
    final controllerFirstName = TextEditingController(text: contact.firstName);
    final controllerLastName = TextEditingController(text: contact.lastName);
    final controllerPhone = TextEditingController(text: contact.phone);
    final controllerCompany = TextEditingController(text: contact.company);
    String gender = contact.gender;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 20,
        ),
        child: Form(
          key: _keyForm,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  "Update Contact",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'First Name is required';
                    }
                    return null;
                  },
                  controller: controllerFirstName,
                  decoration: InputDecoration(
                    labelText: 'First Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    prefixIcon: Icon(
                      Icons.person,
                      color: AppColors.bgColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Last Name is required';
                    }
                    return null;
                  },
                  controller: controllerLastName,
                  decoration: InputDecoration(
                    labelText: 'Last Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    prefixIcon: Icon(
                      Icons.person,
                      color: AppColors.bgColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: gender,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Gender is required';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: 'Gender',
                    prefixIcon: Icon(
                      Icons.transgender,
                      color: AppColors.bgColor,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: ["Male", "Female"].map((gen) {
                    return DropdownMenuItem<String>(
                      value: gen,
                      child: Text(gen),
                    );
                  }).toList(),
                  onChanged: (val) => gender = val!,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Phone is required';
                    }
                    return null;
                  },
                  controller: controllerPhone,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    prefixIcon: Icon(
                      Icons.phone,
                      color: AppColors.bgColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Company is required';
                    }
                    return null;
                  },
                  controller: controllerCompany,
                  decoration: InputDecoration(
                    labelText: 'Company Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    prefixIcon: Icon(
                      Icons.business,
                      color: AppColors.bgColor,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () async {
                    // Update contact logic here
                    if (_keyForm.currentState!.validate()) {
                      EasyLoading.show(status: 'Updating...');
                      await Future.delayed(const Duration(seconds: 1));

                      await _firestoredb
                          .collection('contacts')
                          .doc(contact.id)
                          .update({
                        'first_name': controllerFirstName.text,
                        'last_name': controllerLastName.text,
                        'gender': gender,
                        'phone': controllerPhone.text,
                        'company': controllerCompany.text,
                      });
                      EasyLoading.showSuccess("Contact updated successfully");
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    }
                  },
                  icon: Icon(Icons.save, color: AppColors.white),
                  label: Text(
                    "Save Change",
                    style: TextStyle(color: AppColors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.bgColor,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactList(Stream<List<Contact>> stream) {
    return StreamBuilder<List<Contact>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final contacts = snapshot.data!;
        if (contacts.isEmpty) {
          return const Center(
            child: Text('No Contacts...'),
          );
        }
        return ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  //Update Button
                  onLongPress: () => _updateContactDialog(context, contact),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.bgColor,
                    child: Text(
                      contact.firstName.isNotEmpty ? contact.firstName[0] : '?',
                      style: TextStyle(color: AppColors.white),
                    ),
                  ),
                  title: Text('${contact.firstName} ${contact.lastName}'),
                  subtitle: Text('${contact.gender} ${contact.phone}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Favorite Icon Button
                      IconButton(
                        onPressed: () => toggleFavorite(context, contact),
                        icon: Icon(
                          contact.isFavorite ? Icons.favorite : Icons.favorite,
                          color: contact.isFavorite
                              ? Colors.red
                              : AppColors.bgColor,
                        ),
                      ),
                      Chip(
                        label: Text(contact.company),
                        backgroundColor: AppColors.bgColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),

                      //Delete Icon
                      IconButton(
                          onPressed: () {
                            String strname =
                                '${contact.firstName} ${contact.lastName}';
                            deleteContact(context, contact.id, strname);
                          },
                          icon: Icon(Icons.delete, color: AppColors.red)),
                    ],
                  ),
                ),
              );
            });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Contacts"),
          actions: [
            IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Search functionality coming soon!')),
                );
              },
              icon: const Icon(Icons.search),
            ),
            IconButton(
              onPressed: () => _addContactDialog(context),
              icon: const Icon(Icons.person_add_alt_1),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(kToolbarHeight + 20),
            child: Container(
              color: AppColors.white,
              child: TabBar(
                labelColor: AppColors.bgColor,
                unselectedLabelColor: Colors.grey,
                indicator: UnderlineTabIndicator(
                  borderSide: BorderSide(width: 4.0, color: AppColors.bgColor),
                  insets: EdgeInsets.symmetric(horizontal: 40.0),
                ),
                tabs: [
                  Tab(icon: Icon(Icons.people), text: "All"),
                  Tab(icon: Icon(Icons.history), text: "Recent"),
                  Tab(icon: Icon(Icons.favorite), text: "Favorite"),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildContactList(getContacts()),
            _buildContactList(getContacts().map((contacts) {
              contacts.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
              return contacts;
            })),
            _buildContactList(getFavoriteContacts()),
          ],
        ),
      ),
    );
  }
}
