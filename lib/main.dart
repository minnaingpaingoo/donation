import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pgw_sdk/models/api_environment.dart';
import 'package:pgw_sdk/pgw_sdk.dart';
import 'modules/payment/views/payment_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PGWSDK.initialize(APIEnvironment.Sandbox); // Always sandbox for testing
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fundraising Payment',
      home: PaymentScreen(),
    );
  }
}
