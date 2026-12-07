import 'package:flutter/material.dart';

// core
import "../core/AppTheme.dart";
import "../core/TokenStorage.dart";
import "../core/UserSession.dart";

// screens
import "./register_page.dart";
import "./screen_container.dart";

// components
import "../components/statusSnackBar.dart";

// httpp
import "package:dio/dio.dart";

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreen();
}

class _LoginScreen extends State<LoginScreen> {
  String _email = "";
  String _password = "";

  final dio = Dio();

  Future<void> login(context) async {
    try {
      Response response = await dio.post(
        "${UserSession.baseUrl}/api/auth/login",
        data: {"email": _email, "password": _password},
      );

      if (!response.data["success"]) {
        showStatusBanner(context, [
          response.data?["message"] ?? "Error",
        ], false);
        return;
      }

      await UserSession.start(
        response.data["token"],
        Map<String, dynamic>.from(response.data["user"]),
      );

      showStatusBanner(context, response.data["message"], true);

      await Future.delayed(const Duration(seconds: 3));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => ScreenContainer()),
        (Route<dynamic> route) => false,
      );
    } on DioException catch (e) {
      print(
        "LOGIN FAILED: ${e.response?.statusCode} ${e.response?.data} ${e.message}",
      );

      final data = e.response?.data;

      showStatusBanner(context, [
        data is Map ? (data["message"] ?? "Error") : "Can't reach the server.",
      ], false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.sizeOf(context).width;
    double inputMaxWidth = screenWidth * 0.7;
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 20.0,
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 20.0,
                  children: [
                    Image.asset('lib/assets/images/app_logo.png'),
                    Text(
                      "Login Account",
                      style: TextStyle(
                        fontSize: 32,
                        color: Color(int.parse(AppTheme.secondaryColor)),
                        fontWeight: FontWeight.w900,
                        fontFamily: "Source Sans Pro",
                      ),
                    ),
                  ],
                ),
              ),

              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    spacing: 10.0,
                    children: [
                      SizedBox(
                        width: inputMaxWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Email",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontFamily: "Source Sans Pro",
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                            TextField(
                              style: TextStyle(fontSize: 12.0),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                hintText: "Enter username",
                                border: OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: Color(
                                      int.parse(AppTheme.primaryColor),
                                    ),
                                    width: 2.0,
                                  ),
                                ),

                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  _email = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: inputMaxWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Password",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.normal,
                                fontFamily: "Source Sans Pro",
                              ),
                            ),
                            TextField(
                              style: TextStyle(fontSize: 12.0),
                              obscureText: true,
                              obscuringCharacter: "*",
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                hintText: "Enter password",
                                border: OutlineInputBorder(
                                  borderSide: BorderSide.none,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: Color(
                                      int.parse(AppTheme.primaryColor),
                                    ),
                                    width: 2.0,
                                  ),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  _password = value;
                                });
                              },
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
                          child: Text("Login"),
                          onPressed: () {
                            setState(() {
                              login(context);
                            });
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
                          child: Text("Sign in with other"),
                          onPressed: () {},
                        ),
                      ),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size.zero,
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          splashFactory: NoSplash.splashFactory,
                          shadowColor: Colors.transparent,
                          foregroundColor: Color(
                            int.parse(AppTheme.secondaryColor),
                          ),
                          backgroundColor: Colors.transparent,
                          elevation: 0,
                        ),
                        child: Text.rich(
                          TextSpan(
                            text: "Don't have an Account?",
                            style: TextStyle(
                              color: Color(int.parse(AppTheme.secondaryColor)),
                            ),
                            children: [
                              TextSpan(
                                text: " Create One",
                                style: TextStyle(
                                  color: Color(
                                    int.parse(AppTheme.primaryColor),
                                  ),
                                  fontWeight: FontWeight.w900,
                                  fontFamily: "Source Sans Pro",
                                ),
                              ),
                            ],
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterPage(),
                            ),
                          );
                        },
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
