import 'package:flutter/material.dart';

// theme
import "../core/AppTheme.dart";

// core
import "../core/UserSession.dart";

// screens
import "./login_page.dart";
import "./dashboard_page.dart";
import "./item_page.dart";
import "./calculation_page.dart";
import "./settings_page.dart";

class ScreenContainer extends StatefulWidget {
  const ScreenContainer({super.key});

  @override
  State<ScreenContainer> createState() => _ScreenContainer();
}

class _ScreenContainer extends State<ScreenContainer> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = const [
      DashboardScreen(),
      ItemScreen(),
      CalculationScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(int.parse(AppTheme.primaryBackground)),
        surfaceTintColor: Colors.transparent,
        title: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 10.0,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              spacing: 10.0,
              children: [
                Image.asset(
                  'lib/assets/images/app_logo.png',
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                ),
                Text(
                  "WAT",
                  style: TextStyle(
                    color: Color(int.parse(AppTheme.secondaryColor)),
                    fontSize: 32.0,
                    fontWeight: FontWeight.w900,
                    fontFamily: "Source Sans Pro",
                  ),
                ),
              ],
            ),
          ],
        ),
        elevation: 4,
        scrolledUnderElevation: 4.0,
        shadowColor: Colors.black26,
      ),
      body: screens[_selected],

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, -1),
            ),
          ],
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            iconTheme: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return IconThemeData(
                  color: Color(int.parse(AppTheme.primaryColor)),
                );
              }
              return IconThemeData(
                color: Color(int.parse(AppTheme.secondaryColor)),
              );
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return TextStyle(
                  color: Color(int.parse(AppTheme.primaryColor)),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                );
              }
              return TextStyle(
                color: Color(int.parse(AppTheme.secondaryColor)),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              );
            }),
          ),
          child: NavigationBar(
            height: 60,
            elevation: 4,
            backgroundColor: Color(int.parse(AppTheme.primaryBackground)),
            indicatorColor: Colors.transparent,
            selectedIndex: _selected,
            onDestinationSelected: (index) {
              setState(() {
                _selected = index;
              });
            },
            destinations: [
              NavigationDestination(icon: Icon(Icons.home), label: "Home"),
              NavigationDestination(
                icon: Icon(Icons.add_circle),
                label: "Manage Items",
              ),
              NavigationDestination(
                icon: Icon(Icons.calculate),
                label: "Calculation",
              ),
              NavigationDestination(
                icon: Icon(Icons.settings),
                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
