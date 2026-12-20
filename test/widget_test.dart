import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hostelsafe/main.dart';
import 'package:hostelsafe/services/hostel_safe_store.dart';

void main() {
  testWidgets('Student can login, submit late request, and mark safe',
      (WidgetTester tester) async {
    final store = HostelSafeStore(enablePersistence: false);
    await tester.pumpWidget(HostelSafeApp(store: store));

    // Fill demo student credentials and log in.
    await tester.ensureVisible(find.text('Fill Student'));
    await tester.tap(find.text('Fill Student'));
    await tester.pump();
    await tester.ensureVisible(find.text('Login as Student'));
    await tester.tap(find.text('Login as Student'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Aarav Sharma'), findsOneWidget);
    expect(find.text('Pending (1)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);

    // Navigate to Late Return Request form and submit a new request.
    await tester.ensureVisible(find.text('New Late Return Request'));
    await tester.tap(find.text('New Late Return Request'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField),
      'Attending late coding workshop',
    );
    await tester.ensureVisible(find.text('11:30 PM'));
    await tester.tap(find.text('11:30 PM'));
    await tester.pump();
    await tester.ensureVisible(find.text('Submit Request'));
    await tester.tap(find.text('Submit Request'));
    await tester.pumpAndSettle();

    expect(find.text('Pending (2)'), findsOneWidget);
    expect(find.text('Attending late coding workshop'), findsWidgets);

    // Confirm safe arrival from the active banner.
    await tester.ensureVisible(find.text("I'm Safe — Reached Hostel"));
    await tester.tap(find.text("I'm Safe — Reached Hostel"));
    await tester.pumpAndSettle();

    expect(find.text('Pending (1)'), findsOneWidget);
    expect(find.text('Completed (2)'), findsOneWidget);
  });

  testWidgets('Student can register a new account',
      (WidgetTester tester) async {
    final store = HostelSafeStore(enablePersistence: false);
    await tester.pumpWidget(HostelSafeApp(store: store));

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Meera Krishnan');
    await tester.enterText(fields.at(1), 'Block C');
    await tester.enterText(fields.at(2), '308');
    await tester.enterText(fields.at(3), 'meera@hostelsafe.edu');
    await tester.enterText(fields.at(4), 'secret123');

    await tester.ensureVisible(find.text('Create Student Account'));
    await tester.tap(find.text('Create Student Account'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Meera Krishnan'), findsOneWidget);
    expect(find.text('Block C • Room 308'), findsOneWidget);
  });

  testWidgets('Warden can view pending and completed student requests',
      (WidgetTester tester) async {
    final store = HostelSafeStore(enablePersistence: false);
    await tester.pumpWidget(HostelSafeApp(store: store));

    await tester.ensureVisible(find.text('Fill Warden'));
    await tester.tap(find.text('Fill Warden'));
    await tester.pump();
    await tester.ensureVisible(find.text('Login as Warden'));
    await tester.tap(find.text('Login as Warden'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Warden Verma'), findsOneWidget);
    expect(find.text('Pending (2)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Priya Nair'), findsOneWidget);

    // Switch to Completed tab via bottom navigation bar.
    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.text('Inter-college hackathon wrap-up'), findsOneWidget);
  });
}
