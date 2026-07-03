// To parse this JSON data, do
//
//     final addBranchRequest = addBranchRequestFromJson(jsonString);

import 'dart:convert';

Updatepassword_request addBranchRequestFromJson(String str) => Updatepassword_request.fromJson(json.decode(str));

String addBranchRequestToJson(Updatepassword_request data) => json.encode(data.toJson());

class Updatepassword_request {
  Updatepassword_request({
    this.userId,
     this.newPassword,
    this.confirmPassword,
  });

  int ?userId;
   String? newPassword;
  String ?confirmPassword;


  factory Updatepassword_request.fromJson(Map<String, dynamic> json) => Updatepassword_request(
    userId: json["userId"],
    newPassword: json["newPassword"],
    confirmPassword: json["confirmPassword"],
     );

  Map<String, dynamic> toJson() => {

    "userId": userId,
    "newPassword": newPassword,
    "confirmPassword": confirmPassword,

  };
}
