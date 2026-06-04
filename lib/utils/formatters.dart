import 'package:intl/intl.dart';

class Formatters {
  static final _timeFormatter = DateFormat('HH:mm:ss');

  static String time(DateTime value) => _timeFormatter.format(value);

  static String speed(double metersPerSecond) {
    final kmh = metersPerSecond * 3.6;
    return '${kmh.toStringAsFixed(1)} km/h';
  }

  static String coordinate(double value) => value.toStringAsFixed(6);
}
