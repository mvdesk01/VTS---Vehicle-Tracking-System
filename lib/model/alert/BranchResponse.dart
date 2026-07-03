/*
class BranchListResponse {
  BranchListResponse({
    required this.pageNumber,
    required this.pageSize,
    required this.firstPage,
    required this.lastPage,
    required this.totalPages,
    required this.totalRecords,
    this.nextPage,
    this.previousPage,
    required this.data,
    required this.succeeded,
    this.errors,
    this.message,
  });
  late final int pageNumber;
  late final int pageSize;
  late final String firstPage;
  late final String lastPage;
  late final int totalPages;
  late final int totalRecords;
  late final Null nextPage;
  late final Null previousPage;
  late final List<Data> data;
  late final bool succeeded;
  late final Null errors;
  late final Null message;

  BranchListResponse.fromJson(Map<String, dynamic> json){
    pageNumber = json['pageNumber'];
    pageSize = json['pageSize'];
    firstPage = json['firstPage'];
    lastPage = json['lastPage'];
    totalPages = json['totalPages'];
    totalRecords = json['totalRecords'];
    nextPage = null;
    previousPage = null;
    data = List.from(json['data']).map((e)=>Data.fromJson(e)).toList();
    succeeded = json['succeeded'];
    errors = null;
    message = null;
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['pageNumber'] = pageNumber;
    _data['pageSize'] = pageSize;
    _data['firstPage'] = firstPage;
    _data['lastPage'] = lastPage;
    _data['totalPages'] = totalPages;
    _data['totalRecords'] = totalRecords;
    _data['nextPage'] = nextPage;
    _data['previousPage'] = previousPage;
    _data['data'] = data.map((e)=>e.toJson()).toList();
    _data['succeeded'] = succeeded;
    _data['errors'] = errors;
    _data['message'] = message;
    return _data;
  }
}

class Data {
  Data({
    required this.srNo,
    required this.vendorSrNo,
    required this.vendorName,
    required this.branchCode,
    required this.branchName,
    required this.city,
    required this.mobileNo,
    required this.emailId,
    required this.address,
    required this.acUser,
    required this.acStatus,
  });
  late final int srNo;
  late final int vendorSrNo;
  late final String vendorName;
  late final String branchCode;
  late final String branchName;
  late final String city;
  late final String mobileNo;
  late final String emailId;
  late final String address;
  late final String acUser;
  late final String acStatus;

  Data.fromJson(Map<String, dynamic> json){
    srNo = json['srNo'];
    vendorSrNo = json['vendorSrNo'];
    vendorName = json['vendorName'];
    branchCode = json['branchCode'];
    branchName = json['branchName'];
    city = json['city'];
    mobileNo = json['mobileNo'];
    emailId = json['emailId'];
    address = json['address'];
    acUser = json['acUser'];
    acStatus = json['acStatus'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['srNo'] = srNo;
    _data['vendorSrNo'] = vendorSrNo;
    _data['vendorName'] = vendorName;
    _data['branchCode'] = branchCode;
    _data['branchName'] = branchName;
    _data['city'] = city;
    _data['mobileNo'] = mobileNo;
    _data['emailId'] = emailId;
    _data['address'] = address;
    _data['acUser'] = acUser;
    _data['acStatus'] = acStatus;
    return _data;
  }
}*/


class BranchListResponse {
  BranchListResponse({
    required this.data,
    required this.succeeded,
    this.errors,
    required this.message,
  });
  late final List<Data> data;
  late final bool succeeded;
  late  var errors;
  late final String message;

  BranchListResponse.fromJson(Map<String, dynamic> json){
    data = List.from(json['data']).map((e)=>Data.fromJson(e)).toList();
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

class Data {
  Data({
    required this.srNo,
    required this.vendorSrNo,
    required this.vendorName,
    required this.branchCode,
    required this.branchName,
    required this.city,
    required this.mobileNo,
    required this.emailId,
    required this.address,
    required this.acUser,
    required this.acStatus,
  });
  late final int srNo;
  late final int vendorSrNo;
  late final String vendorName;
  late final String branchCode;
  late final String branchName;
  late final String city;
  late final String mobileNo;
  late final String emailId;
  late final String address;
  late final String acUser;
  late final String acStatus;

  Data.fromJson(Map<String, dynamic> json){
    srNo = json['srNo'];
    vendorSrNo = json['vendorSrNo'];
    vendorName = json['vendorName'];
    branchCode = json['branchCode'];
    branchName = json['branchName'];
    city = json['city'];
    mobileNo = json['mobileNo'];
    emailId = json['emailId'];
    address = json['address'];
    acUser = json['acUser'];
    acStatus = json['acStatus'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['srNo'] = srNo;
    _data['vendorSrNo'] = vendorSrNo;
    _data['vendorName'] = vendorName;
    _data['branchCode'] = branchCode;
    _data['branchName'] = branchName;
    _data['city'] = city;
    _data['mobileNo'] = mobileNo;
    _data['emailId'] = emailId;
    _data['address'] = address;
    _data['acUser'] = acUser;
    _data['acStatus'] = acStatus;
    return _data;
  }
}