// To parse this JSON data, do
//
//     final addBranchResponse = addBranchResponseFromJson(jsonString);

import 'dart:convert';

Changepassword_Response changepassword_ResponseFromJson(String str) => Changepassword_Response.fromJson(json.decode(str));

String changepassword_ResponseToJson(Changepassword_Response data) => json.encode(data.toJson());

class Changepassword_Response {
  Changepassword_Response({
    this.value,
    this.succeeded,
    this.message,
  });
  bool ?succeeded;
  String? value;
  String ?message;

  factory Changepassword_Response.fromJson(Map<String, dynamic> json) => Changepassword_Response(
    succeeded:  json["succeeded"]==null  ? null :json["succeeded"],
    value: json["value"]==null  ? null :json["value"],
    message: json["message"]==null  ? null :json["message"],
  );

  Map<String, dynamic> toJson() => {
    "succeeded": succeeded,
    "value": value,
    "message": message,
  };
}
