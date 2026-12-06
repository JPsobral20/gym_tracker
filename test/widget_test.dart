import 'package:flutter_test/flutter_test.dart';
import 'package:gym_tracker/app/app.dart';

void main() {
  testWidgets('Gym Tracker app launches', (tester) async {
    await tester.pumpWidget(const GymTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome back!'), findsOneWidget);
  });
}