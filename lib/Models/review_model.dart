import 'package:Move/Models/card_model.dart';
import 'package:Move/Models/price_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  String id = "";
  String scooter_type = "";
  int startTime = DateTime.now().millisecondsSinceEpoch;
  int endTime = DateTime.now().millisecondsSinceEpoch;
  String duration = "";

  double reservation_price = 0.0;
  double ride_price = 0.0;
  double vat_price = 0.0;
  double total_price = 0.0;
  String card_type = "";
  String card_number = "";
  double rating = 0.0;
  String scooterImg = "";

  ReviewModel({
    required this.id,
    required this.scooter_type,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.reservation_price,
    required this.ride_price,
    required this.vat_price,
    required this.total_price,
    required this.card_type,
    required this.card_number,
    required this.rating,
    required this.scooterImg,
  });

  Map<String, dynamic> toMap() {
    Map<String, dynamic> returnedMap = {};
    returnedMap["id"] = this.id;
    returnedMap["scooter_type"] = this.scooter_type;
    returnedMap["startTime"] = this.startTime;
    returnedMap["endTime"] = this.endTime;
    returnedMap["duration"] = this.duration;
    returnedMap["reservation_price"] = this.reservation_price;
    returnedMap["ride_price"] = this.ride_price;
    returnedMap["vat_price"] = this.vat_price;
    returnedMap["total_price"] = this.total_price;
    returnedMap["card_type"] = this.card_type;
    returnedMap["card_number"] = this.card_number;
    returnedMap["rating"] = this.rating;
    returnedMap["scooterImg"] = this.scooterImg;
    return returnedMap;
  }

  ReviewModel.fromMap({required data}) {
    try {
      this.id = data['id'] ?? "";
      this.scooter_type =
          data['scooter_type'] != null ? data['scooter_type'].toString() : "";
      this.startTime = data['startTime'] != null
          ? int.parse(data['startTime'].toString())
          : DateTime.now().millisecondsSinceEpoch;
      this.endTime = data['endTime'] != null
          ? int.parse(data['endTime'].toString())
          : DateTime.now().millisecondsSinceEpoch;
      this.duration = data['duration'] != null ? data['duration'] : "";
      this.reservation_price =
          data['reservation_price'] != null ? data['reservation_price'] : 0.0;
      this.ride_price = data['ride_price'] != null ? data['ride_price'] : 0.0;
      this.vat_price = data['vat_price'] != null ? data['vat_price'] : 0.0;
      this.total_price =
          data['total_price'] != null ? data['total_price'] : 0.0;
      this.card_type = data['card_type'] != null ? data['card_type'] : "";
      this.card_number = data['card_number'] != null ? data['card_number'] : "";

      this.scooterImg = data['scooterImg'] != null ? data['scooterImg'] : "";
      this.rating = data['rating'] != null ? data['rating'] : 0.0;
    } catch (e) {
      print(e);
      throw ("Couldn't get review  data correctly");
    }
  }
}
