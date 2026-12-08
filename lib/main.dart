import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'providers/reply_provider.dart';
import 'screens/splash_screen.dart';
import 'services/database_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = DatabaseService();
  final provider = ReplyProvider(database)..load();
  runApp(CustomerRepliesApp(provider: provider));
}

class CustomerRepliesApp extends StatefulWidget {
  const CustomerRepliesApp({required this.provider, super.key});

  final ReplyProvider provider;

  @override
  State<CustomerRepliesApp> createState() => _CustomerRepliesAppState();
}

class _CustomerRepliesAppState extends State<CustomerRepliesApp> {
  Locale _locale = const Locale('ar');

  void _toggleLocale() {
    setState(() {
      _locale =
          _locale.languageCode == 'ar'
              ? const Locale('en')
              : const Locale('ar');
    });
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: widget.provider,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quick Replies',
      theme: AppTheme.light,
      locale: _locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder:
          (context, child) => Directionality(
            textDirection:
                _locale.languageCode == 'ar'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          ),
      home: SplashScreen(onToggleLocale: _toggleLocale),
    ),
  );
}
