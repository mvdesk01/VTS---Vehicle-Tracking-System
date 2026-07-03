class DriverData {
  DriverData({
    required this.data,
    required this.succeeded,
    this.errors,
    required this.message,
  });
  late final List<Data1> data;
  late final bool succeeded;
  late final Null errors;
  late final String message;

  DriverData.fromJson(Map<String, dynamic> json){
    data = List.from(json['data']).map((e)=>Data1.fromJson(e)).toList();
    succeeded = json['succeeded'];
    errors = null;
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['data'] = data.map((e)=>e.toJson()).toList();
    _data['succeeded'] = succeeded;
    _data['errors'] = errors;
    _data['message'] = message;
    return _data;
  }
}

class Data1 {
  Data1({
    required this.driverCode,
    required this.driverName,
  });
  late final String driverCode;
  late final String driverName;

  Data1.fromJson(Map<String, dynamic> json){
    driverCode = json['driverCode'];
    driverName = json['driverName'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['driverCode'] = driverCode;
    _data['driverName'] = driverName;
    return _data;
  }
}