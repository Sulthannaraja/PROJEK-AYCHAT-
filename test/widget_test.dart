
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/core/providers/financial_provider.dart';
import 'package:myapp/core/providers/profile_provider.dart';
import 'package:myapp/core/providers/theme_provider.dart';
import 'package:myapp/presentation/screens/main_screen.dart';
import 'package:myapp/presentation/screens/profile_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('MainScreen has a title and a floating action button', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FinancialProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: const MaterialApp(home: MainScreen()),
      ),
    );

    // Verify that our screen has a title.
    expect(find.text('Laporan Keuangan'), findsOneWidget);

    // Verify that our screen has a floating action button.
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('ProfileScreen shows user name and email', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FinancialProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );

    // Verify that the user's name and email are displayed.
    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('guest@example.com'), findsOneWidget);
  });
}
