import 'package:dalyria/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Dalyria theme builds and shows Arabic text in RTL',
      (WidgetTester tester) async {
    // Build a small app with our theme. It does not use Supabase.
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Center(child: Text('دليريا')),
          ),
        ),
      ),
    );

    // The Arabic text is on the screen.
    expect(find.text('دليريا'), findsOneWidget);
  });
}