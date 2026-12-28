import 'package:flutter/material.dart';

/// شريط الصفحة: عنوان وسطر وصف (`page-header` في الويب).
class StbPageBar extends StatelessWidget implements PreferredSizeWidget {
  const StbPageBar({
    required this.title,
    this.subtitle,
    this.actions,
    this.bottom,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(
    (subtitle == null ? kToolbarHeight : 68) +
        (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppBar(
      toolbarHeight: subtitle == null ? kToolbarHeight : 68,
      actions: actions,
      bottom: bottom,
      title: Row(
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: textTheme.titleLarge),
                if (subtitle != null)
                  Text(subtitle!, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
