import 'package:flutter/material.dart';

PreferredSizeWidget buildAppBar(String title) {
  return AppBar(
    title: Text(title),
    backgroundColor: Colors.green.shade700,
    elevation: 6,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
    ),
  );
}
