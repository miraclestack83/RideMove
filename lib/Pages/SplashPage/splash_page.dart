import 'dart:async';

import 'package:Move/Helpers/helperUtility.dart';

import 'package:Move/Helpers/local_storage.dart';
import 'package:Move/Models/user_model.dart';
import 'package:Move/Pages/App/app.dart';
import 'package:Move/Pages/App/app_provider.dart';

import 'package:Move/Routes/routes.dart';
import 'package:Move/services/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class SplashPage extends StatefulWidget {
  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    splash();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> splash() async {
    Future.delayed(Duration(seconds: 1), () async {
      await getUser();

      await detectRoute();
    });
  }

  Future<void> detectRoute() async {
    bool allow_location = await allowLocation();
    bool allow_notification = await allowNotification();
    if (allow_location) {
      if (allow_notification) {
        HelperUtility.goPage(
          context: context,
          routeName: Routes.HOME,
        );
      } else {
        HelperUtility.goPageReplace(
            context: context,
            routeName: Routes.ALLOW_PERMISSION,
            arg: {'index': 1});
      }
    } else {
      HelperUtility.goPageReplace(
          context: context,
          routeName: Routes.ALLOW_PERMISSION,
          arg: {'index': 0});
    }

    // Timer(Duration(seconds: 2), () {});
  }

  /********************************
   * @Auth: 
   * @Date: 
   * @Desc:
   */

  Future<bool> allowLocation() async {
    PermissionStatus status;
    status = await Permission.location.status;
    print(status);
    if (status.isGranted) {
      return true;
    } else {
      return false;
    }
  }

  Future<bool> allowNotification() async {
    PermissionStatus status;
    status = await Permission.notification.status;
    if (status.isGranted) {
      return true;
    } else {
      return false;
    }
  }

  Future<void> getUser() async {
    bool isLogin = await getDataInLocal(
            key: AppLocalKeys.IS_LOGIN, type: StorableDataType.BOOL) ??
        false;
    String? uid = await getDataInLocal(
        key: AppLocalKeys.UID, type: StorableDataType.String);

    if (isLogin && uid != null) {
      try {
        FirebaseService service = new FirebaseService();
        var userModel = await service.getUser(uid);

        if (userModel != null) {
          AppProvider.of(context).setCurrentUser(userModel);
          AppProvider.of(context).setLogined(true);
        }
      } catch (e) {
        storeDataToLocal(
            key: AppLocalKeys.IS_LOGIN,
            value: false,
            type: StorableDataType.BOOL);
        AppProvider.of(context).setLogined(false);
      }
    } else {
      await storeDataToLocal(
          key: AppLocalKeys.IS_LOGIN,
          value: false,
          type: StorableDataType.BOOL);
      await storeDataToLocal(
          key: AppLocalKeys.UID, value: "", type: StorableDataType.String);
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
                image: AssetImage('assets/images/4.png'), fit: BoxFit.fill),
          ),
        ));
  }
}
