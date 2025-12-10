import 'package:flutter/material.dart';

class FavoriteItems extends StatelessWidget {
  const FavoriteItems({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Favorite Items")),
      body: ListView.builder(
        itemCount: 10,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const Icon(Icons.favorite),
              title: Text('Favorite Item ${index + 1}'),
              subtitle: const Text('This is a favorite item'),
              trailing: const Icon(Icons.delete),
            ),
          );
        },
      ),
    );
  }
}