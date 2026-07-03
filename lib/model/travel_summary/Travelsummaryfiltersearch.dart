class Travelsummaryfiltersearch {
  int? pageNumber;
  int? pageSize;
  String? firstPage;
  String? lastPage;
  int? totalPages;
  var totalRecords;
  Null? nextPage;
  String? previousPage;
  List<Data>? data;
  bool? succeeded;
  Null? errors;
  String? message;

  Travelsummaryfiltersearch(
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

  Travelsummaryfiltersearch.fromJson(Map<String, dynamic> json) {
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
  List<DateWiseTravelSummaryDataTotalHours>?
  dateWiseTravelSummaryDataTotalHours;
  String? totalTravelHoursSummary;
  List<searchDatewiseStatusWiseTravelSummaryData>?
  datewiseStatusWiseTravelSummaryData;

  Data(
      {this.fromDate,
        this.toDate,
        this.dateWiseTravelSummaryDataTotalHours,
        this.totalTravelHoursSummary,
        this.datewiseStatusWiseTravelSummaryData});

  Data.fromJson(Map<String, dynamic> json) {
    fromDate = json['fromDate'];
    toDate = json['toDate'];
    if (json['dateWiseTravelSummaryDataTotalHours'] != null) {
      dateWiseTravelSummaryDataTotalHours =
      <DateWiseTravelSummaryDataTotalHours>[];
      json['dateWiseTravelSummaryDataTotalHours'].forEach((v) {
        dateWiseTravelSummaryDataTotalHours!
            .add(new DateWiseTravelSummaryDataTotalHours.fromJson(v));
      });
    }
    totalTravelHoursSummary = json['totalTravelHoursSummary'];
    if (json['datewiseStatusWiseTravelSummaryData'] != null) {
      datewiseStatusWiseTravelSummaryData =
      <searchDatewiseStatusWiseTravelSummaryData>[];
      json['datewiseStatusWiseTravelSummaryData'].forEach((v) {
        datewiseStatusWiseTravelSummaryData!
            .add(new searchDatewiseStatusWiseTravelSummaryData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fromDate'] = this.fromDate;
    data['toDate'] = this.toDate;
    if (this.dateWiseTravelSummaryDataTotalHours != null) {
      data['dateWiseTravelSummaryDataTotalHours'] = this
          .dateWiseTravelSummaryDataTotalHours!
          .map((v) => v.toJson())
          .toList();
    }
    data['totalTravelHoursSummary'] = this.totalTravelHoursSummary;
    if (this.datewiseStatusWiseTravelSummaryData != null) {
      data['datewiseStatusWiseTravelSummaryData'] = this
          .datewiseStatusWiseTravelSummaryData!
          .map((v) => v.toJson())
          .toList();
    }
    return data;
  }
}

class DateWiseTravelSummaryDataTotalHours {
  String? tDate;
  String? summaryDateWise;

  DateWiseTravelSummaryDataTotalHours({this.tDate, this.summaryDateWise});

  DateWiseTravelSummaryDataTotalHours.fromJson(Map<String, dynamic> json) {
    tDate = json['tDate'];
    summaryDateWise = json['summaryDateWise'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['tDate'] = this.tDate;
    data['summaryDateWise'] = this.summaryDateWise;
    return data;
  }
}

class searchDatewiseStatusWiseTravelSummaryData {
  int? srNo;
  String? tDate;
  String? imei;
  String? vehicleregNo;
  String? vehicleStatus;
  String? vehicleStatusTime;
  var avgSpeed;
  var maxSpeed;
  var distanceTravel;
  var alertCount;

  searchDatewiseStatusWiseTravelSummaryData(
      {this.srNo,
        this.tDate,
        this.imei,
        this.vehicleregNo,
        this.vehicleStatus,
        this.vehicleStatusTime,
        this.avgSpeed,
        this.maxSpeed,
        this.distanceTravel,
        this.alertCount});

  searchDatewiseStatusWiseTravelSummaryData.fromJson(Map<String, dynamic> json) {
    srNo = json['srNo'];
    tDate = json['tDate'];
    imei = json['imei'];
    vehicleregNo = json['vehicleregNo'];
    vehicleStatus = json['vehicleStatus'];
    vehicleStatusTime = json['vehicleStatusTime'];
    avgSpeed = json['avgSpeed'];
    maxSpeed = json['maxSpeed'];
    distanceTravel = json['distanceTravel'];
    alertCount = json['alertCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['srNo'] = this.srNo;
    data['tDate'] = this.tDate;
    data['imei'] = this.imei;
    data['vehicleregNo'] = this.vehicleregNo;
    data['vehicleStatus'] = this.vehicleStatus;
    data['vehicleStatusTime'] = this.vehicleStatusTime;
    data['avgSpeed'] = this.avgSpeed;
    data['maxSpeed'] = this.maxSpeed;
    data['distanceTravel'] = this.distanceTravel;
    data['alertCount'] = this.alertCount;
    return data;
  }
}