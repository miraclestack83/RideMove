import 'package:flutter/material.dart';
import 'Pages/MenuPage/main_menu.dart';

class Video extends StatefulWidget {
  const Video({super.key});

  @override
  State<Video> createState() => _Video();
}

class _Video extends State<Video> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget headerSection = Container(
        padding: const EdgeInsets.only(top: 32, bottom: 12),
        child: Row(
          children: [
            Expanded(
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                  child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(children: <TextSpan>[
                        TextSpan(
                          text: 'How to Ride ',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontFamily: 'Montserrat-SemiBold',
                          ),
                        ),
                        TextSpan(
                          text: ' eScooter',
                          style: TextStyle(
                            color: Color.fromRGBO(52, 202, 52, 1),
                            fontFamily: 'Montserrat-SemiBold',
                            fontSize: 20,
                          ),
                        ),
                      ]))),
            ])),
          ],
        ));
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Container(
            color: Colors.white,
            child: Scaffold(
                drawer: Drawer(
                  child: MainMenu(pageIndex: 3),
                ),
                backgroundColor: Colors.transparent,
                body: Column(
                  children: [
                    Expanded(
                        child: ListView(
                      children: [
                        headerSection,
                      ],
                    )),
                  ],
                ))));
  }
}
