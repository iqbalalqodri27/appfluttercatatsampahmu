import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_page.dart';
import 'inputsampah.dart';
import 'list_sampah.dart';
import 'dashboard_page.dart';
import 'login_page.dart';
import 'export_page.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  WebView.platform = AndroidWebView();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => LoginRegisterPage(),
        '/home': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, String>;

          return HomePage(
            userId: args['userId']!,
            namaUser: args['namaUser']!,
          );
        },
      },
    );
  }
}

// ===========================
//       SPLASH SCREEN
// ===========================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkAuth();
  }

  Future<void> checkAuth() async {
    final prefs = await SharedPreferences.getInstance();

    final userId =
        prefs.getString("user_id") ?? prefs.getInt("user_id")?.toString();
    final namaUser = prefs.getString("name");

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    if (userId != null && namaUser != null) {
      Navigator.pushReplacementNamed(
        context,
        '/home',
        arguments: {
          'userId': userId,
          'namaUser': namaUser,
        },
      );
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

// ===========================
//        HOME PAGE
// ===========================
class HomePage extends StatefulWidget {
  final String userId;
  final String namaUser;

  const HomePage({
    super.key,
    required this.userId,
    required this.namaUser,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      InputSampahPage(
        userId: widget.userId,
        namaUser: widget.namaUser,
      ),
      ListSampahPage(userId: widget.userId),
      DashboardPage(userId: widget.userId),
      ExportPage(userId: widget.userId),
      ProfilePage(userId: widget.userId),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "Input"),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "List"),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart), label: "Dashboard"),
          BottomNavigationBarItem(
              icon: Icon(Icons.picture_as_pdf), label: "Export"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
        ],
      ),
    );
  }
}
