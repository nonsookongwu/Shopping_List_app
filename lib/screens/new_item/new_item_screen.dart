import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import "package:http/http.dart" as http;
import 'package:shopping_list/data/categories.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/grocery_item.dart';

class NewItemScreen extends StatefulWidget {
  const NewItemScreen({super.key});

  @override
  State<NewItemScreen> createState() {
    return _NewItemScreenState();
  }
}

class _NewItemScreenState extends State<NewItemScreen> {
  final _formKey = GlobalKey<FormState>();
  bool isSending = false;

  String _enteredname = '';
  int _enteredQty = 1;
  var _selectedCategory = categories[Categories.vegetables];

  void _showError(String errorMsg) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(errorMsg),
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.fixed,
        dismissDirection: DismissDirection.horizontal,
        showCloseIcon: true,
        // margin: EdgeInsets.only(
        //   bottom: MediaQuery.of(context).size.height * 0.8,
        //   left: 16,
        //   right: 16,
        // ),
      ),
    );
    // Force it to close after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      messenger.hideCurrentSnackBar();
    });
  }

  void _handleSubmitForm() async {
    final isValid = _formKey.currentState!.validate();
    if (isValid) {
      setState(() {
        isSending = true;
      });
      _formKey.currentState!.save();

      try {
        final url = Uri.https(
          "flutterprep-acb4d-default-rtdb.firebaseio.com",
          "shopping_list.json",
        );
        final payload = json.encode({
          "name": _enteredname,
          "category": _selectedCategory!.categoryName,
          "quantity": _enteredQty,
        });
        final result = await http.post(
          url,
          headers: {"Content-Type": "application/json"},
          body: payload,
        );

        if (!context.mounted) {
          return;
        }
        // Navigator.of(context).pop();
        if (result.statusCode == 200) {
          final decoded = json.decode(result.body);
          Navigator.of(context).pop(
            GroceryItem(
              id: decoded["name"],
              name: _enteredname,
              category: _selectedCategory!,
              quantity: _enteredQty,
            ),
          );
        }
      } on SocketException {
        //  print(e);
        _showError("No internet connection");
      } on http.ClientException catch (e) {
        _showError(e.message);
      } catch (e) {
        _showError("Something went wrong");
      } finally {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("New Item")),
      body: Padding(
        padding: EdgeInsetsGeometry.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                maxLength: 50,
                decoration: InputDecoration(
                  label: Text("Title"),
                  // hintText: 'Enter your name',
                  // hintStyle: TextStyle(color: Colors.grey),
                  // focusedBorder: OutlineInputBorder(
                  //   borderSide: BorderSide(color: Colors.green),
                  // ),
                ),
                validator: (value) {
                  if (value == null ||
                      value.isEmpty ||
                      value.trim().length <= 1 ||
                      value.trim().length > 50) {
                    return "Must be between 1 and 50";
                  }
                  return null;
                },
                onSaved: (newValue) {
                  _enteredname = newValue!;
                },
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 8,
                children: [
                  Expanded(
                    child: TextFormField(
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(label: Text("Quantity")),
                      initialValue: _enteredQty.toString(),
                      keyboardType: TextInputType.numberWithOptions(),
                      validator: (value) {
                        // final valueNumber = int.tryParse(value!);
                        if (value == null ||
                            value.isEmpty ||
                            int.tryParse(value) == null ||
                            int.tryParse(value)! <= 0) {
                          return "Must be a valid number";
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _enteredQty = int.parse(newValue!);
                      },
                    ),
                  ),

                  Expanded(
                    child: DropdownButtonFormField(
                      initialValue: _selectedCategory,
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      dropdownColor: Theme.of(context).colorScheme.onSecondary,
                      items: [
                        ...categories.values.map(
                          (item) => DropdownMenuItem(
                            value: item,
                            child: Row(
                              spacing: 10,
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(color: item.color),
                                ),
                                Text(
                                  item.categoryName,
                                  style: Theme.of(context).textTheme.bodyLarge!
                                      .copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        // print(value.categoryName)
                        setState(() {
                          _selectedCategory = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                spacing: 10,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: isSending
                        ? null
                        : () {
                            _formKey.currentState!.reset();
                          },
                    child: Text("Reset"),
                  ),
                  ElevatedButton(
                    onPressed: isSending ? null : _handleSubmitForm,
                    child: isSending
                        ? SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(),
                          )
                        : Text("Add Item"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
