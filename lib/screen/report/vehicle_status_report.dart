import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/alert_notification/fill_alert_notification_vehicle_response.dart';
import 'package:flutter_vts/screen/HttpClientManager.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../model/alert/all_alert_master_response.dart';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/search_vehicle_status_response.dart';
import 'package:http/http.dart' as http;

import 'package:file_picker/src/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import '../../model/report/vehicle_status_filter_report.dart';
import '../../model/report/vehicle_status_filtersearch.dart';
import '../../model/report/vehicle_status_group.dart';
import '../../model/report/vehicle_status_report.dart';
import '../../model/report/vehicle_status_report_drivercode.dart';
import '../../model/report/vehicle_vsrno.dart';
import '../../model/searchString.dart';
import '../../util/search_bar_field.dart';
import 'package:csv/csv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VehicleStatusReport extends StatefulWidget {
  const VehicleStatusReport({Key? key}) : super(key: key);

  @override
  _VehicleStatusReportState createState() => _VehicleStatusReportState();
}

class _VehicleStatusReportState extends State<VehicleStatusReport> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();

  late bool isSearch = false;
  bool isFilter = false;
  bool applyclick = false;
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  var fromDateController,

      toDateController,
      fromTimeController,
      toTimeController,
      vehiclenumber;
  int pageNumber = 1;
  DateTime selectedDate = DateTime.now();
  DateTime selectedToDate = DateTime.now();
  int filpageNumber = 1;
  int pagesize=10;
  int pageSize = 200;
  int datavalue = 0;
  int searchvalue=0;
  int filtervalue=0;
  int filtersearchvalue=0;
  String vehicledropdown = "";
  List list = [];
  late String srNo = "";
  var osvfbranchlist;
  TextEditingController fromdateInput = TextEditingController();
  TextEditingController todateInput = TextEditingController();
  TextEditingController fromtimeInput = TextEditingController();
  TextEditingController totimeInput = TextEditingController();
  late String vehicleRegNo = "";
  late String branchName = "", userType = "";
  String fromTime = "12:00AM",
      toDate = "30-sep-2022",
      fromDate = "01-sep-2022",
      toTime = "11:59PM";
  String imeino = "ALL";
  String arai = "arai";
  //late SharedPreferences sharedPreferences;
  final storage = FlutterSecureStorage();

  late String token = "";
  late int branchid = 1, vendorid = 1;
  List<VehicleStatusReportData> pdfdatalist = [];
  List<ReportVehicleStatusFilter> pdffilterlist = [];
  List<DatewiseTravelHoursDataItem> pdfsearchlist = [];
  List<VehStatusFilterSearchData>pdffiltersearchlist=[];
  List<VehicleStatusReportData>? data = [];
  List<VehicleStatusReportData>? alldata = [];
  var exceldata=0;
  List<String> vehicleno=[];
  List<String> Imeino=[];
  // List<>? gbdata = [];
  List<DatewiseTravelHoursDataItem>? searchData = [];
  List<DatewiseTravelHoursDataItem>? EsearchData = [];
  List<VehStatusFilterSearchData>? filtersearchData = [];
  List<VehStatusFilterSearchData>? EfiltersearchData = [];
  // List<VehicleVSrNoData>? osvfdata = [];
  List<VehicleStatusReportDriverCode>? osvfdata = [];
  bool isvsrdc = false;
  String superUser="";

  var foo=0;
  var vendoreSr;
  bool isInsideOneCompany=false;
  var osvfvendorelist;
  bool isvendoresf=false;
  late String userType1 = "";
  bool isBranchListOneItem=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  int datapagenumber=1;
  int searchpagenumber=1;
  int filterpagenumber=1;
  int filtersearchpagenumber=1;
  bool dataexport=false;
  bool searchexport=false;
  bool filterexport=false;
  bool filtersearchexport=false;
  var vsrdcvsrnolisttiletext;
  var vwdvehiclenolisttiletext;
  bool isvwd = false;
  var vsrdcvehicleno;
  var vwdvehicleno;

  List<VehicleDatum>  vehicleSrNolist=[];
  List<bool> _isvehicleChecked=[];
  String actualDate="";
  List<String>branchname=[];
  var brancfSr;
  List<int>branchId=[];
  // late bool isSearch = false;
  late int totalgeofenceCreateRecords = 0, deleteposition = 0;
  List<Datum>? allVehicleDetaildatalist = [];
  // List<Data>? searchData=[];
  bool isbranchsf=false;
  List<String> items = List.generate(15, (index) => 'Item ${index + 1}');
  List<ReportVehicleStatusFilter>? vehiclestatusfilterreport = [];
  List<ReportVehicleStatusFilter>? filterdata = [];
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  bool isSelected = false;
  late String branchnamee="";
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
  List branchlist=[];
  String branchdropdown = "";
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
  String vendorname="";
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

  final HttpClient customClient = HttpClientManager().client;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getData();
    getdataVS();

    // getvehiclelist();
    getdata();
    currentdatetime();
    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {
        if(foo==1){
          _mainBloc.add(vehicleStatusReportEvent(
              token: token,
              vendorId: vendorid,
              branchid: branchid,
              araino: arai,
              fromdate: actualDate,
              fromTime: fromTime,
              toDate: actualDate,
              toTime: toTime,
              imeno: imeino,
              pagenumber: datapagenumber,
              pagesize: 200));
        }else
        if(foo==2){
          _mainBloc.add(SearchVehicleStatusEvent(
              token: token,
              vendorId: vendorid,
              branchid: branchid,
              araino: arai,
              fromdate: actualDate,
              fromTime: fromTime,
              toDate: actualDate,
              toTime: toTime,
              searchText: searchClass.searchStr,
              pagenumber: searchpagenumber,
              pagesize: 200));
        }else
        if(foo==3){
          _mainBloc
              .add(Vehiclestatusreportfilter(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            araino: arai,
            fromdate: fromDateController,
            fromTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            vehiclelist:
            vwdvehicleno.toString() ==
                null
                ? "ALL"
                : vwdvehicleno.toString(),
            imeno: imeino.toString(),
            pagenumber: filterpagenumber,
            pagesize: 200,
          ));
        }else
        if(foo==4){
          _mainBloc.add(VehStatusFilterSearchEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            araino: arai,
            fromdate: fromDateController,
            fromTime: fromTime,
            toDate: toDateController,
            toTime: toTime,
            imeino: vwdvehicleno,
            searchText: searchClass.searchStr,
            pagenumber: filtersearchpagenumber,
            pagesize: 200,
          ));
        }else{
          setState(() {
            // getdata();
            //getallbranch();
          });
        }



      }
    });
    _mainBloc = BlocProvider.of(context);
  }

  getdataVS() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

    if (token != "" || vendorid != 0 || branchid != 0) {
      //print(token);
      getallbranch();
      // getTravelSummaryFilter();
      setState(() {});
    } else {
      //print("null");
    }
  }
  getData() async {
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
    }

    if(sharedPreferences.getString("VendorName")!=null){
      vendorname=sharedPreferences.getString("VendorName")!;
    }
    if (sharedPreferences.getString("UserType") != null) {
      userType1 = sharedPreferences.getString("UserType")!;
    }
    superUser = sharedPreferences.getString("superUser")!;
    //print("superUser----"+superUser.toString());

    vendorName = sharedPreferences.getString("VendorName")!;
    branchnamee = sharedPreferences.getString("BranchName")!;*/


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

    vendoreSr=vendorid;
    brancfSr=branchid;
    vwdvehicleno="ALL";
    fromDateController=actualDate;
    toDateController=actualDate;
    //print("vendore name.."+vendorname);
    vendoritems.clear();
    vendoritems.add(vendorname);
    branchitems.clear();
    branchitems.addAll(branchname);
    // getallbranch();
    getVehiclelist();
    getBranchlist();

    getCompanylist();
    //print("...."+vendorid.toString());

  }

  Future<String> getVehiclelist() async {
    try {
      setState(() {
        // _isLoading = true;
      });
      String url1 = Constant.vehiclelistUrl + "" + vendorid.toString() + "/" +
          branchid.toString();

      //print(url1);
     /* final response = await http.get(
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



      //print(responseBody);
      var resBody = json.decode(responseBody);
      if(response.statusCode==404){
        setState(() {
          // _isLoading=false;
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
          //_isLoading = false;
        });

        //print("list legth 1 ${list.length}");
        //print("list legth ${resBody['data'][1]['imeino']}");

        for (int i = 0; i <= list.length; i++) {
          //print("list legth ${resBody['data'][i]['imeino']}");
          //print("list legth ${resBody['data'][i]['vehicleRegNo']}");
          vehicleno.add(resBody['data'][i]['vehicleRegNo']);
          Imeino.add(resBody['data'][i]['imeino']);
          //print("vehicle no list" + vehicleno.toString());
        }}
    }catch(error){
      setState(() {
        // _isLoading=false;
      });
    }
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
  currentdatetime(){
    var now = DateTime.now();
    var formatterDate = DateFormat('dd-MMM-yyyy',
        'en_US');
    var formatterTime = DateFormat('H:mm');

    actualDate = formatterDate.format(now).toLowerCase();
    //actualTime = formatterTime.format(now);
    //print("actual date"+actualDate);
    //  //print ("actual time" +actualTime);
  }
  getallbranch() {
    _mainBloc.add(vehicleStatusReportEvent(
        token: token,
        vendorId: vendorid,
        branchid: branchid,
        araino: arai,
        fromdate: actualDate,
        fromTime: fromTime,
        toDate: actualDate,
        toTime: toTime,
        imeno: imeino,
        pagenumber: pageNumber,
        pagesize: 200));
    //print("getvendore"+vendorid.toString());
  }

  String formatDuration(String durationString) {
    List<String> components = durationString.split(', ');

    int hours = int.parse(components[0].split(' ')[0]);
    int minutes = int.parse(components[1].split(' ')[0]);
    int seconds = int.parse(components[2].split(' ')[0]);

    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String durationString = vsrtotalhrs ?? "585 Hours, 45 Minutes, 02 Seconds";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer() /*.getMenuDrawer(context)*/,
      appBar: AppBar(
        title: !isFilter ? Text("VEHICLE STATUS REPORT") : Text("Filter"),
        actions: [
          GestureDetector(
            onTap: () {
              setState(() {
                isFilter = true;
                isSelected = false;
                searchController.text = "";
                vwdvehiclenolisttiletext = "ALL";
                totimeInput.text = "";
                todateInput.text = "";
                osvfbranchlist="-Select-";
                osvfvendorelist="-Select-";
                fromtimeInput.text = "";
                fromdateInput.text = "";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;
                vwdvehicleno="ALL";
                isFilter
                    ? _mainBloc.add(VehicleStatusReportDrivercode(
                    token: token, vendorId: vendorid, branchId: branchid))
                // _mainBloc.add(VehicleVSrNoEvent(
                //     token: token, vendorId: 1, branchId: 1))
                    : Text("Driver code not loaded");
                getBranchList(
                    vendoreSr);
              });
            },
            child: !isFilter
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
                        isFilter = false;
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
   /* sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
      //print("token ${token}");
    }
    if (sharedPreferences.getInt("BranchId") != null) {
      branchid = sharedPreferences.getInt("BranchId")!;
      //print("branchid ${branchid}");
    }
    if (sharedPreferences.getInt("VendorId") != null) {
      vendorid = sharedPreferences.getInt("VendorId")!;
      //print("vendorid ${vendorid}");
    }*/
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);
    //print("branchid ${branchid}   Vendor id   ${vendorid}");

    ////print(""+vendorid.toString()+" "+branchid.toString()+" "+userName+" "+vendorName+" "+branchName+" "+userType);

    if (token != "" ||
        vehicleRegNo != 0 ||
        imeino != 0 ||
        transDate != "" ||
        overSpeed != "") {}
  }
  Future<String> getCompanylist() async {

    // String url = Constant.getLiveTrackingCompanyUrl;
    String url1  ="https://vtsgpsapiv2.m-techinnovations.com/api/VehicleWiseTravelHistoryReport/FillVendor";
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
          // Driver code -----------------
          // if (state is VehicleStsRptDriverCodeLoadingState) {
          //   //print("Entering in driver code filter Loading State");
          // } else if (state is VehicleStsRptDriverCodeLoadedState) {
          //   //print("Entering in driver code filter Loaded State");
          //   vsrdcData!.clear();
          //   vsrdcData!.addAll(state.dmfdriverCoderesponse.data!);
          // } else if (state is VehicleStsRptDriverCodeErorrState) {
          //   //print("Entering in driver code filter Error State");
          // }
          if (state is VehicleStatusReportDriverCodeLoadingState) {
            //print("Entering in driver code filter Loading State");
            _isLoading=true;
          } else if (state is VehicleStatusReportDriverCodeLoadedState) {
            //print("Entering in driver code filter Loaded State");
            if(state.dmfdriverCoderesponse.succeeded==false){
              setState(() {
                _isLoading=false;
              });
              Fluttertoast.showToast(msg: "Vehicle Not found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }
            if(state.dmfdriverCoderesponse.data!=null){
              setState(() {
                _isLoading=false;
                osvfdata!.clear();
                osvfdata!.addAll(state.dmfdriverCoderesponse.data!);
              });
            }


          } else if (state is VehicleStatusReportDriverCodeErorrState) {
            //print("Entering in driver code filter Error State");
            setState(() {
              _isLoading=false;
            });
          }
          // filter -----------------
          if (state is VehicleStatusFilterLoadingState) {
            //print("Entering in filter Loading State");
            setState(() {
              _isLoading = true;
            });
          } else if (state is VehicleStatusFilterLoadedState) {
            //print("Entering in filter Loaded State");
            // setState(() {
            //   _isLoading = false;
            //   vehiclestatusfilterreport!.clear();
            //   vehiclestatusfilterreport!
            //       .addAll(state.VehicleStatusReportResponse.data!);
            // });
            if (state.VehicleStatusReportResponse.data != null) {
              if(applyclick==true&&filterexport==true){
                _isLoading=false;
                filterdata!.clear();
                filterdata!.addAll(state.VehicleStatusReportResponse.data!);
                shareDeviceData(
                    alldata!,
                    filterdata!,
                    applyclick,
                    EsearchData!,
                    filtersearchData!,
                    isSelected);
                Navigator.of(context).popUntil(
                        (route) => route.isCurrent);
                dataexport=false;
                searchexport=false;
                filterexport=false;
                filtersearchexport=false;
                setState(() {
                  _isLoading=false;
                });
              }
              setState(() {
                _isLoading = false;
                filtervalue = state.VehicleStatusReportResponse.totalRecords!;
                vehiclestatusfilterreport!
                    .addAll(state.VehicleStatusReportResponse.data!);
                foo=3;
                filterpagenumber++;
              });

            } else {
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: state.VehicleStatusReportResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });

            }
          } else if (state is VehicleStatuFilterErrorState) {
            //print("Entering in filterError State");
            setState(() {
              _isLoading = false;
            });
          }
          // get data --------------
          if (state is VehicleStatusReportLoadingState) {
            setState(() {
              _isLoading = true;
            });
            //print("Entering in Loading State");
          } else if (state is VehicleStatusReportLoadedState) {
            if (state.VehicleStatusReportResponse.data != null) {
              //pageNumber++;
              //print("Entering in Loaded State");
              if(dataexport==true){
                _isLoading = false;
                alldata!.clear();
                int length=state.VehicleStatusReportResponse.data!.length;
                for(int i=0;i<length;i++)
                {
                  //print("i----"+i.toString());
                  alldata!.add(state.VehicleStatusReportResponse.data!.elementAt(i));
                  //print("data entered..."+data!.length.toString());
                }
                shareDeviceData(
                    alldata!,
                    vehiclestatusfilterreport!,
                    applyclick,
                    searchData!,
                    filtersearchData!,
                    isSelected);
                Navigator.of(context).popUntil(
                        (route) => route.isCurrent);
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
                  datavalue = state.VehicleStatusReportResponse.totalRecords!;
                  int length=state.VehicleStatusReportResponse.data!.length;
                  for(int i=0;i<length;i++)
                  {
                    //print("i----"+i.toString());
                    data!.add(state.VehicleStatusReportResponse.data!.elementAt(i));
                    //print("data entered..."+data!.length.toString());
                  }
                  foo=1;
                  datapagenumber++;
                });
              }

              //   data!.addAll(state.VehicleStatusReportResponse.data!);

              /*if(exceldata==1){

          }*/


            }
            else{
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: state.VehicleStatusReportResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });

            }
          } else if (state is VehicleStatusReportErrorState) {
            //print("Entering in Error State");
            setState(() {
              _isLoading = false;
            });
          }
          //! Vehicle Status Search Report-------------------------------------
          if (state is SearchVehicleStatusReportLoadingState) {
            _isLoading = true;
          } else if (state is SearchVehicleStatusReportLoadedState) {
            // setState(() {
            //   _isLoading = false;
            //   searchData!.clear();
            //   searchData!.addAll(state.searchvehicleStatusGroupResponse.data!);
            // });
            if (state.searchvehicleStatusGroupResponse.data != null) {
              if(isSelected==true&&searchexport==true){
                setState(() {
                  _isLoading=false;
                  EsearchData!.clear();
                  EsearchData!.addAll(state.searchvehicleStatusGroupResponse.data!);
                });
                shareDeviceData(
                    alldata!,
                    vehiclestatusfilterreport!,
                    applyclick,
                    EsearchData!,
                    filtersearchData!,
                    isSelected);
                Navigator.of(context).popUntil(
                        (route) => route.isCurrent);
                dataexport=false;
                searchexport=false;
                filterexport=false;
                filtersearchexport=false;
                setState(() {
                  _isLoading=false;
                });
              }else
                setState(() {
                  _isLoading = false;
                  searchvalue = state.searchvehicleStatusGroupResponse.totalRecords!;
                  searchData!.addAll(state.searchvehicleStatusGroupResponse.data!);
                  foo=2;
                  searchpagenumber++;
                });

            } else {
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: state.searchvehicleStatusGroupResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });

            }
          } else if (state is SearchVehicleStatusReportErrorState) {
            setState(() {
              _isLoading = false;
            });
          }
          // filter search
          if (state is VehStatusFilterSearchLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is VehStatusFilterSearchLoadedState) {
            if (state.searchvehicleStatusGroupResponse.data != null) {
              //print("Entering in filter search Loaded state");
              if(applyclick==true&&isSelected==true&&filtersearchexport==true){
                _isLoading=false;
                EfiltersearchData!.clear();
                EfiltersearchData!.addAll(state.searchvehicleStatusGroupResponse.data!);
                shareDeviceData(
                    alldata!,
                    filterdata!,
                    applyclick,
                    EsearchData!,
                    EfiltersearchData!,
                    isSelected);
                Navigator.of(context).popUntil(
                        (route) => route.isCurrent);
                dataexport=false;
                searchexport=false;
                filterexport=false;
                filtersearchexport=false;
                setState(() {
                  _isLoading=false;
                });
              }
              setState(() {
                _isLoading = false;
                filtersearchvalue = state.searchvehicleStatusGroupResponse.totalRecords!;
                filtersearchData!.addAll(state.searchvehicleStatusGroupResponse.data!);
                foo=4;
                filtersearchpagenumber++;
              });

            } else {
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: state.searchvehicleStatusGroupResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });

            }
          } else if (state is VehStatusFilterSearchErrorState) {
            setState(() {
              _isLoading = false;
            });
          }
        },
        child: isFilter
        //! filterscreen clicked-----------------------------
            ? SingleChildScrollView(
          // controller: notificationController,
          child: Padding(
            padding: const EdgeInsets.all(10.0),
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

                                      if(isInsideOneCompany==false) {
                                        totimeInput.text = "";
                                        fromtimeInput.text = "";
                                        todateInput.text = "";
                                        fromdateInput.text = "";
                                        vwdvehiclenolisttiletext = "-Select-";
                                        osvfbranchlist = "-Select-";
                                        osvfvendorelist = "-Select-";
                                        getData();
                                        getdataVS();

                                        // getvehiclelist();
                                        getdata();
                                        currentdatetime();

                                      }else{
                                        totimeInput.text = "";
                                        fromtimeInput.text = "";
                                        todateInput.text = "";
                                        fromdateInput.text = "";
                                        vwdvehiclenolisttiletext = "-Select-";
                                        osvfbranchlist=branchnamee;
                                        osvfvendorelist=vendorName;
                                      }

                                      setState(() {});
                                      // Navigator.pop(context,{"FilterAlert":false});
                                    },
                                  ),
                                ])),
                        const SizedBox(
                          width: 10,
                        ),
                        Container(
                            height: 36,
                            width: 80,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(50.0),
                              color: Colors.blue,
                            ),
                            child: TextButton(
                                child: const Text("Apply",
                                    style:
                                    TextStyle(color: Colors.white)),
                                onPressed: () {
                                  //print("Applyy clicked");
                                  filterdata!.clear();
                                  vehiclestatusfilterreport!.clear();
                                  searchController.text = "";
                                  if (fromDateController != null &&
                                      fromTimeController != null &&
                                      toDateController != null &&
                                      toTimeController != null &&
                                      vwdvehicleno != null &&
                                      fromtimeInput.text.isNotEmpty &&
                                      totimeInput.text.isNotEmpty) {

                                    Validation();
                                  } else {
                                    Fluttertoast.showToast(
                                      msg: "Enter required fields..!",
                                      toastLength: Toast.LENGTH_SHORT,
                                      timeInSecForIosWeb: 1,
                                    );
                                  }
                                })),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 30,
                  ),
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
                                      color: MyColors.redColorCode)),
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
                                  //print("VendorName---"+vendorName.toString());
                                  //print("selectedVendorid---"+vendoreSr.toString());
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
                      padding: EdgeInsets.only(
                        bottom: 20,
                      )),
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
                                      color: MyColors.redColorCode)),
                            )
                          ],
                        ),
                      )),
                  // Padding(
                  //   padding: const EdgeInsets.only(bottom: 8),
                  //   child: Container(
                  //       height: 50,
                  //       decoration: BoxDecoration(
                  //           color: MyColors.boxBackgroundColorCode,
                  //           border: Border.all(
                  //               color: MyColors.textBoxBorderColorCode,
                  //               width: 2)),
                  //       child: IgnorePointer(
                  //         ignoring: true,
                  //         child: DropdownButtonFormField(
                  //           isExpanded: true,
                  //           value: dropdownvalue2,
                  //           menuMaxHeight: 300,
                  //           onChanged: (value) {},
                  //           items: branchitems.map((String items) {
                  //             return DropdownMenuItem(
                  //               enabled: false,
                  //               value: items,
                  //               child: Container(
                  //                   padding: EdgeInsets.only(left: 10),
                  //                   width: MediaQuery.of(context)
                  //                           .size
                  //                           .width -
                  //                       58,
                  //                   child: Text(items,
                  //                       style: TextStyle(fontSize: 18))),
                  //             );
                  //           }).toList(),
                  //         ),
                  //       )),
                  // ),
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
                                osvfdata!.clear();
                                //print("vendoreSr"+vendoreSr.toString());
                                //print("brancfSr"+brancfSr.toString());
                                vwdvehiclenolisttiletext="-Select-";
                                isFilter
                                    ? _mainBloc.add(VehicleStatusReportDrivercode(
                                    token: token, vendorId: vendoreSr, branchId: brancfSr))
                                // _mainBloc.add(VehicleVSrNoEvent(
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
                      padding: EdgeInsets.only(
                        bottom: 20,
                      )),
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
                                      color: MyColors.redColorCode)),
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
                              //print(article.imeiNo);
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
                                //print("This is vehicleregno - " +
                               //     vwdvehiclenolisttiletext);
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
                  Padding(
                      padding: EdgeInsets.only(
                        bottom: 20,
                      )),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: const [
                            Text(
                              "From Date/Time",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500),
                            ),
                            Padding(
                              padding: EdgeInsets.only(left: 3.0),
                              child: Text("*",
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: MyColors.redColorCode)),
                            )
                          ],
                        ),
                      )),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      // ignore: prefer_const_literals_to_create_immutables
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1950),
                                  lastDate: DateTime(2100));

                              if (pickedDate != null) {
                                //print(pickedDate);
                                selectedDate=pickedDate;
                                String formattedDate =
                                DateFormat('dd-MMM-yyyy', 'en_US')
                                    .format(pickedDate);
                                formattedDate =
                                    formattedDate.replaceRange(
                                        3,
                                        6,
                                        formattedDate
                                            .substring(3, 6)
                                            .toLowerCase());
                                //print("FormatDate is Set-----------");
                                // //print(formattedDate);
                                fromDateController = formattedDate;
                                setState(() {
                                  fromdateInput.text = fromDateController;
                                });
                              } else {}
                            },
                            readOnly: true,
                            controller: fromdateInput,
                            enabled: true,
                            decoration:  InputDecoration(
                              filled: true,
                              fillColor: MyColors.whiteColorCode,
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1,
                                    color: MyColors.buttonColorCode),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1, color: Colors.orange),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1,
                                    color: MyColors.textColorCode),
                              ),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                    width: 1,
                                  )),
                              errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors
                                          .textBoxBorderColorCode)),
                              focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 2,
                                      color: MyColors.buttonColorCode)),
                              hintText: actualDate,
                              suffixIcon: Icon(
                                Icons.calendar_today_outlined,
                                size: 24,
                                color: MyColors.dateIconColorCode,
                              ),
                              hintStyle: TextStyle(
                                  fontSize: 15,
                                  color: MyColors.blackColorCode),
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
                            padding: const EdgeInsets.only(left: 4.0),
                            child: TextField(
                              onTap: () async {
                                final DateFormat formatter = DateFormat(
                                    'H:mm',
                                    Localizations.localeOf(context)
                                        .toLanguageTag());
                                final TimeOfDay? picked =
                                await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now());
                                builder:
                                    (BuildContext context, Widget? child) {
                                  return MediaQuery(
                                      data: MediaQuery.of(context)
                                          .copyWith(
                                          alwaysUse24HourFormat:
                                          true),
                                      child: child!);
                                };
                                if (picked != null) {
                                  final String fromTime =
                                  formatter.format(DateTime(0, 1, 1,
                                      picked.hour, picked.minute));
                                  fromTimeController = fromTime;
                                  setState(() {
                                    fromtimeInput.text =
                                        fromTimeController;
                                  });
                                }
                              },
                              readOnly: true,
                              enabled: true, // to trigger disabledBorder
                              decoration: const InputDecoration(
                                filled: true,
                                fillColor: MyColors.whiteColorCode,
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors.buttonColorCode),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1, color: Colors.orange),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors.textColorCode),
                                ),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(4)),
                                    borderSide: BorderSide(
                                      width: 1,
                                    )),
                                errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(4)),
                                    borderSide: BorderSide(
                                        width: 1,
                                        color: MyColors
                                            .textBoxBorderColorCode)),
                                focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(4)),
                                    borderSide: BorderSide(
                                        width: 2,
                                        color: MyColors.buttonColorCode)),
                                hintText: "hh:mm:AM",
                                suffixIcon: Icon(
                                  Icons.watch_later_outlined,
                                  size: 24,
                                  color: MyColors.dateIconColorCode,
                                ),
                                hintStyle: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.searchTextColorCode),
                                errorText: "",
                              ),
                              controller: fromtimeInput,
                              // onChanged: _authenticationFormBloc.onPasswordChanged,
                              obscureText: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: const [
                            Text(
                              "To Date/Time",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500),
                            ),
                            Padding(
                              padding: EdgeInsets.only(left: 3.0),
                              child: Text("*",
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: MyColors.redColorCode)),
                            )
                          ],
                        ),
                      )),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1950),
                                  lastDate: DateTime(2100));

                              if (pickedDate != null) {
                                //print(pickedDate);
                                selectedToDate=pickedDate;
                                String toDate =
                                DateFormat('dd-MMM-yyyy', 'en_US')
                                    .format(pickedDate);
                                toDate = toDate.replaceRange(3, 6,
                                    toDate.substring(3, 6).toLowerCase());
                                //print("toDate is Set-----------");
                                toDateController = toDate;
                                setState(() {
                                  todateInput.text = toDateController;
                                });
                              } else {}
                            },
                            readOnly: true,
                            enabled: true,
                            controller:
                            todateInput, // to trigger disabledBorder
                            decoration:  InputDecoration(
                              filled: true,
                              fillColor: MyColors.whiteColorCode,
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1,
                                    color: MyColors.buttonColorCode),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1, color: Colors.orange),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1,
                                    color: MyColors.textColorCode),
                              ),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                    width: 1,
                                  )),
                              errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors
                                          .textBoxBorderColorCode)),
                              focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 2,
                                      color: MyColors.buttonColorCode)),
                              hintText: actualDate,
                              suffixIcon: Icon(
                                Icons.calendar_today_outlined,
                                size: 24,
                                color: MyColors.dateIconColorCode,
                              ),
                              hintStyle: TextStyle(
                                  fontSize: 15,
                                  color: MyColors.blackColorCode),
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
                            padding: const EdgeInsets.only(left: 4.0),
                            child: TextField(
                              onTap: () async {
                                final DateFormat formatter = DateFormat(
                                    'H:mm',
                                    Localizations.localeOf(context)
                                        .toLanguageTag());
                                final TimeOfDay? picked =
                                await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now());
                                builder:
                                    (BuildContext context, Widget? child) {
                                  return MediaQuery(
                                      data: MediaQuery.of(context)
                                          .copyWith(
                                          alwaysUse24HourFormat:
                                          true),
                                      child: child!);
                                };
                                if (picked != null) {
                                  final String toTime = formatter.format(
                                      DateTime(0, 1, 1, picked.hour,
                                          picked.minute));
                                  toTimeController = toTime;
                                  setState(() {
                                    totimeInput.text = toTimeController;
                                  });
                                }
                              },
                              readOnly: true,
                              enabled: true, // to trigger disabledBorder
                              decoration: const InputDecoration(
                                filled: true,
                                fillColor: MyColors.whiteColorCode,
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors.buttonColorCode),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1, color: Colors.orange),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors.textColorCode),
                                ),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(4)),
                                    borderSide: BorderSide(
                                      width: 1,
                                    )),
                                errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(4)),
                                    borderSide: BorderSide(
                                        width: 1,
                                        color: MyColors
                                            .textBoxBorderColorCode)),
                                focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(4)),
                                    borderSide: BorderSide(
                                        width: 2,
                                        color: MyColors.buttonColorCode)),
                                hintText: "hh:mm:AM",
                                suffixIcon: Icon(
                                  Icons.watch_later_outlined,
                                  size: 24,
                                  color: MyColors.dateIconColorCode,
                                ),
                                hintStyle: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.searchTextColorCode),
                                errorText: "",
                              ),
                              controller: totimeInput,
                              // onChanged: _authenticationFormBloc.onPasswordChanged,
                              obscureText: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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

                                  if(fromDateController==toDateController){
                                    //print(" same date====");
                                    filtersearchexport=true;
                                    filterexport=true;
                                    searchexport=true;
                                    dataexport=true;

                                    if(applyclick==true&&isSelected==true&&filtersearchexport==true){

                                      _mainBloc.add(VehStatusFilterSearchEvent(
                                        token: token,
                                        vendorId: vendoreSr,
                                        branchid: brancfSr,
                                        araino: arai,
                                        fromdate: fromDateController,
                                        fromTime: fromTime,
                                        toDate: toDateController,
                                        toTime: toTime,
                                        imeino: vwdvehicleno,
                                        searchText: searchClass.searchStr,
                                        pagenumber: 1,
                                        pagesize: 50000,
                                      ));



                                    }else if(applyclick==true&&filterexport==true){

                                      _mainBloc
                                          .add(Vehiclestatusreportfilter(
                                        token: token,
                                        vendorId: vendoreSr,
                                        branchid: brancfSr,
                                        araino: arai,
                                        fromdate: fromDateController,
                                        fromTime: fromTimeController,
                                        toDate: toDateController,
                                        toTime: toTimeController,
                                        vehiclelist:
                                        vwdvehicleno.toString() ==
                                            null
                                            ? "ALL"
                                            : vwdvehicleno.toString(),
                                        imeno: imeino.toString(),
                                        pagenumber: 1,
                                        pagesize: 50000,
                                      ));


                                    }else
                                    if(isSelected==true&&searchexport==true){
                                      _mainBloc.add(SearchVehicleStatusEvent(
                                          token: token,
                                          vendorId: vendorid,
                                          branchid: branchid,
                                          araino: arai,
                                          fromdate: actualDate,
                                          fromTime: fromTime,
                                          toDate: actualDate,
                                          toTime: toTime,
                                          searchText: searchClass.searchStr,
                                          pagenumber: 1,
                                          pagesize: 50000));
                                    }else{
                                      _mainBloc.add(vehicleStatusReportEvent(
                                          token: token,
                                          vendorId: vendorid,
                                          branchid: branchid,
                                          araino: arai,
                                          fromdate: actualDate,
                                          fromTime: fromTime,
                                          toDate: actualDate,
                                          toTime: toTime,
                                          imeno: imeino,
                                          pagenumber: 1,
                                          pagesize: 50000));
                                    }

                                  }
                                  else {
                                    Fluttertoast.showToast(msg: "From Date and To Date should be same",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1);


                                  }
                                  // List<String>? files = result?.files
                                  //     .map((file) => file.path)
                                  //     .cast<String>()
                                  //     .toList();
                                  // //print("File path------${files}");
                                  //    List<String>? files = [
                                  //   "/data/user/0/com.vts.gps/cache/file_picker/DTwisereport.pdf"
                                  // ];
                                  // //print("File path------${files}");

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
                      // GestureDetector(
                      //   onTap: () async {
                      //     pdfdatalist.clear();
                      //     pdfdatalist.addAll(data!);
                      //     pdffilterlist.clear();
                      //     pdffilterlist
                      //         .addAll(vehiclestatusfilterreport!);
                      //     pdfsearchlist.clear();
                      //     pdfsearchlist.addAll(searchData!);
                      //     pdffiltersearchlist.clear();
                      //     pdffiltersearchlist.addAll(filtersearchData!);
                      //     setState(() {});
                      //
                      //     var status = await Permission.storage.status;
                      //     if (await Permission.storage
                      //         .request()
                      //         .isGranted) {
                      //       final pdfFile = await PdfInvoiceApi.generate(
                      //           pdfdatalist,
                      //           pdffilterlist,
                      //           applyclick,
                      //           pdfsearchlist,
                      //           pdffiltersearchlist,
                      //           isSelected,
                      //           fromDateController,
                      //           toDateController,
                      //       actualDate);
                      //       PdfApi.openFile(pdfFile);
                      //     } else {
                      //       //print("Request is not accepted");
                      //       await Permission.storage.request();
                      //     }
                      //
                      //     // if (status.isDenied) {
                      //     // }
                      //   },
                      //   child: Container(
                      //     margin: const EdgeInsets.only(left: 15),
                      //     padding: const EdgeInsets.only(
                      //         top: 6.0, left: 15, right: 15, bottom: 6),
                      //     decoration: const BoxDecoration(
                      //         color: MyColors.analyticActiveColorCode,
                      //         borderRadius:
                      //             BorderRadius.all(Radius.circular(20))),
                      //     child: Row(
                      //       children: const [
                      //         Icon(
                      //           Icons.file_copy_sharp,
                      //           color: Colors.black,
                      //         ),
                      //         Text(
                      //           "Download",
                      //           style: TextStyle(
                      //               color: Colors.black,
                      //               fontWeight: FontWeight.w600),
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // )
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
                    (applyclick && isSelected)
                        ? BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            filtersearchData!.isEmpty
                                ? ""
                                : filtersearchvalue.toString() +
                                " Filter searchRecords found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        })
                        :
                    applyclick
                        ? BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            vehiclestatusfilterreport!.isEmpty
                                ? ""
                                : filtervalue
                                .toString() +
                                " Filter Records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        })
                        : isSelected
                        ? Text(
                      searchData!.isEmpty
                          ? ""
                          : searchvalue.toString() +
                          " Search Records found",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    )
                        : BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            datavalue.toString() +
                                " Records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        }),
                    Container(
                      margin: EdgeInsets.only(top: 10, bottom: 20),
                      padding: EdgeInsets.all(15),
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
                              Text("From Date  -  To Date",
                                  style: TextStyle(fontSize: 18)),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                  fromDateController != null
                                      ? fromDateController + "  -  "
                                      : actualDate + "  -  ",
                                  style: TextStyle(fontSize: 18)),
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
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.start,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        " ",
                                        style: TextStyle(fontSize: 18),
                                      ),
                                      Text(" ",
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
                    // Padding(
                    //   padding: EdgeInsets.all(8),
                    //   child: Column(
                    //     children: [
                    //       Padding(
                    //         padding: const EdgeInsets.all(8.0),
                    //         child: Text(
                    //           "Group By(${vsrdcvsrnolisttiletext ?? "-"}) Total :- " +
                    //                         formatDuration(
                    //                             durationString),
                    //           // gbvehregth==null ? "-" : gbvehregth,
                    //           style: TextStyle(
                    //               fontSize: 18,
                    //               fontWeight: FontWeight.w600),
                    //         ),
                    //       ),
                    //       Text(
                    //         "Group By ( ${fromDateController ?? "01-sep-2022"} ) Total :-"
                    //        +formatDuration(
                    //                             durationString),
                    //         style: TextStyle(
                    //             fontSize: 18,
                    //             fontWeight: FontWeight.w600),
                    //       ),
                    //       Text(
                    //         "Total Over Speed Distance :- "+formatDuration(durationString),
                    //         //  vsrtotalhrs ==null ? "-" : vsrtotalhrs,
                    //         style: TextStyle(
                    //             fontSize: 18,
                    //             fontWeight: FontWeight.w600),
                    //       ),
                    //     ],
                    //   ),
                    // ),

                    (applyclick && isSelected)
                        ? filtersearchData!.isEmpty
                        ? Center(
                        child: Text(
                          "",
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
                              itemCount:
                              filtersearchData!
                                  .length,
                              itemBuilder: (context, index) {
                                var article =
                                filtersearchData![
                                index];
                                var sr = index + 1;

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
                                                          sr.toString(),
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
                                                            "Trans Date",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .tDate!,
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
                                                          "Vehicle Reg No",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .vehicleregNo!,
                                                          style: TextStyle(
                                                              color: MyColors.text5ColorCode,
                                                              fontSize: 18),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  /* Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                        children: [
                                                          // Text(
                                                          //   " ",
                                                          //   style: TextStyle(
                                                          //       color:
                                                          //           MyColors.textprofiledetailColorCode,
                                                          //       fontSize: 18),
                                                          // ),
                                                          // Text(
                                                          //   " ",
                                                          //   textAlign:
                                                          //       TextAlign.left,
                                                          //   style: TextStyle(
                                                          //       color:
                                                          //           MyColors.text5ColorCode,
                                                          //       fontSize: 18),
                                                          // ),
                                                        ],
                                                      ))*/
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
                                                          "Start Time",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .startTime!,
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
                                                            "End Time",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .endTime!,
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
                                            /*  Padding(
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
                                                        // Text(
                                                        //   " ",
                                                        //   style: TextStyle(
                                                        //       color: MyColors.textprofiledetailColorCode,
                                                        //       fontSize: 18),
                                                        // ),
                                                        // Text(
                                                        //   " ",
                                                        //   style: TextStyle(
                                                        //       color: MyColors.text5ColorCode,
                                                        //       fontSize: 18),
                                                        // ),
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
                                                          // Text(
                                                          //   " ",
                                                          //   style: TextStyle(
                                                          //       color:
                                                          //           MyColors.textprofiledetailColorCode,
                                                          //       fontSize: 18),
                                                          // ),
                                                          // Text(
                                                          //   " ",
                                                          //   textAlign:
                                                          //       TextAlign.left,
                                                          //   style: TextStyle(
                                                          //       color:
                                                          //           MyColors.text5ColorCode,
                                                          //       fontSize: 18),
                                                          // ),
                                                        ],
                                                      ))
                                                ],
                                              ),
                                            ),*/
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
                                                          "Vehicle Status",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .vehicleStatus!,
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
                                                            "Vehicle Status Time",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .vehicleStatusTime!,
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
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              });
                        })
                        :
                    applyclick
                        ? vehiclestatusfilterreport!.isEmpty
                        ? Center(
                        child: Text(
                          "",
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
                              itemCount:
                              vehiclestatusfilterreport!
                                  .length,
                              itemBuilder: (context, index) {
                                var article =
                                vehiclestatusfilterreport![
                                index];
                                var sr = index + 1;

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
                                                          sr.toString(),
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
                                                            "Trans Date",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .tDate!,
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
                                                          "Vehicle Reg No",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .vehicleregNo!,
                                                          style: TextStyle(
                                                              color: MyColors.text5ColorCode,
                                                              fontSize: 18),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  /*     Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                        children: [
                                                          //  Text(
                                                          //   " ",
                                                          //   style: TextStyle(
                                                          //       color:
                                                          //           MyColors.textprofiledetailColorCode,
                                                          //       fontSize: 18),
                                                          // ),
                                                          // Text(
                                                          //   " ",
                                                          //   textAlign:
                                                          //       TextAlign.left,
                                                          //   style: TextStyle(
                                                          //       color:
                                                          //           MyColors.text5ColorCode,
                                                          //       fontSize: 18),
                                                          // ),
                                                        ],
                                                      ))*/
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
                                                          "Start Time",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .startTime!,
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
                                                            "End Time",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .endTime!,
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
                                            /*  Padding(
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
                                                        // Text(
                                                        //   " ",
                                                        //   style: TextStyle(
                                                        //       color: MyColors.textprofiledetailColorCode,
                                                        //       fontSize: 18),
                                                        // ),
                                                        // Text(
                                                        //   " ",
                                                        //   style: TextStyle(
                                                        //       color: MyColors.text5ColorCode,
                                                        //       fontSize: 18),
                                                        // ),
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
                                                          // Text(
                                                          //   " ",
                                                          //   style: TextStyle(
                                                          //       color:
                                                          //           MyColors.textprofiledetailColorCode,
                                                          //       fontSize: 18),
                                                          // ),
                                                          // Text(
                                                          //   " ",
                                                          //   textAlign:
                                                          //       TextAlign.left,
                                                          //   style: TextStyle(
                                                          //       color:
                                                          //           MyColors.text5ColorCode,
                                                          //       fontSize: 18),
                                                          // ),
                                                        ],
                                                      ))
                                                ],
                                              ),
                                            ),*/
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
                                                          "Vehicle Status",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .vehicleStatus!,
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
                                                            "Vehicle Status Time",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .vehicleStatusTime!,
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
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              });
                        })
                        : !isSelected
                        ? Padding(
                        padding: const EdgeInsets.only(top: 20.0),
                        child: BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller: vehicleRecordController,
                                  itemCount: data!.length,
                                  itemBuilder: (context, index) {
                                    var article = data![index];
                                    var sr = index + 1;
                                    String formattedDuration =
                                    formatDuration(
                                        durationString);
                                    // //print(formattedDuration);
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
                                                                "Trans Date",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .tDate!,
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
                                                              "Vehicle Reg No",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .vehicleregNo!,
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.text5ColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      /*   Expanded(
                                                          child:
                                                          Column(
                                                            mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                            crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                            children: [
                                                              // Text(
                                                              //   " ",
                                                              //   style: TextStyle(
                                                              //       color: MyColors
                                                              //           .textprofiledetailColorCode,
                                                              //       fontSize:
                                                              //           18),
                                                              // ),
                                                              // Text(
                                                              //   " ",
                                                              //   textAlign:
                                                              //       TextAlign
                                                              //           .left,
                                                              //   style: TextStyle(
                                                              //       color: MyColors
                                                              //           .text5ColorCode,
                                                              //       fontSize:
                                                              //           18),
                                                              // ),
                                                            ],
                                                          ))*/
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
                                                              "Start Time",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .startTime!,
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
                                                                "End Time",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .endTime!,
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
                                                /*   Padding(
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
                                                            // Text(
                                                            //   " ",
                                                            //   style: TextStyle(
                                                            //       color:
                                                            //           MyColors.textprofiledetailColorCode,
                                                            //       fontSize: 18),
                                                            // ),
                                                            // Text(
                                                            //   " ",
                                                            //   style: TextStyle(
                                                            //       color:
                                                            //           MyColors.text5ColorCode,
                                                            //       fontSize: 18),
                                                            // ),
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
                                                                " ",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                " ",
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
                                                ),*/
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
                                                              "Vehicle Status",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .vehicleStatus!,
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
                                                                "Vehicle Status Time",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .vehicleStatusTime!,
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
                        : searchData!.isEmpty
                        ? Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))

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
                                                                "Trans Date",
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.tDate!,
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
                                                              "Vehicle Reg No",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleregNo!,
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
                                                              // Text(
                                                              //   " ",
                                                              //   style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              // ),
                                                              // Text(
                                                              //   " ",
                                                              //   textAlign: TextAlign.left,
                                                              //   style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                              // ),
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
                                                              "Start Time",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.startTime!,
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
                                                                "End Time",
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.endTime!,
                                                                textAlign: TextAlign.left,
                                                                style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                              ),
                                                            ],
                                                          ))
                                                    ],
                                                  ),
                                                ),
                                                /*   Padding(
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
                                                            // Text(
                                                            //   " ",
                                                            //   style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            // ),
                                                            // Text(
                                                            //   " ",
                                                            //   style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            // ),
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
                                                              // Text(
                                                              //   " ",
                                                              //   style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              // ),
                                                              // Text(
                                                              //   " ",
                                                              //   textAlign: TextAlign.left,
                                                              //   style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                              // ),
                                                            ],
                                                          ))
                                                    ],
                                                  ),
                                                ),*/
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
                                                              "Vehicle Status",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleStatus!,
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
                                                                "Vehicle Status Time",
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.vehicleStatusTime!,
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
                            })
                      // : Text(
                      //     "Data Not Found..",
                      //     style: TextStyle(
                      //         fontSize: 18,
                      //         fontWeight: FontWeight.bold),
                      //   )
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
  Validation(){
    //print("validation click"+selectedDate.toString());

    if (selectedDate.month!=selectedToDate.month) {
      //print("if block 2..");
      Fluttertoast.showToast(
        msg:
        "Please check Start & End date! Start date and end date Month Will be Same...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else if (fromDateController.compareTo(toDateController) == 1) {
      //print("if block 1..");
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
      //print("else api call..");
      _mainBloc
          .add(Vehiclestatusreportfilter(
        token: token,
        vendorId: vendoreSr,
        branchid: brancfSr,
        araino: arai,
        fromdate: fromDateController,
        fromTime: fromTimeController,
        toDate: toDateController,
        toTime: toTimeController,
        vehiclelist:
        vwdvehicleno.toString() ==
            null
            ? "ALL"
            : vwdvehicleno.toString(),
        imeno: imeino.toString(),
        pagesize: 200,
        pagenumber: 1,
      ));
      setState(() {
        isFilter = false;
        applyclick = true;
      });
    }

  }
  String convertDataToCsv(
      List<VehicleStatusReportData> data,
      List<ReportVehicleStatusFilter> filterdata,
      bool applyclicked,
      List<DatewiseTravelHoursDataItem> searchdata,
      List<VehStatusFilterSearchData>filtersearchdata,
      bool issearch) {
    List<List<dynamic>> rows = [];
    // Add headers
    applyclicked && issearch ? rows.add(["Vehicle Status Refort Filter Search"])
        :applyclicked
        ? rows.add(["Vehicle Status Report Filter "])
        : issearch
        ? rows.add(["Vehicle Status Report Search"])
        : rows.add(["Vehicle Status Report Data"]);
    rows.add([
      "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
    ]);
    rows.add([
      'SrNo',
      'Date'
          'IMEINo',
      'VehicleRegNo',
      'Start TIme',
      'End Time',
      'Vehicle Status',
      'Vehicle Status Time'

    ]);
    if(applyclicked&&issearch){
      for (var item in filtersearchdata) {
        // //print("This is filter lenght");
        //  //print("Filter data" + filtersearchdata.toString());
        rows.add([
          item.srNo,
          item.tDate,
          item.imei,
          item.vehicleregNo,
          item.startTime,
          item.endTime,
          item.vehicleStatus,
          item.vehicleStatusTime,
        ]);
      }
    }else
      // Add data rows
    if (applyclicked) {
      for (var item in filterdata) {
        // //print("This is filter lenght");
        // //print("Filter data" + filterdata.toString());
        rows.add([
          item.srNo,
          item.tDate,
          item.imei,
          item.vehicleregNo,
          item.startTime,
          item.endTime,
          item.vehicleStatus,
          item.vehicleStatusTime,
        ]);
      }
    } else if (issearch) {
      for (var item in searchdata) {
        // //print("This is filter lenght");
        //print("Search data" + searchdata.toString());
        rows.add([
          item.srNo,
          item.tDate,
          item.imei,
          item.vehicleregNo,
          item.startTime,
          item.endTime,
          item.vehicleStatus,
          item.vehicleStatusTime,
        ]);
      }
    } else {
      for (var item in data) {
        // //print("This is filter lenght");
        //  //print("Filter data" + filterdata.toString());
        rows.add([
          item.srNo,
          item.tDate,
          item.imei,
          item.vehicleregNo,
          item.startTime,
          item.endTime,
          item.vehicleStatus,
          item.vehicleStatusTime,
        ]);
      }
    }
    return csv.encode(rows);
    //return ListToCsvConverter().convert(rows);
  }

  Future<File> saveCsvFile(
      String csvFilterData, bool applyclicked, bool issearch) async {
    final directory = await getTemporaryDirectory();
    final filePath =
    applyclicked && issearch
        ? '${directory.path}/filtersearch_vehiclestatuereport.csv'
        :issearch
        ? '${directory.path}/search_vehiclestatuereport.csv'
        : applyclicked
        ? '${directory.path}/Filter_vehiclestatuereport.csv'
        : '${directory.path}/vehiclestatuereport.csv';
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
      List<VehicleStatusReportData> data,
      List<ReportVehicleStatusFilter> filterdata,
      bool applyclicked,
      List<DatewiseTravelHoursDataItem> searchdata,
      List<VehStatusFilterSearchData> filtersearchdata,
      bool issearch) async {
    String csvData =
    convertDataToCsv(data, filterdata, applyclicked, searchdata,filtersearchdata, issearch);
    File csvFile = await saveCsvFile(csvData, applyclicked, issearch);
    //print("This is csv Filter data " + csvData);

    shareCsvFile(csvFile);
  }

  onSearchTextChanged(String? text) async {
    if (text!.isEmpty || text.length < 0) {
      setState(() {
        isSelected = false;
      });
      return;
    } else {
      if (text.isNotEmpty || text.length > 0) {
        setState(() {
          isSelected = true;
          searchClass.searchStr = text;
          searchData!.clear();
          filtersearchData!.clear();
        });
        (applyclick && isSelected)
            ? _mainBloc.add(VehStatusFilterSearchEvent(
          token: token,
          vendorId: vendoreSr,
          branchid: brancfSr,
          araino: arai,
          fromdate: fromDateController,
          fromTime: fromTime,
          toDate: toDateController,
          toTime: toTime,
          imeino: vwdvehicleno,
          searchText: searchClass.searchStr,
          pagenumber: pageNumber,
          pagesize: 200,
        ))
            : isSelected
            ? _mainBloc.add(SearchVehicleStatusEvent(
            token: token,
            vendorId: vendorid,
            branchid: branchid,
            araino: arai,
            fromdate: actualDate,
            fromTime: fromTime,
            toDate: actualDate,
            toTime: toTime,
            searchText: searchClass.searchStr,
            pagenumber: 1,
            pagesize: 200))
            : Text("Filter Search Error");
      }
    }
  }
}

class PdfInvoiceApi {
  static Future<File> generate(
      List<VehicleStatusReportData> pdflist,
      List<ReportVehicleStatusFilter> pdffilter,
      bool applyclicked,
      List<DatewiseTravelHoursDataItem> pdfsearch,
      List<VehStatusFilterSearchData>pdffiltersearchlist,
      bool issearch,
      var fromDateController,
      var toDateController,
      actualDate) async {
    final pdf = pw.Document();
    double fontsize = 8.0;

    DateTime current_date = DateTime.now();
    pdf.addPage(pw.MultiPage(
      // header: (pw.Context context) {
      //   return pw.Text("header");
      // },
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
              child: pw.Text("VEHICLE STATUS REPORT",
                  style: pw.TextStyle(
                      fontSize: 20.0, fontWeight: pw.FontWeight.bold))),
          pw.Center(
              child: pw.Text(
                  "Date :- ${fromDateController != null ? fromDateController :actualDate} - ${toDateController != null ? toDateController : actualDate}",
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
                          "Start Time",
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
                          "End Time",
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
                          "Vehicle Status",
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
                                applyclicked && issearch

                                // : issearch ?
                                    ?  pdffiltersearchlist[index].imei.toString()

                                    :   applyclicked
                                    ? pdffilter[index].imei.toString()
                                    : issearch
                                    ? pdfsearch[index].imei.toString()

                                    : pdflist[index].imei.toString(),
                                // applyclicked
                                //     ? pdffilter[index].imei.toString()
                                //     : issearch
                                //         ? pdfsearch[index].imei.toString()
                                //         : pdflist[index].imei.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                applyclicked && issearch

                                // : issearch ?
                                    ?  pdffiltersearchlist[index].vehicleregNo.toString()

                                    :   applyclicked
                                    ? pdffilter[index].vehicleregNo.toString()
                                    : issearch
                                    ? pdfsearch[index].vehicleregNo.toString()

                                    : pdflist[index].vehicleregNo.toString(),
                                // applyclicked
                                //     ? pdffilter[index].vehicleregNo.toString()
                                //     : issearch
                                //         ? pdfsearch[index]
                                //             .vehicleregNo
                                //             .toString()
                                //         : pdflist[index]
                                //             .vehicleregNo
                                //             .toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                applyclicked && issearch

                                // : issearch ?
                                    ?  pdffiltersearchlist[index].startTime.toString()

                                    :   applyclicked
                                    ? pdffilter[index].startTime.toString()
                                    : issearch
                                    ? pdfsearch[index].startTime.toString()

                                    : pdflist[index].startTime.toString(),
                                // applyclicked
                                //     ? pdffilter[index].startTime.toString()
                                //     : issearch
                                //         ? pdfsearch[index].startTime.toString()
                                //         : pdflist[index].startTime.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                applyclicked && issearch

                                // : issearch ?
                                    ?  pdffiltersearchlist[index].endTime.toString()

                                    :   applyclicked
                                    ? pdffilter[index].endTime.toString()
                                    : issearch
                                    ? pdfsearch[index].endTime.toString()

                                    : pdflist[index].endTime.toString(),
                                // applyclicked
                                //     ? pdffilter[index].endTime.toString()
                                //     : issearch
                                //         ? pdfsearch[index].endTime.toString()
                                //         : pdflist[index].endTime.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                applyclicked && issearch

                                // : issearch ?
                                    ?  pdffiltersearchlist[index].vehicleStatus.toString()

                                    :   applyclicked
                                    ? pdffilter[index].vehicleStatus.toString()
                                    : issearch
                                    ? pdfsearch[index].vehicleStatus.toString()

                                    : pdflist[index].vehicleStatus.toString(),
                                // applyclicked
                                //     ? pdffilter[index].vehicleStatus.toString()
                                //     : issearch
                                //         ? pdfsearch[index]
                                //             .vehicleStatus
                                //             .toString()
                                //         : pdflist[index]
                                //             .vehicleStatus
                                //             .toString(),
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
              itemCount:applyclicked && issearch?pdffiltersearchlist.length
                  :applyclicked
                  ? pdffilter.length
                  : issearch
                  ? pdfsearch.length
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
        name: applyclicked
            ? 'vehiclestatusFilterReport.pdf'
            : issearch
            ? 'vehiclestatusSearchReport.pdf'
            : 'vehiclestatusreport.pdf',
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
