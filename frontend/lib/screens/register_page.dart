import 'package:flutter/material.dart';

// core
import "../core/AppTheme.dart";

// screens
import "./login_page.dart";

// components
import "../components/statusSnackBar.dart";

// http
import "package:dio/dio.dart";

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPage();
}

class _RegisterPage extends State<RegisterPage> {
  String _firstName = "";
  String _lastName = "";
  String _email = "";
  String _password = "";
  String _passwordChecker = "";
  bool termsConditions = false;
  bool isChecked = false;

  final dio = Dio();

  bool _isLoading = false;

  Future<void> register(
    BuildContext context,
    String firstName,
    String lastName,
    String email,
    String password,
  ) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final Response response = await dio.post(
        "http://localhost:5000/api/auth/register",
        data: {
          "firstName": firstName,
          "lastName": lastName,
          "email": email,
          "password": password,
        },
      );

      if (!mounted || !context.mounted) return;

      if (response.data["success"] == true) {
        showStatusBanner(context, "Registered Successfully!", true);

        if (!mounted || !context.mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen()),
          (Route<dynamic> route) => false,
        );
      } else {
        showStatusBanner(context, [
          response.data?["message"] ?? "Error",
        ], false);
      }
    } on DioException catch (e) {
      if (!mounted || !context.mounted) return;
      showStatusBanner(context, [
        e.response?.data?["message"] ?? "Error",
      ], false);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void submitCredentials(context) {
    var errors = <String>[];

    if (_firstName.isEmpty) {
      errors.add("First name cannot be empty.");
    }
    if (_lastName.isEmpty) {
      errors.add("Last name cannot be empty.");
    }
    if (_email.isEmpty) {
      errors.add("Email cannot be empty.");
    }
    if (_email.isNotEmpty && !_email.contains('@')) {
      errors.add("Please use an email account.");
    }
    if (_password.isEmpty) {
      errors.add("Please enter a password first.");
    } else {
      if (_passwordChecker.isEmpty) {
        errors.add("Please re-enter your password.");
      }
      if (_passwordChecker.isNotEmpty && _passwordChecker != _password) {
        errors.add("Passwords do not match");
      }
    }
    if ((_firstName.isNotEmpty &&
            _lastName.isNotEmpty &&
            _email.isNotEmpty &&
            _password.isNotEmpty) &&
        !isChecked) {
      errors.add("Please agree to the Terms and Conditions.");
    }

    if (errors.length > 0) {
      showStatusBanner(context, errors, false);
      return;
    }

    register(context, _firstName, _lastName, _email, _password);
    return;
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
          child: (_isLoading)
              ? Center(child: CircularProgressIndicator())
              : Column(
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
                            "Register Account",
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
                              child: Row(
                                spacing: 10.0,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 6.0,
                                      children: [
                                        Text(
                                          "First Name",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.normal,
                                            fontFamily: "Source Sans Pro",
                                          ),
                                        ),
                                        TextField(
                                          style: TextStyle(fontSize: 12.0),
                                          decoration: InputDecoration(
                                            hintText: "Enter first name",
                                            filled: true,
                                            fillColor: Colors.white,
                                            border: OutlineInputBorder(
                                              borderSide: BorderSide.none,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(
                                                  int.parse(
                                                    AppTheme.primaryColor,
                                                  ),
                                                ),
                                                width: 2.0,
                                              ),
                                            ),
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 8,
                                                ),
                                          ),
                                          onChanged: (value) {
                                            setState(() {
                                              _firstName = value;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 6.0,
                                      children: [
                                        Text(
                                          "Last Name",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.normal,
                                            fontFamily: "Source Sans Pro",
                                          ),
                                        ),
                                        TextField(
                                          style: TextStyle(fontSize: 12.0),
                                          decoration: InputDecoration(
                                            hintText: "Enter last name",
                                            filled: true,
                                            fillColor: Colors.white,
                                            border: OutlineInputBorder(
                                              borderSide: BorderSide.none,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                color: Color(
                                                  int.parse(
                                                    AppTheme.primaryColor,
                                                  ),
                                                ),
                                                width: 2.0,
                                              ),
                                            ),
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 8,
                                                ),
                                          ),
                                          onChanged: (value) {
                                            setState(() {
                                              _lastName = value;
                                            });
                                          },
                                        ),
                                      ],
                                    ),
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
                                      hintText: "Enter Email",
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
                                      fontFamily: "Source Sans Pro",
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),
                                  TextField(
                                    style: TextStyle(fontSize: 12.0),
                                    obscureText: true,
                                    obscuringCharacter: "*",
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.white,
                                      hintText: "Enter Password",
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Re-enter Password",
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
                                      hintText: "Enter Password",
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
                                        _passwordChecker = value;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(
                              width: inputMaxWidth,
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                  splashColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  splashFactory: NoSplash.splashFactory,
                                ),

                                child: CheckboxListTile(
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  contentPadding: EdgeInsets.zero,
                                  activeColor: Color(
                                    int.parse(AppTheme.primaryColor),
                                  ),
                                  checkColor: Color(
                                    int.parse(AppTheme.primaryBackground),
                                  ),
                                  title: Text(
                                    "By clicking, you agree to the Watt-A-Tracker Terms and Conditions.",
                                    style: TextStyle(
                                      color: Color(
                                        int.parse(AppTheme.secondaryColor),
                                      ),
                                      fontSize: 12,
                                      fontFamily: "Source Sans Pro",
                                    ),
                                  ),
                                  value: isChecked,
                                  onChanged: (bool? value) {
                                    setState(() {
                                      isChecked = value ?? false;
                                    });
                                  },
                                ),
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
                                child: Text("Register"),
                                onPressed: () {
                                  submitCredentials(context);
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
                                      color: Color(
                                        int.parse(AppTheme.secondaryColor),
                                      ).withValues(alpha: 0.5),
                                    ),
                                  ),
                                  Text(
                                    "or",
                                    style: TextStyle(
                                      fontFamily: "Source Sans Pro",
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: Color(
                                        int.parse(AppTheme.secondaryColor),
                                      ).withValues(alpha: 0.5),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      height: 10,
                                      thickness: 0.5,
                                      color: Color(
                                        int.parse(AppTheme.secondaryColor),
                                      ).withValues(alpha: 0.5),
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
                                child: Text("Sign up with other"),
                                onPressed: () {
                                  print("You clicked the login button.");
                                },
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
                                  text: "Already have an Account?",
                                  style: TextStyle(
                                    color: Color(
                                      int.parse(AppTheme.secondaryColor),
                                    ),
                                  ),
                                  children: [
                                    TextSpan(
                                      text: " Sign in.",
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
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LoginScreen(),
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
