// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pantry_pod/main.dart';
import 'package:pantry_pod/models/pantry_controller.dart';
import 'package:pantry_pod/screens/pantry_shell.dart';
import 'package:pantry_pod/theme/pantry_theme.dart';
import 'package:pantry_pod/widgets/grocery_list_view.dart';
import 'package:pantry_pod/widgets/recipe_vault_view.dart';

void main() {
  void setDesktopSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets(
    'serving-size stepper updates scaled ingredient quantities live',
    (
      tester,
    ) async {
      setDesktopSize(tester);
      final controller = InMemoryPantryController(seedDemoData: true);
      addTearDown(controller.dispose);

      final recipe = controller.recipes.firstWhere(
        (r) => r.title == 'Miso Lemon Seared Salmon',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: PantryTheme.dark(),
          home: Scaffold(
            body: SizedBox(
              width: 440,
              height: 900,
              child: RecipeDetailInspector(
                controller: controller,
                recipe: recipe,
                onClose: () {},
                onEdit: () {},
                onDelete: () {},
                onNotify: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Base servings = 2, Salmon Fillet = 320 g
      expect(find.text('2 servings'), findsOneWidget);
      expect(find.text('320 g'), findsOneWidget);

      // Tap 2x preset chip -> 4 servings, Salmon Fillet scales to 640 g
      await tester.tap(find.text('2x'));
      await tester.pumpAndSettle();
      expect(find.text('4 servings'), findsOneWidget);
      expect(find.text('640 g'), findsOneWidget);

      // Tap + stepper -> 5 servings, Salmon Fillet scales to 800 g
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      expect(find.text('5 servings'), findsOneWidget);
      expect(find.text('800 g'), findsOneWidget);
    },
  );

  testWidgets('grocery list groups items by aisle and COMPLETED section', (
    tester,
  ) async {
    setDesktopSize(tester);
    final controller = InMemoryPantryController(seedDemoData: true);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: PantryTheme.dark(),
        home: Scaffold(
          body: GroceryListView(
            controller: controller,
            items: controller.groceryItems,
            onNotify: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PRODUCE'), findsOneWidget);
    expect(find.text('PANTRY'), findsOneWidget);
    expect(find.text('BAKERY'), findsOneWidget);
    expect(find.text('COMPLETED'), findsOneWidget);
    expect(find.text('Move Checked to Pantry'), findsOneWidget);
  });

  testWidgets('empty vault states render cleanly across all three tabs', (
    tester,
  ) async {
    setDesktopSize(tester);
    final controller = InMemoryPantryController(seedDemoData: false);
    addTearDown(controller.dispose);

    await tester.pumpWidget(PantryPodApp(controller: controller));
    await tester.pumpAndSettle();

    // Recipe Vault empty state
    expect(find.text('No matching recipes'), findsOneWidget);
    expect(find.text('0 recipes • 0 pantry items • 0 to buy'), findsOneWidget);

    // Smart Grocery List empty state
    await tester.tap(find.text('Smart Grocery List'));
    await tester.pumpAndSettle();
    expect(find.text('Your grocery list is clear'), findsOneWidget);

    // Pantry Inventory empty state
    await tester.tap(find.text('Pantry Inventory'));
    await tester.pumpAndSettle();
    expect(find.text('No pantry items match'), findsOneWidget);
    expect(find.byType(PantryShell), findsOneWidget);
  });
}
