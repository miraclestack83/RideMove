import 'package:flutter/material.dart';
import 'package:Move/Pages/QRScanPage/qr_scan_page.dart';
import 'Pages/QRScanPage/enter_code.dart';

class AllowQRScan extends StatefulWidget {
  const AllowQRScan({super.key});

  @override
  State<AllowQRScan> createState() => _AllowQRScan();
}

class _AllowQRScan extends State<AllowQRScan> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Widget build(BuildContext context) {
    Widget headerSection = Container(
      padding: const EdgeInsets.only(top: 32, bottom: 12),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 30, bottom: 30),
            child: Image.asset('assets/images/allowcamera.png'),
          ),
          const Text(
            'Camera Access',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 20,
                fontFamily: 'Montserrat-Bold',
                fontWeight: FontWeight.w600),
          ),
          const Text(
            'Required For Drivers ID',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 20,
                fontFamily: 'Montserrat-Bold',
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
    Widget titleSection = Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.only(bottom: 32, left: 30, right: 30),
        child: Container(
          child: Text(
              textAlign: TextAlign.center,
              'We will need to access your camera \nso you can scan the QR code',
              style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Montserrat-Medium',
                  color: Color.fromRGBO(102, 102, 102, 1))),
        ));
    Widget allowSection = Center(
        child: Align(
      alignment: Alignment.bottomCenter,
      child: Column(children: <Widget>[
        Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.06,
          padding: const EdgeInsets.only(left: 30, right: 30),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color.fromRGBO(52, 202, 52, 1),
              textStyle: const TextStyle(
                  color: Colors.white, fontFamily: 'Montserrat'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13.0),
                side: const BorderSide(color: Color.fromRGBO(52, 202, 52, 1)),
              ),
            ),
            onPressed: () async {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => QRScanPage()));
            },
            child: const Text(
              'Allow Camera',
              style: TextStyle(
                  fontSize: 16.0,
                  fontFamily: 'Montserrat-Bold',
                  fontWeight: FontWeight.w700),
            ),
          ),
        ),
        Container(
            alignment: Alignment.center,
            margin: EdgeInsets.only(
                bottom: MediaQuery.of(context).size.height * 0.1),
            padding: const EdgeInsets.all(20),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EnterCode()),
                );
              },
              child: Text(
                'Not I will enter code manually',
                style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Montserrat-Bold',
                    fontWeight: FontWeight.w700),
              ),
            ))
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
