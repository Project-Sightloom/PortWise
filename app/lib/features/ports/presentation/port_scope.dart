import 'package:material_ui/material_ui.dart';

import 'port_choice.dart';

/// One port selection for Home, Explore and Plan.
class PortScope extends InheritedNotifier<PortChoice> {
  const PortScope({super.key, required PortChoice choice, required super.child})
    : super(notifier: choice);
  static PortChoice? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PortScope>()?.notifier;
}
