class AlertFiltersearchmodel {
  int? pageNumber;
  int? pageSize;
  String? firstPage;
  String? lastPage;
  int? totalPages;
  int? totalRecords;
  String? nextPage;
  String? previousPage;
  List<Data>? data;
  bool? succeeded;
  Null? errors;
  String? message;

  AlertFiltersearchmodel(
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

  AlertFiltersearchmodel.fromJson(Map<String, dynamic> json) {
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
  int? srNo;
  int? vendorSrNo;
  String? vendorName;
  int? branchSrNo;
  String? branchName;
  int? vehicleSrNo;
  String? imei;
  String? vehicleRegNo;
  String? vehicleType;
  String? alertCode;
  String? alertIndication;
  String? acUser;
  String? acDate;
  String? displayStatus;
  String? araiNonarai;

  Data(
      {this.srNo,
        this.vendorSrNo,
        this.vendorName,
        this.branchSrNo,
        this.branchName,
        this.vehicleSrNo,
        this.imei,
        this.vehicleRegNo,
        this.vehicleType,
        this.alertCode,
        this.alertIndication,
        this.acUser,
        this.acDate,
        this.displayStatus,
        this.araiNonarai});

  Data.fromJson(Map<String, dynamic> json) {
    srNo = json['srNo'];
    vendorSrNo = json['vendorSrNo'];
    vendorName = json['vendorName'];
    branchSrNo = json['branchSrNo'];
    branchName = json['branchName'];
    vehicleSrNo = json['vehicleSrNo'];
    imei = json['imei'];
    vehicleRegNo = json['vehicleRegNo'];
    vehicleType = json['vehicleType'];
    alertCode = json['alertCode'];
    alertIndication = json['alertIndication'];
    acUser = json['acUser'];
    acDate = json['acDate'];
    displayStatus = json['displayStatus'];
    araiNonarai = json['araiNonarai'];
  }

  Map<String, dynamic> toJson() => {
    "srNo": srNo,
    "vendorSrNo": vendorSrNo,
    "vendorName": vendorName,
    "branchSrNo": branchSrNo,
    "branchName": branchName,
    "vehicleSrNo": vehicleSrNo,
    "imei": imei,
    "vehicleRegNo": vehicleRegNo,
    "vehicleType": vehicleType,
    "alertCode": alertCode,
    "alertIndication": alertIndication,
    "acUser": acUser,
    "acDate": acDate,

    "displayStatus": displayStatus,
    "araiNonarai": araiNonarai,
  };
 /* Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['srNo'] = this.srNo;
    data['vendorSrNo'] = this.vendorSrNo;
    data['vendorName'] = this.vendorName;
    data['branchSrNo'] = this.branchSrNo;
    data['branchName'] = this.branchName;
    data['vehicleSrNo'] = this.vehicleSrNo;
    data['imei'] = this.imei;
    data['vehicleRegNo'] = this.vehicleRegNo;
    data['vehicleType'] = this.vehicleType;
    data['alertCode'] = this.alertCode;
    data['alertIndication'] = this.alertIndication;
    data['acUser'] = this.acUser;
    data['acDate'] = this.acDate;
    data['displayStatus'] = this.displayStatus;
    data['araiNonarai'] = this.araiNonarai;
    return data;
  }*/
}
