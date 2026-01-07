import 'dart:async';
import 'dart:io';
import 'dart:io';
import 'license_scan_overlay.dart';
import 'dart:ui' as ui;
import 'allow_qrscan.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

// A screen that allows users to take a picture using a given camera.
class LicenseScan extends StatefulWidget {
  // Obtain a list of the available cameras on the device.

  LicenseScan({
    super.key,
    required this.camera,
  });

  final CameraDescription camera;

  @override
  LicenseScanState createState() => LicenseScanState();
}

class LicenseScanState extends State<LicenseScan> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  int UploadPossibility = 0;

  @override
  void initState() {
    super.initState();
    // To display the current output from the Camera,
    // create a CameraController.
    _controller = CameraController(
      // Get a specific camera from the list of available cameras.
      widget.camera,
      // Define the resolution to use.
      ResolutionPreset.medium,
    );

    // Next, initialize the controller. This returns a Future.
    _initializeControllerFuture = _controller.initialize();
  }

  @override
  void dispose() {
    // Dispose of the controller when the widget is disposed.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var scanArea = (MediaQuery.of(context).size.width < 400 ||
            MediaQuery.of(context).size.height < 400)
        ? 150.0
        : 300.0;
    double cutWidth = MediaQuery.of(context).size.width > 400 ? 360 : 180;
    double cutHeight = MediaQuery.of(context).size.height > 500 ? 210 : 120;
    double offSet = 30;

    return Scaffold(
      // You must wait until the controller is initialized before displaying the
      // camera preview. Use a FutureBuilder to display a loading spinner until the
      // controller has finished initializing.
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            // If the Future is complete, display the preview.
            return Stack(
              children: [
                Container(
                  margin: EdgeInsets.only(
                      top:
                          (MediaQuery.of(context).size.height - cutHeight) / 2 -
                              offSet,
                      left: (MediaQuery.of(context).size.width - cutWidth) / 2),
                  width: cutWidth,
                  height: cutHeight,
                  child: CameraPreview(_controller),
                ),
                Padding(
                  padding: EdgeInsets.zero,
                  child: Container(
                    decoration: ShapeDecoration(
                      shape: QrScannerOverlayShape(
                        cutOutBottomOffset: offSet,
                        borderColor: Colors.white,
                        borderRadius: 10,
                        borderLength: 50,
                        borderWidth: 15,
                        cutOutHeight: cutHeight,
                        cutOutWidth: cutWidth,
                      )!,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height * 0.15),
                  alignment: Alignment.topCenter,
                  child: Text('Scan your Driver License',
                      style: TextStyle(
                          fontSize: 16.0,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Montserrat-SemiBold')),
                ),
                Container(
                  padding: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height * 0.2),
                  alignment: Alignment.topCenter,
                  child: Text('Fit your license within the guides',
                      style: TextStyle(
                          fontSize: 16.0,
                          color: Colors.white,
                          fontFamily: 'Montserrat-Medium')),
                ),
                Container(
                  height: MediaQuery.of(context).size.height * 0.085,
                  width: double.infinity,
                  margin: EdgeInsets.only(
                      top: MediaQuery.of(context).size.height * 0.66,
                      left: 14,
                      right: 14),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ElevatedButton.icon(
                    icon: Container(),
                    label: const Text('Take a photo',
                        style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.black,
                            fontFamily: 'Montserrat-Bold',
                            fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromRGBO(52, 204, 52, 1),
                      textStyle: const TextStyle(
                          color: Colors.white, fontFamily: 'Montserrat'),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                        side: const BorderSide(
                            color: Color.fromRGBO(255, 219, 209, 1)),
                      ),
                    ),
                    onPressed: () {
                      if (UploadPossibility == 1)
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => AllowQRScan()),
                        );
                      else {
                        setState(() {
                          UploadPossibility = 1;
                        });
                        showDialog<String>(
                          context: context,
                          builder: (BuildContext context) => AlertDialog(
                            alignment: Alignment.bottomLeft,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(32.0))),
                            contentPadding: EdgeInsets.all(20.0),
                            content: Container(
                                width: MediaQuery.of(context).size.width * 0.95,
                                height: 95,
                                // width: double.infinity,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                        padding:
                                            const EdgeInsets.only(bottom: 20),
                                        child: Text(
                                          'Unalbe to Upload',
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontFamily: 'Montserrat-SemiBold',
                                              fontWeight: FontWeight.w600),
                                        )),
                                    Container(
                                      child: Text(
                                        'Please try taking a photo of your drivers ID again',
                                        style: TextStyle(
                                          fontFamily: 'Montserrat-Medium',
                                          fontSize: 14,
                                        ),
                                      ),
                                    )
                                  ],
                                )),
                            actions: <Widget>[
                              Container(
                                width: double.infinity,
                                alignment: Alignment.center,
                                margin: const EdgeInsets.only(bottom: 20),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    color: Color.fromRGBO(52, 202, 52, 1)),
                                child: TextButton(
                                  onPressed: () => {
                                    Navigator.pop(context, 'OK'),
                                  },
                                  child: const Text(
                                    'Try Again',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontFamily: 'Montserrat-Bold'),
                                  ),
                                ),
                              )
                            ],
                          ),
                        );
                      }
                    },
                  ),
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
                              height:
                                  MediaQuery.of(context).size.height * 0.065,
                              width: MediaQuery.of(context).size.width * 0.5,
                              margin: EdgeInsets.only(
                                  left: 15,
                                  right: 20,
                                  bottom: MediaQuery.of(context).size.height *
                                      0.12),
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
                                        fontFamily: 'Montserrat')),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.only(
                                      top: 12, bottom: 12, left: 18, right: 18),
                                  textStyle: const TextStyle(
                                      color: Color.fromRGBO(255, 175, 164, 1),
                                      fontFamily: 'Montserrat-SemiBold'),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13.0),
                                    // side: const BorderSide(color: Color.fromRGBO(255, 175, 164, 1), width: 2),
                                  ),
                                ).copyWith(
                                  side: MaterialStateProperty.resolveWith<
                                      BorderSide>(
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
                                  Navigator.pop(context);
                                },
                              ),
                            ),
                            Container(
                              height:
                                  MediaQuery.of(context).size.height * 0.065,
                              width: MediaQuery.of(context).size.width * 0.5,
                              margin: EdgeInsets.only(
                                  left: 15,
                                  right: 20,
                                  bottom: MediaQuery.of(context).size.height *
                                      0.12),
                              child: OutlinedButton.icon(
                                icon: Container(
                                    child: Image.asset(
                                  'assets/images/flashlight.png',
                                  width: 30,
                                  height: 30,
                                )),
                                label: const Text('Flashlight',
                                    style: TextStyle(
                                        fontSize: 16.0,
                                        color: Colors.white,
                                        fontFamily: 'Montserrat-SemiBold')),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.only(
                                      top: 12, bottom: 12, left: 18, right: 18),
                                  textStyle: const TextStyle(
                                      color: Colors.white,
                                      fontFamily: 'Montserrat'),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13.0),
                                    // side: const BorderSide(color: Colors.white, width: 2),
                                  ),
                                ).copyWith(
                                  side: MaterialStateProperty.resolveWith<
                                      BorderSide>(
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
                                  setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              ],
            );
          } else {
            // Otherwise, display a loading indicator.
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
      // floatingActionButton: FloatingActionButton(
      //   // Provide an onPressed callback.
      //   onPressed: () async {
      //     // Take the Picture in a try / catch block. If anything goes wrong,
      //     // catch the error.
      //     try {
      //       // Ensure that the camera is initialized.
      //       await _initializeControllerFuture;
      //
      //       // Attempt to take a picture and get the file `image`
      //       // where it was saved.
      //       final image = await _controller.takePicture();
      //
      //       if (!mounted) return;
      //       // Image.file(File(image!.path));
      //
      //       // If the picture was taken, display it on a new screen.
      //       await Navigator.of(context).push(
      //         MaterialPageRoute(
      //           builder: (context) => DisplayPictureScreen(
      //             // Pass the automatically generated path to
      //             // the DisplayPictureScreen widget.
      //             imagePath: image.path,
      //           ),
      //         ),
      //       );
      //
      //       // var pictureRecorder = new ui.PictureRecorder();
      //       // Canvas canvas = new Canvas(pictureRecorder);
      //       // canvas.drawImageRect(Image.file(File(imagePath)), src, dst, Paint());
      //
      //     } catch (e) {
      //       // If an error occurs, log the error to the console.
      //       print(e);
      //     }
      //   },
      //   child: const Icon(Icons.camera_alt),
      // ),
    );
  }
}

// A widget that displays the picture taken by the user.
class DisplayPictureScreen extends StatelessWidget {
  final String imagePath;

  const DisplayPictureScreen({super.key, required this.imagePath});

  Future<Image> getDstImg() async {
    try {
      return Image.file(File(imagePath));
    } catch (e) {
      throw Exception('Img get failed!!');
    }
  }

  @override
  Widget build(BuildContext context) {
    // var tempImg;
    // var  dstImg;
    //
    // tempImg = async {
    //   await getDstImg();
    // }
    // var pictureRecorder = ui.PictureRecorder();
    // var paint = Paint();
    // var canvas = Canvas(pictureRecorder);
    // var src = Rect.fromLTWH(
    //     0.0, 0.0, tempImg.width.toDouble(), tempImg.height.toDouble());
    // var dst = Rect.fromLTWH(0.0, 0.0, tempImg.width.toDouble(), tempImg.height.toDouble());

    // canvas.drawImageRect(tempImg, src, dst, paint);
    // dstImg = pictureRecorder.endRecording().toImage(dst.width.floor(), dst.height.floor()) as Image;

    return Scaffold(
      // The image is stored as a file on the device. Use the `Image.file`
      // constructor with the given path to display the image.
      body: Image.file(File(imagePath)),
    );
  }
}
