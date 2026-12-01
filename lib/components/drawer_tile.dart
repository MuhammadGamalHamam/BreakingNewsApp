import 'package:flutter/material.dart';

/// A single row for a navigation drawer.
///
/// Kept for compatibility; the current app uses a bottom
/// navigation bar instead of a drawer, so this widget is unused.
class DrawerTile extends StatelessWidget {
  const DrawerTile({
    super.key,
    required this.icon,
    required this.name,
    this.onTap,
  });

  final Icon icon;
  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        leading: icon,
        title: Text(
          name,
          style: const TextStyle(fontSize: 20),
        ),
        onTap: onTap,
      ),
    );
  }
}
