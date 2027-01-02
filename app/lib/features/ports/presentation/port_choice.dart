import '../../../core/storage/stored_value.dart';
import '../../../core/storage/text_store.dart';
import '../data/port_directory.dart';
import '../domain/port.dart';

/// The port the user picked by hand, kept on the device.
class PortChoice extends StoredValue<Port?> {
  PortChoice(TextStore store) : super(store, null);

  static const key = 'home.port';

  /// A code that is no longer listed means no port, not an error.
  @override
  Port? decode(Object? json) =>
      portDirectory.where((port) => port.code == json).firstOrNull;

  @override
  Object? encode(Port? value) => value?.code;

  void choose(Port? port) => update(port);
}
