import 'package:flutter/material.dart';

// core
import "../core/AppTheme.dart";
import "../core/TokenStorage.dart";

// screens
import "./register_page.dart";
import "./login_page.dart";

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreen();
}

class _WelcomeScreen extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.sizeOf(context).width;
    double inputMaxWidth = screenWidth * 0.7;

    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 100.0,
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 10.0,
                  children: [
                    Image.asset('lib/assets/images/app_logo.png'),
                    Text.rich(
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        fontFamily: "Source Sans Pro",
                      ),
                      TextSpan(
                        text: 'W',
                        style: TextStyle(
                          color: Color(int.parse(AppTheme.secondaryColor)),
                        ),
                        children: [
                          TextSpan(
                            text: 'att-',
                            style: TextStyle(
                              color: Color(int.parse(AppTheme.primaryColor)),
                            ),
                            children: [
                              TextSpan(
                                text: 'A',
                                style: TextStyle(
                                  color: Color(
                                    int.parse(AppTheme.secondaryColor),
                                  ),
                                ),
                                children: [
                                  TextSpan(
                                    text: '-',
                                    style: TextStyle(
                                      color: Color(
                                        int.parse(AppTheme.primaryColor),
                                      ),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'T',
                                        style: TextStyle(
                                          color: Color(
                                            int.parse(AppTheme.secondaryColor),
                                          ),
                                        ),
                                        children: [
                                          TextSpan(
                                            text: 'racker',
                                            style: TextStyle(
                                              color: Color(
                                                int.parse(
                                                  AppTheme.primaryColor,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    spacing: 20.0,
                    children: [
                      SizedBox(
                        width: inputMaxWidth,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            textStyle: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              fontFamily: "Source Sans Pro",
                            ),
                            backgroundColor: Color(
                              int.parse(AppTheme.primaryColor),
                            ),
                            foregroundColor: Color(
                              int.parse(AppTheme.primaryBackground),
                            ),
                            fixedSize: Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text("Login to Account"),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(
                        width: inputMaxWidth,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            textStyle: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              fontFamily: "Source Sans Pro",
                            ),
                            backgroundColor: Color(
                              int.parse(AppTheme.secondaryBackground),
                            ),
                            foregroundColor: Color(
                              int.parse(AppTheme.secondaryColor),
                            ),
                            fixedSize: Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text("Create an Account"),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterPage(),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(
                        width: inputMaxWidth,
                        child: Row(
                          spacing: 10.0,
                          children: [
                            Expanded(
                              child: Divider(
                                height: 10,
                                thickness: 0.5,
                                color: Color(int.parse(AppTheme.secondaryColor))
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            Text(
                              "or",
                              style: TextStyle(
                                fontFamily: "Source Sans Pro",
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Color(int.parse(AppTheme.secondaryColor))
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                height: 10,
                                thickness: 0.5,
                                color: Color(int.parse(AppTheme.secondaryColor))
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(
                        width: inputMaxWidth,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            textStyle: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              fontFamily: "Source Sans Pro",
                            ),
                            backgroundColor: Color(
                              int.parse(AppTheme.primaryBackground),
                            ),
                            foregroundColor: Color(
                              int.parse(AppTheme.primaryColor),
                            ),
                            fixedSize: Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: Color(int.parse(AppTheme.primaryColor)),
                                width: 1.5,
                              ),
                            ),
                          ),
                          child: Text("Sign in with other"),
                          onPressed: () {
                            print("You clicked the login button.");
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
