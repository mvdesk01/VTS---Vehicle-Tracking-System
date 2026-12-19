import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/screen/HttpClientManager.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/alert/all_alert_master_response.dart';
import 'package:flutter_vts/model/report/search_overspeed_response.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/src/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import '../../model/date_wise_travel_history/date_wise_drivercode.dart';
import '../../model/date_wise_travel_history/date_wise_travel_filter.dart';
import '../../model/date_wise_travel_history/date_wise_travel_history.dart';
import '../../model/date_wise_travel_history/date_wise_travelfiltersearch.dart';
import '../../model/date_wise_travel_history/search_datewise_travel_history_response.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/over_speed_report_response.dart';
import '../../model/report/search_datewise_travel_history_response.dart';
import '../../model/report/vehicle_vsrno.dart';
import '../../model/searchString.dart';
import '../../util/constant.dart';
import '../../util/search_bar_field.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DateWiseTravelHistory extends StatefulWidget {
  const DateWiseTravelHistory({Key? key}) : super(key: key);

  @override
  _DateWiseTravelHistoryState createState() => _DateWiseTravelHistoryState();
}

class _DateWiseTravelHistoryState extends State<DateWiseTravelHistory> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  late bool isSearch = false;
  bool isData = false;
  List<DatewiseTravelHistoryData> pdfdatalist = [];
  List<DatewiseTravelFilterData> pdffilterlist = [];
  List<DatewiseTravelHistorySearchData> pdfsearchlist = [];
  List<DatewiseTravelHistoryData>? dwth = [];
  List<DatewiseTravelHistoryData>? datewisedata = [];
  List<DatewiseTravelFilterData>? dwthfilter = [];
  List<DatewiseTravelFilterData>? filterdata = [];
  List<DatewiseTravelHistorySearchData>? dwthsearch = [];
  List<DatewiseTravelHistorySearchData>? searchdata = [];
  List<DatewiseTravelHFSData>? dwthfiltersearch = [];
  List<DatewiseTravelHFSData>? filtersearchdata = [];
  List<DateWiseDriverCodeData>? datewisedrivercode = [];
  // List<VehicleVSrNoData>? datewisedrivercode = [];
  // List<VehicleVSrNoData>? osvfdata = [];
  bool isosvf = false;
  bool isvwd = false;
  var osvfvehno;
  var dwdcdeviceno;
  var osvfvehnolisttiletext;
  var vwdvehicleno;
  var vwdvehiclenolisttiletext;
  bool isdwdc = false;
  int value = 0;
  var foo=0;
  bool dataexport=false;
  bool searchexport=false;
  bool filterexport=false;
  bool filtersearchexport=false;
  int datapagenumber=1;
  int searchpagenumber=1;
  int filterpagenumber=1;
  int filtersearchpagenumber=1;
  int datatotalrecords =0;
  int searchtotalrecords =0;
  int filtertotalrecords = 0;
  int filtersearchtotalrecords = 0;
  bool isbranchsf=false;
  DateTime selectedDate = DateTime.now();
  DateTime selectedToDate = DateTime.now();
  var fromDateController,
      toDateController,
      fromTimeController,
      toTimeController,
      vehiclenumber;
  int vendorid = 1;
  int branchid = 1;
  int pagenumber = 1;
  int pagesize = 10;
  TextEditingController fromdateInput = TextEditingController();
  TextEditingController todateInput = TextEditingController();
  TextEditingController fromTimeInput = TextEditingController();
  TextEditingController toTimrInput = TextEditingController();
  String fromdate = "01-sep-2022";
  String arainonari = "arai";
  String todate = "30-sep-2022";
  String searchtext = "MH12";
  String fromtime = "06:30";
  String totime = "18:00";
  String searchtotime = "15:30";
  String vehiclelist = "86,76";
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  int pageNumber = 1;
  int pageSize = 200;
  var vendoreSr;
  bool isInsideOneCompany=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  late String userType1 = "";
  bool isBranchListOneItem=false;
  var osvfvendorelist;
  bool isvendoresf=false;
  late String srNo = "";
  late String vehicleRegNo = "";
  late String imeino = "ALL", branchName = "", userType = "", arai = "arai";
  final storage = FlutterSecureStorage();
  late String token = "";
  String superUser="";

  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  late int totalgeofenceCreateRecords = 0, deleteposition = 0;
  String actualDate="";
  bool isDataAvailable = false;
  bool applyclicked = false;
  List<String> items = List.generate(15, (index) => 'Item ${index + 1}');
  bool isfilter = false;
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
  List<String>branchname=[];
  List<int>branchId=[];
  var osvfbranchlist;
  String vehicledropdown = "";
  List list = [];
  List<String> vehicleno=[];
  List<String> Imeino=[];
  var brancfSr;
  late String branchnamee="";
  String branchdropdown = "";
  List branchlist=[];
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
  bool isvalue = false;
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
      fromDate = "01-sep-2022",
      toDate = "30-sep-2022",
      searchText = "";

  final HttpClient customClient = HttpClientManager().client;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getdataDT();
    getData();
    getdata();

    currentdatetime();
    setState(() {
      // isvalue = false;
    });

    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset ) {

        setState(() {

          if(foo==1){
            _mainBloc.add(DateWiseTravelHistoryEvent(
                token: token,
                vendorid: vendorid,
                branchid: branchid,
                arainonarai: arai,
                fromdate: actualDate,
                todate: actualDate,
                imeino: imeino,
                pageNumber: datapagenumber,
                pageSize: pageSize));
          }else if(foo==2){
            _mainBloc.add(SearchDatewiseTravelReportEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              arai: arai,
              fromDate: fromDateController ?? actualDate,
              todate: toDateController ?? actualDate,
              searchText: searchClass.searchStr,
              pagenumber: searchpagenumber,
              pagesize: pageSize,
            ));
          }else if(foo==3){
            _mainBloc.add(
                DateWiseTravelFilterEvent(
                    token: token,
                    vendorId: vendoreSr,
                    branchid: brancfSr,
                    arai: arai,
                    fromdate:
                    fromDateController,
                    todate:
                    toDateController,
                    vehiclelist: vwdvehicleno
                        .toString(),
                    pagenumber: filterpagenumber,
                    pagesize: pageSize));
          }
          else
          if(foo==4){
            _mainBloc.add(DateWiseTravelHFilterSearchEvent(
              token: token,
              vendorid: vendoreSr,
              branchid: brancfSr ??branchid ,
              arainonarai: arai,
              fromdate: fromDateController ,
              todate: toDateController,
              imeino: vwdvehicleno,
              searchtext: searchClass.searchStr,
              pageNumber: filtersearchpagenumber,
              pageSize: pageSize,
            ));
          }
          else
          {
            //getallbranch();
          }

          getdata();

        });
      }
    });
    _mainBloc = BlocProvider.of(context);
  }
  // @override
  // void dispose() {
  //   notificationController.dispose();
  //   super.dispose();
  // }
  getdataDT() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

    if (token != "" || vendorid != 0 || branchid != 0) {
      //print(token);
      // getallbranch();
      // getTravelSummaryFilter();
      setState(() {});
    } else {
      //print("null");
    }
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

    /*sharedPreferences = await SharedPreferences.getInstance();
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
    vendorName = sharedPreferences.getString("VendorName")!;
    branchnamee = sharedPreferences.getString("BranchName")!;*/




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
    getVehiclelist();
    getBranchlist();
    getallbranch();

    //print("...."+vendorid.toString());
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
  Future<String> getBranchlist() async {
    try {
      setState(() {
        //  _isLoading = true;
      });
      String url = "https://vtsgpsapiv2.m-techinnovations.com/api/Branch?VendorId=${vendorid}&PageNumber=${pageNumber}&PageSize=${pagesize}";

      //print(url);
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{

          'Authorization': "Bearer ${token}",
        },
      );
      //print(response.body);
      var resBody = json.decode(response.body);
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
        // _isLoading = true;
      });
      String url = Constant.vehiclelistUrl + "" + vendorid.toString() + "/" +
          branchid.toString();

      //print(url);
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{

          'Authorization': "Bearer ${token}",
        },
      );
      //print(response.body);
      var resBody = json.decode(response.body);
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
          //  _isLoading = false;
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

  getallbranch() {
    _mainBloc.add(DateWiseTravelHistoryEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        arainonarai: arai,
        fromdate: actualDate,
        todate: actualDate,
        imeino: imeino,
        pageNumber: pageNumber,
        pageSize: pageSize));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer() /*.getMenuDrawer(context)*/,
      appBar: AppBar(
        title: !isfilter ? Text("Date Wise Travel History") : Text("Filter"),
        actions: [
          GestureDetector(
            onTap: () {
              setState(() {
                isfilter = true;
                isSearch = false;
                searchController.text = "";
                todateInput.text = "";
                fromdateInput.text = "";
                fromTimeInput.text = "";
                toTimrInput.text = "";
                vwdvehiclenolisttiletext = "ALL";
                osvfbranchlist="-Select-";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;
                vwdvehicleno = "ALL";
                isfilter
                    ? _mainBloc.add(DateWiseDriverCodeEvent(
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
    //print("superUser----"+superUser.toString());
    vendorName = sharedPreferences.getString("VendorName")!;
    //print("branchid ${branchid}   Vendor id   ${vendorid}");

    ////print(""+vendorid.toString()+" "+branchid.toString()+" "+userName+" "+vendorName+" "+branchName+" "+userType);
    //print("" +
        vehicleRegNo.toString() +
        " " +
        imeino.toString() +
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

    if (token != "" ||
        vehicleRegNo != 0 ||
        imeino != 0 ||
        transDate != "" ||
        overSpeed != "") {*/
      // _getOverSpeedCreatedetail();
      getCompanylist();
 //   }
  }
  Future<String> getCompanylist() async {

    // String url = Constant.getLiveTrackingCompanyUrl;
    String url1  ="https://vtsgpsapiv2.m-techinnovations.com/api/VehicleWiseTravelHistoryReport/FillVendor";
    //print(url1);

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


    //print("--------------"+responseBody.length.toString());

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
    String url =
        Constant.getLiveTrackingBranchUrl + "" + vendoreSr.toString();

    //print(url);
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );

    var resBody = json.decode(response.body);

    //print(response.body);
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
      branchList = branchResponseFromJson(response.body).data!;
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
       // opacity: 0.5,
        color: Colors.white,
        progressIndicator: CircularProgressIndicator(
          backgroundColor: MyColors.appDefaultColorCode,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
        ),
        child: BlocListener<MainBloc, MainState>(
            listener: (context, state) {

              if (state is DateWiseDriverCodeLoadingState) {
                _isLoading=true;
                const Center(
                  child: CircularProgressIndicator(),
                );
              } else if (state is DateWiseDriverCodeLoadedState) {
                if (state.dmfdriverCoderesponse.data != null) {
                  //print("overspeed vehicle filter data is Loaded state");
                  setState(() {
                    _isLoading=false;
                    datewisedrivercode!.clear();
                    datewisedrivercode!.addAll(state.dmfdriverCoderesponse.data!);
                    //print("datewisedrivercode"+datewisedrivercode!.length.toString());
                  });

                }
                if(state.dmfdriverCoderesponse.succeeded==false){
                  setState(() {
                    _isLoading=false;
                  });
                  Fluttertoast.showToast(msg: "Vehicle not found",
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1);
                }
              } else if (state is DateWiseDriverCodeErorrState) {
                setState(() {
                  _isLoading=false;
                });
              }
              if (state is DateWiseTravelHFilterSearchLoadingState) {
                //print("Entering in DateWiseTravelHFilterSearchLoadingState");
                setState(() {
                  _isLoading = true;
                });
              } else if (state is DateWiseTravelHFilterSearchLoadedState) {
                //print("Entering in DateWiseTravelHFilterSearchLoadedState");
                if(state.datedisetravelhistoryresponse.data!=null){
                  if(applyclicked==true&&isSearch==true&&filtersearchexport==true){
                    _isLoading=false;
                    filtersearchdata!.clear();
                    filtersearchdata!.addAll(state.datedisetravelhistoryresponse.data!);

                    shareDeviceData(
                        datewisedata!,
                        dwthfilter!,
                        applyclicked,
                        searchdata!,
                        filtersearchdata!,
                        isSearch);
                    // await Share.shareFiles(files!);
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
                      filtersearchtotalrecords=state.datedisetravelhistoryresponse.totalRecords!;
                      //print("filtersearchtotalrecords"+filtersearchtotalrecords.toString());
                      dwthfiltersearch!.addAll(state.datedisetravelhistoryresponse.data!);
                      //print("dwfiltersearchlist"+ dwthfiltersearch!.length.toString());
                      foo=4;
                      filtersearchpagenumber++;
                    });
                  }


                }else if(state.datedisetravelhistoryresponse.data==null){
                  setState(() {
                    _isLoading=false;
                    Fluttertoast.showToast(msg: state.datedisetravelhistoryresponse.message!,
                        toastLength: Toast.LENGTH_SHORT,
                        timeInSecForIosWeb: 1);
                  });
                }

              } else if (state is DateWiseTravelHFilterSearchErrorState) {
                //print("Filter Search Datewise Travel Report ErrorState ");
                setState(() {
                  _isLoading = false;
                });
              }
              //! date wise travel history search data !! ----------
              if (state is SearchDatewiseTravelReportLoadingState) {
                //print("Entering in SearchDatewiseTravelReportLoadingState");
                setState(() {
                  _isLoading = true;
                });
              } else if (state is SearchDatewiseTravelReportLoadedState) {
                //print("Entering in SearchDatewiseTravelReportLoadedState");

                if (state.searchResponse.data != null) {
                  if(isSearch==true&&searchexport==true){
                    _isLoading=false;
                    searchdata!.clear();
                    searchdata!.addAll(state.searchResponse.data!);
                    shareDeviceData(
                        datewisedata!,
                        dwthfilter!,
                        applyclicked,
                        searchdata!,
                        filtersearchdata!,
                        isSearch);
                    // await Share.shareFiles(files!);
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
                      searchtotalrecords =state.searchResponse.totalRecords!;
                      dwthsearch!.addAll(state.searchResponse.data!);
                      //print("searchtotallist"+dwthsearch!.length.toString());
                      foo=2;
                      searchpagenumber++;
                    });
                  }


                } else
                if(state.searchResponse.data == null) {
                  setState(() {
                    _isLoading = false;
                    Fluttertoast.showToast(msg: state.searchResponse.message.toString(),
                        toastLength: Toast.LENGTH_SHORT,
                        timeInSecForIosWeb: 1);
                  });

                }
              } else if (state is SearchDatewiseTravelReportErrorState) {
                //print("Search Datewise Travel Report ErrorState ");
                setState(() {
                  _isLoading = false;
                });
              }
              // date wise travel history filter data !! ----------
              if (state is DateWiseTravelFilterLoadingState) {
                //print("Entering in DateWiseTravelFilterLoadingState");
                setState(() {
                  _isLoading = true;
                });
              } else if (state is DateWiseTravelFilterLoadedState) {
                //print("Entering in DateWiseTravelFilterLoadedState");
                if (state.dateWiseTravelFilterResponse.data != null) {
                  //print("Date wise travel filter data loaded");

                  if(applyclicked==true&&filterexport==true){
                    _isLoading=false;
                    filterdata!.clear();
                    filterdata!.addAll(state.dateWiseTravelFilterResponse.data!);
                    shareDeviceData(
                        datewisedata!,
                        filterdata!,
                        applyclicked,
                        dwthsearch!,
                        filtersearchdata!,
                        isSearch);
                    // await Share.shareFiles(files!);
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
                      filtertotalrecords = state.dateWiseTravelFilterResponse.totalRecords!;
                      //print("filtertotalrecords"+filtertotalrecords.toString());
                      dwthfilter!.addAll(state.dateWiseTravelFilterResponse.data!);
                      //print("dwthfilterlist"+dwthfilter!.length.toString());
                      foo=3;
                      filterpagenumber++;
                    });

                  }

                } else if(state.dateWiseTravelFilterResponse.data == null){
                  setState(() {
                    _isLoading = false;
                    Fluttertoast.showToast(msg: state.dateWiseTravelFilterResponse.message.toString(),
                        toastLength: Toast.LENGTH_SHORT,
                        timeInSecForIosWeb: 1);
                  });
                }
              } else if (state is DateWiseTravelFilterErrorState) {
                //print("Date wise travel filter data Error");
                setState(() {
                  _isLoading = false;
                });
              } else if (state is DateWiseTravelHistoryLoadingState) {
                //print("Entering in loading state");
                setState(() {
                  _isLoading = true;
                });
              } else if (state is DateWiseTravelHistoryLoadedState) {
                if (state.datedisetravelhistoryresponse.data != null) {
                  //print("Date wise travel data loaded");

                  if(dataexport==true){
                    _isLoading=false;
                    datewisedata!.clear();
                    datewisedata!.addAll(state.datedisetravelhistoryresponse.data!);

                    //print("if block");
                    shareDeviceData(
                        datewisedata!,
                        dwthfilter!,
                        applyclicked,
                        dwthsearch!,
                        filtersearchdata!,
                        isSearch);
                    // await Share.shareFiles(files!);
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
                      datatotalrecords = state.datedisetravelhistoryresponse.totalRecords!;
                      //print("datatotalrecords"+datatotalrecords.toString());
                      dwth!.addAll(state.datedisetravelhistoryresponse.data!);
                      //print("datalenght.."+dwth!.length.toString());
                      foo=1;
                      datapagenumber++;

                    });

                }else if(state.datedisetravelhistoryresponse.data==null){
                  setState(() {
                    _isLoading = false;
                    Fluttertoast.showToast(msg: state.datedisetravelhistoryresponse.message.toString(),
                        toastLength: Toast.LENGTH_SHORT,
                        timeInSecForIosWeb: 1);
                  });

                }

              } else if (state is DateWiseTravelHistoryErrorState) {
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

                                      if(isInsideOneCompany==false){
                                        toTimrInput.text = "";
                                        todateInput.text = "";
                                        fromTimeInput.text = "";
                                        fromdateInput.text = "";
                                        vwdvehiclenolisttiletext = "-Select-";
                                        osvfbranchlist="-Select-";
                                        osvfvendorelist="-select-";
                                        getdataDT();
                                        getData();
                                        getdata();

                                        currentdatetime();
                                        vwdvehiclenolisttiletext = "-Select-";
                                        osvfbranchlist="-Select-";
                                      }else{
                                         toTimrInput.text = "";
                                        todateInput.text = "";
                                        fromTimeInput.text = "";
                                        fromdateInput.text = "";
                                        vwdvehiclenolisttiletext = "-Select-";
                                        osvfbranchlist=branchnamee;
                                        osvfvendorelist=vendorName;
                                      }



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
                                        dwthfilter!.clear();
                                        searchController.text = "";
                                        //print("Applyy clicked");
                                        if (toDateController != null &&
                                            fromDateController != null &&
                                            vwdvehicleno != ""
                                        ) {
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
                                            //print("VendorName---"+vendorName.toString());
                                            //print("selectedVendorid---"+vendoreSr.toString());
                                            branchList.clear();
                                            osvfbranchlist="-Select-";
                                            vwdvehiclenolisttiletext="-Select-";
                                            datewisedrivercode!.clear();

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
                                              ? _mainBloc.add(DateWiseDriverCodeEvent(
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
                                itemCount: datewisedrivercode!.length,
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
                                             // vwdvehiclenolisttiletext);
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
                                        "From Date",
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
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate: DateTime(1950),
                                          lastDate: DateTime(2100));

                                      if (pickedDate != null) {
                                        //print(pickedDate);
                                        selectedDate=pickedDate;
                                        String fromDate = DateFormat(
                                            'dd-MMM-yyyy', 'en_US')
                                            .format(pickedDate);
                                        fromDate = fromDate.replaceRange(
                                            3,
                                            6,
                                            fromDate
                                                .substring(3, 6)
                                                .toLowerCase());
                                        fromDateController = fromDate;
                                        setState(() {
                                          fromdateInput.text =
                                              fromDateController;
                                        });
                                      } else {}
                                    },
                                    enabled: true,
                                    readOnly: true,
                                    controller:
                                    fromdateInput, // to trigger disabledBorder
                                    decoration:  InputDecoration(
                                      filled: true,
                                      fillColor: MyColors.whiteColorCode,
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(4)),
                                        borderSide: BorderSide(
                                            width: 1,
                                            color:
                                            MyColors.buttonColorCode),
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(4)),
                                        borderSide: BorderSide(
                                            width: 1,
                                            color: Colors.orange),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(4)),
                                        borderSide: BorderSide(
                                            width: 1,
                                            color:
                                            MyColors.textColorCode),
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
                                      focusedErrorBorder:
                                      OutlineInputBorder(
                                          borderRadius:
                                          BorderRadius.all(
                                              Radius.circular(4)),
                                          borderSide: BorderSide(
                                              width: 2,
                                              color: MyColors
                                                  .buttonColorCode)),
                                      hintText: actualDate,
                                      suffixIcon: Icon(
                                        Icons.calendar_today_outlined,
                                        size: 24,
                                        color: MyColors.dateIconColorCode,
                                      ),
                                      hintStyle: TextStyle(
                                          fontSize: 18,
                                          color: MyColors
                                              .blackColorCode),
                                      errorText: "",
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
                                        "To Date",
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
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate: DateTime(1950),
                                          lastDate: DateTime(2100));

                                      if (pickedDate != null) {
                                        //print(pickedDate);
                                        selectedToDate=pickedDate;
                                        String toDate = DateFormat(
                                            'dd-MMM-yyyy', 'en_US')
                                            .format(pickedDate);
                                        toDate = toDate.replaceRange(
                                            3,
                                            6,
                                            toDate
                                                .substring(3, 6)
                                                .toLowerCase());
                                        //print("toDate is Set-----------");
                                        toDateController = toDate;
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
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: MyColors.whiteColorCode,
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(4)),
                                        borderSide: BorderSide(
                                            width: 1,
                                            color:
                                            MyColors.buttonColorCode),
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(4)),
                                        borderSide: BorderSide(
                                            width: 1,
                                            color: Colors.orange),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(4)),
                                        borderSide: BorderSide(
                                            width: 1,
                                            color:
                                            MyColors.textColorCode),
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
                                      focusedErrorBorder:
                                      OutlineInputBorder(
                                          borderRadius:
                                          BorderRadius.all(
                                              Radius.circular(4)),
                                          borderSide: BorderSide(
                                              width: 2,
                                              color: MyColors
                                                  .buttonColorCode)),
                                      hintText: actualDate,
                                      suffixIcon: Icon(
                                        Icons.calendar_today_outlined,
                                        size: 24,
                                        color: MyColors.dateIconColorCode,
                                      ),
                                      hintStyle: TextStyle(
                                          fontSize: 18,
                                          color: MyColors
                                              .blackColorCode),
                                      errorText: "",
                                    ),
                                    // controller: _passwordController,
                                    // onChanged: _authenticationFormBloc.onPasswordChanged,
                                    obscureText: false,
                                  ),
                                ),
                              ],
                            )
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
              child: Column(children: [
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
                                  // isexportclick=true;
                                  // final result = await FilePicker.platform
                                  //     .pickFiles(
                                  //         type: FileType.custom,
                                  //         allowedExtensions: ['pdf']);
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

                                      if(applyclicked==true&&isSearch==true&&filtersearchexport==true){

                                        _mainBloc.add(DateWiseTravelHFilterSearchEvent(
                                          token: token,
                                          vendorid: vendoreSr,
                                          branchid: brancfSr ??branchid ,
                                          arainonarai: arai,
                                          fromdate: fromDateController ,
                                          todate: toDateController,
                                          imeino: vwdvehicleno,
                                          searchtext: searchClass.searchStr,
                                          pageNumber: 1,
                                          pageSize: 50000,
                                        ));



                                      }else if(applyclicked==true&&filterexport==true){

                                        _mainBloc.add(
                                            DateWiseTravelFilterEvent(
                                                token: token,
                                                vendorId: vendoreSr,
                                                branchid: brancfSr,
                                                arai: arai,
                                                fromdate:
                                                fromDateController,
                                                todate:
                                                toDateController,
                                                vehiclelist: vwdvehicleno
                                                    .toString(),
                                                pagenumber: 1,
                                                pagesize: 50000));


                                      }else
                                      if(isSearch==true&&searchexport==true){
                                        _mainBloc.add(SearchDatewiseTravelReportEvent(
                                          token: token,
                                          vendorid: vendorid,
                                          branchid: branchid,
                                          arai: arai,
                                          fromDate: fromDateController ?? actualDate,
                                          todate: toDateController ?? actualDate,
                                          searchText: searchClass.searchStr,
                                          pagenumber: 1,
                                          pagesize: 50000,
                                        ));
                                      }else
                                        _mainBloc.add(DateWiseTravelHistoryEvent(
                                            token: token,
                                            vendorid: vendorid,
                                            branchid: branchid,
                                            arainonarai: arai,
                                            fromdate: actualDate,
                                            todate: actualDate,
                                            imeino: imeino,
                                            pageNumber: 1,
                                            pageSize: 50000));
                                    }
                                    else {
                                      Fluttertoast.showToast(msg: "From Date and To Date should be same",
                                          toastLength: Toast.LENGTH_SHORT,
                                          timeInSecForIosWeb: 1);


                                    }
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
                                      color: MyColors
                                          .analyticActiveColorCode,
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
                        /* GestureDetector(
                                onTap: () async {
                                  pdfdatalist.clear();
                                  pdfdatalist.addAll(dwth!);
                                  pdffilterlist.clear();
                                  pdffilterlist.addAll(dwthfilter!);
                                  pdfsearchlist.clear();
                                  pdfsearchlist.addAll(dwthsearch!);
                                  setState(() {});
                                  var status = await Permission.storage.status;
                                  if (await Permission.storage
                                      .request()
                                      .isGranted) {
                                    final pdfFile =
                                        await PdfInvoiceApi.generate(
                                            pdfdatalist,
                                            pdffilterlist,
                                            applyclicked,
                                            pdfsearchlist,
                                            isSearch,
                                            fromDateController,
                                            toDateController);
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
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(20))),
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
                          controller: searchController,
                          onChanged: onSearchTextChanged),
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
                                Text("From Date  ",
                                    style: TextStyle(fontSize: 18)),
                                Padding(
                                  padding:
                                  const EdgeInsets.only(left: 10.0),
                                  child: Text(" -  To Date",
                                      style: TextStyle(fontSize: 18)),
                                ),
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
                              padding: EdgeInsets.only(top: 10),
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
                                            style:
                                            TextStyle(fontSize: 18)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      (applyclicked&&isSearch)
                          ? BlocBuilder<MainBloc, MainState>(
                          builder: (context, state) {
                            return Text(
                              dwthfiltersearch!.isEmpty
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
                              dwthfilter!.isEmpty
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
                              dwthsearch!.isEmpty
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
                              dwth!.isEmpty
                                  ? ""
                                  : datatotalrecords.toString() +
                                  " Records found",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold),
                            );
                          }),
                      (applyclicked&&isSearch)
                          ? dwthfiltersearch!.isEmpty
                          ? Center(
                          child: Text(
                            " ",
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w500),
                          ))
                      // : _isLoading
                      //     ? Center(
                      //         child:
                      //             Text("Wait data is Loading.."))
                          : Padding(
                          padding: const EdgeInsets.only(
                              top: 20.0),
                          child:
                          BlocBuilder<MainBloc, MainState>(
                              builder: (context, state) {
                                return ListView.builder(
                                    shrinkWrap: true,
                                    controller:
                                    vehicleRecordController,
                                    itemCount: dwthfiltersearch!.length,
                                    itemBuilder:
                                        (context, index) {
                                      var sr = index + 1;
                                      var article =
                                      dwthfiltersearch![index];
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
                                                                  style:
                                                                  TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article.vehicleRegNo!,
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
                                                                  style:
                                                                  TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article.transTime!,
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
                                                                  "DistanceTravel",
                                                                  style:
                                                                  TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article.distancetravel!,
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
                                                        /*Expanded(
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
                                                                  style:
                                                                  TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article.address!,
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
                          ? dwthfilter!.isEmpty
                          ? Center(
                          child: Text(
                            " ",
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w500),
                          ))
                      // : _isLoading
                      //     ? Center(
                      //        child:
                      //             Text("Wait data is Loading.."))
                          : Padding(
                          padding: const EdgeInsets.only(
                              top: 20.0),
                          child:
                          BlocBuilder<MainBloc, MainState>(
                              builder: (context, state) {
                                return ListView.builder(
                                    shrinkWrap: true,
                                    controller:
                                    vehicleRecordController,
                                    itemCount: dwthfilter!.length,
                                    itemBuilder:
                                        (context, index) {
                                      var sr = index + 1;
                                      var article =
                                      dwthfilter![index];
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
                                                                  style:
                                                                  TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article.vehicleRegNo!,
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
                                                                  style:
                                                                  TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article.transTime!,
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
                                                                  "DistanceTravel",
                                                                  style:
                                                                  TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article.distancetravel!,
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
                                                        /*Expanded(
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
                                                                  style:
                                                                  TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article.address!,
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
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    });
                              }))
                          : !isSearch
                          ? Padding(
                          padding:
                          const EdgeInsets.only(top: 20.0),
                          child: BlocBuilder<MainBloc, MainState>(
                              builder: (context, state) {
                                return ListView.builder(
                                    shrinkWrap: true,
                                    controller:
                                    vehicleRecordController,
                                    itemCount: dwth!.length,
                                    itemBuilder: (context, index) {
                                      var sr = index + 1;
                                      var article = dwth![index];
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
                                                                "Trans Date",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .transDate!,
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
                                                                  "Trans Time",
                                                                  style: TextStyle(
                                                                      color:
                                                                      MyColors.textprofiledetailColorCode,
                                                                      fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article
                                                                      .transTime!,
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
                                                                "Speed",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .speed!,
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
                                                                  "Distance Travel",
                                                                  style: TextStyle(
                                                                      color:
                                                                      MyColors.textprofiledetailColorCode,
                                                                      fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article
                                                                      .distancetravel!,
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
                                                        /*  Expanded(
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
                                                                "Longitude",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .longitude!,
                                                                style: TextStyle(
                                                                    color: MyColors.text5ColorCode,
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
                                                                      color:
                                                                      MyColors.textprofiledetailColorCode,
                                                                      fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article
                                                                      .address!,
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
                              }))
                          : dwthsearch!.isEmpty
                          ? Center(
                          child: Text(
                            "",
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w500),
                          ))
                      //         : _isLoading
                      //             ? Center(
                      //                 child: Text(
                      //                     "Wait data is Loading.."))
                          : Padding(
                          padding: const EdgeInsets.only(
                              top: 20.0),
                          child: BlocBuilder<MainBloc, MainState>(builder: (context, state) {
                            return ListView.builder(
                                shrinkWrap: true,
                                controller:
                                vehicleRecordController,
                                itemCount:
                                dwthsearch!.length,
                                itemBuilder:
                                    (context, index) {
                                  var sr = index + 1;
                                  var article =
                                  dwthsearch![index];
                                  return Card(
                                    margin:
                                    EdgeInsets.only(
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
                                      width:
                                      MediaQuery.of(
                                          context)
                                          .size
                                          .width,
                                      decoration:
                                      BoxDecoration(
                                        borderRadius: BorderRadius
                                            .all(Radius
                                            .circular(
                                            10)),
                                      ),
                                      child:
                                      SingleChildScrollView(
                                        // controller: overSpeedScrollController,
                                        child: Padding(
                                          padding: const EdgeInsets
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
                                                    top:
                                                    15.0,
                                                    bottom:
                                                    15),
                                                child:
                                                Row(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.spaceAround,
                                                  children: [
                                                    Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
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
                                                        child: Column(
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
                                                child:
                                                Row(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.spaceAround,
                                                  children: [
                                                    Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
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
                                                        child: Column(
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
                                                child:
                                                Row(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.spaceAround,
                                                  children: [
                                                    Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "Speed",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.speed.toString(),
                                                            style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                          ),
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
                                                child:
                                                Row(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.spaceAround,
                                                  children: [
                                                    /* Expanded(
                                                      child:
                                                      Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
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
                                                        child: Column(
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
                          })),
                    ],
                  ),
                ),
              ]),
            )));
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
      _mainBloc.add(
          DateWiseTravelFilterEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arai,
              fromdate:
              fromDateController,
              todate:
              toDateController,
              vehiclelist: vwdvehicleno
                  .toString(),
              pagenumber: pageNumber,
              pagesize: pageSize));
      setState(() {
        isfilter = false;
        applyclicked = true;
      });
    }

  }
  String convertDataToCsv(
      List<DatewiseTravelHistoryData> deviceData,
      List<DatewiseTravelFilterData> filterdata,
      bool applyclicked,
      List<DatewiseTravelHistorySearchData> searchdata,
      List<DatewiseTravelHFSData> dwthfiltersearch,
      bool issearch) {
    List<List<dynamic>> rows = [];
    // Add headers
    applyclicked && isSearch
        ?  rows.add(["Datewise Travel History Filter Search"])
        :applyclicked
        ? rows.add(["Datewise Travel History Filter"])
        : isSearch
        ? rows.add(["Datewise Travel History Search"])
        : rows.add(["Datewise Travel History"]);
    rows.add([
      "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
    ]);
    rows.add([
      'VehicleRegNo'
          'IMEINo',
      'Trans date',
      'TranseTime',
      'Speed',
      'Distance Travel',
      'Latitude',
      'Longitude',
      'Adress'
    ]);

    // Add data rows
    if(applyclicked && isSearch){
      for (var fitem in dwthfiltersearch) {
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.toString());
        rows.add([
          fitem.vehicleRegNo,
          fitem.imeino,
          fitem.transDate,
          fitem.transTime.toString(),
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
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.toString());
        rows.add([
          fitem.vehicleRegNo,
          fitem.imeino,
          fitem.transDate,
          fitem.transTime.toString(),
          fitem.speed,
          fitem.distancetravel,
          fitem.latitude,
          fitem.longitude,
          fitem.address,
        ]);
      }
    } else if (isSearch) {
      for (var item in searchdata) {
        // //print("This is filter lenght");
        //print("Search data" + searchdata.toString());
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transTime,
          item.transTime.toString(),
          item.speed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address,
        ]);
      }
    } else {
      for (var item in deviceData) {
        // //print("This is filter lenght");
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime.toString(),
          item.speed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address,
        ]);
      }
    }
    return csv.encode(rows);
  //  return ListToCsvConverter().convert(rows);
  }

  Future<File> saveCsvFile(
      String csvFilterData, bool applyclicked, bool issearch) async {
    final directory = await getTemporaryDirectory();
    final filePath =
    applyclicked && isSearch
        ? '${directory.path}/filtersearch_datewisetravelhist.csv'
        :isSearch
        ? '${directory.path}/search_datewisetravelhist.csv'
        : applyclicked
        ? '${directory.path}/Filter_datewisetravelhist.csv'
        : '${directory.path}/datewisetravelhist.csv';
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
      List<DatewiseTravelHistoryData> deviceData,
      List<DatewiseTravelFilterData> filterdata,
      bool applyclicked,
      List<DatewiseTravelHistorySearchData> searchdata,
      List<DatewiseTravelHFSData> dwthfiltersearch,
      bool issearch) async {
    String csvData = convertDataToCsv(
        deviceData, filterdata, applyclicked, searchdata,dwthfiltersearch, issearch);
    File csvFile = await saveCsvFile(csvData, applyclicked, issearch);
    //print("This is csv Filter data " + csvData);

    shareCsvFile(csvFile);
  }

  onSearchTextChanged(String text) async {
    if (text.isEmpty) {
      setState(() {
        isSearch = false;
      });
      return;
    } else {
      setState(() {
        isSearch = true;
        searchClass.searchStr = text;
        dwthsearch!.clear();
        dwthfiltersearch!.clear();
      });
      (applyclicked && isSearch)
          ? _mainBloc.add(DateWiseTravelHFilterSearchEvent(
        token: token,
        vendorid: vendoreSr,
        branchid: brancfSr ??branchid ,
        arainonarai: arai,
        fromdate: fromDateController ,
        todate: toDateController,
        imeino: vwdvehicleno,
        searchtext: searchClass.searchStr,
        pageNumber: pageNumber,
        pageSize: pageSize,
      ))
          : isSearch
          ? _mainBloc.add(SearchDatewiseTravelReportEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        arai: arai,
        fromDate: fromDateController ?? actualDate,
        todate: toDateController ?? actualDate,
        searchText: searchClass.searchStr,
        pagenumber: pageNumber,
        pagesize: pageSize,
      ))
          : Text("Went wrong in filter search");
    }
  }
}

class PdfInvoiceApi {
  static Future<File> generate(
      List<DatewiseTravelHistoryData> pdflist,
      List<DatewiseTravelFilterData> pdffilter,
      bool applyclicked,
      List<DatewiseTravelHistorySearchData> pdfsearch,
      bool issearch,
      var fromDateController,
      var toDateController) async {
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
      pageFormat: PdfPageFormat.a5,
      build: (pw.Context context) {
        return <pw.Widget>[
          pw.Center(
              child: pw.Text("DATE WISE TRAVEL HISTORY",
                  style: pw.TextStyle(
                      fontSize: 20.0, fontWeight: pw.FontWeight.bold))),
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
                                    ? pdffilter[index].imeino.toString()
                                    : issearch
                                    ? pdfsearch[index].imeino.toString()
                                    : pdflist[index].imeino.toString(),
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
                                    ? pdffilter[index].transTime.toString()
                                    : issearch
                                    ? pdfsearch[index].transTime.toString()
                                    : pdflist[index].transTime.toString(),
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
                                    ? pdffilter[index].speed.toString()
                                    : issearch
                                    ? pdfsearch[index].speed.toString()
                                    : pdflist[index].speed.toString(),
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
                                    ? pdffilter[index].distancetravel.toString()
                                    : issearch
                                    ? pdfsearch[index]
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
                            width: 20,
                            child: pw.Text(
                                applyclicked
                                    ? pdffilter[index].latitude.toString()
                                    : issearch
                                    ? pdfsearch[index].latitude.toString()
                                    : pdflist[index].latitude.toString(),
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
                                    ? pdffilter[index].longitude.toString()
                                    : issearch
                                    ? pdfsearch[index].longitude.toString()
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
              itemCount: applyclicked
                  ? pdffilter.length
                  : issearch
                  ? pdfsearch.length
                  : pdflist.length),
        ];
      },
    ));

    return PdfApi.saveDocument(
        name: applyclicked
            ? 'DateWiseFilterReport.pdf'
            : issearch
            ? 'DateWiseSearchReport.pdf'
            : 'DateWiseReport.pdf',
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
