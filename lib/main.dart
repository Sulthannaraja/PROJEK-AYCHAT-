
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:myapp/core/constants/theme.dart';
import 'package:myapp/core/providers/financial_provider.dart';
import 'package:myapp/core/providers/profile_provider.dart';
import 'package:myapp/core/providers/theme_provider.dart';
import 'package:myapp/firebase_options.dart';
import 'package:myapp/presentation/screens/auth/auth_wrapper.dart';
import 'package:provider/provider.dart';
import 'dart:developer' as developer;

void main() {
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await initializeDateFormatting('id_ID', null);
    runApp(const MyApp());
  }, (error, stack) {
    developer.log('Caught unhandled error', error: error, stackTrace: stack);
    runApp(ErrorDisplayApp(error: error));
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FinancialProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        StreamProvider<User?>.value(
          value: FirebaseAuth.instance.authStateChanges().handleError((error) {
            developer.log('Error in authStateChanges stream', error: error);
            return null;
          }),
          initialData: null,
        )
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Financial App',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const AuthWrapper(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

class ErrorDisplayApp extends StatelessWidget {
  final Object error;

  const ErrorDisplayApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Maaf, terjadi kesalahan saat memulai aplikasi.\nCoba muat ulang halaman atau periksa koneksi internet Anda.\n\nError: ${error.toString()}',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
