class Errors {
  Errors({
    required this.succeeded,
    required this.message,
  });
  late final bool succeeded;
  late final String message;

  Errors.fromJson(Map<String, dynamic> json){
    succeeded = json['succeeded'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['succeeded'] = succeeded;
    _data['message'] = message;
    return _data;
  }
}