import 'package:contact_app/core/app_theme.dart';
import 'package:contact_app/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Home screen starts empty, adds contacts, hides Add FAB at 6, and deletes',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.theme,
          home: const HomeScreen(),
        ),
      );

      expect(find.text('There is No Contacts Added Here'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);

      for (var i = 1; i <= 6; i++) {
        await tester.tap(find.byWidgetPredicate(
          (w) => w is FloatingActionButton && w.heroTag == 'add_contact_fab',
        ));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Enter User Name'),
          'User $i',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Enter User Email'),
          'user$i@example.com',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Enter User Phone'),
          '+20100000000$i',
        );
        await tester.pump();

        await tester.tap(find.widgetWithText(ElevatedButton, 'Enter user'));
        await tester.pumpAndSettle();
      }

      // Empty message is gone
      expect(find.text('There is No Contacts Added Here'), findsNothing);
      expect(find.text('User 1'), findsOneWidget);

      // At 6 contacts, Add FAB is hidden and only Delete-Last FAB remains
      expect(
        find.byWidgetPredicate(
          (w) => w is FloatingActionButton && w.heroTag == 'add_contact_fab',
        ),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is FloatingActionButton && w.heroTag == 'delete_last_fab',
        ),
        findsOneWidget,
      );

      // Delete last contact via red FAB -> Add FAB reappears
      await tester.tap(find.byWidgetPredicate(
        (w) => w is FloatingActionButton && w.heroTag == 'delete_last_fab',
      ));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) => w is FloatingActionButton && w.heroTag == 'add_contact_fab',
        ),
        findsOneWidget,
      );

      // Delete first contact via card Delete button
      await tester.tap(find.text('Delete').first);
      await tester.pumpAndSettle();
      expect(find.text('User 1'), findsNothing);
    },
  );
}
