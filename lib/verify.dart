import 'package:flutter/material.dart';
import 'package:Move/Pages/QRScanPage/allow_camera.dart';
import 'verification_code.dart';
import 'welcome_back.dart';

class VerifyCode extends StatefulWidget {
  final email;
  const VerifyCode({super.key, this.email});

  @override
  State<VerifyCode> createState() => _VerifyCode();
}

class _VerifyCode extends State<VerifyCode> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _code = '';
  bool _onEditing = false;
  @override
  Widget build(BuildContext context) {
    Widget headerSection = Container(
      padding: const EdgeInsets.only(top: 32, bottom: 12),
      child: const Text(
        'Enter Verification Code',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 24, fontFamily: 'Montserrat'),
      ),
    );
    Widget titleSection = Container(
        padding: const EdgeInsets.only(bottom: 32, left: 50, right: 50),
        child: Row(children: [
          Expanded(
            /*1*/
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                        fontFamily: 'Montserrat',
                        color: Colors.grey,
                        fontSize: 15.0),
                    children: <TextSpan>[
                      TextSpan(text: 'We have sent the verification code to '),
                      TextSpan(
                        text: '${widget.email}',
                        style: TextStyle(
                          color: Color.fromRGBO(52, 202, 52, 1),
                        ),
                        /*2*/
                      )
                    ],
                  ),
                ),
              ],
            ),
          )
        ]));

    Widget VeryCodeSection = Container(
        padding: const EdgeInsets.only(top: 24, bottom: 6),
        alignment: Alignment.center,
        child: VerificationCode(
          textStyle: TextStyle(
              fontSize: 20.0, color: Colors.red[900], fontFamily: 'Montserrat'),
          keyboardType: TextInputType.number,
          underlineColor: Colors
              .amber, // If this is null it will use primaryColor: Colors.red from Theme
          length: 4,
          fullBorder: true,
          cursorColor:
              Colors.blue, // If this is null it will default to the ambient
          // clearAll is NOT required, you can delete it
          // takes any widget, so you can implement your design
          // clearAll: Container(
          //   decoration: BoxDecoration(
          //     borderRadius: BorderRadius.circular(14),
          //     border: Border.all(
          //       color:Colors.grey.shade300),
          //       ),
          //   margin: const EdgeInsets.all(16.0),
          //   padding: const EdgeInsets.all(12.0),
          //   child: Text(
          //     'Resend Code',
          //     style: TextStyle(fontSize: 18.0, color: Colors.grey[500]),
          //   ),
          // ),
          onCompleted: (String value) {
            setState(() {
              _code = value;
            });
          },
          onEditing: (bool value) {
            setState(() {
              _onEditing = value;
            });
            if (!_onEditing) FocusScope.of(context).unfocus();
          },
        ));
    Widget continueSection = Center(
        child: Align(
      alignment: Alignment.bottomCenter,
      child: Column(children: <Widget>[
        Container(
          width: double.infinity,
          height: 110,
          padding: const EdgeInsets.all(30),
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AllowCamera()),
              );
            },
            child: const Text('Continue',
                style: TextStyle(fontSize: 16.0, fontFamily: 'Montserrat')),
          ),
        ),
      ]),
    ));
    Widget statementSection = Column(children: <Widget>[
      Container(
        width: 250,
        padding: const EdgeInsets.all(12),
        alignment: Alignment.center,
        child: const Text(
          'The code will expired in 00:58',
          style: TextStyle(fontFamily: 'Montserrat'),
        ),
      ),
      Container(
          alignment: Alignment.center,
          margin: const EdgeInsets.only(left: 120, right: 120),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
          ),
          padding: const EdgeInsets.all(12.0),
          child: Text(
            'Resend Code',
            style: TextStyle(
                fontSize: 18.0,
                color: Colors.grey[350],
                fontFamily: 'Montserrat'),
          ))
    ]);
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Container(
            color: Colors.white,
            child: Scaffold(
                backgroundColor: Colors.transparent,
                // appBar: AppBar(
                //   title: const Text('Escooter'),
                //   backgroundColor: Colors.greenAccent,
                //   actions: [
                //     PopupMenuButton(
                //       // add icon, by default "3 dot" icon
                //       // icon: Icon(Icons.book)
                //         itemBuilder: (context){
                //           return [
                //             const PopupMenuItem<int>(
                //               value: 0,
                //               child: Text("My Account"),
                //             ),
                //             const PopupMenuItem<int>(
                //               value: 1,
                //               child: Text("Settings"),
                //             ),
                //             const PopupMenuItem<int>(
                //               value: 2,
                //               child: Text("Logout"),
                //             ),
                //           ];
                //         },
                //         onSelected:(value){
                //           if(value == 0){
                //             print("My account menu is selected.");
                //           }else if(value == 1){
                //             print("Settings menu is selected.");
                //           }else if(value == 2){
                //             print("Logout menu is selected.");
                //           }
                //         }
                //     ),
                //   ],
                // ),
                // body: const Center(
                //   child: Text('Hello World'),
                // ),
                body: Column(
                  children: [
                    Expanded(
                        child: ListView(
                      children: [
                        headerSection,
                        titleSection,
                        VeryCodeSection,
                        statementSection
                      ],
                    )),
                    continueSection
                  ],
                ))));
  }
}
