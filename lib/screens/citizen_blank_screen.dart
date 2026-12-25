import 'package:flutter/material.dart';

import '../widgets/header.dart';

class CitizenBlankScreen extends StatelessWidget {
  const CitizenBlankScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Title(
      title: title,
      color: Theme.of(context).colorScheme.primary,
      child: const Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppHeader(showSos: true),
            ],
          ),
        ),
      ),
    );
  }
}
