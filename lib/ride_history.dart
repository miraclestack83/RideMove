import 'package:Move/Helpers/constant.dart';
import 'package:Move/Helpers/helperUtility.dart';
import 'package:Move/Models/review_model.dart';
import 'package:Move/Routes/routes.dart';
import 'package:Move/Services/firebase_service.dart';
import 'package:flutter/material.dart';
import 'Pages/MenuPage/main_menu.dart';

class RideHistory extends StatefulWidget {
  const RideHistory({super.key});

  @override
  State<RideHistory> createState() => _RideHistory();
}

class _RideHistory extends State<RideHistory> {
  List<ReviewModel> _reviews = [];

  bool isLoading = true;
  bool isError = false;
  @override
  void initState() {
    super.initState();
    getReviews();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> getReviews() async {
    setState(() {
      isLoading = true;
      isError = false;
    });
    try {
      FirebaseService service = FirebaseService();
      _reviews = await service.getReviews();

      print("============================");
      print(_reviews);

      setState(() {
        isLoading = false;
        isError = false;
      });
    } catch (e) {
      print("REIVEW GET ERROR:::::::::::::::::?");

      print(e.toString());
      setState(() {
        isLoading = false;
        isError = true;
      });
    }
  }

  List<Widget> reviewLists(List<ReviewModel> riviews) {
    List<Widget> reviewWidget = [];
    for (ReviewModel review in riviews) {
      reviewWidget.add(Item(
        context: context,
        review: review,
      ));
    }
    return reviewWidget;
  }

  Widget Item({required BuildContext context, required ReviewModel review}) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      margin: const EdgeInsets.only(left: 25, right: 25, bottom: 20),
      elevation: 3,
      child: InkWell(
        splashColor: Colors.blue.withAlpha(30),
        onTap: () {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (context) => RideDetail()),
          // );
          HelperUtility.goPage(
              context: context,
              routeName: Routes.RIDE_DETAIL,
              arg: {"review": review});
        },
        child: Container(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(children: [
            Container(
                decoration:
                    BoxDecoration(borderRadius: BorderRadius.circular(20)),
                height: 200,
                width: double.infinity,
                child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20.0),
                      topRight: Radius.circular(20.0),
                    ),
                    child: Image.asset(
                      'assets/images/detail.png',
                      fit: BoxFit.fill,
                    ))),
            Container(
              alignment: Alignment.topLeft,
              padding: const EdgeInsets.only(left: 25, top: 20),
              child: Text(
                HelperUtility.getFormattedTime(
                    DateTime.fromMillisecondsSinceEpoch(review.startTime),
                    "dd MMMM yyyy"),
                style: TextStyle(
                    fontSize: 16,
                    fontFamily: FontStyles.fMedium,
                    fontWeight: FontWeight.w600,
                    color: ColorConstants.cPrimaryTitleColor),
              ),
            ),
            Container(
                alignment: Alignment.topLeft,
                padding: const EdgeInsets.only(left: 25, top: 10, bottom: 20),
                child: Text(
                  '\$${review.total_price}USD',
                  style: TextStyle(
                      fontSize: 20,
                      color: Color.fromRGBO(52, 202, 52, 1),
                      fontFamily: 'Montserrat-Bold',
                      fontWeight: FontWeight.w600),
                )),
            Container(
                padding: const EdgeInsets.only(left: 20),
                child: Row(children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                          padding: const EdgeInsets.only(
                              left: 10, top: 5, right: 10, bottom: 5),
                          color: Colors.grey[300],
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/images/clockdetail.png',
                                width: 15,
                                height: 15,
                                color: const Color(0xff666666),
                              ),
                              Container(
                                padding: const EdgeInsets.only(left: 10),
                                child: Text(review.duration,
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Montserrat-SemiBold',
                                        color:
                                            Color.fromRGBO(102, 102, 102, 1))),
                              )
                            ],
                          ))),
                  Container(
                    padding: const EdgeInsets.only(left: 10),
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Container(
                            padding: const EdgeInsets.only(
                                left: 10, top: 5, right: 10, bottom: 5),
                            color: Colors.grey[300],
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.only(left: 10),
                                  child: Text('4 km',
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontFamily: 'Montserrat-SemiBold',
                                          fontWeight: FontWeight.w600,
                                          color: Color.fromRGBO(
                                              102, 102, 102, 1))),
                                )
                              ],
                            ))),
                  ),
                  Container(
                    padding: const EdgeInsets.only(left: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                        padding: const EdgeInsets.only(
                            left: 10, top: 5, right: 10, bottom: 5),
                        color: Colors.grey[300],
                        child: Row(
                          children: [
                            Container(
                              margin: const EdgeInsets.only(),
                              padding: const EdgeInsets.only(left: 10),
                              child: Text(
                                  HelperUtility.getFormattedTime(
                                      DateTime.fromMillisecondsSinceEpoch(
                                          review.startTime),
                                      "kk:mm"),
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Montserrat-SemiBold',
                                      fontWeight: FontWeight.w600,
                                      color: Color.fromRGBO(102, 102, 102, 1))),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ]))
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Container(
        color: Colors.white,
        child: Scaffold(
            drawer: Drawer(
              child: MainMenu(pageIndex: 1),
            ),
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: Icon(
                  Icons.arrow_back,
                  color: const Color(0xffB5B5B5),
                ),
              ),
              title: Text(
                'Ride History',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontFamily: 'Montserrat-SemiBold',
                  fontWeight: FontWeight.w600,
                  color: ColorConstants.cPrimaryTitleColor,
                  height: 1.4,
                ),
              ),
            ),
            backgroundColor: Colors.transparent,
            body: isLoading
                ? Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  )
                : _reviews.length > 0
                    ? Column(
                        children: [
                          Expanded(
                            child: ListView(
                              // children: [
                              //   Text("123"),
                              // ],
                              children: reviewLists(_reviews),
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: Text(
                          "NO HISTORY",
                          style: TextStyle(fontSize: 20),
                        ),
                      )),
      ),
    );
  }
}
