import 'package:flutter_test/flutter_test.dart';
import 'package:smart_plant_disease_detection/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: SmartPlantApp()),
    );
    // Verify the app renders at all.
    expect(find.text('Smart Plant'), findsOneWidget);
  });
}
