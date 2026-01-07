import 'dart:ffi';

import 'package:Move/Helpers/constant.dart';
import 'package:Move/Models/price_model.dart';
import 'package:flutter/material.dart';

import '../Helpers/helperUtility.dart';

Widget SlideItem(
    {required BuildContext context,
    required PriceModel priceModel,
    Color? color = ColorConstants.cPrimaryBtnColor}) {
  return Container(
    child: Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Container(
              // height: HelperUtility.screenHeight(context) * 0.45,
              width: HelperUtility.screenWidth(context) * 0.9,
              decoration: BoxDecoration(
                color: Color.fromRGBO(229, 249, 224, 1),
                border: Border.all(
                    color: Color.fromRGBO(229, 249, 224, 1), width: 1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.only(top: 30),
                                child: Text(
                                  '${priceModel.plan}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: FontStyles.fMedium,
                                    fontWeight: FontWeight.w500,
                                    height: 1.25,
                                    letterSpacing: -0.01,
                                    color: ColorConstants.cPrimaryTitleColor,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.only(top: 20),
                                child: Text(
                                  '${priceModel.usageTime} ${priceModel.usageTimeUnit}',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontFamily: FontStyles.fBold,
                                    fontWeight: FontWeight.w600,
                                    height: 0.85,
                                    letterSpacing: -0.01,
                                    color: ColorConstants.cPrimaryTitleColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            // height: HelperUtility.screenHeight(context) * 0.17,
                            // padding: const EdgeInsets.only(bottom: 30),
                            child: getImage(priceModel),
                          ),
                          Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.only(bottom: 15),
                                child: Text(
                                  '\$ ${priceModel.totalCost.toStringAsFixed(2)} USD or',
                                  style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                      fontFamily: 'Montserrat-Medium',
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.only(bottom: 30),
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  text: TextSpan(
                                    children: <TextSpan>[
                                      TextSpan(
                                        text:
                                            '\$${priceModel.cost.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color:
                                              ColorConstants.cPrimaryBtnColor,
                                          fontFamily: FontStyles.fSemiBold,
                                          fontSize: 32,
                                          height: 1,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.01,
                                        ),
                                      ),
                                      TextSpan(
                                          text: '  USD / min',
                                          style: TextStyle(
                                              color: ColorConstants.cTxtColor2,
                                              fontSize: 14,
                                              fontFamily: 'Montserrat-Medium')),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget getImage(PriceModel price) {
  switch (price.usageTimeUnit) {
    case "minutes":
      return Image.asset(
        "assets/images/clock.png",
        height: 68,
        width: 68,
        fit: BoxFit.fill,
      );

    case "hour":
      return Image.asset(
        "assets/images/clock2.png",
        height: 68,
        width: 68,
        fit: BoxFit.fill,
      );

    case "hours":
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            child: Container(
              height: 68,
              width: 68,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    "assets/images/clock2.png",
                  ),
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(8),
            child: Container(
              height: 68,
              width: 68,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    "assets/images/clock2.png",
                  ),
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(8),
            child: Container(
              height: 68,
              width: 68,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(
                    "assets/images/clock2.png",
                  ),
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),
        ],
      );
    case "day":
      return Image.asset(
        "assets/images/clock4.png",
        height: 68,
        width: 68,
        fit: BoxFit.fill,
      );
    default:
      return Image.asset(
        "assets/images/clock1.png",
        height: 84,
        width: 84,
        fit: BoxFit.fill,
      );
  }
}
