class emrfiltersearchgridview {
  int? pageNumber;
  int? pageSize;
  String? firstPage;
  String? lastPage;
  int? totalPages;
  int? totalRecords;
  Null? nextPage;
  String? previousPage;
  List<Data>? data;
  bool? succeeded;
  Null? errors;
  String? message;

  emrfiltersearchgridview(
      {this.pageNumber,
        this.pageSize,
        this.firstPage,
        this.lastPage,
        this.totalPages,
        this.totalRecords,
        this.nextPage,
        this.previousPage,
        this.data,
        this.succeeded,
        this.errors,
        this.message});

  emrfiltersearchgridview.fromJson(Map<String, dynamic> json) {
    pageNumber = json['pageNumber'];
    pageSize = json['pageSize'];
    firstPage = json['firstPage'];
    lastPage = json['lastPage'];
    totalPages = json['totalPages'];
    totalRecords = json['totalRecords'];
    nextPage = json['nextPage'];
    previousPage = json['previousPage'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
    succeeded = json['succeeded'];
    errors = json['errors'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['pageNumber'] = this.pageNumber;
    data['pageSize'] = this.pageSize;
    data['firstPage'] = this.firstPage;
    data['lastPage'] = this.lastPage;
    data['totalPages'] = this.totalPages;
    data['totalRecords'] = this.totalRecords;
    data['nextPage'] = this.nextPage;
    data['previousPage'] = this.previousPage;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['succeeded'] = this.succeeded;
    data['errors'] = this.errors;
    data['message'] = this.message;
    return data;
  }
}

class Data {
  String? fromDate;
  String? toDate;
  List<GroupByDateByCountTotal>? groupByDateByCountTotal;
  List<GroupByVehicleRegNoByCountTotal>? groupByVehicleRegNoByCountTotal;
  var totalRecordsCount;
  List<emrfilsearchDatewiseFramePacketGridViewData>? datewiseFramePacketGridViewData;

  Data(
      {this.fromDate,
        this.toDate,
        this.groupByDateByCountTotal,
        this.groupByVehicleRegNoByCountTotal,
        this.totalRecordsCount,
        this.datewiseFramePacketGridViewData});

  Data.fromJson(Map<String, dynamic> json) {
    fromDate = json['fromDate'];
    toDate = json['toDate'];
    if (json['groupByDateByCountTotal'] != null) {
      groupByDateByCountTotal = <GroupByDateByCountTotal>[];
      json['groupByDateByCountTotal'].forEach((v) {
        groupByDateByCountTotal!.add(new GroupByDateByCountTotal.fromJson(v));
      });
    }
    if (json['groupByVehicleRegNoByCountTotal'] != null) {
      groupByVehicleRegNoByCountTotal = <GroupByVehicleRegNoByCountTotal>[];
      json['groupByVehicleRegNoByCountTotal'].forEach((v) {
        groupByVehicleRegNoByCountTotal!
            .add(new GroupByVehicleRegNoByCountTotal.fromJson(v));
      });
    }
    totalRecordsCount = json['totalRecordsCount'];
    if (json['datewiseFramePacketGridViewData'] != null) {
      datewiseFramePacketGridViewData = <emrfilsearchDatewiseFramePacketGridViewData>[];
      json['datewiseFramePacketGridViewData'].forEach((v) {
        datewiseFramePacketGridViewData!
            .add(new emrfilsearchDatewiseFramePacketGridViewData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fromDate'] = this.fromDate;
    data['toDate'] = this.toDate;
    if (this.groupByDateByCountTotal != null) {
      data['groupByDateByCountTotal'] =
          this.groupByDateByCountTotal!.map((v) => v.toJson()).toList();
    }
    if (this.groupByVehicleRegNoByCountTotal != null) {
      data['groupByVehicleRegNoByCountTotal'] =
          this.groupByVehicleRegNoByCountTotal!.map((v) => v.toJson()).toList();
    }
    data['totalRecordsCount'] = this.totalRecordsCount;
    if (this.datewiseFramePacketGridViewData != null) {
      data['datewiseFramePacketGridViewData'] =
          this.datewiseFramePacketGridViewData!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GroupByDateByCountTotal {
  String? transDate;
  int? transIDCount;

  GroupByDateByCountTotal({this.transDate, this.transIDCount});

  GroupByDateByCountTotal.fromJson(Map<String, dynamic> json) {
    transDate = json['transDate'];
    transIDCount = json['transIDCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['transDate'] = this.transDate;
    data['transIDCount'] = this.transIDCount;
    return data;
  }
}

class GroupByVehicleRegNoByCountTotal {
  String? transDate;
  String? vehicleRegNo;
  String? imei;
  int? transIDCount;

  GroupByVehicleRegNoByCountTotal(
      {this.transDate, this.vehicleRegNo, this.imei, this.transIDCount});

  GroupByVehicleRegNoByCountTotal.fromJson(Map<String, dynamic> json) {
    transDate = json['transDate'];
    vehicleRegNo = json['vehicleRegNo'];
    imei = json['imei'];
    transIDCount = json['transIDCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['transDate'] = this.transDate;
    data['vehicleRegNo'] = this.vehicleRegNo;
    data['imei'] = this.imei;
    data['transIDCount'] = this.transIDCount;
    return data;
  }
}

class emrfilsearchDatewiseFramePacketGridViewData {
  int? transID;
  String? packetHeader;
  String? imeiNo;
  String? packetType;
  String? packetStatus;
  String? date;
  String? time;
  String? gpsValidity;
  String? latitude;
  String? latitudeDirection;
  String? longitude;
  String? longitudeDirection;
  String? altitude;
  String? speed;
  String? distance;
  String? provider;
  String? vehicleRegNo;
  String? replyNumber;
  String? checksum;
  String? updatedOn;

  emrfilsearchDatewiseFramePacketGridViewData(
      {this.transID,
        this.packetHeader,
        this.imeiNo,
        this.packetType,
        this.packetStatus,
        this.date,
        this.time,
        this.gpsValidity,
        this.latitude,
        this.latitudeDirection,
        this.longitude,
        this.longitudeDirection,
        this.altitude,
        this.speed,
        this.distance,
        this.provider,
        this.vehicleRegNo,
        this.replyNumber,
        this.checksum,
        this.updatedOn});

  emrfilsearchDatewiseFramePacketGridViewData.fromJson(Map<String, dynamic> json) {
    transID = json['transID'];
    packetHeader = json['packetHeader'];
    imeiNo = json['imeiNo'];
    packetType = json['packetType'];
    packetStatus = json['packetStatus'];
    date = json['date'];
    time = json['time'];
    gpsValidity = json['gpsValidity'];
    latitude = json['latitude'];
    latitudeDirection = json['latitudeDirection'];
    longitude = json['longitude'];
    longitudeDirection = json['longitudeDirection'];
    altitude = json['altitude'];
    speed = json['speed'];
    distance = json['distance'];
    provider = json['provider'];
    vehicleRegNo = json['vehicleRegNo'];
    replyNumber = json['replyNumber'];
    checksum = json['checksum'];
    updatedOn = json['updatedOn'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['transID'] = this.transID;
    data['packetHeader'] = this.packetHeader;
    data['imeiNo'] = this.imeiNo;
    data['packetType'] = this.packetType;
    data['packetStatus'] = this.packetStatus;
    data['date'] = this.date;
    data['time'] = this.time;
    data['gpsValidity'] = this.gpsValidity;
    data['latitude'] = this.latitude;
    data['latitudeDirection'] = this.latitudeDirection;
    data['longitude'] = this.longitude;
    data['longitudeDirection'] = this.longitudeDirection;
    data['altitude'] = this.altitude;
    data['speed'] = this.speed;
    data['distance'] = this.distance;
    data['provider'] = this.provider;
    data['vehicleRegNo'] = this.vehicleRegNo;
    data['replyNumber'] = this.replyNumber;
    data['checksum'] = this.checksum;
    data['updatedOn'] = this.updatedOn;
    return data;
  }
}