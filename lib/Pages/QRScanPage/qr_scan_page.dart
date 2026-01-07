import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:Move/Helpers/constant.dart';
import 'package:Move/Helpers/helperUtility.dart';
import 'package:Move/Pages/App/app_provider.dart';
import 'package:Move/Pages/StartRidingPage/start_riding_page.dart';
import 'package:Move/Routes/routes.dart';
import 'package:Move/Widgets/toast.dart';
import 'package:Move/services/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dropdown_alert/model/data_alert.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'enter_code.dart';

class QRScanPage extends StatefulWidget {
  const QRScanPage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _QRScanPageState();
}

class _QRScanPageState extends State<QRScanPage> {
  Barcode? result;
  String code = '';
  QRViewController? controller;
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  final GlobalKey<State> _keyLoader = new GlobalKey<State>();
  bool isConfirming = false;
  // Imagine that this function is more complex and slow.

  // In order to get hot reload to work we need to pause the camera if the platform
  // is android, or resume the camera if the platform is iOS.
  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller!.pauseCamera();
    }
    controller!.resumeCamera();
  }

  @override
  void initState() {
    super.initState();
    getCameraPermission();
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  Future<void> getCameraPermission() async {
    PermissionStatus status = await Permission.camera.status;
    if (!status.isGranted) {
      HelperUtility.goPage(context: context, routeName: Routes.ALLOW_CAMERA);
    }
  }

  /************************
   * @Auth: geniusdev0813@gmail.com
   * @Date: 2022.12.12
   * @Desc: Confirm Scooter ID
   */
  Future<void> confirmScooterID(String _code) async {
    if (_code.isNotEmpty) {
      controller!.stopCamera();
      print("??????????????????????? $_code");
      // ========= Check Scooter ID is valid =======
      HelperUtility.showProgressDialog(context: context, key: _keyLoader);
      FirebaseService service = FirebaseService();
      try {
        bool isValid = await service.isValidScooterID(scooterID: _code);

        HelperUtility.closeProgressDialog(_keyLoader);
        if (isValid) {
          controller!.stopCamera();
          AppProvider.of(context).setScooterID(_code);
          Future.delayed(const Duration(milliseconds: 100), () {
            HelperUtility.goPage(
                context: context,
                routeName: Routes.START_RIDING,
                arg: {
                  "isMore": false,
                });
          });
        } else {
          showDialog<String>(
            context: context,
            builder: (BuildContext context) => AlertDialog(
              title: Text(
                'Scan Scooter QR',
                style: TextStyle(
                  color: ColorConstants.cPrimaryTitleColor,
                  fontSize: 20,
                  fontFamily: FontStyles.fSemiBold,
                ),
              ),
              content: const Text('This scooter is not registered!'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, 'Cancel');
                    Future.delayed(const Duration(milliseconds: 1000), () {
                      controller!.resumeCamera();
                    });
                  },
                  child: const Text('RETRY'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, 'OK');
                    Navigator.pop(context);
                  },
                  child: const Text('CANCEL'),
                ),
              ],
            ),
          );
          // Alert.showMessage(
          //     type: TypeAlert.error,
          //     title: "ERROR",
          //     message: Messages.ERROR_INVALID_SCOOTERID);
          // setState(() {
          //   isConfirming = false;
          // });
        }
      } catch (e) {
        print(e);
        controller!.resumeCamera();

        // setState(() {
        //   isConfirming = false;
        // });
        // HelperUtility.closeProgressDialog(_keyLoader);
        // Alert.showMessage(
        //     type: TypeAlert.error, title: "ERROR", message: e.toString());
      }
    } else {
      // setState(() {
      //   isConfirming = false;
      // });
      // Alert.showMessage(
      //     type: TypeAlert.warning,
      //     title: "ERROR",
      //     message: "Please enter code");
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Stack(
          children: <Widget>[
            Expanded(
              flex: 4,
              child: _buildQrView(context),
            ),
            Container(
              padding: const EdgeInsets.only(top: 80, left: 60, right: 60),
              alignment: Alignment.topCenter,
              child: Text(
                  textAlign: TextAlign.center,
                  'Scan QR Code or Enter Code displayed on the scooter',
                  style: TextStyle(
                      fontSize: 16.0,
                      color: Colors.white,
                      fontFamily: 'Montserrat-SemiBold',
                      height: 1.25)),
            ),
            Container(
              alignment: Alignment.bottomRight,
              child: FittedBox(
                fit: BoxFit.contain,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: HelperUtility.screenWidth(context) * 0.5,
                          height: HelperUtility.screenHeight(context) * 0.065,
                          margin: EdgeInsets.only(
                              bottom:
                                  HelperUtility.screenHeight(context) * 0.06),
                          padding: const EdgeInsets.only(left: 20, right: 10),
                          child: OutlinedButton.icon(
                            icon: Container(
                                child: Image.asset(
                              'assets/images/cancel.png',
                              width: 30,
                              height: 30,
                            )),
                            label: const Text('Cancel',
                                style: TextStyle(
                                    fontSize: 16.0,
                                    color: Color.fromRGBO(255, 175, 164, 1),
                                    fontFamily: 'Montserrat-SemiBold')),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.only(
                                  top: 12, bottom: 12, left: 18, right: 9),
                              textStyle: const TextStyle(
                                  color: Color.fromRGBO(255, 175, 164, 1),
                                  fontFamily: 'Montserrat'),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13.0),
                                // side: const BorderSide(color: Color.fromRGBO(255, 175, 164, 1), width: 2),
                              ),
                            ).copyWith(
                              side:
                                  MaterialStateProperty.resolveWith<BorderSide>(
                                (Set<MaterialState> states) {
                                  return BorderSide(
                                    color: Color.fromRGBO(255, 175, 164, 1),
                                    width: 1,
                                  );
                                  // Defer to the widget's default.
                                },
                              ),
                            ),
                            onPressed: () {
                              controller!.stopCamera();

                              Future.delayed(const Duration(milliseconds: 100),
                                  () {
                                Navigator.of(context).pop();
                              });
                            },
                          ),
                        ),
                        Container(
                          width: HelperUtility.screenWidth(context) * 0.5,
                          height: HelperUtility.screenHeight(context) * 0.065,
                          margin: EdgeInsets.only(
                              bottom:
                                  HelperUtility.screenHeight(context) * 0.06),
                          padding: const EdgeInsets.only(left: 10, right: 20),
                          child: OutlinedButton.icon(
                            icon: Container(
                                child: Image.asset(
                              'assets/images/flashlight.png',
                              width: 30,
                              height: 30,
                            )),
                            label: const Text('Flashlight',
                                style: TextStyle(
                                    fontSize: 18.0,
                                    color: Colors.white,
                                    fontFamily: 'Montserrat-SemiBold')),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.only(
                                  top: 12, bottom: 12, left: 9, right: 18),
                              textStyle: const TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Montserrat'),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13.0),
                                // side: const BorderSide(color: Colors.white, width: 2),
                              ),
                            ).copyWith(
                              side:
                                  MaterialStateProperty.resolveWith<BorderSide>(
                                (Set<MaterialState> states) {
                                  return BorderSide(
                                    color: Colors.white,
                                    width: 1,
                                  );
                                  // Defer to the widget's default.
                                },
                              ),
                            ),
                            onPressed: () async {
                              await controller?.toggleFlash();
                              setState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                    Container(
                      alignment: Alignment.center,
                      height: HelperUtility.screenHeight(context) * 0.065,
                      margin: const EdgeInsets.only(bottom: 30),
                      padding: const EdgeInsets.only(left: 15, right: 15),
                      child: OutlinedButton.icon(
                        icon: Container(
                            child: Image.asset(
                          'assets/images/entercode.png',
                          width: 50,
                          height: 30,
                        )),
                        label: const Text('Manually Enter code',
                            style: TextStyle(
                                fontSize: 16.0,
                                color: Colors.white,
                                fontFamily: 'Montserrat-SemiBold')),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.only(left: 15, right: 15),
                          textStyle: const TextStyle(
                              color: Colors.transparent,
                              fontFamily: 'Montserrat'),
                        ).copyWith(
                          side: MaterialStateProperty.resolveWith<BorderSide>(
                            (Set<MaterialState> states) {
                              return BorderSide(
                                style: BorderStyle.none,
                                width: 0,
                              );
                              // Defer to the widget's default.
                            },
                          ),
                        ),
                        onPressed: () {
                          controller!.stopCamera();
                          Future.delayed(const Duration(milliseconds: 100), () {
                            HelperUtility.goPageReplace(
                                context: context, routeName: Routes.ENTERCODE);
                          });
                        },
                      ),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildQrView(BuildContext context) {
    // For this example we check how width or tall the device is and change the scanArea and overlay accordingly.
    var scanArea = (MediaQuery.of(context).size.width < 400 ||
            HelperUtility.screenHeight(context) < 400)
        ? 280.0
        : 280.0;

    // To ensure the Scanner view is properly sizes after rotation
    // we need to listen for Flutter SizeChanged notification and update controller
    return QRView(
      key: qrKey,
      onQRViewCreated: _onQRViewCreated,
      overlay: QrScannerOverlayShape(
          cutOutBottomOffset: 40,
          borderColor: Colors.white,
          overlayColor: const Color.fromRGBO(0, 0, 0, 0.8),
          borderRadius: 10,
          borderLength: 50,
          borderWidth: 15,
          cutOutSize: scanArea),
      onPermissionSet: (ctrl, p) => _onPermissionSet(context, ctrl, p),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    setState(() {
      this.controller = controller;
      controller!.resumeCamera();
    });
    controller.scannedDataStream.listen((scanData) async {
      print("=============================r\r\n");
      print("${scanData.code}");
      String? captureCode = scanData.code;

      if (captureCode != null && captureCode != "") {
        String scooterID = captureCode.split("/").last;
        // setState(() {
        //   isConfirming = true;
        // });
        await confirmScooterID(scooterID);
      }
    });
  }

  void _onPermissionSet(BuildContext context, QRViewController ctrl, bool p) {
    log('${DateTime.now().toIso8601String()}_onPermissionSet $p');
    if (!p) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('no Permission')),
      );
    }
  }
}
