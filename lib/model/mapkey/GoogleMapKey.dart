/*
class GoogleMapKey {
  String? key;
  String? value;

  GoogleMapKey({this.key, this.value});

  GoogleMapKey.fromJson(Map<String, dynamic> json) {
    key = json['key'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['key'] = this.key;
    data['value'] = this.value;
    return data;
  }
}
*/



import 'dart:convert';

GoogleMapKeyResponse GoogleMapKeyFromJson(String str) => GoogleMapKeyResponse.fromJson(json.decode(str));

String GoogleMapKeyResponseToJson(GoogleMapKeyResponse data) => json.encode(data.toJson());

class GoogleMapKeyResponse {
  GoogleMapKeyResponse({
    this.key,
    this.value,
  });

  String ?key;
  String ?value;

  factory GoogleMapKeyResponse.fromJson(Map<String, dynamic> json) => GoogleMapKeyResponse(
    key: json["key"],
   value: json["value"]
  //  key: json["key"] ==null ? null :json["key"],
    //value: json["value"] ==null ? null :json["value"],

  );

  Map<String, dynamic> toJson() => {
    "key": key,
    "value": value,
  };
}


