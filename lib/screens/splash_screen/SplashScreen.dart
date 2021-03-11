import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile/screens/auth_screen/LoginScreen.dart';
import 'package:mobile/screens/main_screen/MainScreen.dart';
import 'package:mobile/theme/Colors.dart' as Style;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    Future<SharedPreferences> prefs = SharedPreferences.getInstance();

    Timer(
      Duration(seconds: 3),
      () {
        prefs.then((value) {
          if (value != null && value.getString(Constants.USER_TOKEN) != null) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (BuildContext context) {
                  return MainScreen();
                },
              ),
            );
          } else {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (BuildContext context) {
                  return LoginScreen();
                },
              ),
            );
          }
        }).catchError((onError) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (BuildContext context) {
                return LoginScreen();
              },
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Style.Colors.primaryColor,
      body: Center(
        child: Container(
          padding: EdgeInsets.all(50),
          child: SvgPicture.asset(
            Constants.LOGO_NAME,
            semanticsLabel: 'Sage iptv Logo',
          ),
        ),
      ),
    );
  }
}
