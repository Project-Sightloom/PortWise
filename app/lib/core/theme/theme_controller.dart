import 'package:material_ui/material_ui.dart';

class ThemeController extends ChangeNotifier {
  ThemeController({required this.mode, required this.save});

  ThemeMode mode;
  final Future<void> Function(ThemeMode) save;
  bool saving = false;

  Future<void> restore(Future<ThemeMode> Function() read) async {
    final initial = mode;
    final stored = await read();
    if (saving || initial != mode || stored == mode) return;
    mode = stored;
    notifyListeners();
  }

  Future<bool> select(ThemeMode next) async {
    if (saving) return false;
    if (next == mode) return true;
    saving = true;
    notifyListeners();
    try {
      await save(next);
      mode = next;
      return true;
    } on Exception {
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
