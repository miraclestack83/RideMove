import 'package:Move/Helpers/constant.dart';
import 'package:Move/Widgets/primaryButton.dart';
import 'package:Move/Routes/routes.dart';
import 'package:Move/Widgets/primaryButton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

class AllowNotificationPage extends StatefulWidget {
  const AllowNotificationPage({super.key});

  @override
  State<AllowNotificationPage> createState() => _AllowNotificationPage();
}

class _AllowNotificationPage extends State<AllowNotificationPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void allowNotification() async {
    // final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    //     FlutterLocalNotificationsPlugin();

    // final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
    //     flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
    //         AndroidFlutterLocalNotificationsPlugin>();

    // final bool? granted = await androidImplementation?.requestPermission();
    // print("-------------------");
    // print(granted);
    // await flutterLocalNotificationsPlugin
    //     .resolvePlatformSpecificImplementation<
    //         IOSFlutterLocalNotificationsPlugin>()
    //     ?.requestPermissions(
    //       alert: true,
    //       badge: true,
    //       sound: true,
    //       critical: true,
    //     );
    // await flutterLocalNotificationsPlugin
    //     .resolvePlatformSpecificImplementation<
    //         MacOSFlutterLocalNotificationsPlugin>()
    //     ?.requestPermissions(
    //         alert: true, badge: true, sound: true, critical: true);
    PermissionStatus status;
    status = await Permission.notification.status;

    if (status.isDenied) {
      status = await Permission.notification.request();
      print(status);
      if (status.isGranted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.HOME,
          (Route<dynamic> route) => false,
        );
      } else {
        Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.HOME,
          (Route<dynamic> route) => false,
        );
      }
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        Routes.HOME,
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget headerSection = Container(
      padding: const EdgeInsets.only(top: 32, bottom: 12),
      child: Column(
        children: [
          Container(
            height: 165,
            margin: const EdgeInsets.only(bottom: 30),
            child: Image.asset('assets/images/bigbell.png'),
          ),
          Text(
            'Allow Notification',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontFamily: FontStyles.fSemiBold,
              fontStyle: FontStyle.normal,
              fontWeight: FontWeight.w600,
              color: Colors.black,
              height: 1,
            ),
          ),
        ],
      ),
    );
    Widget titleSection = Container(
        padding: const EdgeInsets.only(bottom: 32, left: 50, right: 50),
        child: Row(children: [
          Expanded(
            /*1*/
            child: Container(
                alignment: Alignment.center,
                child: Text(
                  'Access your location to get notifications about your scooter',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: FontStyles.fSemiBold,
                      fontWeight: FontWeight.w500,
                      color: Color.fromRGBO(102, 102, 102, 1),
                      fontSize: 14,
                      height: 1.6),
                )),
          )
        ]));
    Widget allowSection = Center(
        child: Align(
      alignment: Alignment.bottomCenter,
      child: Column(children: <Widget>[
        PrimaryButton(
            context: context,
            onTap: allowNotification,
            title: 'Allow Notification'),
        Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(20),
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  Routes.HOME,
                  (Route<dynamic> route) => false,
                );
              },
              child: Text(
                'Maybe Later',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFamily: FontStyles.fBold,
                    fontStyle: FontStyle.normal,
                    height: 1.6,
                    color: Colors.black),
              ),
            )),
        SizedBox(
          height: 30,
        )
      ]),
    ));
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter layout demo',
        home: Container(
            color: Colors.white,
            child: Scaffold(
                backgroundColor: Colors.transparent,
                body: Column(
                  children: [
                    Expanded(
                        child: ListView(
                      children: [
                        headerSection,
                        titleSection,
                      ],
                    )),
                    allowSection
                  ],
                ))));
  }
}
