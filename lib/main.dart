import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:smart_tour_flutter/screens/splash_screen.dart';
import 'package:smart_tour_flutter/screens/home_screen.dart';
import 'package:smart_tour_flutter/screens/destination_explorer_screen.dart';
import 'package:smart_tour_flutter/screens/package_details_screen.dart';
import 'package:smart_tour_flutter/screens/booking_screen.dart';
import 'package:smart_tour_flutter/screens/my_booking_screen.dart';
import 'package:smart_tour_flutter/screens/chatbot_screen.dart';
import 'package:smart_tour_flutter/screens/about_screen.dart';
import 'package:smart_tour_flutter/screens/login_screen.dart';
import 'package:smart_tour_flutter/screens/signup_screen.dart';
import 'package:smart_tour_flutter/screens/profile_screen.dart';
import 'package:smart_tour_flutter/screens/favorites_screen.dart';
import 'package:smart_tour_flutter/screens/admin_dashboard.dart';
import 'package:smart_tour_flutter/services/auth_service.dart';
import 'package:smart_tour_flutter/services/firestore_service.dart';
import 'package:smart_tour_flutter/services/theme_provider.dart';
import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (kIsWeb) {
    // These values are extracted from your google-services.json
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCU3vbavImxfHis9OgnRxMNZzUvvHQOwvI",
        appId: "1:225253431860:web:1270c38eb26ad2dc91dfd8", // Note: Replace with your Web App ID from Firebase Console
        messagingSenderId: "225253431860",
        projectId: "smarttour-dd6f9",
        storageBucket: "smarttour-dd6f9.firebasestorage.app",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<FirestoreService>(create: (_) => FirestoreService()),
      ],
      child: const SmartTourApp(),
    ),
  );
}

class SmartTourApp extends StatelessWidget {
  const SmartTourApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Tour Management',
      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.light),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[900],
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthWrapper(),
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const HomeScreen(bookings: []),
        '/explorer': (context) => const DestinationExplorerScreen(),
        '/details': (context) => const PackageDetailsScreen(),
        '/booking': (context) => const BookingScreen(),
        '/mybookings': (context) => const MyBookingScreen(),
        '/chatbot': (context) => const ChatbotScreen(),
        '/about': (context) => const AboutScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/favorites': (context) => const FavoritesScreen(),
        '/admin_dashboard': (context) => const AdminDashboard(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final firestoreService = Provider.of<FirestoreService>(context);

    return StreamBuilder<User?>(
      stream: authService.user,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          User? user = snapshot.data;
          if (user == null) {
            return const SplashScreen();
          }
          
          return FutureBuilder<String>(
            future: firestoreService.getUserRole(user.uid),
            builder: (context, roleSnapshot) {
              if (roleSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              if (roleSnapshot.data == 'admin') {
                return const AdminDashboard();
              }
              return const HomeScreen(bookings: []);
            },
          );
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
