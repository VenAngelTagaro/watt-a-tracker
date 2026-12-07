import "package:flutter/material.dart";

// core
import "../core/AppTheme.dart";
import "../core/UserSession.dart";

// screens
import "./login_page.dart";

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreen();
}

class _SettingsScreen extends State<SettingsScreen> {
  String get fullName =>
      "${UserSession.firstName ?? ""} ${UserSession.lastName ?? ""}".trim();

  Future<void> logout() async {
    await UserSession.clearSession(); // wipes the memory data and saved token

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14.0,
          children: [
            Text(
              "Settings",
              style: TextStyle(
                fontSize: 24.0,
                color: Color(int.parse(AppTheme.secondaryColor)),
                fontFamily: "Source Sans Pro",
                fontWeight: FontWeight.w900,
              ),
            ),

            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Color(0xFF333333),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4.0,
                children: [
                  Text(
                    "Name",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontFamily: "Source Sans Pro",
                    ),
                  ),
                  Text(
                    fullName.isEmpty ? "—" : fullName,
                    style: TextStyle(
                      color: Color(int.parse(AppTheme.secondaryColor)),
                      fontSize: 24,
                      fontFamily: "Source Sans Pro",
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  textStyle: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    fontFamily: "Source Sans Pro",
                  ),
                  backgroundColor: Color(int.parse(AppTheme.primaryColor)),
                  foregroundColor: Color(int.parse(AppTheme.primaryBackground)),
                  fixedSize: Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: logout,
                child: Text("Logout"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
