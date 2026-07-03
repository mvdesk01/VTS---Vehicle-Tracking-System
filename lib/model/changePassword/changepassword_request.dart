// To parse this JSON data, do
//
//     final addBranchRequest = addBranchRequestFromJson(jsonString);

import 'dart:convert';

Changepassword_request addBranchRequestFromJson(String str) => Changepassword_request.fromJson(json.decode(str));

String addBranchRequestToJson(Changepassword_request data) => json.encode(data.toJson());

class Changepassword_request {
  Changepassword_request({
    this.userId,
    this.vendorSrNo,
    this.oldPassword,
    this.branchSrNo,
    this.newPassword,
    this.confirmPassword,
    this.acUser,
  });

  int ?userId;
  int ?vendorSrNo;
  int ? branchSrNo;
  String ?oldPassword;
  String? newPassword;
  String ?confirmPassword;
  String ?acUser;

  factory Changepassword_request.fromJson(Map<String, dynamic> json) => Changepassword_request(
    vendorSrNo: json["vendorSrNo"],
    branchSrNo: json["branchSrNo"],
    oldPassword: json["oldPassword"],
    userId: json["userId"],
    newPassword: json["newPassword"],
    confirmPassword: json["confirmPassword"],
    acUser: json["acUser"],
  );

  Map<String, dynamic> toJson() => {
    "vendorSrNo": vendorSrNo,
    "branchSrNo": branchSrNo,
    "oldPassword": oldPassword,
    "userId": userId,
    "newPassword": newPassword,
    "confirmPassword": confirmPassword,
    "acUser": acUser,
  };
}
