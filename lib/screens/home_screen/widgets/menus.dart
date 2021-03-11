import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:mobile/screens/about_screen/AboutScreen.dart';
import 'package:mobile/screens/auth_screen/LoginScreen.dart';
import 'package:mobile/screens/playlist_screen/PlaylistScreen.dart';
import 'package:mobile/screens/subscribe_screen/SubscribeScreen.dart';
import 'package:mobile/theme/Colors.dart' as Style;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mobile/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Menus extends StatefulWidget {
  final currentState;
  Menus({Key key, this.currentState}) : super(key: key);
  @override
  _MenusState createState() => _MenusState(currentState);
}

class _MenusState extends State<Menus> {
  final currentState;
  _MenusState(this.currentState);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 10,
        left: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Menus",
            style: TextStyle(
              color: Style.Colors.primaryColor,
            ),
          ),
          ListView(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            scrollDirection: Axis.vertical,
            padding: EdgeInsets.all(0),
            children: [

            ],
          ),
        ],
      ),
    );
  }
}
