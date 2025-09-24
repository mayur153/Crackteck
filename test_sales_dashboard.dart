import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'frontend/lib/screens/sales_person/sales_person_dashboard_screen.dart';

void main() {
  runApp(TestSalesDashboardApp());
}

class TestSalesDashboardApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Test Sales Dashboard',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: SalesPersonDashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
