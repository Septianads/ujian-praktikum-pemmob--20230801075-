import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'models/ticket.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'screens/splash_screen.dart';
import 'screens/ticket_shell.dart';
import 'theme/app_theme.dart';
import 'l10n/app_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('en');
  bool _isDark = false;
  bool _loading = true;

  List<Ticket> _tickets = [];

  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    List<Ticket> data = await _storage.loadTickets();

    if (data.isEmpty) {
      try {
        data = await _api.getTickets();
        await _storage.saveTickets(data);
      } catch (e) {
        debugPrint('API error: $e');
      }
    }

    if (!mounted) return;

    setState(() {
      _tickets = data;
      _loading = false;
    });
  }

  void _changeLanguage(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  void _toggleTheme() {
    setState(() {
      _isDark = !_isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'IT Support Tickets',

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      themeMode: _isDark
          ? ThemeMode.dark
          : ThemeMode.light,

      locale: _locale,

      supportedLocales:
      AppLocalizations.supportedLocales,

      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      home: Builder(
        builder: (context) {
          return SplashScreen(
            onEnter: () {
              if (_loading) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Loading tickets, please wait...'),
                  ),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TicketShell(
                    initialTickets: _tickets,
                    locale: _locale,
                    onLanguageChanged: _changeLanguage,
                    isDark: _isDark,
                    onThemeChanged: _toggleTheme,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}