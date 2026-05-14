import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pz_taxi_mobile/app/pz_taxi_app.dart';

void main() {
  testWidgets('App boots and shows splash branding', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PzTaxiApp()));
    expect(find.text('PZ Taxi'), findsOneWidget);
  });
}
