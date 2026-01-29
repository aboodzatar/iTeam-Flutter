import 'package:flutter/material.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/logo.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MyAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.lightGreen,
      actions: [Logo(width: 70)],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  // AppBar height + TabBar height (adjust as needed)
}
