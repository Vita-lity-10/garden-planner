import 'package:flutter/material.dart';

/// Каркас екрана: прокручуваний вміст із відступами.
/// Нижня панель навігації знаходиться в MainShell і тут не повторюється.
class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: children,
        ),
      ),
    );
  }
}
