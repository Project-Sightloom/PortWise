import 'package:material_ui/material_ui.dart';

import 'trip_controller.dart';

/// Lets Home show the trip in progress.
class ActiveTripScope extends InheritedNotifier<TripController> {
  const ActiveTripScope({
    super.key,
    required TripController controller,
    required this.onOpen,
    required super.child,
  }) : super(notifier: controller);

  /// Opens the Plan Trip tab.
  final VoidCallback onOpen;

  static ActiveTripScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ActiveTripScope>();
}
