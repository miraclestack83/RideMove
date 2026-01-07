import 'package:Move/Helpers/constant.dart';
import 'package:flutter/material.dart';
import 'package:Move/Pages/AllowPermissionPage/screens/allow_notification_page.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../Widgets/primaryButton.dart';
import '../../../firebase_options.dart';

class AllowLocationPage extends StatefulWidget {
  const AllowLocationPage({super.key, required this.onNext()});
  final Function onNext;

  @override
  State<AllowLocationPage> createState() => _AllowLocationPage();
}

class _AllowLocationPage extends State<AllowLocationPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void allowLocation() async {
    PermissionStatus status;
    status = await Permission.location.status;
    print(status.isGranted);
    if (status.isDenied) {
      status = await Permission.location.request();
      if (status.isGranted) {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => Notificate1()),
        // );
        return widget.onNext();
      } else {
        await openAppSettings();
      }
    } else {
      // Navigator.push(
      //   context,
      //   MaterialPageRoute(builder: (context) => Notificate1()),
      // );
      return widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget headerSection = Container(
      padding: const EdgeInsets.only(top: 32, bottom: 12),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 30),
            child: Image.asset('assets/images/Frame 6264.png'),
          ),
          const Text(
            'Allow Location',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 20,
                fontFamily: 'Montserrat-SemiBold',
                fontStyle: FontStyle.normal,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                height: 1),
          ),
        ],
      ),
    );
    Widget titleSection = Container(
      padding: const EdgeInsets.only(bottom: 32, left: 30, right: 30),
      child: Row(
        children: [
          Expanded(
            /*1*/
            child: Container(
                alignment: Alignment.center,
                child: const Text(
                  'Access your location to find eScooter near\n you',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Montserrat-SemiBold',
                      fontWeight: FontWeight.w500,
                      color: Color.fromRGBO(102, 102, 102, 1),
                      fontSize: 14,
                      height: 1.5),
                )),
          ),
        ],
      ),
    );
    Widget allowSection = Center(
        child: Align(
      alignment: Alignment.bottomCenter,
      child: Column(children: <Widget>[
        PrimaryButton(
          context: context,
          title: "Allow Location",
          onTap: () {
            allowLocation();
          },
        ),
        Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(20),
            child: GestureDetector(
              onTap: () {
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(builder: (context) => Notificate1()),
                // );
                widget.onNext();
              },
              child: Text(
                'Maybe Later',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFamily: FontStyles.fBold,
                    fontStyle: FontStyle.normal,
                    color: Colors.black),
              ),
            ))
      ]),
    ));

    return Column(
      children: [
        Expanded(
            child: ListView(
          children: [
            headerSection,
            titleSection,
          ],
        )),
        allowSection,
        SizedBox(
          height: 30,
        )
        // AllowLocationPage()
      ],
    );
  }
}
