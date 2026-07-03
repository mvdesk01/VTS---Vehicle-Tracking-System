// To parse this JSON data, do
//
//     final fillAlertNotificationVehicleResponse = fillAlertNotificationVehicleResponseFromJson(jsonString);

import 'dart:convert';

LIVETRACKINGVehicleResponse VehicleResponseFromJson(String str) => LIVETRACKINGVehicleResponse.fromJson(json.decode(str));

String fillAlertNotificationVehicleResponseToJson(LIVETRACKINGVehicleResponse data) => json.encode(data.toJson());

class LIVETRACKINGVehicleResponse {
  LIVETRACKINGVehicleResponse({
    this.data,
    this.succeeded,
    this.errors,
    this.message,
  });

  List<VehicleDatumm>? data;
  bool ?succeeded;
  dynamic? errors;
  String ?message;

  factory LIVETRACKINGVehicleResponse.fromJson(Map<String, dynamic> json) => LIVETRACKINGVehicleResponse(
    data: List<VehicleDatumm>.from(json["data"].map((x) => VehicleDatumm.fromJson(x))),
    succeeded: json["succeeded"],
    errors: json["errors"],
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "data": List<dynamic>.from(data!.map((x) => x.toJson())),
    "succeeded": succeeded,
    "errors": errors,
    "message": message,
  };
}

class VehicleDatumm {
  VehicleDatumm({
    this.imeino,
    this.vehicleRegNo,
  });

  String? imeino;
  String? vehicleRegNo;

  factory VehicleDatumm.fromJson(Map<String, dynamic> json) => VehicleDatumm(
    imeino: json["imeino"],
    vehicleRegNo: json["vehicleRegNo"],
  );

  Map<String, dynamic> toJson() => {
    "imeino": imeino,
    "vehicleRegNo": vehicleRegNo,
  };
}
