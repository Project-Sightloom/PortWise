import 'package:material_ui/material_ui.dart';

class ThemeController extends ChangeNotifier {
  ThemeController({required this.mode, required this.save});

  ThemeMode mode;
  final Future<void> Function(ThemeMode) save;
  bool saving = false;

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
