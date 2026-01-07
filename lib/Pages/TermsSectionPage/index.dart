import 'package:Move/Helpers/constant.dart';
import 'package:Move/Pages/TermsSectionPage/drink.dart';
import 'package:Move/Pages/TermsSectionPage/helmet.dart';
import 'package:Move/Pages/TermsSectionPage/prohibit.dart';
import 'package:Move/Pages/TermsSectionPage/terms_service.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TermsSectionPage extends StatefulWidget {
  const TermsSectionPage({
    super.key,
  });

  @override
  State<TermsSectionPage> createState() => _TermsSectionPage();
}

class _TermsSectionPage extends State<TermsSectionPage> {
  final _pageController = PageController();

  int pageIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void nextPage() {
    _pageController.nextPage(
        duration: Duration(milliseconds: 400), curve: Curves.easeIn);
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> sliderPages = [
      TermsService(onNext: () {
        nextPage();
      }),
      Prohibit(onNext: () {
        nextPage();
      }),
      Helmet(onNext: () {
        nextPage();
      }),
      Drink(onNext: () {
        nextPage();
      }),
    ];
    _buildPageView() {
      return Container(
        height: MediaQuery.of(context).size.height,
        child: PageView.builder(
          physics: NeverScrollableScrollPhysics(),
          itemCount: sliderPages.length,
          controller: _pageController,
          itemBuilder: (BuildContext context, int index) {
            return sliderPages[index];
          },
          onPageChanged: (index) {
            // pageIndex = pageIndex + 1;
            setState(() {
              pageIndex = index;
            });
          },
        ),
      );
    }

    _buildIndicator() {
      return Positioned(
        left: 0.0,
        right: 0.0,
        bottom: pageIndex == 0 ? 250 : 120,
        child: Column(
          children: [
            const SizedBox(height: 16.0),
            DotsIndicator(
              dotsCount: sliderPages.length,
              position: pageIndex.toDouble(),
              decorator: DotsDecorator(
                  color: Color(0xFFB5B5B5),
                  activeColor: ColorConstants.cPrimaryBtnColor,
                  size: const Size(8.0, 4.0),
                  activeSize: const Size(32.0, 4.0),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0)),
                  activeShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0)),
                  spacing: EdgeInsets.symmetric(horizontal: 2)),
            ),
          ],
        ),
      );
    }

    _buildBody() {
      return Column(
        children: <Widget>[
          Stack(
            children: <Widget>[
              _buildPageView(),
              _buildIndicator(),
            ],
          ),
        ],
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: _buildBody(),
      ),
    );
  }
}
