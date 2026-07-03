/*
import 'dart:convert';


List<VtsLivePOI> vtsLivepoiFromJson(String str) =>
    List<VtsLivePOI>.from(json.decode(str).map((x) => VtsLivePOI.fromJson(x)));
*/
/*
String vtsLivepoiToJson(List<VtsLivePOI> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));*//*





*/
/*
class VtsLivePOI {
  int? srNo;
  int? vendorSrNo;
  int? branchSrNo;
  String? poiname;
  String? poitype;
  String? description;
  int? tolerance;
  int? vehicleSrNo;
  String? locationLatitude;
  String? locationLongitude;
  String? showPoi;
  String? address;

  VtsLivePOI(
      {this.srNo,
        this.vendorSrNo,
        this.branchSrNo,
        this.poiname,
        this.poitype,
        this.description,
        this.tolerance,
        this.vehicleSrNo,
        this.locationLatitude,
        this.locationLongitude,
        this.showPoi,
        this.address});
  factory VtsLivePOI.fromJson(Map<String, dynamic> json) => VtsLivePOI(
      srNo = json['srNo'],
      vendorSrNo = json['vendorSrNo'],
      branchSrNo = json['branchSrNo'];
      poiname = json['poiname'];
      poitype = json['poitype'];
      description = json['description'];
      tolerance = json['tolerance'];
      vehicleSrNo = json['vehicleSrNo'];
      locationLatitude = json['locationLatitude'];
      locationLongitude = json['locationLongitude'];
      showPoi = json['showPoi'];
      address = json['address'];);

   VtsLivePOI.fromJson(Map<String, dynamic> json) {
    srNo = json['srNo'];
    vendorSrNo = json['vendorSrNo'];
    branchSrNo = json['branchSrNo'];
    poiname = json['poiname'];
    poitype = json['poitype'];
    description = json['description'];
    tolerance = json['tolerance'];
    vehicleSrNo = json['vehicleSrNo'];
    locationLatitude = json['locationLatitude'];
    locationLongitude = json['locationLongitude'];
    showPoi = json['showPoi'];
    address = json['address'];
  }
  Map<String, dynamic> toJson() => {

  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['srNo'] = this.srNo;
    data['vendorSrNo'] = this.vendorSrNo;
    data['branchSrNo'] = this.branchSrNo;
    data['poiname'] = this.poiname;
    data['poitype'] = this.poitype;
    data['description'] = this.description;
    data['tolerance'] = this.tolerance;
    data['vehicleSrNo'] = this.vehicleSrNo;
    data['locationLatitude'] = this.locationLatitude;
    data['locationLongitude'] = this.locationLongitude;
    data['showPoi'] = this.showPoi;
    data['address'] = this.address;
    return data;
  }
}*//*

class VtsLivePOI {
  VtsLivePOI({
    required this.srNo,
    required this.vendorSrNo,
    required this.branchSrNo,
    required this.poiname,
    required this.poitype,
    required this.description,
    required this.tolerance,
    required this.vehicleSrNo,
    required this.locationLatitude,
    required this.locationLongitude,
    required this.showPoi,
    required this.address,
  });

  final int? srNo;
  final int? vendorSrNo;
  final int? branchSrNo;
  final String? poiname;
  final String? poitype;
  final String? description;
  final int? tolerance;
  final int? vehicleSrNo;
  final String? locationLatitude;
  final String? locationLongitude;
  final String? showPoi;
  final String? address;

  factory VtsLivePOI.fromJson(Map<String, dynamic> json){
    return VtsLivePOI(
      srNo: json["srNo"],
      vendorSrNo: json["vendorSrNo"],
      branchSrNo: json["branchSrNo"],
      poiname: json["poiname"],
      poitype: json["poitype"],
      description: json["description"],
      tolerance: json["tolerance"],
      vehicleSrNo: json["vehicleSrNo"],
      locationLatitude: json["locationLatitude"],
      locationLongitude: json["locationLongitude"],
      showPoi: json["showPoi"],
      address: json["address"],
    );
  }

}
*/

// To parse this JSON data, do
//
//     final vtsLiveGeo = vtsLiveGeoFromJson(jsonString);

import 'dart:convert';
List<VtsLivePoi> VtsLivePoiFromJson(String str) =>
    List<VtsLivePoi>.from(json.decode(str).map((x) => VtsLivePoi.fromJson(x)));

String VtsLivePoiToJson(List<VtsLivePoi> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class VtsLivePoi {
  int srNo;
  int vendorSrNo;
  int branchSrNo;
  String poiname;
  String poitype;
  String description;
  double tolerance;
  int vehicleSrNo;
  String locationLatitude;
  String locationLongitude;
  String showPoi;
  String address;


  VtsLivePoi({
    required this.srNo,
    required this.vendorSrNo,
    required this.branchSrNo,
    required this.poiname,
    required this.poitype,
    required this.description,
    required this.tolerance,
    required this.vehicleSrNo,
    required this.locationLatitude,
    required this.locationLongitude,
    required this.showPoi,
    required this.address,

  });

  factory VtsLivePoi.fromJson(Map<String, dynamic> json) => VtsLivePoi(
    srNo: json["srNo"],
    vendorSrNo: json["vendorSrNo"],
    branchSrNo: json["branchSrNo"],
    poiname: json["poiname"],
    poitype: json["poitype"],
    description: json["description"],
    tolerance: json["tolerance"],
    vehicleSrNo: json["vehicleSrNo"],
    locationLatitude: json["locationLatitude"],
    locationLongitude: json["locationLongitude"],
    showPoi: json["showPoi"],
    address: json["address"],
      );

  Map<String, dynamic> toJson() => {
    "srNo": srNo,
    "vendorSrNo": vendorSrNo,
    "branchSrNo": branchSrNo,
    "poiname": poiname,
    "poitype": poitype,
    "description": description,
    "tolerance": tolerance,
    "vehicleSrNo": vehicleSrNo,
    "locationLatitude": locationLatitude,
    "locationLongitude": locationLongitude,
    "showPoi": showPoi,
    "address": address,

  };
}
