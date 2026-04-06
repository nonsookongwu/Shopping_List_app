import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:http/http.dart' as http;

class GroceryList extends StatefulWidget {
  const GroceryList({
    super.key,
    required this.groceryItems,
    required this.reloadList,
  });

  final List<GroceryItem> groceryItems;
  final Future<List<GroceryItem>> Function() reloadList;

  @override
  State<GroceryList> createState() {
    return _GroceryListState();
  }
}

class _GroceryListState extends State<GroceryList> {
  void _handleUndo(GroceryItem item) async {
    final url = Uri.https(
      "flutterprep-acb4d-default-rtdb.firebaseio.com",
      "shopping_list.json",
    );
    final payload = json.encode({
      "name": item.name,
      "category": item.category.categoryName,
      "quantity": item.quantity,
    });
    await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: payload,
    );
  }

  void _handleDelete(GroceryItem item) async {
    final currentIndex = widget.groceryItems.indexOf(item);

    setState(() {
      widget.groceryItems.removeAt(currentIndex);
    });
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text("Grocery has been removed"),
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.horizontal,
        action: SnackBarAction(
          label: "Undo",
          onPressed: () {
            setState(() {
              widget.groceryItems.insert(currentIndex, item);
            });
            _handleUndo(item);
          },
        ),
      ),
    );
    // Force it to close after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      messenger.hideCurrentSnackBar();
    });
    // print("Snackbar shown");

    final url = Uri.https(
      "flutterprep-acb4d-default-rtdb.firebaseio.com",
      "shopping_list/${item.id}.json",
    );

    final response = await http.delete(url);

    if (response.statusCode != 200 && context.mounted) {
      setState(() {
        widget.reloadList();
      });
      ScaffoldMessenger.of(context).clearSnackBars();
      setState(() {
        widget.groceryItems.insert(currentIndex, item);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.groceryItems.length,
      // itemBuilder: (ctx, index) => GroceryCard(item: groceryItems[index]),
      itemBuilder: (ctx, index) => Dismissible(
        key: ValueKey(widget.groceryItems[index].id),
        background: Container(color: Theme.of(context).colorScheme.onPrimary),
        onDismissed: (direction) {
          _handleDelete(widget.groceryItems[index]);
        },
        child: ListTile(
          title: Text(
            widget.groceryItems[index].name,
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          leading: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: widget.groceryItems[index].category.color,
            ),
          ),
          trailing: Text(
            widget.groceryItems[index].quantity.toString(),
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
