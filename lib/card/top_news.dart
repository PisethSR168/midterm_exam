import 'package:flutter/material.dart';

class TopNews extends StatelessWidget {
  const TopNews({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Top_News')),
      body: const Center(child: Text('Top News go here')),
    );
  }
}
