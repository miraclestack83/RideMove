import 'package:flutter/material.dart';
import'package:intl_phone_field/intl_phone_field.dart';
import 'verify.dart';

class PhoneNumber extends StatelessWidget{
  const PhoneNumber({super.key});

  @override
  Widget build(BuildContext context) {

    Widget headerSection = Container(
      padding: const EdgeInsets.only(top:32,bottom: 12),
      child: const Text(
        'Continue with Phone Number',
        textAlign: TextAlign.center,
        style: TextStyle(
            fontSize: 24,
            fontFamily: 'Montserrat'
        ),
      ),
    );
    Widget titleSection = Container(
      padding: const EdgeInsets.only(bottom:32,left:72,right:72),
      child: Row(
        children: [
          Expanded(
            /*1*/
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                /*2*/
                Text(
                  'Verify code will sent to your mobile phone number',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 16,
                      fontFamily: 'Montserrat'
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    Widget phoneFieldSection = Column(
        children: [
          Container(
              padding: const EdgeInsets.all(32),
              child: IntlPhoneField(
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.0),
                    borderSide:  const BorderSide(color:Colors.grey),
                  ),
                ),
                initialCountryCode: 'US',
                onChanged: (phone) {
                  print(phone.completeNumber);
                },
              )
          ),
          Container(
              padding:const EdgeInsets.only(left:32,right:32),
              child:Row(
                  children: const <Widget>[
                    Expanded(
                        child: Divider()
                    ),

                    Text("    Or    "),

                    Expanded(
                        child: Divider()
                    ),
                  ]
              )
          )
        ]
    );
    Widget buttonSection = Column(
      children: [
        SizedBox(
          width: 350,
          child:ElevatedButton.icon(
            icon:const Icon(Icons.apple_sharp, color:Colors.black),
            label:const Text('Continue with Apple', style: TextStyle(fontSize: 20.0, color:Colors.black, fontFamily: 'Montserrat')),
            style:ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              textStyle: const TextStyle(color: Colors.black, fontFamily: 'Montserrat'),
              shape:  RoundedRectangleBorder(
                borderRadius:  BorderRadius.circular(13.0),
                side: const BorderSide(color: Colors.grey),
              ),
            ),
            onPressed: () {},
          ),
        ),
        Container(
          width: 350,
          child:ElevatedButton.icon(
            icon:Container(child: Image.asset(
              'assets/images/google_icon.jpg',
              width: 30,
              height: 30,)),
            label:const Text('Continue with Google', style: TextStyle(fontSize: 20.0, color:Colors.black, fontFamily: 'Montserrat')),
            style:ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              textStyle: const TextStyle(color: Colors.black, fontFamily: 'Montserrat'),
              shape:  RoundedRectangleBorder(
                borderRadius:  BorderRadius.circular(13.0),
                side: const BorderSide(color: Colors.grey),
              ),
            ),
            onPressed: () {},
          ),
        ),
      ],
    );
    Widget continueSection = Center(
        child:Align(
          alignment: Alignment.bottomCenter,
          child: Column(
              children: <Widget>[
                Container(
                  width:350,
                  child:ElevatedButton(
                    style:ElevatedButton.styleFrom(
                      backgroundColor: Color.fromRGBO(52, 202, 52, 1),
                      textStyle: const TextStyle(color: Colors.white, fontFamily: 'Montserrat'),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13.0),
                        side: const BorderSide(color: Color.fromRGBO(52, 202, 52, 1)),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => VerifyCode(email: null,)),
                      );
                    },
                    child: const Text('Continue', style: TextStyle(fontSize: 20.0, fontFamily: 'Montserrat')),
                  ),
                ),
                Container(
                    padding: const EdgeInsets.all(15),
                    child:const Text(
                        'By creating an account, you agree to our Terms & Conditions '
                            'and acknowledge our Privacy Policy',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'Montserrat'))
                )
              ]
          ),
        )
    );
    return MaterialApp(
        title: 'Flutter layout demo',
        home: Scaffold(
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
            body:  Column(
              children: [
                Expanded(
                    child:ListView(
                      children:[
                        headerSection,
                        titleSection,
                        phoneFieldSection,
                        buttonSection
                      ],
                    )
                ),
                continueSection
              ],
            )
        )
    );
  }
}