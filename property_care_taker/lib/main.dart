import 'package:flutter/material.dart';
import 'package:property_care_taker/Dashboard/notifications_screen.dart';
import 'package:property_care_taker/Dashboard/profile_screen.dart';
import 'package:property_care_taker/Dashboard/setting_screen.dart';
import 'package:property_care_taker/Providers/property_provider.dart';
import 'package:provider/provider.dart';
import 'Screens/splash_screen.dart';

void main() {
  runApp( ChangeNotifierProvider(
      create: (_) => PropertyProvider(),
      child: const MyApp(), 
    ),
  );
}

class MyApp extends StatelessWidget {   
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue, 
      ),
      initialRoute: '/',
  routes: {
    '/notification': (context) => NotificationsScreen(),
    '/profile': (context) => ProfileScreen(),
    //'/properties': (context) => PropertiesScreen(),
    //'/tenants': (context) => TenantsScreen(),
    '/settings': (context) => SettingScreen(),
    //'/help': (context) => HelpScreen(),
    //'/logout': (context) => LogoutScreen(),
  },
      home: SplashScreen(),
    );
  }
}
