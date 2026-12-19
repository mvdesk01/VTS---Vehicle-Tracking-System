import 'dart:convert';
import 'dart:core';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/alert_notification/fill_alert_notification_vehicle_response.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:flutter_vts/model/vehicle/all_vehicle_detail_response.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:flutter_vts/util/search_bar_field.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/vehicle_vsrno.dart';
import '../../model/searchString.dart';
import 'package:file_picker/src/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../model/vehicle_master/Vehiclemaster.dart';
import '../../model/vehicle_master/search_vehicle_report_data_response.dart';
import '../../model/vehicle_master/vehicle_master_filter.dart';
import '../../model/vehicle_master/vehicle_report_detail.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../model/vehicle_master/vehicle_report_vsrno.dart';
import '../HttpClientManager.dart';

class VehicleReportScreen extends StatefulWidget {
  const VehicleReportScreen({Key? key}) : super(key: key);

  @override
  _VehicleReportScreenState createState() => _VehicleReportScreenState();
}

class _VehicleReportScreenState extends State<VehicleReportScreen> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  // TextEditingController searchController = new TextEditingController();
  late bool isSearch = false;
  late bool _isLoading = false;
  var foo=0;
  int alldatapagenumber=1;
  int searchpagenumber=1;
  int filterpagenumber=1;
  int filtersearchpagenumber=1;
  bool isvendoresf=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  late String userType1 = "";
  var vendoreSr;

  var osvfvendorelist;
  late MainBloc _mainBloc;
  int pageNumber = 1;
  int pageSize = 200;
  int pagesize =10;
  int value = 0;
  late String srNo = "";
  late String vehicleRegNo = "";
  late String imeino = "", branchName = "", userType = "";
 // late SharedPreferences sharedPreferences;
  final storage = FlutterSecureStorage();

  late String token = "";
  late int branchid=1 , vendorid = 1;
  String superUser="";

  List<AllVehicleDetailResponse>? data = [];
  List<VehicleInfo> pdfdatalist = [];
  List<VehicleFilterData> pdffilterlist = [];
  List<SearchingVehItemInfo> pdfsearchlist = [];
  List<VehicleFilterData>? filterData = [];
  List<VehicleFilterData>? EfilterData = [];
  List<VehicleFilterData>? filterallData = [];
  List<Data>?filtersearchdata=[];
  List<Data>?Efiltersearchdata=[];
  List<Data>?filterallsearchdata=[];
  var vwdvehicleno="";
  var vwdvehiclenolisttiletext;
  bool isvwd = false;
  List<VehicleVSrData>? datewisedrivercode = [];
  // List<AllVehicleDetailResponse>? searchData = [];
  int totalVehicleRecords = 0;
  // late bool isSearch = false;
  late int totalgeofenceCreateRecords = 0, deleteposition = 0;
  List<VehicleInfo>? allVehicleDetaildatalist = [];
  List<VehicleInfo>? EallVehicleDetaildatalist = [];
  List<VehicleInfo>?allgetdata=[];
  // List<Data>? searchData=[];
  // int index = 0;
  bool isDataAvailable = false;
  List list = [];
  List branchlist=[];
  var brancfSr;
  String branchdropdown = "";
  List<String> vehicleno=[];
  List<String>branchname=[];
  List vsrno=[];
  bool isInsideOneCompany=false;
  String vehicledropdown = "";
  // List<String> items = List.generate(15, (index) => 'Item ${index + 1}');
  TextEditingController searhcontroller = new TextEditingController();
  bool isSelected = false;
  bool isvalue = false;
  List<SearchingVehItemInfo>? searchVehStrdata = [];
  List<SearchingVehItemInfo>? EsearchVehStrdata = [];
  List<SearchingVehItemInfo>? searchdata = [];
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  late String userName = "";
  List<VehicleDatum>  vehicleSrNolist=[];
  List<bool> _isvehicleChecked=[];
  List<int>branchId=[];
  bool isfilterexport=false;
  bool isalldataexport=false;
  bool issearchexport=false;
  bool isfiltersearchexport=false;
  var osvfbranchlist;
  bool isbranchsf=false;
  bool isBranchListOneItem=false;
  late String branchnamee="";
  late String vendorName = "",
      latitude = "",
      longitude = "",
      address = "",
      transDate = "",
      transTime = "",
      speed = "",
      overSpeed = "",
      updatedOn = "",
      distancetravel = "",
      speedLimit = "",
      searchText = "";
  bool isValue = false;

  bool isfilter = false;
  bool applyclicked = false;
  var vendoritems = [
    'M-Tech',
    'M-Phasis',
    'Info',
    'M&M',
  ];
  String dropdownvalue1 = 'M-Tech';

  var branchitems = [
    'Hinjewadi',
    'Hadpsar',
    'Moshi',
    'Kharadi',
  ];
  String vendorname="";
  String dropdownvalue2 = 'Hinjewadi';
  var deviceitems = [
    'All',
    'DC00001',
    'DC00002',
    'DC00003',
    'DC00004',
    'DC00005',
    'DC00006',
    'DC00007',
    'DC00008',
  ];
  String dropdownvalue3 = 'All';
  bool isosvf = false;
  var osvfvehno;
  var osvfvehnolisttiletext;
  bool isdwdc = false;
  var dwdcdeviceno;

  final HttpClient customClient = HttpClientManager().client;

  @override
  void initState() {
    super.initState();
    getdataDM();
    getData();
    getdata();
    setState(() {
      isValue = false;
    });
    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {
        setState(() {
          if(foo==1){
            _mainBloc.add(GetVehReportDetailsEvent(
                token: token,
                vendorid: vendorid,
                branchid: branchid,
                pageNumber: alldatapagenumber,
                pageSize: pageSize
            ));
          }else
          if(foo==2){
            _mainBloc.add(SearchVehReportDetailsEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              searchText: searchClass.searchStr,
              pageNumber: searchpagenumber,
              pageSize: pageSize,

            ));
          }else
          if(foo==3){
            _mainBloc.add(VehicleReportFilterEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              vsrno:
              vwdvehicleno ,
              pagenumber:filterpagenumber,
              pagesize:pageSize,
            ));

          }else
          if(foo==4){
            _mainBloc.add(VehicleMasterFiltersearchEvent(token: token,
                vendorId: vendoreSr,
                branchId: brancfSr,
                VsrNo:vwdvehicleno,
                searchtext: searchClass.searchStr,
                pagenumber: filtersearchpagenumber,
                pagesize: pageSize));

          }

        });
      }
    });
    _mainBloc = BlocProvider.of(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer() /*.getMenuDrawer(context)*/,
      appBar: AppBar(
        title: !isfilter ? Text("VEHICLE REPORT ") : Text("Filter"),
        actions: [
          GestureDetector(
            onTap: () {
              setState(() {
                isfilter = true;
                osvfbranchlist="-Select-";
                osvfvehnolisttiletext = "";
                osvfvendorelist="-Select-";
                osvfbranchlist="-Select-";
                vwdvehiclenolisttiletext = "ALL";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;
                vwdvehicleno="ALL";
                isfilter
                    ? _mainBloc.add(VehicleMasterVSrNoEvent(
                    token: token, vendorId: vendorid, branchId: branchid))
                    : Text("Driver code not loaded");
                getBranchList(
                    vendoreSr);
              });
            },
            child: !isfilter
                ? Container(
              margin: EdgeInsets.only(right: 10),
              child: Image.asset(
                "assets/filter.png",
                height: 40,
                width: 40,
              ),
            )
                : Container(
                margin: EdgeInsets.only(right: 10),
                child: IconButton(
                    onPressed: () {
                      setState(() {
                        isfilter = false;
                        searhcontroller.text = "";
                      });
                    },
                    icon: Icon(Icons.close))),
          )
        ],
      ),
      body: _vehicleMaster(),
    );
  }
  Future<String> getCompanylist() async {

    // String url = Constant.getLiveTrackingCompanyUrl;
    String url1  ="https://vtsgpsapiv2.m-techinnovations.com/api/VehicleWiseTravelHistoryReport/FillVendor";
    //print(url1);

/*
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );
*/



    final url = Uri.parse(url1);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    //print("--------------"+responseBody.toString());

    // vendorList=vendorResponseFromJson(response.body);
    if(superUser=="Y") {
      vendorList = vendorResponseFromJson(responseBody).data!;
      //print("vendorelist"+vendorList.first.vendorName.toString());
      isInsideOneCompany=false;
    }
    else{
      //print("vendorList.vendorid ---"+vendorid.toString());
      //print("vendorList.vendorName ---"+vendorName.toString());

      VendorDatum v=new VendorDatum(vendorId: vendorid,vendorName: vendorName);
      vendorList.add(v);
      isInsideOneCompany=true;
      //vendorename.addAll(vendorList.first.vendorName as Iterable);
      //vendoreId.addAll(vendorList.first.vendorId);
      //print("vendorList.length---"+vendorList.length.toString());
      //print("vendorList.length---"+vendorList.first.vendorName.toString());

      //print("Else---");
    }

    return "Success";
    branchList.clear();
  }
  Future<String> getBranchList(int vendoreSr) async {
    setState(() {
      _isLoading = true;
    });
    String url1 =
        Constant.getLiveTrackingBranchUrl + "" + vendoreSr.toString();

    //print(url1);
/*
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );
*/


    final url = Uri.parse(url1);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    var resBody = json.decode(responseBody);

    //print(responseBody);
    if (response.statusCode == 404) {
      setState(() {
        _isLoading = false;
      });
      //print("Succeed value : ${resBody["succeeded"].toString()}");
      if (resBody["succeeded"] == false) {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: resBody['message'],
        );
      }
    } else {
      setState(() {
        _isLoading = false;
      });
      branchList = branchResponseFromJson(responseBody).data!;
      //print("branch list lenght"+branchList.length.toString());
      if(superUser=="Y")
      {
        //print("ifffff");
        isBranchListOneItem=false;

      }
      else{
        //print("ELSE_______________");

        isBranchListOneItem=true;

      }    }

    return "Success";
  }
  Future<String> getBranchlist() async {
    try {
      setState(() {
        //  _isLoading = true;
      });
      String url1 = "https://vtsgpsapiv2.m-techinnovations.com/api/Branch?VendorId=${vendorid}&PageNumber=${pageNumber}&PageSize=${pagesize}";

      //print(url1);
     /* final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{

          'Authorization': "Bearer ${token}",
        },
      );*/

      final url = Uri.parse(url1);

      // Open the request with the custom HttpClient
      final request = await customClient.getUrl(url);
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('Authorization', 'Bearer $token');
      // Set the authorization header with the token

      // Send the request and get the response
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();




      //print(responseBody);
      var resBody = json.decode(responseBody);
      if(response.statusCode==404){
        setState(() {
          //  _isLoading=false;
        });
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: resBody['message'],
        );
      }
      else{
        setState(() {
          branchdropdown = resBody['data'][0]['branchName'];
          branchlist = resBody['data'];
          //  _isLoading = false;
        });

        //print("branchlist legth 1 ${branchlist.length}");

        for (int i = 0; i <= branchlist.length; i++) {
          //print("branchlist legth ${resBody['data'][i]['branchName']}");
          //print("branchid legth ${resBody['data'][i]['srNo']}");
          branchname.add(resBody['data'][i]['branchName']);
          branchId.add(resBody['data'][i]['srNo']);
          //print("branch list" + branchname.toString());
          //print("branch sr no*****"+branchId.toString());
        }
        //print("branch sr no----------"+branchId.length.toString());


      }
    }catch(error){
      setState(() {
        // _isLoading=false;
      });
    }
    return "Success";
  }
  Future<String> getVehiclelist() async {
    try {
      setState(() {
        //_isLoading = true;
      });
      String url1 = Constant.vehiclesrno+ vendorid.toString() + "/" +
          branchid.toString();

      //print(url1);
  /*    final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{

          'Authorization': "Bearer ${token}",
        },
      );*/



      final url = Uri.parse(url1);

      // Open the request with the custom HttpClient
      final request = await customClient.getUrl(url);
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('Authorization', 'Bearer $token');
      // Set the authorization header with the token

      // Send the request and get the response
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();


      //print(responseBody);
      var resBody = json.decode(responseBody);
      if(response.statusCode==404){
        setState(() {
          //  _isLoading=false;
        });
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: resBody['message'],
        );
      }
      else{
        setState(() {
          vehicledropdown = resBody['data'][0]['vehicleRegNo'];
          list = resBody['data'];
          //  _isLoading = false;
        });
        int lengthhh=0;
        setState(() {
          lengthhh=list.length;
          //print("lengthhh---"+lengthhh.toString());

        });
        //print("list legth.. 1 ${list.length}");
        //print("list legth ${resBody['data'][1]['']}");
        // vehicleno.addAll(resBody['data']['vehicleRegNo']);
        // //print("vehicleno length----" + vehicleno.length.toString());

        for(int i=0;i<15;i++){
          //print("i==========="+i.toString());

        }

        for (int i = 0; i <= list.length; i++) {
          //print("i---"+i.toString());
          //  //print("list legth ${resBody['data'][i]['vsrNo']}");
          //  //print("list legth ${resBody['data'][i]['vehicleRegNo']}");
          vehicleno.add(resBody['data'][i]['vehicleRegNo']);
          vsrno.add(resBody['data'][i]['vsrNo']);
          //print("vehicle no list" + vehicleno.length.toString());
        }
      }
    }catch(error){
      setState(() {
        // _isLoading=false;
      });
    }
    return "Success";
  }
  getData() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);


    String? vendorNamee = await storage.read(key: 'VendorName');
    vendorname=vendorNamee!;


    String? branchNamee = await storage.read(key: 'BranchName');
    branchName=branchNamee!;
    String? userTypee = await storage.read(key: 'UserType');
    userType1=userTypee!;
    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;

    String? vendorNamee1 = await storage.read(key: 'VendorName');
    vendorName=vendorNamee1!;


    String? branchNamee1 = await storage.read(key: 'BranchName');
    branchnamee=branchNamee1!;



  /*  sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
      //print("token ${token}");
    }
    if (sharedPreferences.getInt("VendorId") != null) {
      vendorid = sharedPreferences.getInt("VendorId")!;
    }
    if (sharedPreferences.getInt("BranchId") != null) {
      branchid = sharedPreferences.getInt("BranchId")!;
    }
    if(sharedPreferences.getString("VendorName")!=null){
      vendorname=sharedPreferences.getString("VendorName")!;
    }
    vendorName = sharedPreferences.getString("VendorName")!;
    if (sharedPreferences.getString("UserType") != null) {
      userType1 = sharedPreferences.getString("UserType")!;
    }
    vendorName = sharedPreferences.getString("VendorName")!;
    branchnamee = sharedPreferences.getString("BranchName")!;
    superUser = sharedPreferences.getString("superUser")!;*/
    //print("superUser----"+superUser.toString());
    vendoreSr=vendorid;
    brancfSr=branchid;
    vwdvehicleno="ALL";
    //print("vendore name.."+vendorname);
    vendoritems.clear();
    vendoritems.add(vendorname);
    branchitems.clear();
    branchitems.addAll(branchname);
    getVehiclelist();
    getBranchlist();
    getallbranch();
    getCompanylist();

    //getvehiclelist();
    // _vehicleMaster();

    //print("...."+vendorid.toString());
  }
  getdataDM() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");
    if (token != "" || vendorid != 0 || branchid != 0) {
      //print(token);
      // getallbranch();
      // getfilter();
      // getTravelSummaryFilter();
      setState(() {});
    } else {
      //print("null");
    }
  }

  getdata() async {

    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);


   /* sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
      //print("token ${token}");
    }
    if (sharedPreferences.getInt("VendorId") != null) {
      vendorid = sharedPreferences.getInt("VendorId")!;
    }
    if (sharedPreferences.getInt("BranchId") != null) {
      branchid = sharedPreferences.getInt("BranchId")!;
    }*/
    // getvehiclelist();

  }

  // getallbranch() {
  //   _mainBloc.add(GetVehReportDetailsEvent(
  //       token: token,
  //       branchid: branchid,
  //       pageNumber: pageNumber,
  //       pageSize: pageSize,
  //       vendorid: vendorid));
  // }
  getalldatabranch(){
    _mainBloc.add(GetVehMasterReportDetailsEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        pageNumber: pageNumber,
        pageSize: 50000
    ));

  }
  getfilterdata(){
    _mainBloc.add(VehicleFilterEvent(
      token: token,
      vendorId: vendorid,
      branchid: brancfSr,
      vsrno:
      dwdcdeviceno.toString() ,
      pagenumber: pageNumber,
      pagesize:50000,
    ));
  }

  getfiltersearchdata(){
    _mainBloc.add(VehicleFiltersearchEvent(token: token,
        vendorId: vendorid,
        branchId: brancfSr,
        VsrNo: dwdcdeviceno.toString(),
        searchtext: searchClass.searchStr,
        pagenumber: pageNumber,
        pagesize: pageSize));
  }
  getallbranch() {
    _mainBloc.add(GetVehReportDetailsEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        pageNumber: pageNumber,
        pageSize: pageSize
    ));
  }

  _getSearchDataVehicledetailReport() {
    _mainBloc.add(SearchVehReportDetailsEvent(
        vendorid: vendorid,
        branchid: branchid,
        pageNumber: pageNumber,
        pageSize: pageSize,
        token: token,
        searchText: searchClass.searchStr));
  }

  _vehicleMaster() {
    return LoadingOverlay(
      isLoading: _isLoading,
      //opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: MyColors.appDefaultColorCode,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context, state) {
          if (state is VehicleMasterVSrNoLoadingState) {
            _isLoading=true;
            //print("vehicle vsr data is Loading state");
          } else if (state is VehicleMasterVSrNoLoadedState) {
            if (state.vehiclemastervsrnoresponse.data != null) {
              //print("vehicle vsr data is Loaded state");
              setState(() {
                _isLoading=false;
                datewisedrivercode!.clear();
                datewisedrivercode!
                    .addAll(state.vehiclemastervsrnoresponse.data!);
              });

              //print("*******"+state.vehiclemastervsrnoresponse.data!.first.vsrNo.toString()) ;
              for(int i=0;i<datewisedrivercode!.length;i++){
                //print("imei number.."+datewisedrivercode!.elementAt(i).vehicleRegNo.toString());

                //print("imei number.."+datewisedrivercode!.elementAt(i).vsrNo.toString());
              }
              //print("imei number.."+datewisedrivercode!.first.vehicleRegNo.toString());

              //print("imei number.."+datewisedrivercode!.first.vsrNo.toString());
            }
            if(state.vehiclemastervsrnoresponse.succeeded==false){
              setState(() {
                _isLoading=false;
              });
              Fluttertoast.showToast(msg: "Vehicle Not Found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }
          } else if (state is VehicleMasterVSrNoErorrState) {
            //print("Something went Wrong  data VehicleVSrNoErorrState");
            Fluttertoast.showToast(
              msg: state.msg,
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
            );
          }
          if(state is VehicleMasterFilterSearchLoadingState){
            _isLoading=true;
          }
          else if(state is VehicleMasterFilterSearchLoadedState){
            if(state.vehiclemasterfiltersearch.data!=null){
              if(applyclicked==true&&isSelected==true&&isfiltersearchexport==true){
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();
                  Efiltersearchdata!.clear();

                  Efiltersearchdata!.addAll(state.vehiclemasterfiltersearch.data!);
                  //print("filter data"+Efiltersearchdata!.length.toString());

                  shareDeviceData(
                      allgetdata!,
                      filterallData!,
                      applyclicked,
                      searchVehStrdata!,
                      Efiltersearchdata!,
                      isSelected);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  issearchexport=false;
                  isfilterexport=false;
                  isfiltersearchexport=false;
                  isalldataexport=false;
                  setState(() {
                    _isLoading=false;
                  });
                });

              }
              else{
                setState(() {
                  _isLoading= false;
                  // filtersearchdata!.clear();
                  filtersearchdata!.addAll(state.vehiclemasterfiltersearch.data!);
                  //print("filterdatalength-----------"+state.vehiclemasterfiltersearch.data!.length.toString());
                  //print("filtersearchlength----------"+filtersearchdata!.length.toString());
                  foo=4;
                  filtersearchpagenumber++;
                });
              }



            }
            else{
              setState(() {
                //print("loadingis");
                _isLoading=false;
                Fluttertoast.showToast(msg: state.vehiclemasterfiltersearch.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1
                );
              });
            }
          }
          else if(state is VehicleMasterFilterSearchErorrState){
            _isLoading = false;
          }

          if (state is VehicleReportFilterLoadingState) {
            //print("Vehicle Report Filter Loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is VehicleReportFilterLoadedState) {


            if (state.vehicleReportFilter.data != null) {
              if(applyclicked==true&&isfilterexport==true){
                //print("ifffff");
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();

                  EfilterData!.clear();
                  EfilterData!.addAll(state.vehicleReportFilter.data!);
                  //print("filter data"+EfilterData!.length.toString());

                  shareDeviceData(
                      allgetdata!,
                      EfilterData!,
                      applyclicked,
                      searchVehStrdata!,
                      filtersearchdata!,
                      isSelected);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);

                  isfilterexport=false;
                  issearchexport=false;
                  isfiltersearchexport=false;
                  isalldataexport=false;

                  setState(() {
                    _isLoading=false;
                  });
                });
              }
              else{
                setState(() {
                  _isLoading = false;
                  // filterData!.clear();
                  filterData!.addAll(state.vehicleReportFilter.data!);
                  //print("filter data--"+filterData!.length.toString());
                  //value = state.vehicleReportFilter.totalRecords!;
                  foo=3;
                  filterpagenumber++;
                });
              }



            } else
            if(state.vehicleReportFilter.succeeded==false){
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: state.vehicleReportFilter.message.toString(),
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }

          }
          else if (state is VehicleReportFilterErorrState) {
            //print("Vehicle Report Filter Error");
            setState(() {
              _isLoading = false;
            });
          }

          /*   if (state is GetVehicleMasterReportLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is GetVehicleMasterReportLoadedState) {
            //print("Enter in report  loaded state****");
            if (state.vehiclemasterReportResponse.data != null) {
              //   pageSize++;
              setState(() {
                _isLoading = false;
              //  allVehicleDetaildatalist!.clear();
                value = state.vehiclemasterReportResponse.totalRecords!;
                allgetdata!.addAll(state.vehiclemasterReportResponse.data!);
                //print("alldata"+allgetdata!.length.toString());
                shareDeviceData(
                    allgetdata!,
                    filterData!,
                    applyclicked,
                    searchVehStrdata!,
                    filtersearchdata!,
                    isSelected);
                Navigator.of(context).popUntil(
                        (route) => route.isCurrent);
                //foo=1;
               // alldatapagenumber++;
              });
            }
            if(state.vehiclemasterReportResponse.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: state.vehiclemasterReportResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1
                );
              });
            }
          }
          else if (state is GetVehicleMasterReportErrorState) {

            setState(() {
              _isLoading = false;
            });
          }*/

          if (state is GetVehicleReportLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is GetVehicleReportLoadedState) {
            //print("Enter in report  loaded state------------------");
            if (state.vehicleReportResponse.data != null) {
              //   pageSize++;
              if(isalldataexport==true){
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();
                  EallVehicleDetaildatalist!.clear();

                  EallVehicleDetaildatalist!.addAll(state.vehicleReportResponse.data!);
                  //print("filter data"+EallVehicleDetaildatalist!.length.toString());

                  shareDeviceData(
                      EallVehicleDetaildatalist!,
                      filterData!,
                      applyclicked,
                      searchVehStrdata!,
                      filtersearchdata!,
                      isSelected);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  isfilterexport=false;
                  issearchexport=false;
                  isfiltersearchexport=false;
                  isalldataexport=false;
                  setState(() {
                    _isLoading=false;
                  });
                });

              }
              else{
                setState(() {
                  _isLoading = false;
                  value = state.vehicleReportResponse.totalRecords!;
                  allVehicleDetaildatalist!.addAll(state.vehicleReportResponse.data!);
                  foo=1;
                  alldatapagenumber++;
                });

              }


            }

            if(state.vehicleReportResponse.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: state.vehicleReportResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1
                );
              });
            }
          }
          else if (state is GetVehicleReportErrorState) {

            setState(() {
              _isLoading = false;
            });
          }
          //Handling search text of point of interest
          if (state is SearchVehicleReportLoadingState) {
            //print("Enter in search loading======>");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is SearchVehicleReportLoadedState) {
            //print("Search loaded state block");
            if(state.searchVehicleReportResponse.succeeded==false)
            {
              setState(() {
                _isLoading = false;
                //print("data null");
                Fluttertoast.showToast(msg: "Record not found for given input",
                    toastLength: Toast.LENGTH_LONG,
                    timeInSecForIosWeb: 1);
              });
            }
            if (state.searchVehicleReportResponse.data != null) {

              if(isSelected==true&&issearchexport==true){
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();
                  EsearchVehStrdata!.clear();

                  EsearchVehStrdata!.addAll(state.searchVehicleReportResponse.data!);
                  //  //print("search data"+searchVehStrdata!.length.toString());

                  shareDeviceData(
                      allgetdata!,
                      filterData!,
                      applyclicked,
                      EsearchVehStrdata!,
                      filtersearchdata!,
                      isSelected);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  issearchexport=false;
                  isfilterexport=false;
                  isfiltersearchexport=false;
                  isalldataexport=false;
                  setState(() {
                    _isLoading=false;
                  });
                });

              }
              else{
                setState(() {
                  _isLoading = false;
                  //print("data null..");
                  //  searchVehStrdata!.clear();
                  value = state.searchVehicleReportResponse.totalRecords!;
                  searchVehStrdata!.addAll(state.searchVehicleReportResponse.data!);
                  foo=2;
                  searchpagenumber++;
                });
              }


            }





          }
          else if (state is SearchVehicleReportErrorState) {
            setState(() {
              _isLoading = false;
            });
          }
          /*if (state is SearchVehReportLoadingState) {
            //print("Enter in search loading======>");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is SearchVehReportLoadedState) {
            //print("Search loaded state block");
            if (state.searchVehicleReportResponse.data != null) {
              setState(() {
                _isLoading = false;
                //  searchVehStrdata!.clear();
                value = state.searchVehicleReportResponse.totalRecords!;
                searchdata!.addAll(state.searchVehicleReportResponse.data!);
                shareDeviceData(
                    allgetdata!,
                    filterData!,
                    applyclicked,
                    searchdata!,
                    filtersearchdata!,
                    isSelected);
                Navigator.of(context).popUntil(
                        (route) => route.isCurrent);
              });
            }
            if(state.searchVehicleReportResponse.succeeded==false){
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: state.searchVehicleReportResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }
          }
          else if (state is SearchVehReportErrorState) {
            setState(() {
              _isLoading = false;
            });
          }*/
        },
        child: isfilter
            ? SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(0),
            //left: 8, top: 16.0, right: 8.0),
            child: Container(
              margin: const EdgeInsets.all(0.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                        left: 8.0, right: 8.0, bottom: 8.0, top: 16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                child: const Text(
                                  "Filter",
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: MyColors.blackColorCode),
                                ),
                                onPressed: () {},
                              ),
                              TextButton(
                                child: const Text(
                                  "Clear",
                                  style: TextStyle(
                                      decoration:
                                      TextDecoration.underline,
                                      fontSize: 18),
                                ),
                                onPressed: () {
                                  // toTimeInput.text = "";
                                  //     todateInput.text = "";
                                  //     fromTimeInput.text = "";
                                  //     fromdateInput.text = "";

                                  if(isInsideOneCompany==false){
                                      vwdvehiclenolisttiletext = "-Select-";
                                      osvfvendorelist="-Select-";
                                      osvfbranchlist="-Select-";
                                      getdataDM();
                                      getData();
                                      getdata();
                                    }
                                  else
                                   {
                                      vwdvehiclenolisttiletext = "-Select-";
                                      osvfbranchlist=branchnamee;
                                      osvfvendorelist=vendorName;
                                   }


                                  setState(() {});
                                  setState(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        GestureDetector(
                          onTap: () {
                            // applyFilter();
                          },
                          child: Container(
                              height: 36,
                              width: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50.0),
                                color: /*isapplybtnvisible ?*/ Colors
                                    .blue, /*: MyColors.blueColorCode.withOpacity(0.5)*/
                              ),
                              child: TextButton(
                                  child: const Text("Apply",
                                      style:
                                      TextStyle(color: Colors.white)),
                                  onPressed: () {
                                    //print("Apply button clicked ");
                                    //print("ven"+vendoreSr.toString());
                                    //print("branch"+brancfSr.toString());
                                    //print("vsrn"+vwdvehicleno.toString());
                                    isSelected=false;
                                    filterData!.clear();
                                    searhcontroller.text = "";
                                    if(vwdvehiclenolisttiletext == "-Select-"){
                                      Fluttertoast.showToast(
                                        msg: "Please select vehicle",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1,
                                      );
                                    }else

                                    if (vwdvehicleno != "" &&
                                        vwdvehiclenolisttiletext != "") {
                                      _mainBloc.add(VehicleReportFilterEvent(
                                        token: token,
                                        vendorId: vendoreSr,
                                        branchid: brancfSr,
                                        vsrno:
                                        vwdvehicleno ,
                                        pagenumber: pageNumber,
                                        pagesize:pageSize,
                                      ));
                                      setState(() {
                                        isfilter = false;
                                        applyclicked = true;
                                      });
                                    } else {
                                      Fluttertoast.showToast(
                                        msg: "Enter required fields..!",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1,
                                      );
                                    }
                                  })),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      children: [
                        Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: const [
                                  Text(
                                    "Vendor Name",
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(left: 3.0),
                                    child: Text("*",
                                        style: TextStyle(
                                            fontSize: 18,
                                            color:
                                            MyColors.redColorCode)),
                                  )
                                ],
                              ),
                            )),
                        /*   Container(
                                height: 50,
                                decoration: BoxDecoration(
                                    color: MyColors.boxBackgroundColorCode,
                                    border: Border.all(
                                        color: MyColors.textBoxBorderColorCode,
                                        width: 2)),
                                child: IgnorePointer(
                                  ignoring: true,
                                  child: DropdownButtonFormField(
                                    isExpanded: true,
                                    focusColor: Colors.white70,
                                    value: vendorname != "" ? vendorname : null,
                                    menuMaxHeight: 300,
                                    onChanged: (value) {
                                      // setState(() {
                                      //   dropdownvalue1 = value!.toString();
                                      //   isvalue = true;
                                      // });
                                      // _mainBloc.add(FilterDeviceMasterReportEvent(
                                      //     token: token,
                                      //     vendorid: vendorid,
                                      //     branchid: branchid,
                                      //     pageNumber: pageNumber,
                                      //     pageSize: pagesize,
                                      //     deviceNumber: deviceNo));
                                    },
                                    items: vendoritems.map((String items) {
                                      return DropdownMenuItem(
                                        enabled: false,
                                        value: items,
                                        child: Container(
                                            padding: EdgeInsets.only(left: 10),
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width -
                                                58,
                                            child: Text(items,
                                                style:
                                                    TextStyle(fontSize: 18))),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),*/
                        GestureDetector(

                          onTap: () {
                            if(isInsideOneCompany){
                              setState(() {
                                isvendoresf = false;

                              });

                            }else{
                              setState(() {
                                isvendoresf = true;

                              });

                            }

                            setState(() {});
                          },
                          child:
                          isInsideOneCompany?
                          Container(
                            margin: EdgeInsets.only(top: 5.0, right: 1.0, left: .0),
                            height: 50.0,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(width: 1.0, color: Colors.grey),

                            ),

                            child: ListTile(
                              tileColor: MyColors.textFieldBackgroundColorCode,
                              leading: Text(osvfvendorelist ?? "--select--",style:TextStyle(
                                  fontSize: 13
                              ),),
                              //  trailing: Icon(Icons.keyboard_arrow_down,
                              //  ),

                            ),
                          )

                              :Container(
                            margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                            height: 50.0,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(width: 1.0, color: Colors.grey),

                            ),
                            /* height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*/
                            child: ListTile(
                              leading: Text(osvfvendorelist ?? vendorName.toString()),
                              trailing: Icon(Icons.keyboard_arrow_down),
                            ),
                          ),
                        ),
                        isvendoresf
                            ? Card(
                          elevation: 3.0,


                          child: Container(
                            height: 150.0,
                            width: double.infinity,
                            margin: EdgeInsets.only(left: 20.0, right: 20.0),
                            child: ListView.builder(
                              itemCount: vendorList!.length,

                              itemBuilder: (BuildContext context, int index) {
                                return Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: GestureDetector(
                                      onTap: () {
                                        isvendoresf = false;
                                        vendoreSr = vendorList![index].vendorId;
                                        osvfvendorelist = vendorList![index]
                                            .vendorName
                                            .toString();
                                        setState(() {});
                                        //print("VendorName---"+vendorName.toString());
                                        //print("selectedVendorid---"+vendoreSr.toString());
                                        branchList.clear();
                                        osvfbranchlist="-Select-";
                                        vwdvehiclenolisttiletext="-Select-";
                                        //  osvfdata!.clear();

                                        getBranchList(
                                            vendorList[index].vendorId!);
                                        /*setState(() {
                                  selectedVendorid =
                                  vendorList[index].vendorId!;
                                  selectedbranchid = 0;
                                  branchList.clear();
                                 *//* getBranchList(
                                      vendorList[index].vendorId!);*//*
                                });*/
                                      },
                                      child: SizedBox(
                                        height: 40.0,
                                        width: 50.0,
                                        child: Text(vendorList![index]
                                            .vendorName
                                            .toString()),
                                      ),
                                    ));
                              },
                            ),
                          ),


                        )
                            : SizedBox(),
                        Padding(
                            padding:
                            EdgeInsets.only(bottom: 20, top: 10)),
                        Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: const [
                                  Text(
                                    "Branch Name",
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(left: 3.0),
                                    child: Text("*",
                                        style: TextStyle(
                                            fontSize: 18,
                                            color:
                                            MyColors.redColorCode)),
                                  )
                                ],
                              ),
                            )),
                        /*   Container(
                                  height: 50,
                                  decoration: BoxDecoration(
                                      color: MyColors.boxBackgroundColorCode,
                                      border: Border.all(
                                          color:
                                              MyColors.textBoxBorderColorCode,
                                          width: 2)),
                                  child: IgnorePointer(
                                    ignoring: true,
                                    child: DropdownButtonFormField(
                                      isExpanded: true,
                                      value: dropdownvalue2,
                                      menuMaxHeight: 300,
                                      onChanged: (value) {
                                        // setState(() {
                                        //   dropdownvalue2 = value!.toString();
                                        //   isvalue = true;
                                        // });
                                        // _mainBloc.add(FilterDeviceMasterReportEvent(
                                        //     token: token,
                                        //     vendorid: vendorid,
                                        //     branchid: branchid,
                                        //     pageNumber: pageNumber,
                                        //     pageSize: pagesize,
                                        //     deviceNumber: deviceNo));
                                      },
                                      items: branchitems.map((String items) {
                                        return DropdownMenuItem(
                                          enabled: false,
                                          value: items,
                                          child: Container(
                                              padding:
                                                  EdgeInsets.only(left: 10),
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width -
                                                  58,
                                              child: Text(items,
                                                  style:
                                                      TextStyle(fontSize: 18))),
                                        );
                                      }).toList(),
                                    ),
                                  )),*/
                        isBranchListOneItem?
                        Container(
                            height: 50,
                            decoration: BoxDecoration(
                                color: MyColors.whiteColorCode,
                                border: Border.all(
                                    color:
                                    MyColors.textBoxBorderColorCode,
                                    width: 2)),

                            child: ListTile(

                              leading: Text(
                                osvfbranchlist == ""
                                    ? "-Select-"
                                    : osvfbranchlist,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400),
                              ),

                              tileColor: MyColors.textFieldBackgroundColorCode,
                              /*  trailing: isbranchsf
                                  ? IconButton(
                                icon: Icon(
                                  Icons.keyboard_arrow_up,
                                ),
                                onPressed: () {
                                  isbranchsf = false;
                                  setState(() {});
                                },
                              )
                                  : IconButton(
                                icon:
                                Icon(Icons.keyboard_arrow_down),
                                onPressed: () {
                                  //print("osvfvendorelist name"+osvfvendorelist);
                                  if(osvfvendorelist=="-Select-"){
                                    Fluttertoast.showToast(msg: "Please select Vendore name",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1);
                                  }else{


                                    isbranchsf = true;

                                  }
                                  setState(() {});
                                },
                              ),*/
                            )):
                        Container(
                            height: 50,
                            decoration: BoxDecoration(
                                color: MyColors.whiteColorCode,
                                border: Border.all(
                                    color:
                                    MyColors.textBoxBorderColorCode,
                                    width: 2)),

                            child: ListTile(
                              leading: Text(
                                osvfbranchlist == ""
                                    ? "-Select-"
                                    : osvfbranchlist,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400),
                              ),
                              trailing: isbranchsf
                                  ? IconButton(
                                icon: Icon(
                                  Icons.keyboard_arrow_up,
                                ),
                                onPressed: () {
                                  isbranchsf = false;
                                  setState(() {});
                                },
                              )
                                  : IconButton(
                                icon:
                                Icon(Icons.keyboard_arrow_down),
                                onPressed: () {
                                  //print("osvfvendorelist name"+osvfvendorelist);
                                  if(osvfvendorelist=="-Select-"){
                                    Fluttertoast.showToast(msg: "Please select Vendore name",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1);
                                  }else{


                                    isbranchsf = true;

                                  }
                                  setState(() {});
                                },
                              ),
                            )),
                        isbranchsf
                            ? Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                  blurRadius: 5.0, spreadRadius: 1),
                            ],
                            color: Colors.white,
                            //  boxShadow:
                          ),
                          height: 200,
                          width: double.infinity,


                          child: ListView.builder(
                            itemCount: branchList!.length,
                            itemBuilder:
                                (BuildContext context, int index) {
                              branchList![index];
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: GestureDetector(
                                  child: Text(
                                    branchList![index].branchName.toString(),
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight:
                                        FontWeight.w400),
                                  ),
                                  onTap: () {
                                    // //print(article.vehicleRegNo);

                                    setState(() {
                                      isbranchsf = false;
                                      osvfbranchlist =
                                          branchList![index].branchName
                                              .toString();
                                      brancfSr=
                                          branchList[index].branchId;
                                      // brancfSr = branchId[index].toString();
                                      //print(" brancfSr "+brancfSr.toString());
                                      //print("branchosvfvehnolisttiletext"+osvfbranchlist);
                                      datewisedrivercode!.clear();
                                      //print("vendoreSr"+vendoreSr.toString());
                                      //print("brancfSr"+brancfSr.toString());
                                      vwdvehiclenolisttiletext="-Select-";
                                      isfilter
                                          ? _mainBloc.add(VehicleMasterVSrNoEvent(
                                          token: token, vendorId: vendoreSr, branchId: brancfSr))
                                          : Text("Driver code not loaded");
                                    });


                                  },
                                ),
                              );
                            },
                          ),
                        )
                            : SizedBox(),
                        Padding(
                            padding:
                            EdgeInsets.only(bottom: 20, top: 10)),
                        Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: const [
                                  Text(
                                    "Vehicle Number",
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(left: 3.0),
                                    child: Text("*",
                                        style: TextStyle(
                                            fontSize: 18,
                                            color:
                                            MyColors.redColorCode)),
                                  )
                                ],
                              ),
                            )),
                        Container(
                            height: 50,
                            decoration: BoxDecoration(
                                color: MyColors.whiteColorCode,
                                border: Border.all(
                                    color:
                                    MyColors.textBoxBorderColorCode,
                                    width: 2)),
                            child: ListTile(
                              leading: Text(
                                vwdvehiclenolisttiletext == ""
                                    ? "-select-"
                                    : vwdvehiclenolisttiletext,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400),
                              ),
                              trailing: isvwd
                                  ? IconButton(
                                icon: Icon(
                                  Icons.keyboard_arrow_up,
                                ),
                                onPressed: () {

                                  isvwd = false;

                                  setState(() {});
                                },
                              )
                                  : IconButton(
                                icon: Icon(
                                  Icons.keyboard_arrow_down,
                                ),
                                onPressed: () {

                                  if(osvfbranchlist=="-Select-"){

                                    Fluttertoast.showToast(msg: "Please select Vendore name and Branch name",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1
                                    );
                                  }else if(datewisedrivercode!.isEmpty){
                                    isvwd = false;
                                    Fluttertoast.showToast(msg: "vehicle not found",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1);
                                    osvfbranchlist="-Select-";
                                    osvfvendorelist="-Select-";
                                  }
                                  else{
                                    isvwd = true;
                                    /* osvfdata!.clear();
                                    isfilter
                                        ? _mainBloc.add(VehiclewiseDrivercode(
                                        token: token, vendorId: vendoreSr, branchId: brancfSr))
                                        : Text("Driver code not loaded");*/

                                  }

                                  setState(() {});
                                },
                              ),
                            )),
                        isvwd
                            ? Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                  blurRadius: 5.0, spreadRadius: 1),
                            ],
                            color: Colors.white,
                            //  boxShadow:
                          ),
                          height: 200,
                          width: double.infinity,
                          child: ListView.builder(
                            itemCount:datewisedrivercode!.length,
                            itemBuilder:
                                (BuildContext context, int index) {
                              var article = datewisedrivercode![index];
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: GestureDetector(
                                  child: Text(
                                    article.vehicleRegNo!
                                        .toString(),
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight:
                                        FontWeight.w400),
                                  ),
                                  onTap: () {

                                    isvwd = false;
                                    setState(() {
                                      vwdvehiclenolisttiletext =
                                          article.vehicleRegNo
                                              .toString();
                                      vwdvehicleno =
                                      //datewisedrivercode!.first.vsrNo.toString();
                                      article.vehicleRegNo ==
                                          "ALL"
                                          ? "ALL"
                                          : article.vsrNo
                                          .toString();
                                      //osvfvendorelist="-Select";
                                      // osvfbranchlist="-Select";
                                      //print("This is vehicleregno - " +
                                        //  vwdvehiclenolisttiletext);
                                      //print("This is imeino - " +
                                       //   vwdvehicleno);

                                    });
                                  },
                                ),
                              );
                            },
                          ),
                        )
                            : SizedBox(),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        )
            : SingleChildScrollView(
          controller: notificationController,
          child: Column(
            children: [
              Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                            blurRadius: 2,
                            color: MyColors.shadowGreyColorCode)
                      ]),
                  height: 60,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                            color: MyColors.analyticActiveColorCode,
                            borderRadius:
                            BorderRadius.all(Radius.circular(20))),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () async {
                                //  final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
                                // FilePicker.platform.pickFiles(allowMultiple: false,allowedExtensions:FileType.custom(), );
                                // final result = await FilePicker.platform
                                //     .pickFiles(
                                //         type: FileType.custom,
                                //         allowedExtensions: ['pdf']);
                                // FilePicker.platform.pickFiles(allowMultiple: false,allowedExtensions:FileType.custom(), );
                                try {
                                  isfilterexport=true;
                                  isalldataexport=true;
                                  issearchexport=true;
                                  isfiltersearchexport=true;
                                  if(applyclicked==true&&isSelected==true&&isfiltersearchexport==true){
                                    _mainBloc.add(VehicleMasterFiltersearchEvent(token: token,
                                        vendorId: vendoreSr,
                                        branchId: brancfSr,
                                        VsrNo:vwdvehicleno,
                                        searchtext: searchClass.searchStr,
                                        pagenumber: pageNumber,
                                        pagesize: 50000));
                                  }

                                  else
                                  if(applyclicked==true&& isfilterexport==true){
                                    _mainBloc.add(VehicleReportFilterEvent(
                                      token: token,
                                      vendorId: vendoreSr,
                                      branchid: brancfSr,
                                      vsrno:
                                      vwdvehicleno ,
                                      pagenumber: pageNumber,
                                      pagesize:50000,
                                    ));
                                  }
                                  else
                                  if(isSelected==true&&issearchexport==true){
                                    _mainBloc.add(SearchVehReportDetailsEvent(
                                      token: token,
                                      vendorid: vendorid,
                                      branchid: branchid,
                                      searchText: searchClass.searchStr,
                                      pageNumber: pageNumber,
                                      pageSize: 50000,

                                    ));

                                  }
                                  else
                                  {
                                    _mainBloc.add(GetVehReportDetailsEvent(
                                        token: token,
                                        vendorid: vendorid,
                                        branchid: branchid,
                                        pageNumber: pageNumber,
                                        pageSize: 50000
                                    ));
                                  }

                                  /* getalldatabranch();
                                        getsearchdata();
                                        getfilterdata();
                                        getfiltersearchdata();*/
                                  // List<String>? files = result?.files
                                  //     .map((file) => file.path)
                                  //     .cast<String>()
                                  //     .toList();
                                  // //print("File path------${files}");
                                  //    List<String>? files = [
                                  //   "/data/user/0/com.vts.gps/cache/file_picker/DTwisereport.pdf"
                                  // ];
                                  // //print("File path------${files}");
                                  /* shareDeviceData(
                                            allVehicleDetaildatalist!,
                                            filterData!,
                                            applyclicked,
                                            searchVehStrdata!,
                                            filtersearchdata!,
                                            isSelected);
                                        Navigator.of(context).popUntil(
                                            (route) => route.isCurrent);*/
                                } catch (e) {
                                  Fluttertoast.showToast(
                                    msg: "Download the pdf first",
                                    toastLength: Toast.LENGTH_SHORT,
                                    timeInSecForIosWeb: 1,
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.only(
                                    top: 6.0,
                                    left: 15,
                                    right: 15,
                                    bottom: 6),
                                decoration: BoxDecoration(
                                    color:
                                    MyColors.analyticActiveColorCode,
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(20))),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.file_copy_outlined,
                                      color: Colors.black,
                                    ),
                                    Text(
                                      "Export",
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      /*GestureDetector(
                              onTap: () async {
                                pdfdatalist.clear();
                                pdfdatalist.addAll(allVehicleDetaildatalist!);
                                pdffilterlist.clear();
                                pdffilterlist.addAll(filterData!);
                                pdfsearchlist.clear();
                                pdfsearchlist.addAll(searchVehStrdata!);
                                setState(() {});

                                var status = await Permission.storage.status;
                                if (await Permission.storage
                                    .request()
                                    .isGranted) {
                                  final pdfFile = await PdfInvoiceApi.generate(
                                      pdfdatalist,
                                      pdffilterlist,
                                      applyclicked,
                                      pdfsearchlist,
                                      isSearch);
                                  PdfApi.openFile(pdfFile);
                                } else {
                                  //print("Request is not accepted");
                                  await Permission.storage.request();
                                }

                                // if (status.isDenied) {
                                // }
                              },
                              child: Container(
                                margin: const EdgeInsets.only(left: 15),
                                padding: const EdgeInsets.only(
                                    top: 6.0, left: 15, right: 15, bottom: 6),
                                decoration: const BoxDecoration(
                                    color: MyColors.analyticActiveColorCode,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(20))),
                                child: Row(
                                  children: const [
                                    Icon(
                                      Icons.file_copy_sharp,
                                      color: Colors.black,
                                    ),
                                    Text(
                                      "Download",
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            )*/
                    ],
                  )),
              Padding(
                padding: const EdgeInsets.only(
                    top: 20.0, left: 15, right: 15, bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SearchBarScreen(
                        searchStrClass: searchClass,
                        controller: searhcontroller,
                        onChanged: onSearchTextChanged),
                    (applyclicked && isSelected)
                        ? Text(
                        filtersearchdata!.isEmpty
                            ? ""
                            : filtersearchdata!.length.toString() +
                            " Filter Search Records found",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold))

                        :applyclicked
                        ? Text(
                        filterData!.isEmpty
                            ? ""
                            : filterData!.length.toString() +
                            " Filter Records found",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold))
                        : isSelected
                        ? Text(
                        searchVehStrdata!.isEmpty
                            ? ""
                            : searchVehStrdata!.length
                            .toString() +
                            " Search Records found",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold))
                        : Text(
                      "${allVehicleDetaildatalist!.length} Records found",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),

                    (applyclicked && isSelected)
                        ? filtersearchdata!.isEmpty
                        ? Center(
                        child: Text(
                          " ",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))
                        : BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return ListView.builder(
                              shrinkWrap: true,
                              controller:
                              vehicleRecordController,
                              itemCount:filtersearchdata!.length,
                              itemBuilder: (context, index) {
                                // //print(
                                //     "Entering in filter list");
                                var article =
                                filtersearchdata![index];
                                return Card(
                                  margin: EdgeInsets.only(
                                      bottom: 15),
                                  shape: RoundedRectangleBorder(
                                    side: BorderSide(
                                        width: 1,
                                        color: MyColors
                                            .textBoxBorderColorCode),
                                    borderRadius:
                                    BorderRadius.circular(
                                        10.0),
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.only(
                                        top: 15,
                                        left: 14,
                                        right: 14,
                                        bottom: 15),
                                    width:
                                    MediaQuery.of(context)
                                        .size
                                        .width,
                                    decoration: BoxDecoration(
                                      borderRadius:
                                      BorderRadius.all(
                                          Radius.circular(
                                              10)),
                                    ),
                                    child:
                                    SingleChildScrollView(
                                      // controller: overSpeedScrollController,
                                      child: Padding(
                                        padding:
                                        const EdgeInsets
                                            .only(
                                            top: 20.0,
                                            left: 15,
                                            right: 15,
                                            bottom: 20),
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                          children: [
                                            Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  top: 15.0,
                                                  bottom:
                                                  15),
                                              child: Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceAround,
                                                children: [
                                                  Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                      children: [
                                                        Text(
                                                          "Sr.No",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          "${filtersearchdata!.elementAt(index).vsrNo.toString()}",
                                                          style: TextStyle(
                                                              color: MyColors.text5ColorCode,
                                                              fontSize: 18),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                        children: [
                                                          Text(
                                                            "VehicleRegNo",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .vehicleRegNo!,
                                                            textAlign:
                                                            TextAlign.left,
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.text5ColorCode,
                                                                fontSize: 18),
                                                          ),
                                                        ],
                                                      ))
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  top: 15.0,
                                                  bottom:
                                                  15),
                                              child: Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceAround,
                                                children: [
                                                  Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                      children: [
                                                        Text(
                                                          "Vehicle Name",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .vehicleName!,
                                                          style: TextStyle(
                                                              color: MyColors.text5ColorCode,
                                                              fontSize: 18),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                        children: [
                                                          Text(
                                                            "Fuel Type",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .fuelType!,
                                                            textAlign:
                                                            TextAlign.left,
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.text5ColorCode,
                                                                fontSize: 18),
                                                          ),
                                                        ],
                                                      ))
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  top: 15.0,
                                                  bottom:
                                                  15),
                                              child: Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceAround,
                                                children: [
                                                  Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                      children: [
                                                        Text(
                                                          "Speed Limit",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .speedLimit
                                                              .toString(),
                                                          style: TextStyle(
                                                              color: MyColors.text5ColorCode,
                                                              fontSize: 18),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                        children: [
                                                          Text(
                                                            "Vehicle Type",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .vehicleTypeName!,
                                                            textAlign:
                                                            TextAlign.left,
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.text5ColorCode,
                                                                fontSize: 18),
                                                          ),
                                                        ],
                                                      ))
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  top: 15.0,
                                                  bottom:
                                                  15),
                                              child: Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceAround,
                                                children: [
                                                  Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                      children: [
                                                        Text(
                                                          "Current Odometer",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .currentOdometer
                                                              .toString(),
                                                          style: TextStyle(
                                                              color: MyColors.text5ColorCode,
                                                              fontSize: 18),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              });
                        })

                        :applyclicked
                        ? filterData!.isEmpty
                        ? Center(
                        child: Text(
                          " ",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))
                        : BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return ListView.builder(
                              shrinkWrap: true,
                              controller:
                              vehicleRecordController,
                              itemCount: filterData!.length,
                              itemBuilder: (context, index) {
                                // //print(
                                //     "Entering in filter list");
                                var article =
                                filterData![index];
                                return Card(
                                  margin: EdgeInsets.only(
                                      bottom: 15),
                                  shape: RoundedRectangleBorder(
                                    side: BorderSide(
                                        width: 1,
                                        color: MyColors
                                            .textBoxBorderColorCode),
                                    borderRadius:
                                    BorderRadius.circular(
                                        10.0),
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.only(
                                        top: 15,
                                        left: 14,
                                        right: 14,
                                        bottom: 15),
                                    width:
                                    MediaQuery.of(context)
                                        .size
                                        .width,
                                    decoration: BoxDecoration(
                                      borderRadius:
                                      BorderRadius.all(
                                          Radius.circular(
                                              10)),
                                    ),
                                    child:
                                    SingleChildScrollView(
                                      // controller: overSpeedScrollController,
                                      child: Padding(
                                        padding:
                                        const EdgeInsets
                                            .only(
                                            top: 20.0,
                                            left: 15,
                                            right: 15,
                                            bottom: 20),
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                          children: [
                                            Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  top: 15.0,
                                                  bottom:
                                                  15),
                                              child: Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceAround,
                                                children: [
                                                  Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                      children: [
                                                        Text(
                                                          "Sr.No",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          "${filterData!.elementAt(index).vsrNo.toString()}",
                                                          style: TextStyle(
                                                              color: MyColors.text5ColorCode,
                                                              fontSize: 18),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                        children: [
                                                          Text(
                                                            "VehicleRegNo",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .vehicleRegNo!,
                                                            textAlign:
                                                            TextAlign.left,
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.text5ColorCode,
                                                                fontSize: 18),
                                                          ),
                                                        ],
                                                      ))
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  top: 15.0,
                                                  bottom:
                                                  15),
                                              child: Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceAround,
                                                children: [
                                                  Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                      children: [
                                                        Text(
                                                          "Vehicle Name",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .vehicleName!,
                                                          style: TextStyle(
                                                              color: MyColors.text5ColorCode,
                                                              fontSize: 18),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                        children: [
                                                          Text(
                                                            "Fuel Type",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .fuelType!,
                                                            textAlign:
                                                            TextAlign.left,
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.text5ColorCode,
                                                                fontSize: 18),
                                                          ),
                                                        ],
                                                      ))
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  top: 15.0,
                                                  bottom:
                                                  15),
                                              child: Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceAround,
                                                children: [
                                                  Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                      children: [
                                                        Text(
                                                          "Speed Limit",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .speedLimit
                                                              .toString(),
                                                          style: TextStyle(
                                                              color: MyColors.text5ColorCode,
                                                              fontSize: 18),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                        children: [
                                                          Text(
                                                            "Vehicle Type",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .vehicleTypeName!,
                                                            textAlign:
                                                            TextAlign.left,
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.text5ColorCode,
                                                                fontSize: 18),
                                                          ),
                                                        ],
                                                      ))
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  top: 15.0,
                                                  bottom:
                                                  15),
                                              child: Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceAround,
                                                children: [
                                                  Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                      children: [
                                                        Text(
                                                          "Current Odometer",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .currentOdometer
                                                              .toString(),
                                                          style: TextStyle(
                                                              color: MyColors.text5ColorCode,
                                                              fontSize: 18),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              });
                        })
                        : isSelected
                        ? searchVehStrdata!.isEmpty
                        ? Center(
                        child: Text(
                          " ",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))
                        : Padding(
                        padding: const EdgeInsets.only(
                            top: 20.0),
                        child: ListView.builder(
                            shrinkWrap: true,
                            controller:
                            vehicleRecordController,
                            itemCount:
                            searchVehStrdata!.length,
                            itemBuilder:
                                (context, index) {
                              var sr = index + 1;
                              return Card(
                                margin: EdgeInsets.only(
                                    bottom: 15),
                                shape:
                                RoundedRectangleBorder(
                                  side: BorderSide(
                                      width: 1,
                                      color: MyColors
                                          .textBoxBorderColorCode),
                                  borderRadius:
                                  BorderRadius
                                      .circular(10.0),
                                ),
                                child: Container(
                                  padding:
                                  EdgeInsets.only(
                                      top: 15,
                                      left: 14,
                                      right: 14,
                                      bottom: 15),
                                  width: MediaQuery.of(
                                      context)
                                      .size
                                      .width,
                                  decoration:
                                  BoxDecoration(
                                    borderRadius:
                                    BorderRadius.all(
                                        Radius
                                            .circular(
                                            10)),
                                  ),
                                  child:
                                  SingleChildScrollView(
                                    // controller: overSpeedScrollController,
                                    child: Padding(
                                      padding:
                                      const EdgeInsets
                                          .only(
                                          top: 20.0,
                                          left: 15,
                                          right: 15,
                                          bottom: 20),
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets
                                                .only(
                                                top: 15.0,
                                                bottom:
                                                15),
                                            child: Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment
                                                  .spaceAround,
                                              children: [
                                                Expanded(
                                                  child:
                                                  Column(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "Sr.No",
                                                        style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                      ),
                                                      Text(
                                                        "${sr.toString()}",
                                                        style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          "VehicleRegNo",
                                                          style:
                                                          TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                        ),
                                                        Text(
                                                          "${searchVehStrdata!.elementAt(index).vehicleRegNo}",
                                                          textAlign:
                                                          TextAlign.left,
                                                          style:
                                                          TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                        ),
                                                      ],
                                                    ))
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets
                                                .only(
                                                top: 15.0,
                                                bottom:
                                                15),
                                            child: Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment
                                                  .spaceAround,
                                              children: [
                                                Expanded(
                                                  child:
                                                  Column(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "Vehicle Name",
                                                        style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                      ),
                                                      Text(
                                                        "${searchVehStrdata!.elementAt(index).vehicleName}",
                                                        style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          "Fuel Type",
                                                          style:
                                                          TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                        ),
                                                        Text(
                                                          "${searchVehStrdata!.elementAt(index).fuelType}",
                                                          textAlign:
                                                          TextAlign.left,
                                                          style:
                                                          TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                        ),
                                                      ],
                                                    ))
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets
                                                .only(
                                                top: 15.0,
                                                bottom:
                                                15),
                                            child: Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment
                                                  .spaceAround,
                                              children: [
                                                Expanded(
                                                  child:
                                                  Column(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "Speed Limit",
                                                        style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                      ),
                                                      Text(
                                                        "${searchVehStrdata!.elementAt(index).speedLimit}",
                                                        style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          "Vehicle Type",
                                                          style:
                                                          TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                        ),
                                                        Text(
                                                          "${searchVehStrdata!.elementAt(index).vehicleTypeName}",
                                                          textAlign:
                                                          TextAlign.left,
                                                          style:
                                                          TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                        ),
                                                      ],
                                                    ))
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets
                                                .only(
                                                top: 15.0,
                                                bottom:
                                                15),
                                            child: Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment
                                                  .spaceAround,
                                              children: [
                                                Expanded(
                                                  child:
                                                  Column(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "Current Odometer",
                                                        style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                      ),
                                                      Text(
                                                        "${searchVehStrdata!.elementAt(index).currentOdometer}",
                                                        style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }))
                        : Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child:
                      allVehicleDetaildatalist!.length != 0
                          ? ListView.builder(
                          shrinkWrap: true,
                          controller:
                          vehicleRecordController,
                          itemCount:
                          allVehicleDetaildatalist!
                              .length,
                          itemBuilder:
                              (context, index) {
                            return Card(
                              margin: EdgeInsets.only(
                                  bottom: 15),
                              shape:
                              RoundedRectangleBorder(
                                side: BorderSide(
                                    width: 1,
                                    color: MyColors
                                        .textBoxBorderColorCode),
                                borderRadius:
                                BorderRadius
                                    .circular(10.0),
                              ),
                              child: Container(
                                padding:
                                EdgeInsets.only(
                                    top: 15,
                                    left: 14,
                                    right: 14,
                                    bottom: 15),
                                width: MediaQuery.of(
                                    context)
                                    .size
                                    .width,
                                decoration:
                                BoxDecoration(
                                  borderRadius:
                                  BorderRadius.all(
                                      Radius
                                          .circular(
                                          10)),
                                ),
                                child:
                                SingleChildScrollView(
                                  // controller: overSpeedScrollController,
                                  child: Padding(
                                    padding:
                                    const EdgeInsets
                                        .only(
                                        top: 20.0,
                                        left: 15,
                                        right: 15,
                                        bottom: 20),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets
                                              .only(
                                              top: 15.0,
                                              bottom:
                                              15),
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .spaceAround,
                                            children: [
                                              Expanded(
                                                child:
                                                Column(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Sr.No",
                                                      style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                    ),
                                                    Text(
                                                      "${allVehicleDetaildatalist!.elementAt(index).vsrNo}",
                                                      style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                  child:
                                                  Column(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "VehicleRegNo",
                                                        style:
                                                        TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                      ),
                                                      Text(
                                                        "${allVehicleDetaildatalist!.elementAt(index).vehicleRegNo}",
                                                        textAlign:
                                                        TextAlign.left,
                                                        style:
                                                        TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                      ),
                                                    ],
                                                  ))
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets
                                              .only(
                                              top: 15.0,
                                              bottom:
                                              15),
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .spaceAround,
                                            children: [
                                              Expanded(
                                                child:
                                                Column(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Vehicle Name",
                                                      style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                    ),
                                                    Text(
                                                      "${allVehicleDetaildatalist!.elementAt(index).vehicleName}",
                                                      style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                  child:
                                                  Column(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "Fuel Type",
                                                        style:
                                                        TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                      ),
                                                      Text(
                                                        "${allVehicleDetaildatalist!.elementAt(index).fuelType}",
                                                        textAlign:
                                                        TextAlign.left,
                                                        style:
                                                        TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                      ),
                                                    ],
                                                  ))
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets
                                              .only(
                                              top: 15.0,
                                              bottom:
                                              15),
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .spaceAround,
                                            children: [
                                              Expanded(
                                                child:
                                                Column(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Speed Limit",
                                                      style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                    ),
                                                    Text(
                                                      "${allVehicleDetaildatalist!.elementAt(index).speedLimit}",
                                                      style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                  child:
                                                  Column(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "Vehicle Type",
                                                        style:
                                                        TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                      ),
                                                      Text(
                                                        "${allVehicleDetaildatalist!.elementAt(index).vehicleTypeName}",
                                                        textAlign:
                                                        TextAlign.left,
                                                        style:
                                                        TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                      ),
                                                    ],
                                                  ))
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets
                                              .only(
                                              top: 15.0,
                                              bottom:
                                              15),
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .spaceAround,
                                            children: [
                                              Expanded(
                                                child:
                                                Column(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Current Odometer",
                                                      style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                    ),
                                                    Text(
                                                      "${allVehicleDetaildatalist!.elementAt(index).currentOdometer}",
                                                      style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          })
                          : const Text(
                        " ",
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight:
                            FontWeight.bold),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String convertDataToCsv(
      List<VehicleInfo> data,
      List<VehicleFilterData> filterdata,
      bool applyclicked,
      List<SearchingVehItemInfo> searchdata,
      List<Data>filtersearchdata,
      bool issearch) {
    List<List<dynamic>> rows = [];
    // Add headers
    applyclicked && issearch
        ?rows.add(["Vehicle Master filter search"])
        :applyclicked
        ? rows.add(["Vehicle Master Filter "])
        : issearch
        ? rows.add(["Vehicle Master Search"])
        : rows.add(["Vehicle Master Data"]);
    rows.add([
      'SrNo',
      'VehicleRegNo',
      'VehicleName',
      'Fuel Type',
      'Speed Limit',
      'Vehicle Type',
      'Current Odometer'
    ]);

    // Add data
    if (applyclicked&&issearch) {
      for (var item in filtersearchdata) {
        // //print("This is filter lenght");
        //print("Filter data" + filtersearchdata.toString());
        rows.add([
          item.vsrNo,
          item.vehicleRegNo,
          item.vehicleName,
          item.fuelType,
          item.speedLimit,
          item.vehicleType,
          item.currentOdometer,
        ]);
      }
    }else

    if (applyclicked) {
      for (var item in filterdata) {
        // //print("This is filter lenght");
        //print("Filter data......" + filterdata.toString());
        rows.add([
          item.vsrNo,
          item.vehicleRegNo,
          item.vehicleName,
          item.fuelType,
          item.speedLimit,
          item.vehicleType,
          item.currentOdometer,
        ]);
      }
    }
    else if (issearch) {
      for (var item in searchdata) {
        // //print("This is filter lenght");
        //  //print("Search data" + searchdata.toString());
        rows.add([
          item.vsrNo,
          item.vehicleRegNo,
          item.vehicleName,
          item.fuelType,
          item.speedLimit,
          item.vehicleType,
          item.currentOdometer,
        ]);
      }
    } else {
      for (var item in data) {
        // //print("This is filter lenght");
        //print("Filter data..." + filterdata.toString());
        rows.add([
          item.vsrNo,
          item.vehicleRegNo,
          item.vehicleName,
          item.fuelType,
          item.speedLimit,
          item.vehicleType,
          item.currentOdometer,
        ]);
      }
    }
    return csv.encode(rows);
  }

  Future<File> saveCsvFile(
      String csvFilterData, bool applyclicked, bool issearch) async {
    final directory = await getTemporaryDirectory();
    final filePath =
    applyclicked && issearch
        ? '${directory.path}/filtersearch_vehiclemaster.csv'
        :issearch
        ? '${directory.path}/search_vehiclemaster.csv'
        : applyclicked
        ? '${directory.path}/Filter_vehiclemaster.csv'
        : '${directory.path}/vehiclemaster.csv';
    final file = File(filePath);
    return file.writeAsString(csvFilterData);
  }

  // void shareCsvFile(File csvFilterFile) {
  //   Share.shareFiles([csvFilterFile.path],
  //       text: 'Sharing device data CSV file');
  // }
  void shareCsvFile(File csvFilterFile) {
    Share.shareXFiles(
      [XFile(csvFilterFile.path)],
      text: 'Sharing device data CSV file',
    );
  }

  void shareDeviceData(
      List<VehicleInfo> data,
      List<VehicleFilterData> filterdata,
      bool applyclicked,
      List<SearchingVehItemInfo> searchdata,
      List<Data>filtersearchdata,
      bool issearch) async {
    String csvData =
    convertDataToCsv(data, filterdata, applyclicked, searchdata,filtersearchdata, issearch);
    File csvFile = await saveCsvFile(csvData, applyclicked, issearch);
    //print("This is csv Filter data " + csvData);

    shareCsvFile(csvFile);
  }
  getsearchdata(){
    _mainBloc.add(SearchVehicleReportDetailsEvent(
      token: token,
      vendorid: vendorid,
      branchid: branchid,
      searchText: searchClass.searchStr,
      pageNumber: pageNumber,
      pageSize: 50000,

    ));
  }
  onSearchTextChanged(String text) async {
    if (text.isEmpty) {
      setState(() {
        isSelected = false;
      });
      return;
    } else {
      //print("else***");
      setState(() {
        isSelected = true;
        searchClass.searchStr = text;
        //  filtersearchdata!.clear();
        filterData!.clear();
        filtersearchdata!.clear();
        searchVehStrdata!.clear();
        //print("filtersearchdatadata"+filtersearchdata!.length.toString());
      });
      (applyclicked && isSelected)
          ? _mainBloc.add(VehicleMasterFiltersearchEvent(token: token,
          vendorId: vendoreSr,
          branchId: brancfSr,
          VsrNo: vwdvehicleno,
          searchtext: searchClass.searchStr,
          pagenumber: pageNumber,
          pagesize: pageSize))
          :isSelected ?
      _mainBloc.add(SearchVehReportDetailsEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        searchText: searchClass.searchStr,
        pageNumber: pageNumber,
        pageSize: pageSize,

      ))
          :

      print("Something went wrong---");
    }
    // traveldata!.forEach((userDetail) {
    //   if (userDetail.vehicleregNo!.contains(text)) searchdata!.add(userDetail);
    // });
  }
}

class PdfInvoiceApi {
  static Future<File> generate(
      List<VehicleInfo> pdflist,
      List<VehicleFilterData> pdffilterlist,
      bool applyclicked,
      List<SearchingVehItemInfo> pdfsearchlist,
      bool issearch) async {
    final pdf = pw.Document();
    double fontsize = 8.0;
    DateTime current_date = DateTime.now();
    pdf.addPage(pw.MultiPage(
      footer: (pw.Context context) {
        return pw.Column(children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                "Printed by : Techno",
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                "Page : ${context.pageNumber} of ${context.pagesCount}",
                textDirection: pw.TextDirection.ltr,
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
          pw.Row(
            children: [
              pw.Text(
                "Printed on : " + current_date.toString(),
                textAlign: pw.TextAlign.left,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              )
            ],
          )
        ]);
      },
      pageFormat: PdfPageFormat.a4,
      build: (context) {
        return <pw.Widget>[
          pw.Center(
              child: pw.Text("VEHICLE REPORT",
                  style: pw.TextStyle(
                      fontSize: 20.0, fontWeight: pw.FontWeight.bold))),
          pw.Container(
            margin: const pw.EdgeInsets.only(top: 10.0),
            child: pw.Table(
              border: pw.TableBorder.all(color: PdfColors.black, width: 0.8),
              children: [
                pw.TableRow(children: [
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Sr No",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Vehicle RegNo",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Vehicle Name",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Fuel Type",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Speed Limit",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Vehicle Type",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Current odometer",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                ])
              ],
            ),
          ),
          // pw.Expanded(
          //     child:
          pw.ListView.builder(
              itemBuilder: (pw.Context context, int index) {
                // var article = pdflist[index];
                var sr = index + 1;
                return pw.Table(
                    border:
                    pw.TableBorder.all(color: PdfColors.black, width: 0.8),
                    children: [
                      pw.TableRow(children: [
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 20,
                            child: pw.Text(sr.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 20,
                            child: pw.Text(
                                applyclicked
                                    ? pdffilterlist[index]
                                    .vehicleRegNo
                                    .toString()
                                    : issearch
                                    ? pdfsearchlist[index]
                                    .vehicleRegNo
                                    .toString()
                                    : pdflist[index]
                                    .vehicleRegNo
                                    .toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 20,
                            child: pw.Text(
                                applyclicked
                                    ? pdffilterlist[index]
                                    .vehicleName
                                    .toString()
                                    : issearch
                                    ? pdfsearchlist[index]
                                    .vehicleName
                                    .toString()
                                    : pdflist[index].vehicleName.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 20,
                            child: pw.Text(
                                applyclicked
                                    ? pdffilterlist[index].fuelType.toString()
                                    : issearch
                                    ? pdfsearchlist[index]
                                    .fuelType
                                    .toString()
                                    : pdflist[index].fuelType.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 20,
                            child: pw.Text(
                                applyclicked
                                    ? pdffilterlist[index].speedLimit.toString()
                                    : issearch
                                    ? pdfsearchlist[index]
                                    .speedLimit
                                    .toString()
                                    : pdflist[index].speedLimit.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 20,
                            child: pw.Text(
                                applyclicked
                                    ? pdffilterlist[index]
                                    .vehicleType
                                    .toString()
                                    : issearch
                                    ? pdfsearchlist[index]
                                    .vehicleType
                                    .toString()
                                    : pdflist[index].vehicleType.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 20,
                            child: pw.Text(
                                applyclicked
                                    ? pdffilterlist[index]
                                    .currentOdometer
                                    .toString()
                                    : issearch
                                    ? pdfsearchlist[index]
                                    .currentOdometer
                                    .toString()
                                    : pdflist[index]
                                    .currentOdometer
                                    .toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                      ])
                    ]);
              },
              itemCount: applyclicked
                  ? pdffilterlist.length
                  : issearch
                  ? pdfsearchlist.length
                  : pdflist.length)
          // ),
        ];
      },
    ));

    return PdfApi.saveDocument(
        name: applyclicked
            ? 'VehicleFilterReport.pdf'
            : issearch
            ? 'VehicleSearchReport.pdf'
            : 'VehicleReport.pdf',
        pdf: pdf);
  }
}

class PdfApi {
  static Future<File> saveDocument({
    required String name,
    required pw.Document pdf,
  }) async {
    final bytes = await pdf.save();

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$name');

    await file.writeAsBytes(bytes);

    return file;
  }

  static Future openFile(File file) async {
    final url = file.path;

    await OpenFile.open(url);
  }
}
