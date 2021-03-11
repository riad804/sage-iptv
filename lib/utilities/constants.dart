import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:toast/toast.dart';

class Constants {
  static final String LOGO_NAME = 'assets/images/sageiptv-logo.svg';
  // static final String IS_LOGED_IN = "isLogin";
  static final String USER_TOKEN = "userToken";
  static final String USER_EMAIL = "userEmail";
  static final String IS_LIST_GRID = "isListGrid";

  static final String ANDROID_PRODUCT_ID = "sageiptv.android.premium.access";
  static final String IOS_PRODUCT_ID = "sageiptv.ios.premium.access";

  static Future<Void> showToastF(BuildContext context, String msg,
      {int duration, int gravity}) {
    Toast.show(msg, context,
        duration: duration != null ? duration : Toast.LENGTH_LONG,
        gravity: gravity != null ? gravity : Toast.BOTTOM);
  }

  static void showToast(BuildContext context, String msg,
      {int duration, int gravity}) {
    Toast.show(msg, context,
        duration: duration != null ? duration : Toast.LENGTH_LONG,
        gravity: gravity != null ? gravity : Toast.BOTTOM);
  }
}
