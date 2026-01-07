import 'package:Move/Helpers/constant.dart';
import 'package:Move/Routes/routes.dart';
import 'package:Move/services/firebase_service.dart';
import 'package:flutter/material.dart';

import '../Helpers/helperUtility.dart';
import '../Pages/App/app_provider.dart';

Widget MenuBarItem({
  required BuildContext context,
  required int menu_id,
  required int index,
  required img,
  required activeImg,
  required String text,
  required String routeName,
}) {
  var appContext = AppProvider.of(context);
  return (menu_id == index)
      ? Container(
          height: 50,
          margin: const EdgeInsets.only(left: 16, right: 16),
          padding: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Color(0xFFE5F9E0),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Color.fromRGBO(229, 249, 224, 1),
            ),
          ),
          child: ListTile(
              onTap: () async {
                if (routeName == Routes.SIGN_OUT) {
                  FirebaseService service = FirebaseService();
                  try {
                    await service.signOut();
                  } catch (e) {
                    print(e);
                  }
                  AppProvider.of(context).setLogined(false);
                  AppProvider.of(context).setLoginType(LoginType.NONE);

                  HelperUtility.goPageAllClear(
                      context: context, routeName: Routes.HOME);
                } else {
                  appContext.setIndex(index);
                  Navigator.pop(context);
                  HelperUtility.goPage(context: context, routeName: routeName);
                }
              },
              leading: Container(child: activeImg),
              title: Text(
                text,
                style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Montserrat-SemiBold',
                    color: Colors.black),
              )))
      : Container(
          height: 50,
          margin: const EdgeInsets.only(left: 16, right: 16),
          padding: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            onTap: () async {
              if (routeName == Routes.SIGN_OUT) {
                FirebaseService service = FirebaseService();
                await service.signOut();
                AppProvider.of(context).setLogined(false);
                AppProvider.of(context).setLoginType(LoginType.NONE);

                Navigator.of(context).pop();

                // HelperUtility.goPageAllClear(
                //     context: context, routeName: Routes.HOME);
              } else {
                appContext.setIndex(index);
                HelperUtility.goPage(context: context, routeName: routeName);
              }
            },
            leading: Container(child: img),
            title: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Montserrat-SemiBold',
                color: Color.fromRGBO(102, 102, 102, 1),
              ),
            ),
          ),
        );
}
