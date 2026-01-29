import 'package:flutter/material.dart';

class Logo extends StatelessWidget {
  final double width;

  const Logo({super.key, required this.width});

  @override
  Widget build(BuildContext context) {
    return Image.asset("assets/iTeam.png", width: width);
  }
}
