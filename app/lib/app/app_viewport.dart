import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Put the whole navigator, including menus, in one unobstructed pane.
class AppViewport extends StatelessWidget {
  const AppViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final overlay = dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    final bounds = Offset.zero & media.size;
    final panes = DisplayFeatureSubScreen.subScreensInBounds(
      bounds,
      DisplayFeatureSubScreen.avoidBounds(media),
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Rect? selected;
    for (final pane in panes) {
      if (pane.isEmpty) continue;
      final area = pane.width * pane.height;
      if (selected == null ||
          area > selected.width * selected.height ||
          (area == selected.width * selected.height &&
              (rtl ? pane.right > selected.right : pane.left < selected.left))) {
        selected = pane;
      }
    }
    final pane = selected ?? bounds;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: overlay.statusBarIconBrightness,
      ),
      child: ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            pane.left,
            pane.top,
            bounds.right - pane.right,
            bounds.bottom - pane.bottom,
          ),
          child: MediaQuery(
            data: media.removeDisplayFeatures(pane).copyWith(size: pane.size),
            child: child,
          ),
        ),
      ),
    );
  }
}
