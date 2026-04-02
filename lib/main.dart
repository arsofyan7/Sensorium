import 'package:flutter/material.dart';
import 'core/services/background_service.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/services/sensor_service.dart';
import 'core/services/api_service.dart';
import 'core/services/state_manager.dart';
import 'core/services/dashboard_provider.dart';
import 'core/services/mission_provider.dart';
import 'core/services/hardware_service.dart';
import 'modules/explore/explore_screen.dart';
import 'modules/chat/chat_screen.dart';
import 'modules/module/module_library_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GhostModeService.initializeService();
  runApp(
    MultiProvider(
      providers: [
        Provider<ApiService>(
          create: (_) => ApiService(),
        ),
        Provider<SensorService>(
          create: (_) => SensorService(),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProxyProvider<SensorService, HardwareService>(
          create: (context) => HardwareService(Provider.of<SensorService>(context, listen: false)),
          update: (context, sensorService, previous) => previous ?? HardwareService(sensorService),
        ),
        ChangeNotifierProvider<StateManager>(
          create: (_) => StateManager(),
        ),
        ChangeNotifierProvider<DashboardProvider>(
          create: (_) => DashboardProvider(),
        ),
        ChangeNotifierProxyProvider2<SensorService, ApiService, MissionProvider>(
          create: (context) => MissionProvider(
            Provider.of<SensorService>(context, listen: false),
            Provider.of<ApiService>(context, listen: false),
          ),
          update: (context, sensor, api, previous) => 
            previous ?? MissionProvider(sensor, api),
        ),
      ],
      child: const SensoriumApp(),
    ),
  );
}

class SensoriumApp extends StatelessWidget {
  const SensoriumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sensorium AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00FFCC),
          brightness: Brightness.dark,
          primary: const Color(0xFF00FFCC),
          secondary: const Color(0xFF0099FF),
        ),
        textTheme: GoogleFonts.shareTechMonoTextTheme(
          ThemeData.dark().textTheme,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121212),
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const RootScreen(),
    );
  }
}

class RootScreen extends StatelessWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, dashboard, child) {
        return Scaffold(
          body: IndexedStack(
            index: dashboard.tabIndex,
            children: const [
              ExploreScreen(),
              ChatScreen(),
              ModuleLibraryScreen(),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: const Color(0xFF121212),
            selectedItemColor: const Color(0xFF00FFCC),
            unselectedItemColor: Colors.white54,
            currentIndex: dashboard.tabIndex,
            onTap: (index) => dashboard.setTabIndex(index),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard),
                label: 'EXPLORE',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.smart_toy),
                label: 'INTELLIGENCE',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.apps_rounded),
                label: 'LIBRARY',
              ),
            ],
          ),
        );
      },
    );
  }
}
