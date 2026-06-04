import 'package:flutter_test/flutter_test.dart';
import 'package:ubacion_en_tiempo_real/main.dart';

void main() {
  testWidgets('BusTracker app starts on splash screen', (tester) async {
    await tester.pumpWidget(MyApp());

    expect(find.text('BusTracker Comunitario'), findsOneWidget);
  });
}
