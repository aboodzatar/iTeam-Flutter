import 'package:flutter/material.dart';

class MySearchBar extends StatelessWidget {
  final String hintText;
  final ValueChanged<String> onTextChanged;

  const MySearchBar({
    Key? key,
    required this.hintText,
    required this.onTextChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        onChanged: onTextChanged,
        decoration: InputDecoration(
          labelText: hintText,
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
