import 'dart:async';

import 'package:Move/Helpers/constant.dart';
import 'package:Move/Helpers/helperUtility.dart';
import 'package:Move/Models/price_model.dart';
import 'package:Move/Pages/App/app_provider.dart';
import 'package:Move/Pages/MenuPage/main_menu.dart';
import 'package:Move/Pages/StartRidingPage/start_riding_page.dart';
import 'package:Move/Routes/routes.dart';
import 'package:Move/Widgets/primaryButton.dart';

import 'package:Move/Widgets/toast.dart';
import 'package:Move/Widgets/unableAlert.dart';

import 'package:Move/photo_scooter.dart';
import 'package:Move/services/httpService.dart';

import 'package:Move/services/local_notification_service.dart';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dropdown_alert/model/data_alert.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class RideNow extends StatefulWidget {
  @override
  _RideNowState createState() => _RideNowState();
}

class _RideNowState extends State<RideNow> with TickerProviderStateMixin {
  StreamSubscription<Position>? _positionStreamSubscription;
  StreamSubscription<ServiceStatus>? _serviceStatusStreamSubscription;
  final GeolocatorPlatform _geolocatorPlatform = GeolocatorPlatform.instance;

  bool _setuserLocation = false;
  bool positionStreamStarted = false;
  Position? userLocation;

  late Marker userLocationMarker;
  late final MapController _mapController;
  bool isMapReady = false;
  bool isShowProgress = false; // Show "Ride in Progress Bar"

  bool progressStatus = true; // Ride in progress

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Availabel Ride Time (seconds)
  Timer? _timer;

  // int endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 300;
  // int _totalRidetime = 10;

  late final NotificationService notificationService;

  /// is Show Init Start Riding Dialog
  bool isAllowDismiss = false;

  final GlobalKey<State> _keyLoader = new GlobalKey<State>();

  //////////////////////////////////////////////
  /// START RIDING DIALOG WAITING TIME: 60s
  /// TOTAL RIDE TIME: SECOND
  /// NOTIFY TIME BEFORE OUT OF TIME : 5 * 60s
  /// USED SCOOTER TIME
  //////////////////////////////////////////////
  int _totalRidetimeRidingWaitingTime = 60;
  int _totalRidetime = 7 * 60;
  int _notifyBeforeTime = 5 * 60;
  int _usedTime = 0;
  @override
  void initState() {
    super.initState();
    _totalRidetime = getDuraion();

    _mapController = MapController();
    _toggleServiceStatusStream();
    _toggleListening();

    notificationService = NotificationService();
    listenToNotificationStream();
    notificationService.initSetUp();

    Future.delayed(const Duration(seconds: 0), () async {
      showRidingDialog();
    });
  }

  /**************************
   * @Auth: Leopard
   * @Date: 2022.12.14
   * @Desc: Get Usage Time Seconds
   */
  int getDuraion() {
    // var appContext = AppProvider.of(context);
    PriceModel _currentPrice = AppProvider.of(context).selectedPrice;
    int _duration = (_currentPrice.totalCost / _currentPrice.cost).toInt() * 60;
    print(_duration);
    return _duration;
  }

  void listenToNotificationStream() =>
      notificationService.behaviorSubject.listen((payload) {
        print("============Notification Payload ============\r\n");
        print(payload);
      });

/********************
 * @Auth Leopard
 * @Date 2022.12.12
 * @Desc count down timer
 */
  Widget CountDownTimer({required int time_value, TextStyle? textStyle}) {
    String value = '';
    // if (time.days != null) {
    //   var days = _getNumberAddZero(time.days!);
    //   value = '$value$days days ';
    // }

    var hours = _getNumberAddZero((time_value / 3600).floor() ?? 0);
    value = '$value$hours:';
    time_value = time_value % 3600;
    var min = _getNumberAddZero((time_value / 60).floor() ?? 0);
    value = '$value$min:';
    time_value = time_value % 60;
    var sec = _getNumberAddZero(time_value ?? 0);
    value = '$value$sec';
    return Text(
      value,
      style: textStyle,
    );
  }

/********************
 * @Auth Leopard
 * @Date 2022.12.12
 * @Desc Add zero to number
 * @exam  1->01
 */
  String _getNumberAddZero(int number) {
    if (number < 10) {
      return "0" + number.toString();
    }
    return number.toString();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _positionStreamSubscription?.pause();
    _positionStreamSubscription?.cancel();
    _serviceStatusStreamSubscription?.pause();
    _serviceStatusStreamSubscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  Dialog NoRideDialog = Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          padding:
              const EdgeInsets.only(bottom: 15, left: 15, right: 15, top: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 5,
                offset: Offset(0, 3), // changes position of shadow
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                child: Image.asset('assets/images/prohibit.png'),
              ),
              Container(
                margin: const EdgeInsets.only(bottom: 10, top: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text(
                        "NO RIDE ZONE",
                        style: TextStyle(
                          fontSize: 20,
                          fontFamily: FontStyles.fBold,
                          fontWeight: FontWeight.w600,
                          color: ColorConstants.cPrimaryTitleColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.only(bottom: 20),
                child: Text(
                  "You can be fined for riding in this zone. This scooter will remain lock until you leave this zone.",
                  style: TextStyle(
                    fontFamily: FontStyles.fMedium,
                    color: Color(0xffAD0505),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),

        // ========= PAYMENT PART =============
      ],
    ),
  );

  Future<void> showNoRideDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) => NoRideDialog,
    );
  }

  Future<void> onPause() async {
    /************ Send command 73 ******** */
    await changeLock(false, () async {
      setState(() {
        progressStatus = false;
      });
      _timer?.cancel();

      // Cancel All Notification
      notificationService.cancelAllNotification();
    });
  }

  Future<void> onResume() async {
    /************ Send command 75 ******** */
    await changeLock(true, () async {
      setState(() {
        progressStatus = true;
      });
      startTimer();

      // Cancel All Notification
      notificationService.cancelAllNotification();
      scheduleNotification(
          totalRideTime: _totalRidetime, notifyTimeBefore: _notifyBeforeTime);
    });
  }

  Future<void> addMoreTime() async {
    await sendRing();
    showBottomDialog(
      img1: 'assets/images/almosttime.png',
      title: 'You\'re almost out of time',
      subtitle:
          'This scooter will automatically lock when the time is out. Please purchase addition time to keep riding.',
      btntxt: 'Add More Time',
      onTap: () async {
        // _timer?.cancel();
        final time = await Navigator.of(context).push(
          MaterialPageRoute(
              builder: (context) => const StartRiding(data: {"isMore": true})),
        );
        if (time != null) {
          setState(() {
            _totalRidetime = _totalRidetime + int.parse(time.toString());
          });
          Navigator.of(context).pop();
          scheduleNotification(
              totalRideTime: _totalRidetime,
              notifyTimeBefore: _notifyBeforeTime);
        }
      },
    );
    /********** Sound Scotter Alarm ************* */
  }

  Future<void> onDone() async {
    if (ModalRoute.of(context)?.isCurrent != null) {
      print("_______________ Dialog Opened");
      Navigator.of(context).pop();
      await Future.delayed(const Duration(milliseconds: 500), () {});
    }
    isAllowDismiss = false;
    showBottomDialog(
      img1: 'assets/images/almosttime.png',
      title: 'You\'re out of time',
      subtitle:
          'This scooter is locked and ride has ended. Please purchase addition time to keep riding.',
      btntxt: 'Done',
      isDismissible: false,
      enableDrag: false,
      onTap: () async {
        Navigator.of(context).pop();

        // Set User Ride End Time
        AppProvider.of(context).setEndRideTime(DateTime.now());
        AppProvider.of(context).setUsedTime(_usedTime);

        HelperUtility.goPageAllClear(context: context, routeName: Routes.HOME);
        // final cameras = await availableCameras();
        // final firstCamera = cameras.first;
        // HelperUtility.goPageReplace(
        //     context: context,
        //     routeName: Routes.PHOTO_SCOTTER,
        //     arg: {'camera': firstCamera});
      },
    );
  }

// If user have still time, this runs
  Future<void> onEndRide() async {
    if (_totalRidetime > 0) {
      showBottomDialog(
          img1: 'assets/images/stilltime.png',
          title: 'You still have time',
          subtitle:
              'You\'re about to end this ride with time remaining. You won\'t be reimbursed for unused time. Please',
          btntxt: 'Confirm End Ride',
          onTap: () async {
            Navigator.of(context).pop();
            notificationService.cancelAllNotification();

            _timer?.cancel();

            // Set User End Ride Time
            AppProvider.of(context).setEndRideTime(DateTime.now());
            AppProvider.of(context).setUsedTime(_usedTime);

            HelperUtility.goPageReplace(
              context: context,
              routeName: Routes.PHOTO_SCOTTER,
            );
          });
    }
  }

  Future<void> sendRing() async {
    try {
      var res = await HttpService()
          .sendRing(scooterID: AppProvider.of(context).scooterID);
      if (res['result']) {
        // showRingDialog();
      } else {
        Alert.showMessage(
            type: TypeAlert.error, title: "ERROR", message: "Failed Alarm");
      }
    } catch (e) {
      unableAlert(
          error: e.toString(),
          message: Messages.ERROR_UNABLE_BIKE,
          context: context);
    }
  }

  /*****************
   * Show "Start Ride" Dialog
   */
  void showRidingDialog() {
    isAllowDismiss = false;

    // ========= Start Timer for closing this dialog
    _timer = new Timer.periodic(
      Duration(seconds: _totalRidetimeRidingWaitingTime),
      (Timer timer) async {
        // After 60s, close modal, cancel this timer;
        _timer?.cancel();
        Navigator.of(context).pop();

        setState(() {
          isShowProgress = true;
          isAllowDismiss = true;
        });
        // Start Riding Timer
        // startTimer();
        startRiding();
      },
    );
    showBottomDialog(
        img1: 'assets/images/nowbike.png',
        img2: 'assets/images/nowcheck.png',
        title: 'Let\'s ride',
        subtitle:
            'You can start your ride by now.Kick your scooter to get going!',
        btntxt: "Start Riding",
        isDismissible: false,
        enableDrag: false,
        onTap: () {
          _timer?.cancel();

          Navigator.of(context).pop();

          setState(() {
            isShowProgress = true;
            isAllowDismiss = true;
          });
          // startTimer();
          startRiding();

          // _countTimeController.start();
        });
  }

/************* Check NoRideZone Function **************/
  bool isNoRideZone = false;
  void CheckNoRideZone(Position userLocation, Position noRide) {}

/*************/

  void moveToUserLocation() {
    _animatedMapMove(
        LatLng(userLocation!.latitude, userLocation!.longitude), 15);
  }

  void _animatedMapMove(LatLng destLocation, double destZoom) {
    // Create some tweens. These serve to split up the transition from one location to another.
    // In our case, we want to split the transition be<tween> our current map center and the destination.
    final latTween = Tween<double>(
        begin: _mapController.center.latitude, end: destLocation.latitude);
    final lngTween = Tween<double>(
        begin: _mapController.center.longitude, end: destLocation.longitude);
    final zoomTween = Tween<double>(begin: _mapController.zoom, end: destZoom);

    // Create a animation controller that has a duration and a TickerProvider.
    final controller = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);
    // The animation determines what path the animation will take. You can try different Curves values, although I found
    // fastOutSlowIn to be my favorite.
    final Animation<double> animation =
        CurvedAnimation(parent: controller, curve: Curves.fastOutSlowIn);

    controller.addListener(() {
      _mapController.move(
          LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
          zoomTween.evaluate(animation));
    });

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        controller.dispose();
      } else if (status == AnimationStatus.dismissed) {
        controller.dispose();
      }
    });

    controller.forward();
  }

  void _toggleServiceStatusStream() {
    // if service is turn off
    if (_serviceStatusStreamSubscription == null) {
      // Request service turn on
      final serviceStatusStream = _geolocatorPlatform.getServiceStatusStream();
      _serviceStatusStreamSubscription =
          serviceStatusStream.handleError((error) {
        // If error exist , Turn off service
        _serviceStatusStreamSubscription?.cancel();
        _serviceStatusStreamSubscription = null;
      }).listen((serviceStatus) {
        String serviceStatusValue;

        if (serviceStatus == ServiceStatus.enabled) {
          // If Service is enable, Start user's position tracking
          if (positionStreamStarted) {
            _toggleListening();
          }
          serviceStatusValue = 'enabled';
        } else {
          // If Service is disable, turn off service
          if (_positionStreamSubscription != null) {
            setState(() {
              _positionStreamSubscription?.cancel();
              _positionStreamSubscription = null;
            });
          }
          serviceStatusValue = 'disabled';
        }
        // _updatePositionList(
        //   _PositionItemType.log,
        //   'Location service has been $serviceStatusValue',
        // );
      });
    }
  }

  void _toggleListening() {
    if (_positionStreamSubscription == null) {
      final positionStream = _geolocatorPlatform.getPositionStream();
      _positionStreamSubscription = positionStream.handleError((error) {
        _positionStreamSubscription?.cancel();
        _positionStreamSubscription = null;
      }).listen((position) => {
            print(position.toString()),
            setState(() {
              _setuserLocation = true;
              userLocation = position;
              isMapReady = true;
              // position = LatLng(37.31936, 101.94528);
              userLocationMarker = Marker(
                width: 50.0,
                height: 50.0,
                point: LatLng(position.latitude, position.longitude),
                builder: (ctx) => Container(
                    child: Stack(children: <Widget>[
                  Image.asset('assets/images/usermarker.png'),
                ])),
              );
            }),
          });
      _positionStreamSubscription?.pause();
    }

    setState(() {
      if (_positionStreamSubscription == null) {
        return;
      }

      String statusDisplayValue;
      if (_positionStreamSubscription!.isPaused) {
        _positionStreamSubscription!.resume();
        statusDisplayValue = 'resumed';
      } else {
        _positionStreamSubscription!.pause();
        statusDisplayValue = 'paused';
      }
    });
  }

  /********************************
   * @Auth: geniusdev
   * @Date: 2022.12.16
   * @Desc: Handle Back Button
   */
  Future<bool> _handleBackButton() async {
    // ======= If Start Riding Dialog is opened

    return isAllowDismiss;
  }

  /**********************************
   * @Auth: geniusdev
   * @Date: 2022.12.16
   * @Desc: Start Riding
   */
  Future<void> startRiding() async {
    await changeLock(true, () async {
      scheduleNotification(
        totalRideTime: _totalRidetime,
        notifyTimeBefore: _notifyBeforeTime,
      );

      // Set User Start Ride Time
      AppProvider.of(context).setStartRideTime(DateTime.now());
      startTimer();
    });
  }

  /*********************************
   * @Auth: geniusdev0813@gmail.com
   * @Date: 2022.12.16
   * @Desc: Schedule Notification
   */
  void scheduleNotification(
      {required int totalRideTime,
      required int notifyTimeBefore,
      bool isRemove = false}) async {
    if (isRemove) await notificationService.cancelAllNotification();

    notificationService.showScheduledLocalNotification(
        id: 0,
        title: "Time is Up!",
        body:
            "This scooter is locked and ride has ended. Please purchase addition time to keep riding.",
        payload: "",
        seconds: totalRideTime);

    if (totalRideTime - notifyTimeBefore > 0)
      notificationService.showScheduledLocalNotification(
          id: 1,
          title: "You\'re almost out of time",
          body:
              "This scooter will automatically lock when the time is out. Please purchase addition time to keep riding.",
          payload: "",
          seconds: totalRideTime - notifyTimeBefore);
  }

  /***************************
   * @Auth: geniusdev
   * @Auth: 2022.12.16
   * @Desc: Lock/ Unlock Scooter
   */
  Future<void> changeLock(bool isUnlock, Function callback) async {
    HelperUtility.showProgressDialog(
        context: context,
        key: _keyLoader,
        title: isUnlock ? "Unlocking..." : "Locking...");
    var res = await HttpService().changeLockStatus(status: isUnlock.toString());
    HelperUtility.closeProgressDialog(_keyLoader);
    if (res['result']) {
      return callback();
    } else {
      await unableAlert(
        context: context,
        message: Messages.ERROR_UNABLE_BIKE,
        error: res['message'],
        scooterID: AppProvider.of(context).scooterID,
      );
    }
  }

  /****************** 
   * @Auth: Leopard
   * @Date: 2022.12.12
   * @Desc: ShowBottomDialog
   * *************************/
  void showBottomDialog({
    required String img1,
    String? img2,
    required String title,
    required String subtitle,
    required String btntxt,
    required Function onTap,
    bool? isDismissible = true,
    bool? enableDrag = true,
    Color? color,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.5),
      isDismissible: isDismissible!,
      enableDrag: enableDrag!,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async {
            return await _handleBackButton();
            // return true;
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                  margin:
                      const EdgeInsets.only(bottom: 20, left: 15, right: 15),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: Offset(0, 3), // changes position of shadow
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        child: Image.asset(img1),
                      ),
                      Container(
                        margin: const EdgeInsets.only(bottom: 10, top: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            img2 != null ? Image.asset(img2) : Container(),
                            Container(
                              padding: const EdgeInsets.only(left: 10),
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontFamily: 'Montserrat-SemiBold',
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(bottom: 20),
                        child: Text(
                          subtitle,
                          style: TextStyle(
                            fontFamily: 'Montserrat-Medium',
                            color: color,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      PrimaryButton(
                          width: HelperUtility.screenWidth(context),
                          context: context,
                          onTap: () {
                            onTap();
                          },
                          horizontalPadding: 0,
                          title: btntxt)
                    ],
                  )),

              // ========= PAYMENT PART =============
            ],
          ),
        );
      },
    );
  }

/***********************************************
 * @Auth Leopard
 * @Date 2022.12.02
 * @Desc Start Timer
 */
  void startTimer() {
    const oneSec = const Duration(seconds: 1);
    _timer = new Timer.periodic(
      oneSec,
      (Timer timer) async {
//         if (!mounted) {
//           return;
//         }

        setState(() {
          _totalRidetime--;
          _usedTime++;
        });
        if (_totalRidetime == _notifyBeforeTime) {
          await addMoreTime();
        } else if (_totalRidetime == 0) {
          setState(() {
            timer.cancel();
          });
          await onDone();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    var appContext = AppProvider.of(context);
    if (appContext.lastUserLocation != null) {
      userLocation =
          userLocation == null ? appContext.lastUserLocation! : userLocation;
      _setuserLocation = true;
    }

    return new WillPopScope(
        onWillPop: () async {
          return false;
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
          ),
          child: Scaffold(
            key: _scaffoldKey,
            drawer: Drawer(
              child: MainMenu(
                pageIndex: -1,
              ),
            ),
            body: Container(
              child: Stack(children: <Widget>[
                if (_setuserLocation && userLocation != null)
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      onMapReady: () {
                        setState(() {
                          isMapReady = true;
                        });
                      },
                      center: LatLng(
                          userLocation!.latitude, userLocation!.longitude),
                      zoom: 15,
                      maxZoom: 18,
                      minZoom: 3,
                      interactiveFlags:
                          InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                    ),
                    children: [
                      TileLayer(urlTemplate: AppConstants.urlTemplate),
                      MarkerLayer(markers: [
                        Marker(
                          width: 50.0,
                          height: 50.0,
                          point: LatLng(
                              userLocation!.latitude, userLocation!.longitude),
                          builder: (ctx) => Container(
                            child: InkWell(
                              onTap: () async {
                                // show No Ride Zone Dialog

                                showNoRideDialog(context);
                              },
                              child: Stack(children: <Widget>[
                                Image.asset('assets/images/usermarker.png'),
                              ]),
                            ),
                          ),
                        ),
                      ])
                    ],
                  ),
                Row(
                  children: <Widget>[
                    InkWell(
                      onTap: () {
                        _scaffoldKey.currentState!.openDrawer();
                      },
                      child: Container(
                          alignment: Alignment.topLeft,
                          margin: const EdgeInsets.only(top: 45, left: 12),
                          width: MediaQuery.of(context).size.width * 0.15,
                          height: 60,
                          child: Image.asset('assets/images/menuimg.png')),
                    ),
                    if (isShowProgress)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(
                            top: 45,
                            right: 10,
                          ),
                          height: 45,
                          width: MediaQuery.of(context).size.width * 0.7,
                          child: OutlinedButton.icon(
                            icon: Container(
                                child: Image.asset(
                                    'assets/images/progressbike.png')),
                            label: Text(
                              progressStatus
                                  ? 'Ride in Progress'
                                  : 'Ride in Paused',
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16.0,
                                  fontFamily: 'Montserrat-SemiBold',
                                  fontWeight: FontWeight.w400),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              textStyle: TextStyle(color: Colors.grey),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    MediaQuery.of(context).size.width * 0.025),
                                side: const BorderSide(color: Colors.white),
                              ),
                            ),
                            onPressed: () {
                              showBottomDialog(
                                  img1: 'assets/images/stilltime.png',
                                  title: 'You still have time',
                                  subtitle:
                                      'You\'re about to end this ride with time remaining. You won\'t be reimbursed for unused time. Please',
                                  btntxt: 'Confirm end Ride',
                                  onTap: () {
                                    return Navigator.of(context).pop();
                                  });
                            },
                          ),
                        ),
                      ),
                  ],
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        InkWell(
                          onTap: () => moveToUserLocation(),
                          child: Container(
                              margin:
                                  const EdgeInsets.only(right: 12, bottom: 12),
                              alignment: Alignment.bottomRight,
                              width: 120,
                              height: 60,
                              child: Image.asset('assets/images/zoomimg.png')),
                        )
                      ],
                    ),
                    Container(
                        margin: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.white),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Column(
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(
                                      left: 10, top: 20, bottom: 5, right: 10),
                                  child: Image.asset('assets/images/bar1.png'),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(
                                    left: 10,
                                    top: 5,
                                    bottom: 20,
                                    right: 10,
                                  ),
                                  child: Text(
                                    '84km (92%)',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 14,
                                        height: 1,
                                        fontFamily: FontStyles.fMedium),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              width: 1,
                              child: Center(
                                child: Container(
                                  width: 1,
                                  margin: EdgeInsetsDirectional.only(
                                      top: 1, bottom: 1),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      left: Divider.createBorderSide(context,
                                          color: Colors.grey[200], width: 2),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Column(
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(
                                      left: 10, top: 20, bottom: 5, right: 10),
                                  child: Image.asset('assets/images/visa.png'),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(
                                      left: 10, top: 5, bottom: 20, right: 10),
                                  child: Text(
                                    "\$${appContext.selectedPrice.totalCost.toString()}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 20,
                                      height: 1,
                                      fontFamily: FontStyles.fMedium,
                                    ),
                                  ),
                                )
                              ],
                            ),
                            SizedBox(
                              width: 1,
                              height: 58,
                              child: Center(
                                child: Container(
                                  width: 1,
                                  margin: EdgeInsetsDirectional.only(
                                      top: 1, bottom: 1),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      left: Divider.createBorderSide(context,
                                          color: Colors.grey[200], width: 2),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                // setState(() {
                                //   _ridingState = 4;
                                // });
                              },
                              child: Column(
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(
                                        left: 10,
                                        top: 20,
                                        // bottom: 5,
                                        right: 10),
                                    child: Image.asset(
                                      'assets/images/clockdetail.png',
                                      width: 24,
                                      height: 24,
                                    ),
                                  ),
                                  Container(
                                    margin: const EdgeInsets.only(
                                        left: 10,
                                        top: 5,
                                        bottom: 20,
                                        right: 10),
                                    child: CountDownTimer(
                                      time_value: _totalRidetime,
                                      textStyle: TextStyle(
                                        fontFamily: FontStyles.fMedium,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )),
                    Container(
                      color: Colors.white,
                      child: Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 10, bottom: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                    child: Image.asset(
                                  'assets/images/ridenowbike.png',
                                  width: 30,
                                  height: 30,
                                )),
                                Container(
                                  padding: const EdgeInsets.only(left: 10),
                                  child: ClipRRect(
                                      borderRadius: BorderRadius.circular(15),
                                      child: Container(
                                          height: 30,
                                          padding: const EdgeInsets.only(
                                              left: 10,
                                              top: 5,
                                              right: 10,
                                              bottom: 5),
                                          color: Colors.grey[300],
                                          child: Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 5),
                                                child: Text(
                                                    "#${appContext.scooterID}",
                                                    style: TextStyle(
                                                        fontSize: 14,
                                                        fontFamily:
                                                            FontStyles.fMedium,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: Color.fromRGBO(
                                                            102, 102, 102, 1))),
                                              )
                                            ],
                                          ))),
                                )
                              ],
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(
                                left: 14, bottom: 10, right: 14),
                            child: Divider(
                              color: Colors.grey[400],
                            ),
                          ),
                          Row(
                            children: [
                              PrimaryButton(
                                  width:
                                      HelperUtility.screenWidth(context) * 0.5,
                                  context: context,
                                  margin: EdgeInsets.only(bottom: 30),
                                  color: Colors.white,
                                  txtColor: ColorConstants.cTxtColor2,
                                  onTap: () async {
                                    await progressStatus
                                        ? onPause()
                                        : onResume();
                                  },
                                  title: progressStatus ? "Pause" : "Resume",
                                  icon: Icon(
                                    progressStatus
                                        ? Icons.pause
                                        : Icons.play_circle_outline,
                                    color: ColorConstants.cTxtColor2,
                                  ),
                                  borderColor: Colors.grey[400]),
                              PrimaryButton(
                                width: HelperUtility.screenWidth(context) * 0.5,
                                context: context,
                                margin: EdgeInsets.only(bottom: 30),
                                onTap: () async {
                                  await onEndRide();
                                },
                                title: "End Ride",
                                icon: Container(
                                  child: Image.asset(
                                    'assets/images/endride.png',
                                    width: 30,
                                    height: 30,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ));
  }
}
