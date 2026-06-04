import 'package:flutter/foundation.dart';

class SettingsProvider extends ChangeNotifier {
  bool shareOnlyWhenTraveling = true;
  bool showAlternativePaths = true;
  bool darkMap = false;

  void setShareOnlyWhenTraveling(bool value) {
    shareOnlyWhenTraveling = value;
    notifyListeners();
  }

  void setShowAlternativePaths(bool value) {
    showAlternativePaths = value;
    notifyListeners();
  }

  void setDarkMap(bool value) {
    darkMap = value;
    notifyListeners();
  }
}
