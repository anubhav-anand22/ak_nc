import 'package:flutter/material.dart';
import '../utils/enum/LatestPopular.dart';

class Latestorpupular extends StatelessWidget {
  final LatestPopularEnum type;

  const Latestorpupular({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(type == LatestPopularEnum.Latest ? "Latest" : "Popular"),
      ),
      body: Center(child: Text('This is the Details Screen')),
    );
  }
}
