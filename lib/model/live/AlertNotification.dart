import 'dart:convert';

AlertNotification AlertNotificationResponseFromJson(String str) => AlertNotification.fromJson(json.decode(str));

String AlertNotificationResponseToJson(AlertNotification data) => json.encode(data.toJson());



class AlertNotification {
  Data? data;
  bool? succeeded;
  Null? errors;
  String? message;

  AlertNotification({this.data, this.succeeded, this.errors, this.message});

  AlertNotification.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
    succeeded = json['succeeded'];
    errors = json['errors'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['succeeded'] = this.succeeded;
    data['errors'] = this.errors;
    data['message'] = this.message;
    return data;
  }
}

class Data {
  int? srNo;
  int? vendorSrNo;
  String? vendorName;
  int? branchSrNo;
  String? branchName;
  int? vehicleSrNo;
  String? imei;
  String? vehicleRegNo;
  String? vehicleType;
  String? alertCode;
  String? alertIndication;
  String? acUser;
  String? acDate;
  String? displayStatus;
  String? araiNonarai;

  Data(
      {this.srNo,
        this.vendorSrNo,
        this.vendorName,
        this.branchSrNo,
        this.branchName,
        this.vehicleSrNo,
        this.imei,
        this.vehicleRegNo,
        this.vehicleType,
        this.alertCode,
        this.alertIndication,
        this.acUser,
        this.acDate,
        this.displayStatus,
        this.araiNonarai});

  Data.fromJson(Map<String, dynamic> json) {
    srNo = json['srNo'];
    vendorSrNo = json['vendorSrNo'];
    vendorName = json['vendorName'];
    branchSrNo = json['branchSrNo'];
    branchName = json['branchName'];
    vehicleSrNo = json['vehicleSrNo'];
    imei = json['imei'];
    vehicleRegNo = json['vehicleRegNo'];
    vehicleType = json['vehicleType'];
    alertCode = json['alertCode'];
    alertIndication = json['alertIndication'];
    acUser = json['acUser'];
    acDate = json['acDate'];
    displayStatus = json['displayStatus'];
    araiNonarai = json['araiNonarai'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['srNo'] = this.srNo;
    data['vendorSrNo'] = this.vendorSrNo;
    data['vendorName'] = this.vendorName;
    data['branchSrNo'] = this.branchSrNo;
    data['branchName'] = this.branchName;
    data['vehicleSrNo'] = this.vehicleSrNo;
    data['imei'] = this.imei;
    data['vehicleRegNo'] = this.vehicleRegNo;
    data['vehicleType'] = this.vehicleType;
    data['alertCode'] = this.alertCode;
    data['alertIndication'] = this.alertIndication;
    data['acUser'] = this.acUser;
    data['acDate'] = this.acDate;
    data['displayStatus'] = this.displayStatus;
    data['araiNonarai'] = this.araiNonarai;
    return data;
  }
}