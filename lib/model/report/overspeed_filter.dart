class OverSpeedFilter {
  int? pageNumber;
  int? pageSize;
  String? firstPage;
  String? lastPage;
  int? totalPages;
  int? totalRecords;
  String? nextPage;
  String? previousPage;
  List<OverSpeedFilterDetail>? data;
  List<GroupByfilDateTotal>?fildata;
  List<GroupByVehicleRegesterNoTotal>?filvehicledata;
  List<Data>?fildatalist;
  bool? succeeded;
  String? errors;
  String? message;

  OverSpeedFilter(
      {this.pageNumber,
        this.pageSize,
        this.firstPage,
        this.lastPage,
        this.totalPages,
        this.totalRecords,
        this.nextPage,
        this.previousPage,
        this.data,
        this.fildatalist,
        this.fildata,
        this.filvehicledata,
        this.succeeded,
        this.errors,
        this.message});

  OverSpeedFilter.fromJson(Map<String, dynamic> json) {
    pageNumber = json['pageNumber'];
    pageSize = json['pageSize'];
    firstPage = json['firstPage'];
    lastPage = json['lastPage'];
    totalPages = json['totalPages'];
    totalRecords = json['totalRecords'];
    nextPage = json['nextPage'];
    previousPage = json['previousPage'];
    if (json['data'] != null) {
      data = <OverSpeedFilterDetail>[];
      json['data'].forEach((v) {
        var overfilterdata = v['overSpeeddDetail'] as List<dynamic>;
        overfilterdata.forEach((element) {
          data!.add(new OverSpeedFilterDetail.fromJson(element));
        });
      });
      fildatalist=<Data>[];
      json['data'].forEach((v) {
        fildatalist!.add(new Data.fromJson(v));
      });
      fildata=<GroupByfilDateTotal>[];
      json['data'].forEach((v){
        var datefildata=v['groupByDateTotal']as List<dynamic>;
        datefildata.forEach((element) {
          fildata!.add(new GroupByfilDateTotal.fromJson(element));
        });
      });
      filvehicledata=<GroupByVehicleRegesterNoTotal>[];
      json['data'].forEach((v){
        var vehfildata=v['groupByVehicleRegNoTotal']as List<dynamic>;
        vehfildata.forEach((element) {
          filvehicledata!.add(new GroupByVehicleRegesterNoTotal.fromJson(element));
        });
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
  List<GroupByfilDateTotal>? groupByDateTotal;
  List<GroupByVehicleRegesterNoTotal>? groupByVehicleRegNoTotal;
  List<GroupByVehicleRegesterNoTotal>? groupByVehicleRegNoTotal1;

  double? totalOverSpeedTravel;
  List<OverSpeedFilterDetail>? overSpeeddDetail;

  Data(
      {this.fromDate,
        this.toDate,
        this.groupByDateTotal,
        this.groupByVehicleRegNoTotal,
        this.totalOverSpeedTravel,
        this.overSpeeddDetail});

  Data.fromJson(Map<String, dynamic> json) {
    fromDate = json['fromDate'];
    toDate = json['toDate'];
    if (json['groupByDateTotal'] != null) {
      groupByDateTotal = <GroupByfilDateTotal>[];
      json['groupByDateTotal'].forEach((v) {
        groupByDateTotal!.add(new GroupByfilDateTotal.fromJson(v));
      });
    }
    if (json['groupByVehicleRegNoTotal'] != null) {
      groupByVehicleRegNoTotal = <GroupByVehicleRegesterNoTotal>[];
      json['groupByVehicleRegNoTotal'].forEach((v) {
        groupByVehicleRegNoTotal!.add(new GroupByVehicleRegesterNoTotal.fromJson(v));
      });
    }
    totalOverSpeedTravel = json['totalOverSpeedTravel'];
    if (json['overSpeeddDetail'] != null) {
      overSpeeddDetail = <OverSpeedFilterDetail>[];
      json['overSpeeddDetail'].forEach((v) {
        overSpeeddDetail!.add(new OverSpeedFilterDetail.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fromDate'] = this.fromDate;
    data['toDate'] = this.toDate;
    if (this.groupByDateTotal != null) {
      data['groupByDateTotal'] =
          this.groupByDateTotal!.map((v) => v.toJson()).toList();
    }
    if (this.groupByVehicleRegNoTotal != null) {
      data['groupByVehicleRegNoTotal'] =
          this.groupByVehicleRegNoTotal!.map((v) => v.toJson()).toList();
    }
    data['totalOverSpeedTravel'] = this.totalOverSpeedTravel;
    if (this.overSpeeddDetail != null) {
      data['overSpeeddDetail'] =
          this.overSpeeddDetail!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GroupByfilDateTotal {
  String? transDate;
  double? distanceTravel;

  GroupByfilDateTotal({this.transDate, this.distanceTravel});

  GroupByfilDateTotal.fromJson(Map<String, dynamic> json) {
    transDate = json['transDate'];
    distanceTravel = json['distanceTravel'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> fildata = new Map<String, dynamic>();
    fildata['transDate'] = this.transDate;
    fildata['distanceTravel'] = this.distanceTravel;
    return fildata;
  }
}

class GroupByVehicleRegesterNoTotal {
  String? transDate;
  String? vehicleRegNo;
  String? imei;
  int? speedLimit;
  double? distanceTravel;

  GroupByVehicleRegesterNoTotal(
      {this.transDate,
        this.vehicleRegNo,
        this.imei,
        this.speedLimit,
        this.distanceTravel});

  GroupByVehicleRegesterNoTotal.fromJson(Map<String, dynamic> json) {
    transDate = json['transDate'];
    vehicleRegNo = json['vehicleRegNo'];
    imei = json['imei'];
    speedLimit = json['speedLimit'];
    distanceTravel = json['distanceTravel'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['transDate'] = this.transDate;
    data['vehicleRegNo'] = this.vehicleRegNo;
    data['imei'] = this.imei;
    data['speedLimit'] = this.speedLimit;
    data['distanceTravel'] = this.distanceTravel;
    return data;
  }
}

class OverSpeedFilterDetail {
  String? vehicleRegNo;
  String? imeino;
  String? latitude;
  String? longitude;
  String? address;
  String? transDate;
  String? transTime;
  String? speed;
  String? overSpeed;
  String? updatedOn;
  String? distancetravel;
  int? speedLimit;

  OverSpeedFilterDetail(
      {this.vehicleRegNo,
        this.imeino,
        this.latitude,
        this.longitude,
        this.address,
        this.transDate,
        this.transTime,
        this.speed,
        this.overSpeed,
        this.updatedOn,
        this.distancetravel,
        this.speedLimit});

  OverSpeedFilterDetail.fromJson(Map<String, dynamic> json) {
    vehicleRegNo = json['vehicleRegNo'];
    imeino = json['imeino'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    address = json['address'];
    transDate = json['transDate'];
    transTime = json['transTime'];
    speed = json['speed'];
    overSpeed = json['overSpeed'];
    updatedOn = json['updatedOn'];
    distancetravel = json['distancetravel'];
    speedLimit = json['speedLimit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['vehicleRegNo'] = this.vehicleRegNo;
    data['imeino'] = this.imeino;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    data['address'] = this.address;
    data['transDate'] = this.transDate;
    data['transTime'] = this.transTime;
    data['speed'] = this.speed;
    data['overSpeed'] = this.overSpeed;
    data['updatedOn'] = this.updatedOn;
    data['distancetravel'] = this.distancetravel;
    data['speedLimit'] = this.speedLimit;
    return data;
  }
}
