import 'package:flutter/material.dart';

class ContactUs extends StatelessWidget {
  const ContactUs({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact Us"),
        actions: [
          IconButton(onPressed: () {}, icon: Icon(Icons.person_add_alt_1))
        ],
      ),
      body: const Center(child: Text("")),
    );
  }
}
