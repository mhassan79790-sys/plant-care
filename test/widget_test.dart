import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Import the screen we want to test
import 'package:plant_new/screens/home_screen.dart';
// Import the card widget to find it in the test
import 'package:plant_new/screens/plant_card.dart';

void main() {
  testWidgets('HomeScreen full integration test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text('My Garden'), findsOneWidget);

    // Verify the header
    expect(find.text('Hello, Planter! 👋'), findsOneWidget);

    // Verify the StatsCards are present
    expect(find.text('Total Plants'), findsOneWidget);
    expect(find.text('Plants to Water'), findsOneWidget);
    expect(find.text('Garden Health'), findsOneWidget);

    // 3. Verify the mock plants are listed
    // This data comes from the _HomeScreenState's mock list
    expect(find.text('Monty'), findsOneWidget);
    expect(find.text('Susie'), findsOneWidget);
    expect(find.text('Fern'), findsOneWidget);

    // 4. Verify the state-dependent header text.
    // Based on the mock data, 'Fern' is overdue, so the count is 1.
    expect(find.text('You have 1 plants that need water today.'), findsOneWidget);

    // 5. Find and tap the "Water" button for the overdue plant.

    // Find the specific ModernPlantCard widget that contains the text 'Fern'
    final fernCardFinder = find.widgetWithText(ModernPlantCard, 'Fern');
    expect(fernCardFinder, findsOneWidget);

    // Find the 'Water' button *within* that specific card
    final waterButtonFinder = find.descendant(
      of: fernCardFinder,
      matching: find.text('Water'),
    );
    expect(waterButtonFinder, findsOneWidget);

    // Tap the 'Water' button
    await tester.tap(waterButtonFinder);

    // Rebuild the widget tree after the state change (e.g., setState)
    // and wait for animations (like the SnackBar) to finish.
    await tester.pumpAndSettle();

    // 6. Verify the state has changed correctly.

    // Verify the SnackBar appears after watering
    expect(find.text('Watered Fern! ✨'), findsOneWidget);

    // Verify the header text updated, as there are no more plants to water
    expect(find.text('Your plants are all happy and watered!'), findsOneWidget);

    // Verify the old header text is gone
    expect(find.text('You have 1 plants that need water today.'), findsNothing);
  });
}