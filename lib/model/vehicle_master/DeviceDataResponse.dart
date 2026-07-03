class DeviceDataResponse {
  DeviceDataResponse({
    required this.data,
    required this.succeeded,
    this.errors,
    required this.message,
  });
  late final List<Data2> data;
  late final bool succeeded;
  late final Null errors;
  late final String message;

  DeviceDataResponse.fromJson(Map<String, dynamic> json){
    data = List.from(json['data']).map((e)=>Data2.fromJson(e)).toList();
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

class Data2 {
  Data2({
    required this.deviceId,
    required this.deviceName,
  });
  late final int deviceId;
  late final String deviceName;

  Data2.fromJson(Map<String, dynamic> json){
    deviceId = json['deviceId'];
    deviceName = json['deviceName'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['deviceId'] = deviceId;
    _data['deviceName'] = deviceName;
    return _data;
  }
}