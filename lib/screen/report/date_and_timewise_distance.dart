import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/screen/HttpClientManager.dart';
//import 'package:flutter_vts/screen/report/NewResponse.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/Timewisetravelhistory.dart';
import '../../model/alert/all_alert_master_response.dart';
import 'package:flutter_vts/model/report/search_overspeed_response.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/date_and_timewise_filter.dart';
import '../../model/report/date_and_timewise_filtersearch.dart';
import '../../model/report/date_and_timewise_search.dart';
import '../../model/report/date_and_timewise_travel.dart';
import '../../model/report/dateandtimewisedrivercode.dart';
import '../../model/report/over_speed_report_response.dart';
import '../../model/report/vehicle_vsrno.dart';
import '../../model/searchString.dart';
import '../../util/constant.dart';
import '../../util/search_bar_field.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DateAndTimeWiseDistanceScreen extends StatefulWidget {
  const DateAndTimeWiseDistanceScreen({Key? key}) : super(key: key);

  @override
  _DateAndTimeWiseDistanceScreenState createState() =>
      _DateAndTimeWiseDistanceScreenState();
}

class _DateAndTimeWiseDistanceScreenState
    extends State<DateAndTimeWiseDistanceScreen> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  late bool isSearch = false;
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  int pageNumber = 1;
  int datapageNumber = 1;
  int searchpageNumber=1;
  int filterpageNumber=1;
  int filtersearchpagenumber=1;
  int filpageno = 1;
  int pageSize = 10;
  int filtertotalrecords = 0;
  int filtersearchtotalrecords=0;
  var foo=0;
  var datatotalpage;
  int datatotalrecords=0;
  int searchtotalrecords=0;
  late String srNo = "";
  late String vehicleRegNo = "";
  late String branchName = "", userType = "";
  // late SharedPreferences sharedPreferences;
  late String token = "";
  int vendorid = 1;
  int branchid = 1;
  String arai = "arai";
  bool dataexport=false;
  bool searchexport=false;
  bool filterexport=false;
  bool filtersearchexport=false;
  List<DateAndTimewiseData> pdfdatalist = [];
  List<DateAndTimewiseFilterData> pdffilterlist = [];
  List<DateAndTimeWiseSearchData> pdfsearchlist = [];
  List<DateAndTimewiseData>? data = [];
  List<DatewiseTravelHistoryData>?historydata = [];
  List<DatewiseTravelHistoryData>?hdata = [];
  List<DateAndTimeWiseSearchData>? searchData = [];
  List<DateAndTimeWiseSearchData>? sData = [];
  List<DateTimewiseDFSData>? filtersearchData = [];
  List<DateTimewiseDFSData>? fsearchData = [];
  List<DateAndTimewiseFilterData>? filterData = [];
  List<DateAndTimewiseFilterData>? fData = [];
  DateTime selectedDate = DateTime.now();
  DateTime selectedToDate = DateTime.now();
  var fromDateController,
      toDateController,
      fromTimeController,
      toTimeController,
      vehiclenumber;

  TextEditingController fromdateInput = TextEditingController();
  TextEditingController todateInput = TextEditingController();
  TextEditingController fromTimeInput = TextEditingController();
  TextEditingController toTimeInput = TextEditingController();
  String fromdate = "28-Nov-2023";
  String todate = "28-Nov-2023";
  String fromtime = "00:01";
  String totime = "11:59";
  String vehiclelist = "86,76";
  String SfromTime = "07:30";
  String StoTime = "20:00";
  String imeno = "ALL";
  String actualDate="";
  List<String>branchname=[];
  var vendoreSr;
  late String branchnamee="";
  var osvfvendorelist;
  bool isvendoresf=false;
  bool isInsideOneCompany=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  late String userType1 = "";
  bool isBranchListOneItem=false;
  List vendorename=[];
  var brancfSr;
  List<String> items = List.generate(15, (index) => 'Item ${index + 1}');
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  late String userName = "";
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
  String vendorname="";
  var osvfbranchlist;
  bool isbranchsf=false;
  bool isfilter = false;
  bool applyclicked = false;
  String branchdropdown = "";
  String vendoredropdown="";
  String vehicledropdown = "";
  bool isvwd = false;
  var osvfvehno;
  var osvfvehnolisttiletext;
  var vwdvehicleno;
  var vwdvehiclenolisttiletext;

  List list = [];
  List<String> vehicleno=[];
  List<String> Imeino=[];
  int pagesize=10;
  List branchlist=[];
  List vendorelist=[];
  List<int>branchId=[];
  List vendoreId=[];
  // List<VehicleVSrNoData>? osvfdata = [];
  List<DateAndTimeWiseDrivercode>? osvfdata = [];
  bool isosvf = false;
  String superUser="";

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
  final storage = FlutterSecureStorage();

  final HttpClient customClient = HttpClientManager().client;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getData();
    getdataDT();
    getdata();
    currentdatetime();
   // getVendorelist();
    setState(() {
      // isvalue = false;
    });
    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {
        setState(() {
          //print"notification ..");
          if(foo==1){
            //print"if block...");

            _mainBloc.add(TimeWiseTravelhistoryEvents(
                token: token,
                vendorId: vendorid,
                branchid: branchid,
                araino: arai,
                fromdate: actualDate,
                fromTime: fromtime,
                toDate: actualDate,
                toTime: totime,
                imeno: imeno,
                pagenumber: datapageNumber,
                pagesize: 200
            ));

          }else
          if(foo==2){
            _mainBloc.add(DateAndTimeWiseSearchEvents(
              token: token,
              vendorId: vendorid,
              branchid: branchid,
              araino: arai,
              fromdate: fromDateController ?? actualDate,
              fromTime: fromTimeController ?? fromtime,
              toDate: toDateController ?? actualDate,
              toTime: toTimeController ?? totime,
              searchtxt: searchClass.searchStr,
              pagenumber: searchpageNumber,
              pagesize: 200,
            ));
          }else
          if(foo==3){
            _mainBloc.add(
                DateAndTimeWiseFilterEvents(
                  token: token,
                  vendorId: vendoreSr,
                  branchid: brancfSr,
                  araino: arai,
                  fromdate: fromDateController,
                  fromTime: fromTimeController,
                  toDate: toDateController,
                  toTime: toTimeController,
                  vehiclelist: vwdvehicleno,
                  pagenumber: filterpageNumber,
                  pagesize: 200,
                ));
          }else
          if(foo==4){
            _mainBloc.add(DateAndTimeWiseDFilterSearchEvents(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              araino: arai,
              fromdate: fromDateController,
              fromTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeno: vwdvehicleno,
              searchtext: searchClass.searchStr,
              pagenumber: filtersearchpagenumber,
              pagesize: 200,
            ));
          }

          else
          {
            //getallbranch();
          }

        });
      }
    });
    _mainBloc = BlocProvider.of(context);
  }
  getData() async {

    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print"token--**********---- ${token}");

    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);


    String? vendorNamee = await storage.read(key: 'VendorName');
    vendorName=vendorNamee!;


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

  /*
    sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
      //print"token ${token}");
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
    if (sharedPreferences.getString("UserType") != null) {
      userType1 = sharedPreferences.getString("UserType")!;
    }
    superUser = sharedPreferences.getString("superUser")!;*/









    //print"superUser----"+superUser.toString());
    //vendorName = sharedPreferences.getString("VendorName")!;
   // branchnamee = sharedPreferences.getString("BranchName")!;
    vendoreSr=vendorid;
    brancfSr=branchid;
    vwdvehicleno="ALL";
    fromDateController=actualDate;
    toDateController=actualDate;


    //print"vendore name.."+vendorname);
    vendoritems.clear();
    vendoritems.add(vendorname);
    branchitems.clear();
    branchitems.addAll(branchname);
    getVehiclelist();
    getBranchlist();


    //print"...."+vendorid.toString());
  }
  Future<String> getBranchlist() async {
    try {
      setState(() {
        _isLoading = true;
      });
      String url1 = "https://vtsapitesting.m-techinnovations.com:444/api/Branch?VendorId=${vendorid}&PageNumber=${pageNumber}&PageSize=${pagesize}";

      //printurl1);
   /*   final response = await http.get(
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



      //printresponseBody);
      var resBody = json.decode(responseBody);
      if(response.statusCode==404){
        setState(() {
          _isLoading=false;
        });
        /*Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: resBody['message'],
        );*/
      }
      else{
        setState(() {
          branchdropdown = resBody['data'][0]['branchName'];
          branchlist = resBody['data'];
          _isLoading = false;
        });

        //print"branchlist legth 1 ${branchlist.length}");

        for (int i = 0; i <= branchlist.length; i++) {
          //print"branchlist legth ${resBody['data'][i]['branchName']}");
          //print"branchid legth ${resBody['data'][i]['srNo']}");
          branchname.add(resBody['data'][i]['branchName']);
          branchId.add(resBody['data'][i]['srNo']);
          //print"branch list" + branchname.toString());
          //print"branch sr no*****"+branchId.toString());
        }
        //print"branch sr no----------"+branchId.length.toString());


      }
    }catch(error){
      setState(() {
        // _isLoading=false;
      });
    }
    return "Success";
  }

  Future<String> getVendorelist() async {
    try {
      setState(() {
        //  _isLoading = true;
      });
      String url = "https://vtsapitesting.m-techinnovations.com:444/api/TimeWiseTravelHistoryReport/FillVendor";

      //print"venorelisturel " + url);
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{

          'Authorization': "Bearer ${token}",
        },
      );
      //print"vendore list response body"+response.body.toString());
      var resBody = json.decode(response.body);


      setState(() {
        vendoredropdown = resBody['data'][0]['vendorName'];
        vendorelist = resBody['data'];
        //  _isLoading = false;
        //print"vendorelist legth 1 ${vendorelist.length}");
      });



      for (int i = 0; i <= vendorelist.length; i++) {
        //print"vendorelist legth ${resBody['data'][i]['vendorName']}");
        //print"vendoreid legth ${resBody['data'][i]['vendorId']}");
        vendorename.add(resBody['data'][i]['vendorName']);
        vendoreId.add(resBody['data'][i]['vendorId']);
        //print"vendorename list" + vendorename.toString());
        //print"vendore sr no*****"+vendoreId.toString());
      }
      //print"vendoreId sr no----------"+vendoreId.length.toString());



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
        // _isLoading = true;
      });
      String url1 = Constant.vehiclelistUrl + "" + vendorid.toString() + "/" +
          branchid.toString();

      //printurl1);
     /* final response = await http.get(
        Uri.parse(url1),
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



      //printresponseBody);
      var resBody = json.decode(responseBody);







      if(response.statusCode==404){
        setState(() {
          // _isLoading=false;
        });
       /* Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: resBody['message'],
        );*/
      }
      else{
        setState(() {
          vehicledropdown = resBody['data'][0]['vehicleRegNo'];
          list = resBody['data'];
          //  _isLoading = false;
        });

        //print"list legth 1 ${list.length}");
        //print"list legth ${resBody['data'][1]['imeino']}");

        for (int i = 0; i <= list.length; i++) {
          //print"list legth ${resBody['data'][i]['imeino']}");
          //print"list legth ${resBody['data'][i]['vehicleRegNo']}");
          vehicleno.add(resBody['data'][i]['vehicleRegNo']);
          Imeino.add(resBody['data'][i]['imeino']);
          //print"vehicle no list" + vehicleno.toString());
        }}
    }catch(error){
      setState(() {
        // _isLoading=false;
      });
    }
    return "Success";
  }
  getdataDT() async {
  /*  sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
    }*/
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print"token--**********---- ${token}");


    if (token != "" || vendorid != 0 || branchid != 0) {
      //printtoken);
      // getallbranch();
      // getTravelSummaryFilter();
      getallbranchforlist();
      //print"getDatacalled..");
      setState(() {});
    } else {
      //print"null");
    }
  }
  currentdatetime(){
    var now = DateTime.now();
    var formatterDate = DateFormat('dd-MMM-yyyy',
        'en_US');
    var formatterTime = DateFormat('H:mm');

    actualDate = formatterDate.format(now).toLowerCase();
    //actualTime = formatterTime.format(now);
    //print"actual date"+actualDate);
    //  print ("actual time" +actualTime);
  }
  getallbranch() {
    _mainBloc.add(DateAndTimeWiseTravelEvents(
        token: token,
        vendorId: vendorid,
        branchid: branchid,
        araino: arai,
        fromdate: actualDate,
        fromTime: fromtime,
        toDate: actualDate,
        toTime: totime,
        imeno: imeno,
        pagenumber: pageNumber,
        pagesize: pageSize
    ));
  }

  getallbranchforlist() {
    _mainBloc.add(TimeWiseTravelhistoryEvents(
        token: token,
        vendorId: vendorid,
        branchid: branchid,
        araino: arai,
        fromdate: actualDate,
        fromTime: fromtime,
        toDate: actualDate,
        toTime: totime,
        imeno: imeno,
        pagenumber: pageNumber,
        pagesize: 200
    ));
    //print"vendoreid "+vendorid.toString());
    //print"branchid "+branchid.toString());
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer() /*.getMenuDrawer(context)*/,
      appBar: AppBar(
        title:
        !isfilter ? Text("TIME WISE DISTANCE TRAVEL ",
         // style: TextStyle(fontSize: 13),

        ) : Text("Filter"),
        actions: [
          GestureDetector(
            onTap: () {
              isfilter = true;
              isSearch = false;
              searchController.text = "";
              todateInput.text = "";
              fromdateInput.text = "";
              fromTimeInput.text = "";
              toTimeInput.text = "";
              vwdvehiclenolisttiletext = "ALL";
              osvfbranchlist="-Select-";
              osvfvendorelist="-Select-";
              osvfbranchlist=branchnamee;
              osvfvendorelist=vendorName;
              vwdvehicleno = "ALL";
              isfilter
                  ? _mainBloc.add(DateAndTimeWiseDriverCode(
                  token: token, vendorId: vendorid, branchId: branchid))
              //  _mainBloc.add(VehicleVSrNoEvent(
              //     token: token, vendorId: 1, branchId: 1))
                  : Text("Driver code not loaded");
              getBranchList(
                  vendoreSr);
              setState(() {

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
                        searchController.text = "";
                      });
                    },
                    icon: Icon(Icons.close))),
          )
        ],
      ),
      body: _vehicleMaster(),
    );
  }

  getdata() async {
/*
    sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
      //print"token ${token}");
    }
    if (sharedPreferences.getInt("SrNo") != null) {
      vendorid = sharedPreferences.getInt("SrNo")!;
    }
    if (sharedPreferences.getInt("vehicleRegNo") != null) {
      vendorid = sharedPreferences.getInt("vehicleRegNo")!;
    }
    if (sharedPreferences.getInt("imeino") != null) {
      branchid = sharedPreferences.getInt("imeino")!;
    }
    if (sharedPreferences.getString("latitude") != null) {
      userName = sharedPreferences.getString("latitude")!;
    }
    if (sharedPreferences.getString("longitude") != null) {
      vendorName = sharedPreferences.getString("longitude")!;
    }
    if (sharedPreferences.getString("address") != null) {
      branchName = sharedPreferences.getString("address")!;
    }
    if (sharedPreferences.getString("transDate") != null) {
      userType = sharedPreferences.getString("transDate")!;
    }
    if (sharedPreferences.getString("transTime") != null) {
      userType = sharedPreferences.getString("transTime")!;
    }
    if (sharedPreferences.getString("speed") != null) {
      userType = sharedPreferences.getString("speed")!;
    }
    if (sharedPreferences.getString("overSpeed") != null) {
      userType = sharedPreferences.getString("overSpeed")!;
    }
    if (sharedPreferences.getString("updatedOn") != null) {
      userType = sharedPreferences.getString("updatedOn")!;
    }
    if (sharedPreferences.getString("distancetravel") != null) {
      userType = sharedPreferences.getString("distancetravel")!;
    }
    if (sharedPreferences.getString("speedLimit") != null) {
      userType = sharedPreferences.getString("speedLimit")!;
    }
    if (sharedPreferences.getString("searchText") != null) {
      userType = sharedPreferences.getString("searchText")!;
    }
    superUser = sharedPreferences.getString("superUser")!;
    //print"superUser----"+superUser.toString());
    vendorName = sharedPreferences.getString("VendorName")!;
    //print"branchid ${branchid}   Vendor id   ${vendorid}");

    ////print""+vendorid.toString()+" "+branchid.toString()+" "+userName+" "+vendorName+" "+branchName+" "+userType);
    //print"" +
        vehicleRegNo.toString() +
        " " +
        imeno.toString() +
        " " +
        latitude.toString() +
        " " +
        longitude.toString() +
        " " +
        address.toString() +
        " " +
        transDate.toString() +
        " " +
        transTime.toString() +
        " " +
        speed.toString() +
        " " +
        overSpeed.toString() +
        " " +
        updatedOn.toString() +
        " " +
        distancetravel.toString() +
        " " +
        speedLimit.toString() +
        " " +
        searchText);
*/

    /*if (token != "" ||
        vehicleRegNo != 0 ||
        imeno != 0 ||
        transDate != "" ||
        overSpeed != "") {*/
      // _getOverSpeedCreatedetail();
      getCompanylist();
    //}
  }
  Future<String> getCompanylist() async {
    // String url = Constant.getLiveTrackingCompanyUrl;
    String url1  ="https://vtsapitesting.m-techinnovations.com:444/api/VehicleWiseTravelHistoryReport/FillVendor";
    //printurl1);
 /*   final response = await http.get(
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



    //print"--------------"+responseBody.toString());
    // vendorList=vendorResponseFromJson(response.body);
    if(superUser=="Y") {
      vendorList = vendorResponseFromJson(responseBody).data!;
      //print"vendorelist"+vendorList.first.vendorName.toString());
      //print"ifff---");
      //print"vendorList.length---"+vendorList.length.toString());

      isInsideOneCompany=false;
    }
    else{
      //print"vendorList.vendorid ---"+vendorid.toString());
      //print"vendorList.vendorName ---"+vendorName.toString());

      VendorDatum v=new VendorDatum(vendorId: vendorid,vendorName: vendorName);
      vendorList.add(v);
      isInsideOneCompany=true;
      //vendorename.addAll(vendorList.first.vendorName as Iterable);
      //vendoreId.addAll(vendorList.first.vendorId);
      //print"vendorList.length---"+vendorList.length.toString());
      //print"vendorList.length---"+vendorList.first.vendorName.toString());

      //print"Else---");
    }
    return "Success";
    branchList.clear();
  }
  Future<String> getBranchList(int vendoreSr) async {
    setState(() {
        _isLoading = true;
    });
    String url =
        Constant.getLiveTrackingBranchUrl + "" + vendoreSr.toString();

    //printurl);
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );

    var resBody = json.decode(response.body);

    //printresponse.body);
    if (response.statusCode == 404) {
      setState(() {
          _isLoading = false;
      });
      //print"Succeed value : ${resBody["succeeded"].toString()}");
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
      branchList = branchResponseFromJson(response.body).data!;
      //print"branch list lenght"+branchList.length.toString());
      if(superUser=="Y")
      {
        //print"ifffff");
        isBranchListOneItem=false;

      }
      else{
        //print"ELSE_______________");

        isBranchListOneItem=true;

      }    }

    return "Success";
  }
  _vehicleMaster() {
    return LoadingOverlay(
      isLoading: _isLoading,
      opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: MyColors.appDefaultColorCode,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context, state) {
          if (state is DateAndTimeWiseDriverCodeLoadingState) {
            _isLoading=true;
            const Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is DateAndTimeWiseDriverCodeLoadedState) {
            if (state.dmfdriverCoderesponse.data != null) {
              //print"overspeed vehicle filter data is Loaded state");
              setState(() {
                _isLoading=false;
                osvfdata!.clear();
                osvfdata!.addAll(state.dmfdriverCoderesponse.data!);
              });
              // overspeedfilter!.addAll(state.overspeedFilter.data!);

            }
            if(state.dmfdriverCoderesponse.succeeded==false){
              setState(() {
                _isLoading=false;
              });

              Fluttertoast.showToast(
                msg: "Vehicles Not Found",
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );
            }
          } else if (state is DateAndTimeWiseDriverCodeErorrState) {
            //print"Something went Wrong  data VehicleVSrNoErorrState");
            Fluttertoast.showToast(
              msg: state.msg,
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
            );
          }
          //timewisetravelhistory
          if(state is TimeWiseTravelhistoryLoadingState){
            //print"TimeWiseTravelhistoryLoadingState");
            setState(() {
              _isLoading = true;
            });
          }
          else if(state is TimeWiseTravelhistoryLoadedState){

            if(state.timewisetravelhistoryResponse.data==null){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found...",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if(state.timewisetravelhistoryResponse.data!= null) {
              //print"data Export---" + dataexport.toString());
              if (dataexport == true) {
                _isLoading = false;
                hdata!.clear();
                //print"historydata lenght" + hdata!.length.toString());
                hdata!.addAll(state.timewisetravelhistoryResponse.data!.first
                    .datewiseTravelHistoryData!);
                //print"historydata lenght" + hdata!.length.toString());
                shareDeviceData(hdata!, filterData!,
                    applyclicked, searchData!, fsearchData!,isSearch);
                Navigator.of(context)
                    .popUntil((route) => route.isCurrent);
                dataexport = false;
                searchexport = false;
                filterexport = false;
                filtersearchexport = false;
                setState(() {
                  _isLoading = false;

                });

              }
              else {
                //print"else****");
                setState(() {
                  _isLoading = false;
                  historydata!.addAll(
                      state.timewisetravelhistoryResponse.data!.first
                          .datewiseTravelHistoryData!);
                 /* //print"historydata.." +
                      state.timewisetravelhistoryResponse.data!.first
                          .datewiseTravelHistoryData!.length.toString());*/
                  //print"historydata" + historydata!.length.toString());
                  datatotalpage =
                      state.timewisetravelhistoryResponse.totalPages.toString();
                  //print"datatotalpage" + datatotalpage);
                  datatotalrecords =
                  state.timewisetravelhistoryResponse.totalRecords!;
                  foo = 1;
                  datapageNumber++;
                });
              }
            }else
            if(state.timewisetravelhistoryResponse.succeeded== false)
            {
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "Record not found for given input",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });


            }

            //print"TimeWiseTravelhistoryLoadedState");
            // //print" dataaaaaaaaaaa"+state.timewisetravelhistoryResponse.data!.first.datewiseTravelHistoryData!.length.toString());









          }else
          if(state is TimewisetravelhistoryErrorState){
            //print"TimewisetravelhistoryErrorState");
            setState(() {
              _isLoading =false;
            });
          }

          if (state is DateAndTimeWiseTravelLoadingState) {
            //print"Entering in Date And Time Wise loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is DateAndTimeWiseTravelLoadedState) {
            //print"Entering in Date And Time Wise loaded state");

            if (state.dateandtimewisetravelResponse.data != null) {
              setState(() {
                _isLoading = false;
              });
              //print"Data-------"+state.dateandtimewisetravelResponse.data!.length.toString());
              int length=state.dateandtimewisetravelResponse.data!.length;
              for(int i=0;i<length;i++)
              {
                //print"i----"+i.toString());
                data!.add(state.dateandtimewisetravelResponse.data!.elementAt(i));
                //print"data entered..."+data!.length.toString());
              }
              shareDeviceData(historydata!, filterData!,
                  applyclicked, searchData!, fsearchData!,isSearch);
              Navigator.of(context)
                  .popUntil((route) => route.isCurrent);

            }


          } else if (state is DateAndTimeWiseTravelErrorState) {
            //print"Entering in Date And Time Wise error state");
            setState(() {
              _isLoading = false;
            });
          }
          if (state is DateAndTimeWiseFilterLoadingState) {
            //print"Entering in Date And Time Wise Filter  loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is DateAndTimeWiseFilterLoadedState) {
            //print"Entering in Date And Time Wise Filter  loaded state");

            /* if(applyclicked==true&&filterexport==true){
              _isLoading=false;
              filterData!.clear();
              filterData!.addAll(state.dateandtimewisefilterResponse.data!);

              shareDeviceData(historydata!, filterData!,
                  applyclicked, searchData!, isSearch);
              Navigator.of(context)
                  .popUntil((route) => route.isCurrent);
              dataexport=false;
              searchexport=false;
              filterexport=false;
              filtersearchexport=false;
            }*/
            if (state.dateandtimewisefilterResponse.data != null) {
              if(applyclicked==true&&filterexport==true){
                _isLoading=false;
                fData!.clear();
                fData!.addAll(state.dateandtimewisefilterResponse.data!);

                shareDeviceData(historydata!, fData!,
                    applyclicked, searchData!,fsearchData!, isSearch);
                Navigator.of(context)
                    .popUntil((route) => route.isCurrent);
                dataexport=false;
                searchexport=false;
                filterexport=false;
                filtersearchexport=false;
                setState(() {
                  _isLoading=false;
                });
              }else{
                setState(() {
                  _isLoading = false;
                  filtertotalrecords = state.dateandtimewisefilterResponse.totalRecords!;
                  filterData!.addAll(state.dateandtimewisefilterResponse.data!);
                  //print"filtertotalrecords"+filtertotalrecords.toString() );
                  foo=3;
                  filterpageNumber++;
                });
              }


            }else
            if(state.dateandtimewisefilterResponse.succeeded==false) {
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: "Records not found for given input...");
              });
            }
          } else if (state is DateAndTimeWiseFilterErrorState) {
            //print"Entering in Date And Time Wise Filter error state");
            setState(() {
              _isLoading = false;
            });
          }
          //! Search Data a nd Time Wise
          if (state is DateAndTimeWiseSearchLoadingState) {
            //print"Entering in Date And Time Wise search loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is DateAndTimeWiseSearchLoadedState) {
            //print"Entering in Date And Time Wise search loading state");
            int totalpagenumber=0;


            if (state.dateandtimewisesearchResponse.data!= null) {
              if(isSearch==true&&searchexport==true){
                _isLoading=false;
                sData!.clear();
                sData!.addAll(state.dateandtimewisesearchResponse.data!);
                shareDeviceData(historydata!, filterData!,
                    applyclicked, sData!,fsearchData!, isSearch);
                Navigator.of(context)
                    .popUntil((route) => route.isCurrent);
                dataexport=false;
                searchexport=false;
                filterexport=false;
                filtersearchexport=false;
                setState(() {
                  _isLoading=false;
                });

              }else{
                setState(() {
                  _isLoading = false;
                  //print"state.dateandtimewisesearchResponse.data!--"+state.dateandtimewisesearchResponse.data!.length.toString());
                  if(state.dateandtimewisesearchResponse.data!.length>0){
                    searchData!.addAll(state.dateandtimewisesearchResponse.data!);
                    //print"searchData .."+searchData!.length.toString());
                    searchtotalrecords=state.dateandtimewisesearchResponse.totalRecords!;
                    totalpagenumber=state.dateandtimewisesearchResponse.totalPages!;
                    //print" searchtotalrecords"+ searchtotalrecords.toString());
                    //print"search loaded state..");
                    foo=2;
                    searchpageNumber++;

                  }
                  else{
                    //print"listis nullll");
                    Fluttertoast.showToast(msg: "Records not found for given input...");

                  }

                });
              }


            }



            if(state.dateandtimewisesearchResponse.succeeded==false){
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: "Record not found for given input..",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }

          } else if (state is DateAndTimeWiseSearchErrorState) {
            //print"Entering in Date And Time Wise search loading state");
            setState(() {
              _isLoading = false;
            });
          }
          if (state is DateAndTimeWiseDFilterSearchLoadingState) {
            //print"Entering in Date And Time Wise Filter search loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is DateAndTimeWiseDFilterSearchLoadedState) {
            //print"Entering in Date And Time Wise filter search loaded state");

            if(state.dateandtimewisetravelResponse.data==null){
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: "No more records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }

            if (state.dateandtimewisetravelResponse.data != null) {

              //print".....");
              //print"applyclicked"+applyclicked.toString());
              //print"isSearch"+isSearch.toString());
              //print"filtersearchexport"+filtersearchexport.toString());
              if(applyclicked==true&&isSearch==true&&filtersearchexport==true){
                //print"if bloc called");
                setState(() {
                  _isLoading=false;
                  fsearchData!.clear();
                  fsearchData!.addAll(state.dateandtimewisetravelResponse.data!);
                  //print"fsearchData"+fsearchData!.length.toString());
                  shareDeviceData(historydata!, filterData!,
                      applyclicked, searchData!,fsearchData!, isSearch);
                  Navigator.of(context)
                      .popUntil((route) => route.isCurrent);
                  dataexport=false;
                  searchexport=false;
                  filterexport=false;
                  filtersearchexport=false;
                });

                setState(() {
                  _isLoading=false;
                });
              }else{
                setState(() {
                  _isLoading = false;
                  filtersearchtotalrecords = state.dateandtimewisetravelResponse.totalRecords!;
                  filtersearchData!.addAll(state.dateandtimewisetravelResponse.data!);
                  //print"filtersearch..."+filtersearchData!.length.toString());
                  foo=4;
                  filtersearchpagenumber++;
                });
              }




            }
          } else if (state is DateAndTimeWiseDFilterSearchErrorState) {
            //print"Entering in Date And Time Wise filter search error state");
            setState(() {
              _isLoading = false;
            });
          }
        },
        child: isfilter
            ? SingleChildScrollView(
          // controller: notificationController,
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
                              left: 8.0,
                              right: 8.0,
                              bottom: 8.0,
                              top: 16.0),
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

                                        if(isInsideOneCompany==false) {
                                          toTimeInput.text = "";
                                          todateInput.text = "";
                                          fromTimeInput.text = "";
                                          fromdateInput.text = "";
                                          vwdvehiclenolisttiletext = "";
                                          osvfbranchlist="-Select-";
                                          osvfvendorelist="-Select-";

                                          getData();
                                          getdataDT();
                                          getdata();
                                          currentdatetime();
                                        }else
                                        {
                                          toTimeInput.text = "";
                                          todateInput.text = "";
                                          fromTimeInput.text = "";
                                          fromdateInput.text = "";
                                          vwdvehiclenolisttiletext = "";
                                          osvfbranchlist=branchnamee;
                                          osvfvendorelist=vendorName;

                                        }

                                       // getVendorelist();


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
                                      borderRadius:
                                      BorderRadius.circular(50.0),
                                      color: /*isapplybtnvisible ?*/ Colors
                                          .blue, /*: MyColors.blueColorCode.withOpacity(0.5)*/
                                    ),
                                    child: TextButton(
                                        child: const Text("Apply",
                                            style: TextStyle(
                                                color: Colors.white)),
                                        onPressed: () {
                                          filterData!.clear();
                                          searchController.text = "";
                                          if (toDateController != null &&
                                              fromDateController != null &&
                                              toTimeController != null &&
                                              fromTimeController != null &&
                                              vwdvehiclenolisttiletext != "" &&
                                              fromTimeInput
                                                  .text.isNotEmpty &&
                                              toTimeInput.text.isNotEmpty&&
                                              vendoreSr!=null&&
                                              brancfSr!=null) {
                                            Validation();
                                          } else {
                                            Fluttertoast.showToast(
                                              msg:
                                              "Enter required fields..!",
                                              toastLength:
                                              Toast.LENGTH_SHORT,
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
                                    padding:
                                    const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: const [
                                        Text(
                                          "Vendor Name",
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w500),
                                        ),
                                        Padding(
                                          padding:
                                          EdgeInsets.only(left: 3.0),
                                          child: Text("*",
                                              style: TextStyle(
                                                  fontSize: 18,
                                                  color: MyColors
                                                      .redColorCode)),
                                        )
                                      ],
                                    ),
                                  )),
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
                                              //print"VendorName---"+vendorName.toString());
                                              //print"selectedVendorid---"+vendoreSr.toString());
                                              branchList.clear();
                                              osvfbranchlist="-Select-";
                                              vwdvehiclenolisttiletext="-Select-";
                                              osvfdata!.clear();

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
                                    padding:
                                    const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: const [
                                        Text(
                                          "Branch Name",
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w500),
                                        ),
                                        Padding(
                                          padding:
                                          EdgeInsets.only(left: 3.0),
                                          child: Text("*",
                                              style: TextStyle(
                                                  fontSize: 18,
                                                  color: MyColors
                                                      .redColorCode)),
                                        )
                                      ],
                                    ),
                                  )),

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
                                  //print"osvfvendorelist name"+osvfvendorelist);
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
                                        //print"osvfvendorelist name"+osvfvendorelist);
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
                                          // //printarticle.vehicleRegNo);

                                          setState(() {
                                            isbranchsf = false;
                                            osvfbranchlist =
                                                branchList![index].branchName
                                                    .toString();
                                            brancfSr=
                                                branchList[index].branchId;
                                            // brancfSr = branchId[index].toString();
                                            //print" brancfSr "+brancfSr.toString());
                                            //print"branchosvfvehnolisttiletext"+osvfbranchlist);
                                            osvfdata!.clear();
                                            //print"vendoreSr"+vendoreSr.toString());
                                            //print"brancfSr"+brancfSr.toString());
                                            vwdvehiclenolisttiletext="-Select-";
                                            isfilter
                                                ? _mainBloc.add(DateAndTimeWiseDriverCode(
                                                token: token, vendorId: vendoreSr, branchId: brancfSr))
                                            //  _mainBloc.add(VehicleVSrNoEvent(
                                            //     token: token, vendorId: 1, branchId: 1))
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
                                    padding:
                                    const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: const [
                                        Text(
                                          "Vehicle Number",
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w500),
                                        ),
                                        Padding(
                                          padding:
                                          EdgeInsets.only(left: 3.0),
                                          child: Text("*",
                                              style: TextStyle(
                                                  fontSize: 18,
                                                  color: MyColors
                                                      .redColorCode)),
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
                                        }else if(osvfdata!.isEmpty){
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
                                  itemCount: osvfdata!.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    var article = osvfdata![index];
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
                                          //printarticle.imeiNo);
                                          isvwd = false;
                                          setState(() {
                                            vwdvehiclenolisttiletext =
                                                article.vehicleRegNo
                                                    .toString();
                                            vwdvehicleno =
                                            article.vehicleRegNo ==
                                                "ALL"
                                                ? "ALL"
                                                : article.imeino
                                                .toString();
                                            //osvfvendorelist="-Select";
                                            // osvfbranchlist="-Select";
                                            //print"This is vehicleregno - " +
                                            //    vwdvehiclenolisttiletext);
                                            //print"This is imeino - " +
                                              //  vwdvehicleno);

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
                              Container(
                                  height: 310,
                                  width: MediaQuery.of(context).size.width -
                                      20,
                                  child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                          mainAxisAlignment:
                                          MainAxisAlignment.start,
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding:
                                              const EdgeInsets.only(
                                                  top: 2.0, bottom: 10),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    "From Date/Time",
                                                    style: TextStyle(
                                                        fontSize: 20,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500),
                                                  ),
                                                  Padding(
                                                    padding:
                                                    EdgeInsets.only(
                                                        left: 3.0),
                                                    child: Text("*",
                                                        style: TextStyle(
                                                            fontSize: 18,
                                                            color: MyColors
                                                                .redColorCode)),
                                                  )
                                                ],
                                              ),
                                            ),
                                            Row(
                                              // ignore: prefer_const_literals_to_create_immutables
                                              children: [
                                                Expanded(
                                                  flex: 3,
                                                  child:
                                                  TextField(
                                                    // onChanged: (value) {
                                                    //   fromDateController = value;
                                                    // },
                                                    onTap: () async {
                                                      DateTime? pickedDate =
                                                      await showDatePicker(
                                                          context:
                                                          context,
                                                          initialDate:
                                                          DateTime
                                                              .now(),
                                                          firstDate:
                                                          DateTime(
                                                              1950),
                                                          lastDate:
                                                          DateTime(
                                                              2100));

                                                      if (pickedDate !=
                                                          null) {
                                                        //printpickedDate);
                                                        selectedDate=pickedDate;
                                                        String

                                                        formattedDate =
                                                        DateFormat(
                                                            'dd-MMM-yyyy',
                                                            'en_US')
                                                            .format(
                                                            pickedDate);
                                                        formattedDate = formattedDate
                                                            .replaceRange(
                                                            3,
                                                            6,
                                                            formattedDate
                                                                .substring(
                                                                3,
                                                                6)
                                                                .toLowerCase());
                                                        //print
                                                            //"FormatDate is Set-----------");
                                                        //print
                                                         //   formattedDate);
                                                        fromDateController =
                                                            formattedDate;
                                                        setState(() {
                                                          fromdateInput
                                                              .text =
                                                              fromDateController;
                                                        });
                                                      } else {}
                                                    },
                                                    controller:
                                                    fromdateInput,
                                                    enabled: true,
                                                    readOnly: true,
                                                    decoration:
                                                    InputDecoration(
                                                      filled: true,
                                                      fillColor: MyColors
                                                          .whiteColorCode,
                                                      focusedBorder:
                                                      OutlineInputBorder(
                                                        borderRadius:
                                                        BorderRadius
                                                            .all(Radius
                                                            .circular(
                                                            4)),
                                                        borderSide: BorderSide(
                                                            width: 1,
                                                            color: MyColors
                                                                .buttonColorCode),
                                                      ),
                                                      disabledBorder:
                                                      OutlineInputBorder(
                                                        borderRadius:
                                                        BorderRadius
                                                            .all(Radius
                                                            .circular(
                                                            4)),
                                                        borderSide:
                                                        BorderSide(
                                                            width: 1,
                                                            color: Colors
                                                                .orange),
                                                      ),
                                                      enabledBorder:
                                                      OutlineInputBorder(
                                                        borderRadius:
                                                        BorderRadius
                                                            .all(Radius
                                                            .circular(
                                                            4)),
                                                        borderSide: BorderSide(
                                                            width: 1,
                                                            color: MyColors
                                                                .textColorCode),
                                                      ),
                                                      border:
                                                      OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(
                                                                  4)),
                                                          borderSide:
                                                          BorderSide(
                                                            width: 1,
                                                          )),
                                                      errorBorder: OutlineInputBorder(
                                                          borderRadius: BorderRadius
                                                              .all(Radius
                                                              .circular(
                                                              4)),
                                                          borderSide: BorderSide(
                                                              width: 1,
                                                              color: MyColors
                                                                  .textBoxBorderColorCode)),
                                                      focusedErrorBorder: OutlineInputBorder(
                                                          borderRadius: BorderRadius
                                                              .all(Radius
                                                              .circular(
                                                              4)),
                                                          borderSide: BorderSide(
                                                              width: 2,
                                                              color: MyColors
                                                                  .buttonColorCode)),
                                                      hintText: actualDate,
                                                      suffixIcon: Icon(
                                                        Icons
                                                            .calendar_today_outlined,
                                                        size: 24,
                                                        color: MyColors
                                                            .dateIconColorCode,
                                                      ),
                                                      hintStyle: TextStyle(
                                                          fontSize: 15,
                                                          color: MyColors
                                                              .blackColorCode),
                                                      errorText: "",
                                                    ),
                                                    // controller: _passwordController,
                                                    // onChanged: _authenticationFormBloc.onPasswordChanged,
                                                    obscureText: false,
                                                  ),
                                                ),
                                                // ignore: prefer_const_constructors
                                                Expanded(
                                                  flex: 2,
                                                  child: Padding(
                                                    padding:
                                                    const EdgeInsets
                                                        .only(
                                                        left: 4.0),
                                                    child:
                                                    TextField(
                                                      // onChanged: (value) {
                                                      //   fromTimeController = value;
                                                      // },
                                                      onTap: () async {
                                                        final DateFormat
                                                        formatter =
                                                        DateFormat(
                                                            'H:mm',
                                                            Localizations.localeOf(
                                                                context)
                                                                .toLanguageTag());
                                                        final TimeOfDay? picked =
                                                        await showTimePicker(
                                                            context:
                                                            context,
                                                            initialTime:
                                                            TimeOfDay
                                                                .now());
                                                        builder:
                                                            (BuildContext
                                                        context,
                                                            Widget? child) {
                                                          return MediaQuery(
                                                              data: MediaQuery.of(
                                                                  context)
                                                                  .copyWith(
                                                                  alwaysUse24HourFormat:
                                                                  true),
                                                              child:
                                                              child!);
                                                        };
                                                        if (picked !=
                                                            null) {
                                                          final String
                                                          fromTime =
                                                          formatter.format(
                                                              DateTime(
                                                                  0,
                                                                  1,
                                                                  1,
                                                                  picked
                                                                      .hour,
                                                                  picked
                                                                      .minute));
                                                          fromTimeController =
                                                              fromTime;
                                                          setState(() {
                                                            fromTimeInput
                                                                .text =
                                                                fromTimeController;
                                                          });
                                                        }
                                                      },
                                                      readOnly: true,
                                                      enabled:
                                                      true, // to trigger disabledBorder
                                                      decoration:
                                                      const InputDecoration(
                                                        filled: true,
                                                        fillColor: MyColors
                                                            .whiteColorCode,
                                                        focusedBorder:
                                                        OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius
                                                              .all(Radius
                                                              .circular(
                                                              4)),
                                                          borderSide: BorderSide(
                                                              width: 1,
                                                              color: MyColors
                                                                  .buttonColorCode),
                                                        ),
                                                        disabledBorder:
                                                        OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius
                                                              .all(Radius
                                                              .circular(
                                                              4)),
                                                          borderSide: BorderSide(
                                                              width: 1,
                                                              color: Colors
                                                                  .orange),
                                                        ),
                                                        enabledBorder:
                                                        OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius
                                                              .all(Radius
                                                              .circular(
                                                              4)),
                                                          borderSide: BorderSide(
                                                              width: 1,
                                                              color: MyColors
                                                                  .textColorCode),
                                                        ),
                                                        border:
                                                        OutlineInputBorder(
                                                            borderRadius:
                                                            BorderRadius.all(Radius.circular(
                                                                4)),
                                                            borderSide:
                                                            BorderSide(
                                                              width: 1,
                                                            )),
                                                        errorBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius
                                                                .all(Radius
                                                                .circular(
                                                                4)),
                                                            borderSide: BorderSide(
                                                                width: 1,
                                                                color: MyColors
                                                                    .textBoxBorderColorCode)),
                                                        focusedErrorBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius
                                                                .all(Radius
                                                                .circular(
                                                                4)),
                                                            borderSide: BorderSide(
                                                                width: 2,
                                                                color: MyColors
                                                                    .buttonColorCode)),
                                                        hintText:
                                                        "hh:mm:AM",
                                                        suffixIcon: Icon(
                                                          Icons
                                                              .watch_later_outlined,
                                                          size: 24,
                                                          color: MyColors
                                                              .dateIconColorCode,
                                                        ),
                                                        hintStyle: TextStyle(
                                                            fontSize: 18,
                                                            color: MyColors
                                                                .searchTextColorCode),
                                                        errorText: "",
                                                      ),
                                                      controller:
                                                      fromTimeInput,
                                                      // controller: _passwordController,
                                                      // onChanged: _authenticationFormBloc.onPasswordChanged,
                                                      obscureText: false,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Padding(
                                              padding: EdgeInsets.only(
                                                  top: 2.0, bottom: 10),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    "To Date/Time",
                                                    style: TextStyle(
                                                        fontSize: 20,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500),
                                                  ),
                                                  Padding(
                                                    padding:
                                                    EdgeInsets.only(
                                                        left: 3.0),
                                                    child: Text("*",
                                                        style: TextStyle(
                                                            fontSize: 18,
                                                            color: MyColors
                                                                .redColorCode)),
                                                  )
                                                ],
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  flex: 3,
                                                  child: TextField(
                                                    // onChanged: (value) {
                                                    //   toDateController = value;
                                                    // },
                                                    onTap: () async {
                                                      DateTime? pickedDate =
                                                      await showDatePicker(
                                                          context:
                                                          context,
                                                          initialDate:
                                                          DateTime
                                                              .now(),
                                                          firstDate:
                                                          DateTime(
                                                              1950),
                                                          lastDate:
                                                          DateTime(
                                                              2100));

                                                      if (pickedDate !=
                                                          null) {
                                                        //printpickedDate);
                                                        selectedToDate=pickedDate;
                                                        String toDate = DateFormat(
                                                            'dd-MMM-yyyy',
                                                            'en_US')
                                                            .format(
                                                            pickedDate);
                                                        toDate = toDate
                                                            .replaceRange(
                                                            3,
                                                            6,
                                                            toDate
                                                                .substring(
                                                                3,
                                                                6)
                                                                .toLowerCase());
                                                        //print
                                                     //       "toDate is Set-----------");
                                                        toDateController =
                                                            toDate;
                                                        setState(() {
                                                          todateInput.text =
                                                              toDateController;
                                                        });
                                                      } else {}
                                                    },
                                                    enabled: true,
                                                    readOnly: true,
                                                    controller:
                                                    todateInput, // to trigger disabledBorder
                                                    decoration:
                                                    InputDecoration(
                                                      filled: true,
                                                      fillColor: MyColors
                                                          .whiteColorCode,
                                                      focusedBorder:
                                                      OutlineInputBorder(
                                                        borderRadius:
                                                        BorderRadius
                                                            .all(Radius
                                                            .circular(
                                                            4)),
                                                        borderSide: BorderSide(
                                                            width: 1,
                                                            color: MyColors
                                                                .buttonColorCode),
                                                      ),
                                                      disabledBorder:
                                                      OutlineInputBorder(
                                                        borderRadius:
                                                        BorderRadius
                                                            .all(Radius
                                                            .circular(
                                                            4)),
                                                        borderSide:
                                                        BorderSide(
                                                            width: 1,
                                                            color: Colors
                                                                .orange),
                                                      ),
                                                      enabledBorder:
                                                      OutlineInputBorder(
                                                        borderRadius:
                                                        BorderRadius
                                                            .all(Radius
                                                            .circular(
                                                            4)),
                                                        borderSide: BorderSide(
                                                            width: 1,
                                                            color: MyColors
                                                                .textColorCode),
                                                      ),
                                                      border:
                                                      OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(
                                                                  4)),
                                                          borderSide:
                                                          BorderSide(
                                                            width: 1,
                                                          )),
                                                      errorBorder: OutlineInputBorder(
                                                          borderRadius: BorderRadius
                                                              .all(Radius
                                                              .circular(
                                                              4)),
                                                          borderSide: BorderSide(
                                                              width: 1,
                                                              color: MyColors
                                                                  .textBoxBorderColorCode)),
                                                      focusedErrorBorder: OutlineInputBorder(
                                                          borderRadius: BorderRadius
                                                              .all(Radius
                                                              .circular(
                                                              4)),
                                                          borderSide: BorderSide(
                                                              width: 2,
                                                              color: MyColors
                                                                  .buttonColorCode)),
                                                      hintText: actualDate,
                                                      suffixIcon: Icon(
                                                        Icons
                                                            .calendar_today_outlined,
                                                        size: 24,
                                                        color: MyColors
                                                            .dateIconColorCode,
                                                      ),
                                                      hintStyle: TextStyle(
                                                          fontSize: 15,
                                                          color: MyColors
                                                              .blackColorCode),
                                                      errorText: "",
                                                    ),
                                                    // controller: _passwordController,
                                                    // onChanged: _authenticationFormBloc.onPasswordChanged,
                                                    obscureText: false,
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Padding(
                                                    padding:
                                                    const EdgeInsets
                                                        .only(
                                                        left: 4.0),
                                                    child: TextField(
                                                      onTap: () async {
                                                        final DateFormat
                                                        formatter =
                                                        DateFormat(
                                                            'H:mm',
                                                            Localizations.localeOf(
                                                                context)
                                                                .toLanguageTag());
                                                        final TimeOfDay? picked =
                                                        await showTimePicker(
                                                            context:
                                                            context,
                                                            initialTime:
                                                            TimeOfDay
                                                                .now());
                                                        builder:
                                                            (BuildContext
                                                        context,
                                                            Widget? child) {
                                                          return MediaQuery(
                                                              data: MediaQuery.of(
                                                                  context)
                                                                  .copyWith(
                                                                  alwaysUse24HourFormat:
                                                                  true),
                                                              child:
                                                              child!);
                                                        };
                                                        if (picked !=
                                                            null) {
                                                          final String
                                                          toTime =
                                                          formatter.format(
                                                              DateTime(
                                                                  0,
                                                                  1,
                                                                  1,
                                                                  picked
                                                                      .hour,
                                                                  picked
                                                                      .minute));
                                                          toTimeController =
                                                              toTime;
                                                          setState(() {
                                                            toTimeInput
                                                                .text =
                                                                toTimeController;
                                                          });
                                                        }
                                                      },
                                                      readOnly: true,
                                                      enabled:
                                                      true, // to trigger disabledBorder
                                                      decoration:
                                                      const InputDecoration(
                                                        filled: true,
                                                        fillColor: MyColors
                                                            .whiteColorCode,
                                                        focusedBorder:
                                                        OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius
                                                              .all(Radius
                                                              .circular(
                                                              4)),
                                                          borderSide: BorderSide(
                                                              width: 1,
                                                              color: MyColors
                                                                  .buttonColorCode),
                                                        ),
                                                        disabledBorder:
                                                        OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius
                                                              .all(Radius
                                                              .circular(
                                                              4)),
                                                          borderSide: BorderSide(
                                                              width: 1,
                                                              color: Colors
                                                                  .orange),
                                                        ),
                                                        enabledBorder:
                                                        OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius
                                                              .all(Radius
                                                              .circular(
                                                              4)),
                                                          borderSide: BorderSide(
                                                              width: 1,
                                                              color: MyColors
                                                                  .textColorCode),
                                                        ),
                                                        border:
                                                        OutlineInputBorder(
                                                            borderRadius:
                                                            BorderRadius.all(Radius.circular(
                                                                4)),
                                                            borderSide:
                                                            BorderSide(
                                                              width: 1,
                                                            )),
                                                        errorBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius
                                                                .all(Radius
                                                                .circular(
                                                                4)),
                                                            borderSide: BorderSide(
                                                                width: 1,
                                                                color: MyColors
                                                                    .textBoxBorderColorCode)),
                                                        focusedErrorBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius
                                                                .all(Radius
                                                                .circular(
                                                                4)),
                                                            borderSide: BorderSide(
                                                                width: 2,
                                                                color: MyColors
                                                                    .buttonColorCode)),
                                                        hintText:
                                                        "hh:mm:AM",
                                                        suffixIcon: Icon(
                                                          Icons
                                                              .watch_later_outlined,
                                                          size: 24,
                                                          color: MyColors
                                                              .dateIconColorCode,
                                                        ),
                                                        hintStyle: TextStyle(
                                                            fontSize: 18,
                                                            color: MyColors
                                                                .searchTextColorCode),
                                                        errorText: "",
                                                      ),
                                                      controller:
                                                      toTimeInput,
                                                      obscureText: false,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ])))
                            ],
                          ),
                        ),
                      ]),
                )))
            :
        SingleChildScrollView(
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
                      GestureDetector(
                        onTap: () async {
                          // final result = await FilePicker.platform
                          //     .pickFiles(
                          //         type: FileType.custom,
                          //         allowedExtensions: ['pdf']);
                          // FilePicker.platform.pickFiles(allowMultiple: false,allowedExtensions:FileType.custom(), );
                          try {
                            // getallbranch();
                            dataexport=true;
                            searchexport=true;
                            filterexport=true;
                            filtersearchexport=true;
                            //print"filtersearchexport"+filtersearchexport.toString());

                            if(applyclicked==true&&isSearch==true&&filtersearchexport==true){
                              //print"filter search export");
                              _mainBloc.add(DateAndTimeWiseDFilterSearchEvents(
                                token: token,
                                vendorId: vendoreSr,
                                branchid: brancfSr,
                                araino: arai,
                                fromdate: fromDateController,
                                fromTime: fromTimeController,
                                toDate: toDateController,
                                toTime: toTimeController,
                                imeno: vwdvehicleno,
                                searchtext: searchClass.searchStr,
                                pagenumber: 1,
                                pagesize: 50000,
                              ));
                            }
                            else
                            if(applyclicked==true&&filterexport==true){
                              _mainBloc.add(
                                  DateAndTimeWiseFilterEvents(
                                    token: token,
                                    vendorId: vendoreSr,
                                    branchid: brancfSr,
                                    araino: arai,
                                    fromdate: fromDateController,
                                    fromTime: fromTimeController,
                                    toDate: toDateController,
                                    toTime: toTimeController,
                                    vehiclelist: vwdvehicleno,
                                    pagenumber: 1,
                                    pagesize: 50000,
                                  ));
                            }else
                            if(isSearch==true&&searchexport==true){
                              _mainBloc.add(DateAndTimeWiseSearchEvents(
                                token: token,
                                vendorId: vendorid,
                                branchid: branchid,
                                araino: arai,
                                fromdate: fromDateController ?? actualDate,
                                fromTime: fromTimeController ?? fromtime,
                                toDate: toDateController ?? actualDate,
                                toTime: toTimeController ?? totime,
                                searchtxt: searchClass.searchStr,
                                pagenumber: 1,
                                pagesize:50000,
                              ));
                            }
                            /*if(applyclicked==true&&isSearch==true&&filtersearchexport==true){
                                  //print"filter search export");
                                  _mainBloc.add(DateAndTimeWiseDFilterSearchEvents(
                                    token: token,
                                    vendorId: vendorid,
                                    branchid: branchid,
                                    araino: arai,
                                    fromdate: fromDateController,
                                    fromTime: fromTimeController,
                                    toDate: toDateController,
                                    toTime: toTimeController,
                                    imeno: osvfvehno,
                                    searchtext: searchClass.searchStr,
                                    pagenumber: 1,
                                    pagesize: 50000,
                                  ));
                                }*/
                            else{
                              _mainBloc.add(TimeWiseTravelhistoryEvents(
                                  token: token,
                                  vendorId: vendorid,
                                  branchid: branchid,
                                  araino: arai,
                                  fromdate: actualDate,
                                  fromTime: fromtime,
                                  toDate: actualDate,
                                  toTime: totime,
                                  imeno: imeno,
                                  pagenumber: 1,
                                  pagesize: 50000
                              ));

                            }
                            //   List<String>? files = result?.files
                            //       .map((file) => file.path)
                            //       .cast<String>()
                            //       .toList();
                            //   //print"File path------${files}");
                            //    List<String>? files = [
                            //   "/data/user/0/com.vts.gps/cache/file_picker/DTwisereport.pdf"
                            // ];
                            // //print"File path------${files}");
                            //print"exceldata"+data!.length.toString());
                            // shareDeviceData(data!, filterData!,
                            //     applyclicked, searchData!, isSearch);
                            // Navigator.of(context)
                            //     .popUntil((route) => route.isCurrent);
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
                              top: 6.0, left: 15, right: 15, bottom: 6),
                          decoration: BoxDecoration(
                              color: MyColors.analyticActiveColorCode,
                              borderRadius:
                              BorderRadius.all(Radius.circular(20))),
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
                  )),
              Padding(
                padding: const EdgeInsets.only(
                    top: 20.0, left: 15, right: 15, bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SearchBarScreen(
                        searchStrClass: searchClass,
                        controller: searchController,
                        onChanged: onSearchTextChanged),
                    (applyclicked && isSearch)
                        ? BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            filtersearchData!.isEmpty
                                ? ""
                                : filtersearchtotalrecords.toString() +
                                " Filter Search Records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        })
                        :
                    applyclicked
                        ? BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            filterData!.isEmpty
                                ? ""
                                : filtertotalrecords!.toString() +
                                " Filter Records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        })
                        : isSearch
                        ? BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            searchData!.isEmpty
                                ? ""
                                : searchtotalrecords.toString() +
                                " Search Records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        })
                        : BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            //  historydata!.length.toString() +
                            historydata!.isEmpty
                                ? ""
                                : datatotalrecords.toString()+
                                " Total records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        }),
                    Container(
                      margin: EdgeInsets.only(top: 10, bottom: 20),
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                          color: MyColors.bluereportColorCode,
                          borderRadius:
                          BorderRadius.all(Radius.circular(10))),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text("From Date     -     To Date",
                                  style: TextStyle(fontSize: 18)),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                  fromDateController != null
                                      ? fromDateController +"   "+"-"+"   "
                                      : actualDate+"   "+"-"+"   ",
                                  style: TextStyle(fontSize: 18)
                              ),

                              Text(
                                  toDateController != null
                                      ? toDateController
                                      : actualDate,
                                  style: TextStyle(fontSize: 18)),
                            ],
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 0),
                            child: Row(
                              // mainAxisAlignment: MainAxisAlignment.start,
                              // crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.start,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "VehicleRegNo",
                                        style: TextStyle(fontSize: 18),
                                      ),
                                      Text(
                                          vwdvehiclenolisttiletext == null
                                              ? "ALL"
                                              : vwdvehiclenolisttiletext,
                                          style: TextStyle(fontSize: 18)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    (applyclicked && isSearch)
                        ? filtersearchData!.isEmpty
                        ? Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))
                    // : _isLoading
                    // ? Center(
                    // child: Text("Wait data is Loading.."))
                        : Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  physics: const ScrollPhysics(),
                                  controller:
                                  vehicleRecordController,
                                  itemCount: filtersearchData!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    filtersearchData![index];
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
                                                      top:
                                                      15.0,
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
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              sr.toString(),
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .vehicleRegNo.toString(),
                                                                textAlign:
                                                                TextAlign.left,
                                                                style: TextStyle(
                                                                    color: MyColors.text5ColorCode,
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
                                                      top:
                                                      15.0,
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
                                                              "Trans Date",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.transDate.toString() ,
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                                                "Trans Time",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.transTime.toString()
                                                                ,
                                                                textAlign:
                                                                TextAlign.left,
                                                                style: TextStyle(
                                                                    color: MyColors.text5ColorCode,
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
                                                      top:
                                                      15.0,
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
                                                              "Speed",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.speed.toString(),
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                                                "Distance Travel",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .distancetravel.toString(),
                                                                textAlign:
                                                                TextAlign.left,
                                                                style: TextStyle(
                                                                    color: MyColors.text5ColorCode,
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
                                                      top:
                                                      15.0,
                                                      bottom:
                                                      15),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                    children: [
                                                      /* Expanded(
                                                        child:
                                                        Column(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment.start,
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              "Address",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.longitude ?? "-",
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ),
                                                      ),*/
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
                                                                "Address",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .address ?? "-",
                                                                textAlign:
                                                                TextAlign.left,
                                                                style: TextStyle(
                                                                    color: MyColors.text5ColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                            ],
                                                          ))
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
                            }))
                        :
                    applyclicked
                        ? filterData!.isEmpty
                        ? Center(
                        child: Text(
                          " ",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))
                    // : _isLoading
                    // ? Center(
                    // child: Text("Wait data is Loading.."))
                        : Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  physics: const ScrollPhysics(),
                                  controller:
                                  vehicleRecordController,
                                  itemCount: filterData!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    filterData![index];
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
                                                      top:
                                                      15.0,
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
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              sr.toString(),
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .vehicleRegNo!,
                                                                textAlign:
                                                                TextAlign.left,
                                                                style: TextStyle(
                                                                    color: MyColors.text5ColorCode,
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
                                                      top:
                                                      15.0,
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
                                                              "Trans Date",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.transDate!,
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                                                "Trans Time",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.transTime!,
                                                                textAlign:
                                                                TextAlign.left,
                                                                style: TextStyle(
                                                                    color: MyColors.text5ColorCode,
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
                                                      top:
                                                      15.0,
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
                                                              "Speed",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.speed!,
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                                                "Distance Travel",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .distancetravel!,
                                                                textAlign:
                                                                TextAlign.left,
                                                                style: TextStyle(
                                                                    color: MyColors.text5ColorCode,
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
                                                      top:
                                                      15.0,
                                                      bottom:
                                                      15),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                    children: [
                                                      /*   Expanded(
                                                        child:
                                                        Column(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment.start,
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              "Longitude",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.longitude!,
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ),
                                                      ),*/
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
                                                                "Address",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .address!,
                                                                textAlign:
                                                                TextAlign.left,
                                                                style: TextStyle(
                                                                    color: MyColors.text5ColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                            ],
                                                          ))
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
                            }))
                        : isSearch
                        ? searchData!.isEmpty
                        ? Center(
                        child: Text(
                          " ",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))
                    // : _isLoading
                    // ? Center(
                    // child: Text(
                    //     "Wait data is Loading.."))
                        : Padding(
                        padding: const EdgeInsets.only(
                            top: 20.0),
                        child: BlocBuilder<MainBloc,
                            MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  searchData!.length,
                                  itemBuilder:
                                      (context, index) {
                                    var article =
                                    searchData![index];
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
                                            .circular(
                                            10.0),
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
                                          BorderRadius
                                              .all(Radius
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
                                                bottom:
                                                20),
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .only(
                                                      top:
                                                      15.0,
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
                                                              sr.toString(),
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
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.vehicleRegNo!,
                                                                textAlign: TextAlign.left,
                                                                style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                              ),
                                                            ],
                                                          ))
                                                    ],
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .only(
                                                      top:
                                                      15.0,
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
                                                              "Trans Date",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.transDate!,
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
                                                                "Trans Time",
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.transTime!,
                                                                textAlign: TextAlign.left,
                                                                style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                              ),
                                                            ],
                                                          ))
                                                    ],
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .only(
                                                      top:
                                                      15.0,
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
                                                              "Speed",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.speed!,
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
                                                                "Distance Travel",
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.distancetravel!,
                                                                textAlign: TextAlign.left,
                                                                style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                              ),
                                                            ],
                                                          ))
                                                    ],
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .only(
                                                      top:
                                                      15.0,
                                                      bottom:
                                                      15),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                    children: [
                                                      /*  Expanded(
                                                        child:
                                                        Column(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment.start,
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              "Longitude",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.longitude!,
                                                              style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ),
                                                      ),*/
                                                      Expanded(
                                                          child:
                                                          Column(
                                                            mainAxisAlignment:
                                                            MainAxisAlignment.start,
                                                            crossAxisAlignment:
                                                            CrossAxisAlignment.start,
                                                            children: [
                                                              Text(
                                                                "Address",
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.address!,
                                                                textAlign: TextAlign.left,
                                                                style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                              ),
                                                            ],
                                                          ))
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
                            }))
                        : Padding(
                        padding: const EdgeInsets.only(top: 20.0),
                        child: BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller: vehicleRecordController,
                                  itemCount: historydata!.length,
                                  itemBuilder: (context, index) {
                                    var article = historydata![index];
                                    var sr = index + 1;
                                    ////print"hiiii...."+historydata!.length.toString());
                                    return Card(
                                      margin:
                                      EdgeInsets.only(bottom: 15),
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
                                        width: MediaQuery.of(context)
                                            .size
                                            .width,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                          BorderRadius.all(
                                              Radius.circular(
                                                  10)),
                                        ),
                                        child: SingleChildScrollView(
                                          // controller: overSpeedScrollController,
                                          child: Padding(
                                            padding:
                                            const EdgeInsets.only(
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
                                                      bottom: 15),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                    children: [
                                                      Expanded(
                                                        child: Column(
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
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              sr.toString(),
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.text5ColorCode,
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
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .vehicleRegNo!,
                                                                textAlign:
                                                                TextAlign
                                                                    .left,
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .text5ColorCode,
                                                                    fontSize:
                                                                    18),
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
                                                      bottom: 15),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                    children: [
                                                      Expanded(
                                                        child: Column(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                          children: [
                                                            Text(
                                                              "Trans Date",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .transDate!,
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.text5ColorCode,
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
                                                                "Trans Time",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article.transTime!,
                                                                textAlign:
                                                                TextAlign
                                                                    .left,
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .text5ColorCode,
                                                                    fontSize:
                                                                    18),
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
                                                      bottom: 15),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                    children: [
                                                      Expanded(
                                                        child: Column(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                          children: [
                                                            Text(
                                                              "Speed",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .speed!,
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.text5ColorCode,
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
                                                                "Distance Travel",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .distancetravel!,
                                                                textAlign:
                                                                TextAlign
                                                                    .left,
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .text5ColorCode,
                                                                    fontSize:
                                                                    18),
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
                                                      bottom: 15),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                    children: [
                                                      /* Expanded(
                                                        child: Column(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                          children: [
                                                            Text(
                                                              "Longitude",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .longitude!,
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.text5ColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                          ],
                                                        ),
                                                      ),*/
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
                                                                "Address",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .address!,
                                                                textAlign:
                                                                TextAlign
                                                                    .left,
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .text5ColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                            ],
                                                          ))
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
                            }))
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Validation(){
    //print"validation click"+selectedDate.toString());

    if (selectedDate.month!=selectedToDate.month) {
      //print"if block 2..");
      Fluttertoast.showToast(
        msg:
        "Please check Start & End date! Start date and end date Month Will be Same...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else if (fromDateController.compareTo(toDateController) == 1) {
      //print"if block 1..");
      Fluttertoast.showToast(
        msg:
        "Please check Start & End date! Start date should be less than to End date...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else
    if( vwdvehiclenolisttiletext == "-Select-" ){
      Fluttertoast.showToast(
        msg:
        "Please Select the vehicle",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }

    else{
      //print"else api call..");
      _mainBloc.add(
          DateAndTimeWiseFilterEvents(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            araino: arai,
            fromdate: fromDateController,
            fromTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            vehiclelist: vwdvehicleno,
            pagenumber: pageNumber,
            pagesize: 200,
          ));
      setState(() {
        isfilter = false;
        applyclicked = true;
        searchController.text = "";
      });
    }

  }

  String convertDataToCsv(
      List<DatewiseTravelHistoryData>historydata,
      List<DateAndTimewiseFilterData> filterdata,
      bool applyclicked,
      List<DateAndTimeWiseSearchData> searchdata,
      List<DateTimewiseDFSData> filtersearchData,
      bool issearch) {
    List<List<dynamic>> rows = [];
    // Add headers
    (applyclicked&& isSearch)
        ?rows.add(["DateAndTwise Distance Filter Search"])
        :applyclicked
        ? rows.add(["DateAndTwise Distance Filter"])
        : isSearch
        ? rows.add(["DateAndTwise Distance Search"])
        : rows.add(["DateAndTwise Distance Data"]);
    rows.add([
      "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
    ]);
    rows.add([
      'VehicleRegNo'
          'IMEINo',
      'Trans Date'
          'TranseTime',
      'Speed',
      'Distance Travel',
      'Latitude',
      'Longitude',
      'Adress'
    ]);

    // Add data rows
    if(applyclicked && isSearch){
      for (var fitem in filtersearchData) {
        // //print"This is filter lenght");
        //print"Filter search data" + filtersearchData.toString());
        rows.add([
          fitem.vehicleRegNo,
          fitem.imeino,
          fitem.transDate,
          fitem.transTime,
          fitem.speed,
          fitem.distancetravel,
          fitem.latitude,
          fitem.longitude,
          fitem.address,
        ]);
      }
    }else
    if (applyclicked) {
      for (var fitem in filterdata) {
        // //print"This is filter lenght");
        //print"Filter data" + filterdata.toString());
        rows.add([
          fitem.vehicleRegNo,
          fitem.imeino,
          fitem.transDate,
          fitem.transTime,
          fitem.speed,
          fitem.distancetravel,
          fitem.latitude,
          fitem.longitude,
          fitem.address,
        ]);
      }
    } else if (isSearch) {
      for (var item in searchdata) {
        // //print"This is filter lenght");
        //print"Search data" + searchdata.toString());
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime,
          item.speed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address,
        ]);
      }
    } else {
      for (var item in historydata) {
        // //print"This is filter lenght");
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime,
          item.speed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address,
        ]);
      }
    }
    return ListToCsvConverter().convert(rows);
  }

  Future<File> saveCsvFile(
      String csvFilterData, bool applyclicked, bool issearch) async {
    final directory = await getTemporaryDirectory();
    final filePath =
    applyclicked&&issearch
        ? '${directory.path}/filtersearch_dateAndTwiseDistance.csv'
        :issearch
        ? '${directory.path}/search_dateAndTwiseDistance.csv'
        : applyclicked
        ? '${directory.path}/Filter_dateAndTwiseDistance.csv'
        : '${directory.path}/dateAndTwiseDistance.csv';
    final file = File(filePath);
    return file.writeAsString(csvFilterData);
  }

  void shareCsvFile(File csvFilterFile) {
    Share.shareFiles([csvFilterFile.path],
        text: 'Sharing device data CSV file');
  }

  void shareDeviceData(
      List<DatewiseTravelHistoryData>historydata,
      List<DateAndTimewiseFilterData> filterdata,
      bool applyclicked,
      List<DateAndTimeWiseSearchData> searchdata,
      List<DateTimewiseDFSData> filtersearchData,
      bool issearch) async {
    String csvData = convertDataToCsv(
        historydata, filterdata, applyclicked, searchdata,filtersearchData, issearch);
    File csvFile = await saveCsvFile(csvData, applyclicked, issearch);
    //print"This is csv Filter data " + csvData);

    shareCsvFile(csvFile);
  }

  onSearchTextChanged(String? text) async {
    if (text!.isEmpty || text.length < 0) {
      setState(() {
        isSearch = false;
      });
      return;
    } else {
      //print"issearch...");
      if (text.isNotEmpty) {
        setState(() {
          isSearch = true;
          searchClass.searchStr = text;
          filtersearchData!.clear();
          searchData!.clear();
        });
        (applyclicked && isSearch)
            ? _mainBloc.add(DateAndTimeWiseDFilterSearchEvents(
          token: token,
          vendorId: vendoreSr,
          branchid: brancfSr,
          araino: arai,
          fromdate: fromDateController,
          fromTime: fromTimeController,
          toDate: toDateController,
          toTime: toTimeController,
          imeno: vwdvehicleno,
          searchtext: searchClass.searchStr,
          pagenumber: pageNumber,
          pagesize: 200,
        ))
            : isSearch
            ? _mainBloc.add(DateAndTimeWiseSearchEvents(
          token: token,
          vendorId: vendorid,
          branchid: branchid,
          araino: arai,
          fromdate: fromDateController ?? actualDate,
          fromTime: fromTimeController ?? fromtime,
          toDate: toDateController ?? actualDate,
          toTime: toTimeController ?? totime,
          searchtxt: searchClass.searchStr,
          pagenumber: pageNumber,
          pagesize: 200,
        ))
            : Text("Something went wrong in filter search");
      }
    }
  }
}

class PdfInvoiceApi {
  static Future<File> generate(
      List<DateAndTimewiseData> pdflist,
      List<DateAndTimewiseFilterData> filterpdflist,
      bool iscllicked,
      List<DateAndTimeWiseSearchData> searchpdf,
      bool issearch,
      var fromDateController,
      var toDateController) async {
    final pdf = pw.Document();
    double fontsize = 8.0;

    DateTime current_date = DateTime.now();
    pdf.addPage(pw.MultiPage(
      maxPages: 3200,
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
      build: (pw.Context context) {
        return <pw.Widget>[
          pw.Center(
              child: pw.Text("DATE AND TIME WISE DISTANCE TRAVEL",
                  style: pw.TextStyle(
                      fontSize: 20.0, fontWeight: pw.FontWeight.bold))),
          // "Date :- ${fromDateController != null ? fromDateController : "01-sep-2022"} - ${toDateController != null ? toDateController : "30-sep-2022"}"
          pw.Center(
              child: pw.Text(
                  "Date :- ${fromDateController != null ? fromDateController : "01-sep-2022"} - ${toDateController != null ? toDateController : "30-sep-2022"}",
                  style: pw.TextStyle(fontSize: 18.0))),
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
                          "IMEI NO",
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
                          "Trans Time",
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
                          "Speed",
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
                          "Distance Travel",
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
                          "lattitude",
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
                          "longitude",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  // pw.Padding(
                  //     padding: pw.EdgeInsets.only(
                  //         top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
                  //     child: pw.SizedBox(
                  //       width: 50,
                  //       child: pw.Text(
                  //         "Address",
                  //         style: pw.TextStyle(
                  //             fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                  //       ),
                  //     )),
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
                //print"sr no---"+sr.toString());
                return pw.Table(
                    border:
                    pw.TableBorder.all(color: PdfColors.black, width: 0.8),
                    children: [
                      pw.TableRow(children: [
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(sr.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                iscllicked
                                    ? filterpdflist[index].imeino.toString()
                                    : issearch
                                    ? searchpdf[index].imeino.toString()
                                    : pdflist[index].imeino.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                iscllicked
                                    ? filterpdflist[index].transTime.toString()
                                    : issearch
                                    ? searchpdf[index].transTime.toString()
                                    : pdflist[index].transTime.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                iscllicked
                                    ? filterpdflist[index].speed.toString()
                                    : issearch
                                    ? searchpdf[index].speed.toString()
                                    : pdflist[index].speed.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                iscllicked
                                    ? filterpdflist[index]
                                    .distancetravel
                                    .toString()
                                    : issearch
                                    ? searchpdf[index]
                                    .distancetravel
                                    .toString()
                                    : pdflist[index]
                                    .distancetravel
                                    .toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                iscllicked
                                    ? filterpdflist[index].latitude.toString()
                                    : issearch
                                    ? searchpdf[index].latitude.toString()
                                    : pdflist[index].latitude.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                iscllicked
                                    ? filterpdflist[index].longitude.toString()
                                    : issearch
                                    ? searchpdf[index].longitude.toString()
                                    : pdflist[index].longitude.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        // pw.Padding(
                        //   padding: pw.EdgeInsets.only(
                        //       left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                        //   child: pw.SizedBox(
                        //     width: 20,
                        //     child: pw.Text(article.address.toString(),
                        //         style: pw.TextStyle(fontSize: fontsize)),
                        //   ),
                        // ),
                      ])
                    ]);
              },
              itemCount: iscllicked
                  ? filterpdflist.length
                  : issearch
                  ? searchpdf.length
                  : pdflist.length),
          // ),
          // pw.SizedBox(height: 15),
          // pw.Row(
          //   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          //   children: [
          //     pw.Text(
          //       "Printed by : Techno",
          //       textAlign: pw.TextAlign.left,
          //       style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          //     ),
          //     pw.Text(
          //       "Page : 1/1",
          //       textDirection: pw.TextDirection.ltr,
          //       textAlign: pw.TextAlign.left,
          //       style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          //     ),
          //   ],
          // ),
          //  pw.SizedBox(height: 5),
          // pw.Row(
          //   children: [
          //     pw.Text(
          //       "Printed on : " + current_date.toString(),
          //       textAlign: pw.TextAlign.left,
          //       style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          //     )
          //   ],
          // )
        ];
      },
    ));

    return PdfApi.saveDocument(
        name: iscllicked
            ? 'DTwisefilterreport.pdf'
            : issearch
            ? 'DTwisesearchreport.pdf'
            : 'DTwisereport.pdf',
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
