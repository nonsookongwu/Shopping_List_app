import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shopping_list/data/categories.dart';
// import 'package:shopping_list/data/dummy_data.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:shopping_list/screens/grocery_list/grocery_list.dart';
// import 'package:shopping_list/screens/grocery_list/grocery_card.dart';
import 'package:shopping_list/screens/new_item/new_item_screen.dart';
import "package:http/http.dart" as http;

class GroceryListScreen extends StatefulWidget {
  const GroceryListScreen({super.key});

  @override
  State<GroceryListScreen> createState() => _GroceryListScreenState();
}

class _GroceryListScreenState extends State<GroceryListScreen> {
  List<GroceryItem> groceryItems = [];
  bool isLoading = false;
  bool isError = false;
  String errorMsg = "";
  late Future<List<GroceryItem>> itemsResult;

  @override
  void initState() {
    _loadItems();
    super.initState();
    itemsResult = _loadItems();
  }

  Future<List<GroceryItem>> _loadItems() async {
    final url = Uri.https(
      "flutterprep-acb4d-default-rtdb.firebaseio.com",
      "shopping_list.json",
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      if (response.body == "null") {
        return [];
      }
      final Map<String, dynamic> listData = json.decode(response.body);
      final List<GroceryItem> loadedItem = [];

      for (var item in listData.entries) {
        final category = categories.entries.firstWhere(
          (catItem) => catItem.value.categoryName == item.value["category"],
        );

        loadedItem.add(
          GroceryItem(
            id: item.key,
            name: item.value["name"],
            quantity: item.value["quantity"],
            category: category.value,
          ),
        );
      }
      // print(loadedItem);
      return loadedItem;
    } else {
      // setState(() {
      //   isError = true;
      //   errorMsg = "Failed to fetch data, please try again";
      // });
      throw Exception("Failed to fetch data, please try again");
    }
  }
  // void _loadItems() async {
  //   setState(() {
  //     isLoading = true;
  //   });

  //   try {
  //     final url = Uri.https(
  //       "flutterprep-acb4d-default-rtdb.firebaseio.com",
  //       "shopping_list.json",
  //     );
  //     final response = await http.get(url);

  //     if (response.statusCode == 200) {
  //       if (response.body == "null") {
  //         setState(() {
  //           groceryItems = [];
  //         });
  //         return;
  //       }
  //       final Map<String, dynamic> listData = json.decode(response.body);
  //       final List<GroceryItem> loadedItem = [];

  //       for (var item in listData.entries) {
  //         final category = categories.entries.firstWhere(
  //           (catItem) => catItem.value.categoryName == item.value["category"],
  //         );

  //         loadedItem.add(
  //           GroceryItem(
  //             id: item.key,
  //             name: item.value["name"],
  //             quantity: item.value["quantity"],
  //             category: category.value,
  //           ),
  //         );
  //       }
  //       // print(loadedItem);
  //       setState(() {
  //         groceryItems = loadedItem;
  //       });
  //     } else {
  //       setState(() {
  //         isError = true;
  //         errorMsg = "Failed to fetch data, please try again";
  //       });
  //     }
  //   } catch (e) {
  //     // print("error is ${e.toString()}");
  //     setState(() {
  //       isError = true;
  //       errorMsg = "Something went wrong, please try again";
  //     });
  //   } finally {
  //     setState(() {
  //       isLoading = false;
  //     });
  //   }
  // }

  void _handleNavigation() async {
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(builder: (ctx) => NewItemScreen()),
    // );
    // final newItem = await Navigator.of(
    //   context,
    // ).push<GroceryItem>(MaterialPageRoute(builder: (ctx) => NewItemScreen()));
    // if (newItem == null) return;
    // setState(() {
    //   groceryItems.add(newItem);
    // });
    await Navigator.of(
      context,
    ).push<GroceryItem>(MaterialPageRoute(builder: (ctx) => NewItemScreen()));
    setState(() {
      itemsResult = _loadItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    // final bool isGroceryEmpty = groceryItems.isEmpty;

    // Widget content = GroceryList(groceryItems: groceryItems);

    // if (isGroceryEmpty) {
    //   content = Center(
    //     child: Text(
    //       textAlign: TextAlign.center,
    //       "No Grocery yet, \n Click above to add one",
    //       style: Theme.of(context).textTheme.bodyLarge!.copyWith(
    //         color: Theme.of(context).colorScheme.inverseSurface,
    //       ),
    //     ),
    //   );
    // }

    // if (isLoading) {
    //   content = Center(child: CircularProgressIndicator());
    // }

    // if (isError) {
    //   content = Center(
    //     child: Text(
    //       textAlign: TextAlign.center,
    //       errorMsg,
    //       style: Theme.of(context).textTheme.bodyLarge!.copyWith(
    //         color: Theme.of(context).colorScheme.error,
    //       ),
    //     ),
    //   );
    // }

    return Scaffold(
      appBar: AppBar(
        title: Text("Your Groceries"),
        actions: [
          IconButton(onPressed: _handleNavigation, icon: Icon(Icons.add)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(4),
        child: FutureBuilder(
          future: itemsResult,
          builder: (content, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  textAlign: TextAlign.center,
                  snapshot.error.toString(),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              );
            }

            if (snapshot.data!.isEmpty) {
              return Center(
                child: Text(
                  textAlign: TextAlign.center,
                  "No Grocery yet, \n Click above to add one",
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: Theme.of(context).colorScheme.inverseSurface,
                  ),
                ),
              );
            }

            return GroceryList(groceryItems: snapshot.data!, reloadList: _loadItems,);
          },
        ),
      ),
    );
  }
}
