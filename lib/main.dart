import 'package:chalbazar_final/screens/login_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Add comprehensive error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    print('🚨 FLUTTER ERROR: ${details.exception}');
    if (details.stack != null) {
      print('📋 STACK TRACE: ${details.stack}');
    }
  };
  
  try {
    print('🔧 Loading environment variables...');
    await dotenv.load(fileName: ".env");
    
    final supabaseUrl = dotenv.env['SUPABASE_URL'];
    final supabaseKey = dotenv.env['SUPABASE_ANON_KEY'];
    
    print('🔗 Supabase URL: $supabaseUrl');
    print('🔑 Supabase Key: ${supabaseKey != null ? 'Loaded' : 'NULL'}');
    
    if (supabaseUrl == null || supabaseKey == null) {
      throw Exception('Missing Supabase credentials in .env file');
    }
    
    print('🚀 Initializing Supabase...');
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseKey,
    );
    print('✅ Supabase initialized successfully');
    
  } catch (e) {
    print('❌ SUPABASE INIT ERROR: $e');
    // Fallback to direct initialization
    print('🔄 Trying fallback initialization...');
    await Supabase.initialize(
      url: 'https://tdyjuxiihastzpjdcywm.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRkeWp1eGlpaGFzdHpwamRjeXdtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkwMDkzMzcsImV4cCI6MjA3NDU4NTMzN30.TO0iw7Vo9edgaJONzD0I6BfT8QLPbkFdFMsp_JfzcIM',
    );
    print('✅ Supabase initialized with fallback');
  }
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'চালবাজার',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: SafeApp(), // Use safe wrapper
      debugShowCheckedModeBanner: false,
    );
  }
}

// Safe wrapper to catch any errors in the home page
class SafeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      child: Builder(
        builder: (context) {
          try {
            return LoginPage(); // Your actual login page
          } catch (e) {
            print('❌ LOGIN PAGE ERROR: $e');
            return ErrorScreen(error: e.toString());
          }
        },
      ),
    );
  }
}

// Fallback error screen
class ErrorScreen extends StatelessWidget {
  final String error;
  
  const ErrorScreen({Key? key, required this.error}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red),
              SizedBox(height: 20),
              Text(
                'অ্যাপ লোড হতে সমস্যা হচ্ছে',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                'দয়া করে অ্যাপ বন্ধ করে আবার চালু করুন',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              SizedBox(height: 20),
              Text(
                'Error: $error',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  // Try to navigate to login page again
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => SafeApp()),
                  );
                },
                child: Text('আবার চেষ্টা করুন'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}