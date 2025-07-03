// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:expense_management/desktop_dashboard.dart';
import 'package:expense_management/expense_provider.dart';
import 'package:expense_management/mobile_dashboard.dart';
import 'package:expense_management/tablet_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:expense_management/hive_services.dart';
import 'package:expense_management/login.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const ExpenseManagementApp());
  configLoading();
}

void configLoading() {
  EasyLoading.instance
    ..displayDuration = const Duration(milliseconds: 2000)
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle
    ..loadingStyle = EasyLoadingStyle.dark
    ..indicatorSize = 45.0
    ..radius = 10.0
    ..progressColor = Colors.yellow
    ..backgroundColor = Colors.green
    ..indicatorColor = Colors.yellow
    ..textColor = Colors.yellow
    ..userInteractions = true
    ..dismissOnTap = false;
}

class ExpenseManagementApp extends StatelessWidget {
  const ExpenseManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ExpenseProvider())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Expense Management',
        theme: ThemeData(primarySwatch: Colors.indigo),
        builder: EasyLoading.init(),
        // home: DashboardScreen(),
        home: HiveService.getLogin() != null && HiveService.getLogin()!
            ? DashboardScreen()
            : LoginScreen(),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    var provider = Provider.of<ExpenseProvider>(context, listen: false);
    provider.getIncome();
    provider.getMonthlyExpenseAndIncome();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: ScreenTypeLayout.builder(
        mobile: (BuildContext context) => MobileDashboard(),
        tablet: (BuildContext context) => TabletDashboard(),
        desktop: (BuildContext context) => DesktopDashboard(),
      ),
    );
  }
}
