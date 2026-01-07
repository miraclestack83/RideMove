import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:Move/Pages/QRScanPage/qr_scan_page.dart';
import 'package:passwordfield/passwordfield.dart';

class WelcomeBack extends StatefulWidget {
  const WelcomeBack({super.key});

  @override
  State<WelcomeBack> createState() => _WelcomeBack();
}

class _WelcomeBack extends State<WelcomeBack> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String get _email => _emailController.text;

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
      child: Column(children: [
        Container(
          alignment: Alignment.center,
          margin: const EdgeInsets.only(bottom: 20),
          child: Image.asset('assets/images/logo.png'),
        ),
        const Text(
          'Welcome Back!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontFamily: 'Montserrat'),
        ),
      ]),
    );
    Widget titleSection = Container(
      padding: const EdgeInsets.only(top: 32, bottom: 12, left: 25, right: 25),
      child: Row(
        children: [
          Expanded(
            /*1*/
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /*2*/
                Container(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Email',
                    textAlign: TextAlign.start,
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontFamily: 'Montserrat'),
                  ),
                ),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      hintText: 'example@email.com',
                      border: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                          borderRadius: BorderRadius.circular(15.0)),
                    ),
                    autocorrect: false,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Password',
                    textAlign: TextAlign.start,
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontFamily: 'Montserrat'),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  width: double.infinity,
                  child: PasswordField(
                      color: Colors.blue,
                      passwordConstraint: r'.*[@$#.*].*',
                      inputDecoration: PasswordDecoration(),
                      hintText: 'Password',
                      border: PasswordBorder(
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.blue.shade100,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.blue.shade100,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(width: 2, color: Colors.red.shade200),
                        ),
                      ),
                      errorMessage: ''
                      // 'must contain special character either . * @ # \$',
                      ),
                ),
                Container(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                        text: 'Forgot Password',
                        style: TextStyle(
                          color: Color.fromRGBO(52, 202, 52, 1),
                          decoration: TextDecoration.underline,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {}),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
    Widget continueSection = Center(
        child: Align(
      alignment: Alignment.bottomCenter,
      child: Column(children: <Widget>[
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.only(top: 30, left: 20, right: 20, bottom: 30),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(17),
              backgroundColor: Color.fromRGBO(52, 202, 52, 1),
              textStyle: const TextStyle(
                  color: Colors.white, fontFamily: 'Montserrat'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
                side: const BorderSide(color: Color.fromRGBO(52, 202, 52, 1)),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const QRScanPage()),
              );
            },
            child: const Text('Continue',
                style: TextStyle(fontSize: 20.0, fontFamily: 'Montserrat')),
          ),
        ),
      ]),
    ));
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Container(
            decoration: const BoxDecoration(
                image: DecorationImage(
              image: AssetImage("assets/images/escooter.png"),
              fit: BoxFit.cover,
            )),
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
                    continueSection
                  ],
                ))));
  }
}
