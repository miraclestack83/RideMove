import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:Move/Helpers/helperUtility.dart';
import 'package:Move/Pages/App/app_provider.dart';
import 'package:Move/Routes/routes.dart';
import 'package:Move/Widgets/primaryButton.dart';
import 'package:Move/Widgets/unableAlert.dart';
import 'package:Move/services/firebase_service.dart';
import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:camerawesome/pigeon.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'license_scan_overlay.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

// A screen that allows users to take a picture using a given camera.
// ignore: must_be_immutable
class PhotoScooter extends StatefulWidget {
  // Obtain a list of the available cameras on the device.

  PhotoScooter({
    super.key,
    // required this.camera,
    required this.data,
  });
  final dynamic data;

  // final CameraDescription camera;

  @override
  PhotoScooterState createState() => PhotoScooterState();
}

class PhotoScooterState extends State<PhotoScooter> {
  CameraController? _controller;
  late Future<void> _initializeControllerFuture;
  late List<CameraDescription> _cameras;
  int UploadPossibility = 0;
  final GlobalKey<State> _keyLoader = new GlobalKey<State>();

  @override
  void initState() {
    super.initState();
    print("camerea======");
    // print(widget.data["camera"]);
    // To display the current output from the Camera,
    // create a CameraController.
    // _controller = CameraController(
    //   // Get a specific camera from the list of available cameras.
    //   widget.data["camera"],
    //   // Define the resolution to use.
    //   ResolutionPreset.medium,
    // );

    // // Next, initialize the controller. This returns a Future.
    // _initializeControllerFuture = _controller.initialize();
    getCamera();
  }

  Future<void> getCamera() async {
    _cameras = await availableCameras();
    _controller = CameraController(_cameras.first, ResolutionPreset.max);
    _controller?.initialize().then((_) {
      if (!mounted) {
        return;
      }
      setState(() {});
    }).catchError((Object e) {
      if (e is CameraException) {
        switch (e.code) {
          case 'CameraAccessDenied':
            // Handle access errors here.
            break;
          default:
            // Handle other errors here.
            break;
        }
      }
    });
  }

  @override
  void dispose() {
    // Dispose of the controller when the widget is disposed.
    _controller?.dispose();
    super.dispose();
  }

  /*******************************************
   * @Auth: geniusdev0813
   * @Date: 2022.12.17
   * @Desc: Take Photo
   */
  Future<void> takePhoto(PhotoCameraState picState) async {
    String path = await picState.takePhoto();
    await uploadPhoto(picState, path);
  }

  /******************************************
   * @Auth: geniusdev
   * @Date: 2022.12.16
   * @Desc: Upload Image into FireStore
   */
  Future<void> uploadPhoto(PhotoCameraState picState, String path) async {
    HelperUtility.showProgressDialog(
        context: context, key: _keyLoader, title: "Uploading...");
    try {
      String url = await FirebaseService().uploadImage(
          file: File(path),
          fileName:
              "${AppProvider.of(context).scooterID}${DateTime.now().millisecondsSinceEpoch}");
      print(url);
      HelperUtility.closeProgressDialog(_keyLoader);

      HelperUtility.goPageReplace(
          context: context,
          routeName: Routes.HOWRIDE,
          arg: {"scooterPhoto": url});
    } catch (e) {
      print(e);
      HelperUtility.closeProgressDialog(_keyLoader);
      unableAlert(
          context: context,
          message: "Unable to take a photo of your scooter. Please try again.",
          btnTxt: "Try Again",
          title: 'Unable to upload',
          onTap: () async {
            await takePhoto(picState);
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    var scanArea = (MediaQuery.of(context).size.width < 400 ||
            MediaQuery.of(context).size.height < 400)
        ? 150.0
        : 300.0;
    double cutWidth = MediaQuery.of(context).size.width - 50;
    double cutHeight = MediaQuery.of(context).size.height * 0.6;
    double offSet = 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        // statusBarColor: Colors.transparent,
        statusBarColor: const Color.fromRGBO(0, 0, 0, 0.8),
        statusBarIconBrightness: Brightness.dark,
      ),
      child: new WillPopScope(
        onWillPop: () async {
          // HelperUtility.goPageReplace(
          //     context: context, routeName: Routes.HOWRIDE);
          return false;
        },
        child: Scaffold(
          body: CameraAwesomeBuilder.custom(
            builder: (cameraState) {
              return Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.zero,
                    child: Container(
                      decoration: ShapeDecoration(
                        color: Colors.transparent,
                        shape: QrScannerOverlayShape(
                          cutOutBottomOffset: offSet,
                          borderColor: Colors.white,
                          borderRadius: 10,
                          borderLength: 50,
                          borderWidth: 15,
                          cutOutHeight: cutHeight,
                          cutOutWidth: cutWidth,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.only(
                        top: MediaQuery.of(context).size.height * 0.08),
                    alignment: Alignment.topCenter,
                    child: Text(
                        textAlign: TextAlign.center,
                        'Take a shot to the eScooter\n placed properly',
                        style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Montserrat-SemiBold')),
                  ),
                  Positioned(
                    bottom: 30,
                    left: 0,
                    child: Column(
                      children: [
                        // ============ Take Photo Button
                        Container(
                          height: HelperUtility.screenHeight(context) * 0.08,
                          width: HelperUtility.screenWidth(context),
                          padding: EdgeInsets.only(
                              bottom: 12,
                              left: (MediaQuery.of(context).size.width -
                                      cutWidth) /
                                  2,
                              right: (MediaQuery.of(context).size.width -
                                      cutWidth) /
                                  2),
                          child: OutlinedButton.icon(
                            icon: Container(
                              width: 15,
                              height: 15,
                              child: Image.asset('assets/images/camera.png'),
                            ),
                            label: const Text('Take a shot',
                                style: TextStyle(
                                    fontSize: 16.0,
                                    color: Colors.white,
                                    fontFamily: 'Montserrat-SemiBold',
                                    fontWeight: FontWeight.w700)),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Color.fromRGBO(0, 0, 0, 0),
                              textStyle: const TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Montserrat'),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.0),
                                side: const BorderSide(color: Colors.white),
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
                              cameraState.when(onPhotoMode: (picState) async {
                                await takePhoto(picState);
                              });
                            },
                          ),
                        ),

                        // =========== TURN FLASH ON/ OFF  BUTTON
                        Container(
                          height: 20,
                          child: OutlinedButton(
                            onPressed: () async {
                              // await _controller?.toggleFlash();
                            },
                            child: Text(
                              'TURN ON FLASH',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'Montserrat-Bold',
                                  color: Colors.white),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: Colors.transparent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
            saveConfig: SaveConfig.photo(
              pathBuilder: () async {
                final Directory extDir = await getTemporaryDirectory();
                final testDir = await Directory('${extDir.path}/ridemove')
                    .create(recursive: true);
                return '${testDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
              },
            ),
          ),
        ),
      ),
    );
  }

//   @override
//   Widget build(BuildContext context) {
//     var scanArea = (MediaQuery.of(context).size.width < 400 ||
//             MediaQuery.of(context).size.height < 400)
//         ? 150.0
//         : 300.0;
//     double cutWidth = MediaQuery.of(context).size.width * 0.8;
//     double cutHeight = MediaQuery.of(context).size.height * 0.6;
//     double offSet = 0;
//     return new WillPopScope(
//       onWillPop: () async {
//         HelperUtility.goPageReplace(
//             context: context, routeName: Routes.HOWRIDE);
//         return false;
//         //  HelperUtility.goPageReplace(
//         //     context: context, routeName: Routes.HOWRIDE);
//       },
//       child: AnnotatedRegion<SystemUiOverlayStyle>(
//         value: const SystemUiOverlayStyle(
//           statusBarColor: Colors.transparent,
//           statusBarIconBrightness: Brightness.dark,
//         ),
//         child: Scaffold(
//           // controller has finished initializing.
//           body: (_controller == null || !_controller!.value.isInitialized)
//               ? Container()
//               : Stack(
//                   children: [
//                     CameraAwesomeBuilder.custom(
//                       saveConfig: SaveConfig.photo(
//                         pathBuilder: () => _path(CaptureMode.photo),
//                       ),
//                       // onMediaTap: (mediaCapture) {
//                       //   // OpenFile.open(mediaCapture.filePath);
//                       // },
//                       builder: (state) {
//                         return Stack(children: [
//                           Container(
//                             color: Colors.transparent,
//                           ),
//                           Column(
//                             children: [
//                               Container(
//                                 // height:
//                                 //     MediaQuery.of(context).size.height * 0.085,
//                                 width: double.infinity,
//                                 margin: EdgeInsets.only(
//                                     top: MediaQuery.of(context).size.height *
//                                         0.6,
//                                     left: (MediaQuery.of(context).size.width -
//                                             cutWidth) /
//                                         2,
//                                     right: (MediaQuery.of(context).size.width -
//                                             cutWidth) /
//                                         2),
//                                 padding: const EdgeInsets.only(bottom: 12),
//                                 child: OutlinedButton.icon(
//                                   icon: Container(
//                                     width: 15,
//                                     height: 15,
//                                     child:
//                                         Image.asset('assets/images/camera.png'),
//                                   ),
//                                   label: const Text('Take a shot',
//                                       style: TextStyle(
//                                           fontSize: 16.0,
//                                           color: Colors.white,
//                                           fontFamily: 'Montserrat-SemiBold',
//                                           fontWeight: FontWeight.w700)),
//                                   style: OutlinedButton.styleFrom(
//                                     backgroundColor: Color.fromRGBO(0, 0, 0, 0),
//                                     textStyle: const TextStyle(
//                                         color: Colors.white,
//                                         fontFamily: 'Montserrat'),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(16.0),
//                                       side:
//                                           const BorderSide(color: Colors.white),
//                                     ),
//                                   ).copyWith(
//                                     side: MaterialStateProperty.resolveWith<
//                                         BorderSide>(
//                                       (Set<MaterialState> states) {
//                                         return BorderSide(
//                                           color: Colors.white,
//                                           width: 1,
//                                         );
//                                         // Defer to the widget's default.
//                                       },
//                                     ),
//                                   ),
//                                   onPressed: () async {
//                                     state.when(
//                                       onPhotoMode: (photoState) =>
//                                           photoState.saveConfig,
//                                     );
//                                     // await _initializeControllerFuture;
//                                     // final image =
//                                     //     await _controller.takePicture();
//                                     // print(image.path);
//                                     // if (!mounted) return;

//                                     /**************************************** Add api  ***************/

//                                     /**********/

//                                     // if (UploadPossibility == 1)
//                                     //   HelperUtility.goPageReplace(
//                                     //       context: context,
//                                     //       routeName: Routes.HOWRIDE);
//                                     // else {
//                                     //   setState(() {
//                                     //     UploadPossibility = 1;
//                                     //   });
//                                     //   unableAlert(
//                                     //     context: context,
//                                     //     message:
//                                     //         "Unable to take a photo of your scooter. Please try again.",
//                                     //     btnTxt: "Try Again",
//                                     //     title: 'Unable to upload',
//                                     //   );
//                                     // }
//                                   },
//                                 ),
//                               ),
//                               Container(
//                                 height: 20,
//                                 child: OutlinedButton(
//                                   onPressed: () async {
//                                     // await _controller?.toggleFlash();
//                                   },
//                                   child: Text(
//                                     'TURN ON FLASH',
//                                     style: TextStyle(
//                                         fontSize: 12,
//                                         fontFamily: 'Montserrat-Bold',
//                                         color: Colors.white),
//                                   ),
//                                   style: OutlinedButton.styleFrom(
//                                     side: BorderSide(
//                                       color: Colors.transparent,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ]);
//                       },
//                     ),

//                     Padding(
//                       padding: EdgeInsets.zero,
//                       child: Container(
//                         decoration: ShapeDecoration(
//                           color: Colors.transparent,
//                           shape: QrScannerOverlayShape(
//                             cutOutBottomOffset: offSet,
//                             borderColor: Colors.white,
//                             borderRadius: 10,
//                             borderLength: 50,
//                             borderWidth: 15,
//                             cutOutHeight: cutHeight,
//                             cutOutWidth: cutWidth,
//                           ),
//                         ),
//                       ),
//                     ),
//                     Container(
//                       padding: EdgeInsets.only(
//                           top: MediaQuery.of(context).size.height * 0.1),
//                       alignment: Alignment.topCenter,
//                       child: Text(
//                           textAlign: TextAlign.center,
//                           'Take a shot to the eScooter\n placed properly',
//                           style: TextStyle(
//                               fontSize: 16.0,
//                               color: Colors.white,
//                               fontWeight: FontWeight.w600,
//                               fontFamily: 'Montserrat-SemiBold')),
//                     ),

//                     // CameraPreview(_controller!),
//                     // PrimaryButton(
//                     //     context: context,
//                     //     onTap: () async {
//                     //       final CameraController? cameraController =
//                     //           _controller;
//                     //       if (cameraController == null ||
//                     //           !cameraController.value.isInitialized) {
//                     //         print('Error: select a camera first.');
//                     //         return null;
//                     //       }

//                     //       if (cameraController.value.isTakingPicture) {
//                     //         // A capture is already pending, do nothing.
//                     //         return null;
//                     //       }

//                     //       try {
//                     //         final XFile file =
//                     //             await cameraController.takePicture();
//                     //         print("................. Take Photo ............");
//                     //         print(file.path);
//                     //         return file;
//                     //       } on CameraException catch (e) {
//                     //         print(e);
//                     //         return null;
//                     //       }
//                     //     },
//                     //     title: "Take Photo"),
//                   ],
//                 ),

// //           FutureBuilder<void>(
// //             future: _initializeControllerFuture,
// //             builder: (context, snapshot) {
// //               if (snapshot.connectionState == ConnectionState.done) {
// //                 // If the Future is complete, display the preview.

// //                 return Stack(
// //                   children: [
// //                     Container(
// //                       margin: EdgeInsets.only(
// //                           top:
// //                               (MediaQuery.of(context).size.height - cutHeight) /
// //                                       2 -
// //                                   offSet,
// //                           left: (MediaQuery.of(context).size.width - cutWidth) /
// //                               2),
// //                       width: cutWidth,
// //                       height: cutHeight,
// //                       child: CameraPreview(_controller),
// //                     ),
// //                     Padding(
// //                       padding: EdgeInsets.zero,
// //                       child: Container(
// //                         decoration: ShapeDecoration(
// //                           color: Colors.transparent,
// //                           shape: QrScannerOverlayShape(
// //                             cutOutBottomOffset: offSet,
// //                             borderColor: Colors.white,
// //                             borderRadius: 10,
// //                             borderLength: 50,
// //                             borderWidth: 15,
// //                             cutOutHeight: cutHeight,
// //                             cutOutWidth: cutWidth,
// //                           )!,
// //                         ),
// //                       ),
// //                     ),
// //                     Container(
// //                       padding: EdgeInsets.only(
// //                           top: MediaQuery.of(context).size.height * 0.1),
// //                       alignment: Alignment.topCenter,
// //                       child: Text(
// //                           textAlign: TextAlign.center,
// //                           'Take a shot to the eScooter\n placed properly',
// //                           style: TextStyle(
// //                               fontSize: 16.0,
// //                               color: Colors.white,
// //                               fontWeight: FontWeight.w600,
// //                               fontFamily: 'Montserrat-SemiBold')),
// //                     ),
// //                     Column(
// //                       children: [
// //                         Container(
// //                           height: MediaQuery.of(context).size.height * 0.085,
// //                           width: double.infinity,
// //                           margin: EdgeInsets.only(
// //                               top: MediaQuery.of(context).size.height * 0.86,
// //                               left: (MediaQuery.of(context).size.width -
// //                                       cutWidth) /
// //                                   2,
// //                               right: (MediaQuery.of(context).size.width -
// //                                       cutWidth) /
// //                                   2),
// //                           padding: const EdgeInsets.only(bottom: 12),
// //                           child: OutlinedButton.icon(
// //                             icon: Container(
// //                               width: 15,
// //                               height: 15,
// //                               child: Image.asset('assets/images/camera.png'),
// //                             ),
// //                             label: const Text('Take a shot',
// //                                 style: TextStyle(
// //                                     fontSize: 16.0,
// //                                     color: Colors.white,
// //                                     fontFamily: 'Montserrat-SemiBold',
// //                                     fontWeight: FontWeight.w700)),
// //                             style: OutlinedButton.styleFrom(
// //                               backgroundColor: Color.fromRGBO(0, 0, 0, 0),
// //                               textStyle: const TextStyle(
// //                                   color: Colors.white,
// //                                   fontFamily: 'Montserrat'),
// //                               shape: RoundedRectangleBorder(
// //                                 borderRadius: BorderRadius.circular(16.0),
// //                                 side: const BorderSide(color: Colors.white),
// //                               ),
// //                             ).copyWith(
// //                               side:
// //                                   MaterialStateProperty.resolveWith<BorderSide>(
// //                                 (Set<MaterialState> states) {
// //                                   return BorderSide(
// //                                     color: Colors.white,
// //                                     width: 1,
// //                                   );
// //                                   // Defer to the widget's default.
// //                                 },
// //                               ),
// //                             ),
// //                             onPressed: () async {
// //                               await _initializeControllerFuture;
// //                               final image = await _controller.takePicture();
// //                               print(image.path);
// //                               if (!mounted) return;

// // /**************************************** Add api  ***************/

// // /**********/

// //                               if (UploadPossibility == 1)
// //                                 HelperUtility.goPageReplace(
// //                                     context: context,
// //                                     routeName: Routes.HOWRIDE);
// //                               else {
// //                                 setState(() {
// //                                   UploadPossibility = 1;
// //                                 });
// //                                 unableAlert(
// //                                   context: context,
// //                                   message:
// //                                       "Unable to take a photo of your scooter. Please try again.",
// //                                   btnTxt: "Try Again",
// //                                   title: 'Unable to upload',
// //                                 );
// //                               }
// //                             },
// //                           ),
// //                         ),
// //                         Container(
// //                           height: 20,
// //                           child: OutlinedButton(
// //                             onPressed: () async {
// //                               // await _controller?.toggleFlash();
// //                             },
// //                             child: Text(
// //                               'TURN ON FLASH',
// //                               style: TextStyle(
// //                                   fontSize: 12,
// //                                   fontFamily: 'Montserrat-Bold',
// //                                   color: Colors.white),
// //                             ),
// //                             style: OutlinedButton.styleFrom(
// //                               side: BorderSide(
// //                                 color: Colors.transparent,
// //                               ),
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ],
// //                 );
// //               } else {
// //                 // Otherwise, display a loading indicator.
// //                 return const Center(child: CircularProgressIndicator());
// //               }
// //             },
// //           ),
//         ),
//       ),
//     );
//   }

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
