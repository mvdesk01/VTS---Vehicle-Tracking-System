class AssignMenuRights {
  AssignMenuRights({
    required this.data,
    required this.succeeded,
    this.errors,
    required this.message,
  });
  late final Data data;
  late final bool succeeded;
  late final Null errors;
  late final String message;

  AssignMenuRights.fromJson(Map<String, dynamic> json){
    data = Data.fromJson(json['data']);
    succeeded = json['succeeded'];
    errors = null;
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['data'] = data.toJson();
    _data['succeeded'] = succeeded;
    _data['errors'] = errors;
    _data['message'] = message;
    return _data;
  }
}

class Data {
  Data({
    required this.userId,
    required this.userName,
    required this.vendorSrNo,
    required this.vendorName,
    required this.branchSrNo,
    required this.branchName,
    required this.updatedBy,
    required this.menuList,
  });
  late final int userId;
  late final String userName;
  late final int vendorSrNo;
  late final String vendorName;
  late final int branchSrNo;
  late final String branchName;
  late final String updatedBy;
  late final List<MenuList> menuList;

  Data.fromJson(Map<String, dynamic> json){
    userId = json['userId'];
    userName = json['userName'];
    vendorSrNo = json['vendorSrNo'];
    vendorName = json['vendorName'];
    branchSrNo = json['branchSrNo'];
    branchName = json['branchName'];
    updatedBy = json['updatedBy'];
    menuList = List.from(json['menuList']).map((e)=>MenuList.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['userId'] = userId;
    _data['userName'] = userName;
    _data['vendorSrNo'] = vendorSrNo;
    _data['vendorName'] = vendorName;
    _data['branchSrNo'] = branchSrNo;
    _data['branchName'] = branchName;
    _data['updatedBy'] = updatedBy;
    _data['menuList'] = menuList.map((e)=>e.toJson()).toList();
    return _data;
  }
}

class MenuList {
  MenuList({
    required this.menuId,
    required this.menuCaption,
  });
  late final int menuId;
  late final String menuCaption;

  MenuList.fromJson(Map<String, dynamic> json){
    menuId = json['menuId'];
    menuCaption = json['menuCaption'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['menuId'] = menuId;
    _data['menuCaption'] = menuCaption;
    return _data;
  }
}