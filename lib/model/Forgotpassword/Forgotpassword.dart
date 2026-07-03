class Forgotpassword {
  bool? succeeded;
  String? value;
  String? message;

  Forgotpassword({this.succeeded, this.value, this.message});

  Forgotpassword.fromJson(Map<String, dynamic> json) {
    succeeded = json['succeeded'];
    value = json['value'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['succeeded'] = this.succeeded;
    data['value'] = this.value;
    data['message'] = this.message;
    return data;
  }

}