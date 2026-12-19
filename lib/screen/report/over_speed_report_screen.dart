import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_vts/model/Driver_Master/driver_master_filter.dart';
import 'package:flutter_vts/model/report/overspeed_filter.dart';
import 'package:flutter_vts/screen/onboarding/OnboardingScreen.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:loading_overlay/loading_overlay.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';

import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/report/search_overspeed_response.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:file_picker/src/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/over_speed_report_response.dart';
import '../../model/report/overspeed_filtersearch.dart';
import '../../model/report/overspeed_vehicle_filter.dart';
import '../../model/report/vehicle_vsrno.dart';
import '../../model/searchString.dart';
import '../../util/constant.dart';
import '../../util/search_bar_field.dart';
import 'package:csv/csv.dart';
import 'package:flutter_vts/model/report/overspeed_filter.dart';
import 'package:flutter_vts/model/report/overspeed_filter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:flutter_vts/model/report/overspeed_filter.dart';

import '../HttpClientManager.dart';
class OverSpeedReportScreen extends StatefulWidget {
  const OverSpeedReportScreen({Key? key}) : super(key: key);

  @override
  _OverSpeedReportScreenState createState() => _OverSpeedReportScreenState();
}

class _OverSpeedReportScreenState extends State<OverSpeedReportScreen> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  bool isvalue = false;
  bool isosvf = false;
  var osvfvehno;
  var osvfvehnolisttiletext;
  var osvfbranchlist;
  bool isvwd = false;
  var vwdvehicleno;
  var vwdvehiclenolisttiletext;
  bool isbranchsf=false;
  var brancfSr;
  List<OSFilterData>? osvfdata = [];
  bool dataexport=false;
  bool searchexport=false;
  bool filterexport=false;
  bool filtersearchexport=false;
  var vendoreSr;
  var osvfvendorelist;
  bool isvendoresf=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  final _text = TextEditingController();
  bool _validate = false;
  bool isBranchListOneItem=false;
  // List<VehicleVSrNoData>? osvfdata = [];
  bool ispopup = false;
  bool isSelected = false;
  bool _isLoading = false;
  bool filterdata=false;
  late MainBloc _mainBloc;
  int pageNumber = 1;
  int pageSize = 200;
  int srNo = 1;
  int value = 0;
  int searchpagenumber=1;
  int searchtotalrecords=1;
  int datatotalrecord = 1;
  String vehicleRegNo = "";
  String branchName = "", userType = "";
  String imeino = "ALL";
  var article;
  int pagesize = 10;
  DateTime selectedDate = DateTime.now();
  DateTime selectedToDate = DateTime.now();
  var fromDateController , toDateController, vehiclenumber;
  int vendorid = 1;
  int branchid = 1;
  int pageNumber1=1;
  String vendorname="";
  TextEditingController fromdateInput = TextEditingController();
  TextEditingController todateInput = TextEditingController();
  TextEditingController fromTimeInput = TextEditingController();
  TextEditingController toTimrInput = TextEditingController();
  String fromdate = "01-sep-2022";
  String arainonari = "nonarai";
  String arai = "nonarai";
  String todate = "30-sep-2022";
  String searchtext = "MH12";
  String fromtime = "06:30";
  String totime = "18:00";
  String searchtotime = "15:30";
  String vehiclelist = "86,76";
  //late SharedPreferences sharedPreferences;
  final storage = FlutterSecureStorage();

  late String token = "";
  var filgroupbydate="";
  var filgroupbyvehicle="";
  var filtotaltraveldist="";
  var filsearchgroupbydate="";
  var filsearchgroupbyvehicle="";
  var filsearchtotaltraveldist="";
  var searchogroupbydate="";
  var searchogroupbyvehicle="";
  var searchototaltraveldist="";
  List<OverSpeeddDetail>? overspeedlist = [];
  List<OverSpeeddDetail>? Eoverspeedlist = [];
  List<OSTotalTime> ?timeData=[];
  List<Data> fildatalist=[];
  List<GroupByfilDateTotal>?groupbyfildatetotal=[];
  List<GroupByVehicleRegesterNoTotal>?groupbyvehfildatetotal=[];
  List<DataForSearch>? filsearchlist=[];
  List<searchOverspeedData>searchoverlist=[];
  List<OverSpeedFilterDetail>? overspeedfilterdetail = [];
  List<OverSpeedFilterDetail>? Eoverspeedfilterdetail = [];
  List<OverSpeeddDetailItem>? searchData = [];
  List<OverSpeeddDetailItem>? EsearchData = [];
  List<OverSpeedFilterSearchData>? filtersearchData = [];
  List<OverSpeedFilterSearchData>? EfiltersearchData = [];
  List<OverSpeeddDetail> pdfdatalist = [];
  List<OverSpeedFilterDetail> pdffilterlist = [];
  List<OverSpeeddDetailItem> pdfsearchlist = [];
  List<OverSpeedFilterSearchData>pdffiltersearch=[];
  List list = [];
  List branchlist=[];
  List vendorlist=[];
  String branchdropdown = "";
  String vendordropdown ="";
  List<String> vehicleno=[];
  List<String>branchname=[];
  List<int>branchId=[];
  List<String>VendorName=[];
  List<int>vendoreId=[];
  List<String> Imeino=[];
  String vehicledropdown = "";
  bool isfilter = false;
  String actualDate="";
  var groupbydate="";
  var datalen;
  var vehdatalen;
  var maindate;
  var vehmaindate;
  var date;
  var foo=0;
  bool isInsideOneCompany=false;
  bool isVendorcontainerselected = false;
  var filtersearchtotalrecords;
  int filtersearchpagenumber=1;
  var filtertotalrecords;
  int filterpagenumber=1;
  int transdatelist=0;
  var fildate="";
  var groupbyvehicle="";
  var totaltraveldist="";
  List<String> datewisedate=[];
  List vehwisedate=[];
  var vendoritems = [
    'MTECH company',
    'M-Phasis',
    'Info',
    'M&M',
  ];
  String superUser="";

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
  // bool isvalue = false;

  // late bool isSearch = false;
  late int totalgeofenceCreateRecords = 0, deleteposition = 0;
  SearchStringClass searchClass = SearchStringClass(searchStr: '');

  bool isDataAvailable = false;
  List<String> items = List.generate(15, (index) => 'Item ${index + 1}');
  bool applyclicked = false;
  var total;
  int totalpages=0;
  int overspeeddatapageno=1;
  int filtertotalpages=0;
  int searchtotalpages=0;
  late String branchnamee="";
  OverSpeedFilter overspeedfiler=new OverSpeedFilter();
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

  late String userType1 = "";

  final HttpClient customClient = HttpClientManager().client;
  @override
  void dispose() {
    todateInput.dispose();
    super.dispose();
  }

  String formatDuration(String durationString) {
    List<String> components = durationString.split(', ');

    int hours = int.parse(components[0].split(' ')[0]);
    int minutes = int.parse(components[1].split(' ')[0]);
    int seconds = int.parse(components[2].split(' ')[0]);

    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String durationString =
  ostotalhrs.toString() == "" ? "" : "585 Hours, 45 Minutes, 02 Seconds";
  // List<OverSpeeddSearchDetail>? overspeedsearchlist = [];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer() /*.getMenuDrawer(context)*/,
      appBar: AppBar(
        title: !isfilter ? Text("OVERSPEED REPORT") : Text("Filter"),
        actions: [
          GestureDetector(
            onTap: () {
              setState(() {
                isfilter = true;
                isSelected = false;
                searchController.text = "";
                todateInput.text = "";
                fromdateInput.text = "";
                osvfbranchlist="-Select-";
                vwdvehiclenolisttiletext = "ALL";
                vwdvehicleno="ALL";
                osvfvehnolisttiletext = "-Select-";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;
                ispopup = true;
                isfilter
                    ? _mainBloc.add(OverSpeedVehicleFilterEvent(
                    token: token, vendorId: vendorid, branchId: branchid))
                    : Text("Driver code not loaded");
              });
              getBranchList(
                  vendoreSr);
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

  @override
  void initState() {
    super.initState();

    getdata();
    getData();
    currentdatetime();
    getVendorelist();
    getdataOS();
    // setState(() {});
    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {
        if(foo==1){
          _mainBloc.add(OverSpeedEvents(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              arai: arainonari,
              fromDate: actualDate,
              toDate: actualDate,
              imeno: imeino,
              pagenumber: overspeeddatapageno,
              pagesize: 200));
        }else
        if(foo==2){
          _mainBloc.add(SearchOverSpeedCreateEvents(
              token: token,
              vendorId: vendorid,
              barnchId: branchid,
              arainonarai: arai,
              fromDate: actualDate,
              toDate: actualDate,
              searchText: searchClass.searchStr,
              pageNumber: searchpagenumber,
              pageSize: 200));
        }else
        if(foo==3){
          _mainBloc.add(OverSpeedFilterEvents(
            token: token,
            vendorid: vendoreSr,
            branchid: brancfSr,
            arai: arai,
            fromDate:
            fromDateController == null
                ? ""
                : fromDateController,
            toDate: toDateController == null
                ? ""
                : toDateController,
            vehiclelist: vwdvehicleno,
            pagenumber: filterpagenumber,
            pagesize: 200,
          ));
        }else if(foo==4){
          _mainBloc.add(OverSpeedFilterSearchEvents(
              token: token,
              vendorId: vendoreSr,
              barnchId: brancfSr,
              arainonarai: arai,
              fromDate: fromDateController,
              toDate: toDateController,
              imeino: vwdvehicleno,
              searchText: searchClass.searchStr,
              pageNumber: filtersearchpagenumber,
              pageSize: pageSize));

        }

        setState(() {
        });
      }
    });
    _mainBloc = BlocProvider.of(context);

  }

  getdataOS() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");
    if (token != "" || vendorid != 0 || branchid != 0) {
      //print(token);
      getallbranch();
      setState(() {});
    } else {
      //print("null");
    }
  }

  currentdatetime(){
    var now = DateTime.now();
    var formatterDate = DateFormat('dd-MMM-yyyy', 'en_US'
    );
    var formatterTime = DateFormat('H:mm');

    actualDate = formatterDate.format(now).toLowerCase();
    //actualTime = formatterTime.format(now);
    //print("actual date"+actualDate);
    //  //print ("actual time" +actualTime);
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

    String? vendorNamee1 = await storage.read(key: 'VendorName');
    vendorName=vendorNamee1!;
    String? branchNamee1 = await storage.read(key: 'BranchName');
    branchnamee=branchNamee1!;

    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;
   // vendorName = sharedPreferences.getString("VendorName")!;
   // branchnamee = sharedPreferences.getString("BranchName")!;
  //  superUser = sharedPreferences.getString("superUser")!;
    //print("superUser----"+superUser.toString());
    //print("branchnamee name.."+branchnamee);
    vendoritems.clear();
    vendoritems.add(vendorname);
    branchitems.clear();
    branchitems.addAll(branchname);
    vendoreSr=vendorid;
    brancfSr=branchid;
    vwdvehicleno="ALL";
    fromDateController=actualDate;
    toDateController=actualDate;
    getCompanylist();

    getVehiclelist();
    getBranchlist();
    // getBranchList( vendorid);
    // _vehicleMaster();

    //print("...."+vendorid.toString());
  }
  Future<String> getCompanylist() async {

    // String url = Constant.getLiveTrackingCompanyUrl;
    String url1  ="https://vtsgpsapiv2.m-techinnovations.com/api/VehicleWiseTravelHistoryReport/FillVendor";
    //print(url1);

    /*final response = await http.get(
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
  getallbranch()   {
    _mainBloc.add(OverSpeedEvents(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        arai: arainonari,
        fromDate: actualDate,
        toDate: actualDate,
        imeno: imeino,
        pagenumber: pageNumber,
        pagesize: 200));

    Future.delayed(const Duration(seconds: 3),(){
      int totalpagess= totalpages;
      //print("totalpages.."+totalpages.toString());
      if(totalpages>1){
        for(int i=2;i<=totalpagess;i++)
        {
          Future.delayed(const Duration(seconds: 0),()
          {
            //print("api calling--------------" + i.toString());
            // getOverspeed(i);
          });
        }

      }

    });
  }
  getOverspeed(pageNumber){
    _mainBloc.add(OverSpeedEvents(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        arai: arainonari,
        fromDate: actualDate,
        toDate: actualDate,
        imeno: imeino,
        pagenumber: pageNumber,
        pagesize: 200));
  }
  getfilteroverspeed(pageNumber1){
    _mainBloc.add(OverSpeedFilterEvents(
      token: token,
      vendorid: vendorid,
      branchid: branchid,
      arai: arai,
      fromDate:
      fromDateController == null
          ? ""
          : fromDateController,
      toDate: toDateController == null
          ? ""
          : toDateController,
      vehiclelist: osvfvehno,
      pagenumber: pageNumber,
      pagesize: 200,
    ));
  }

  getdata() async {

    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");
    String? userTypee = await storage.read(key: 'UserType');
    userType1=userTypee!;
   /* sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
      //print("token ${token}");
    }

    if (sharedPreferences.getString("UserType") != null) {
      userType1 = sharedPreferences.getString("UserType")!;
    }*/

    //print("branchid ${branchid}   Vendor id   ${vendorid}");

    if (token != "" ||
        vehicleRegNo != 0 ||
        imeino != 0 ||
        transDate != "" ||
        overSpeed != "") {
      // _getOverSpeedCreatedetail();
    }
  }
  Future<String> getBranchlist() async {
    try {
      setState(() {
        //  _isLoading = true;
      });
      String url1 = "https://vtsgpsapiv2.m-techinnovations.com/api/Branch?VendorId=${vendorid}&PageNumber=${pageNumber}&PageSize=${pagesize}";

      //print(url1);
    /*  final response = await http.get(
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


  Future<String> getVendorelist() async {
    try {
      setState(() {
        //  _isLoading = true;
      });
      // String url = "https://vtsgpsapiv2.m-techinnovations.com/api/Branch?VendorId=${vendorid}&PageNumber=${pageNumber}&PageSize=${pagesize}";
      String url1="https://vtsgpsapiv2.m-techinnovations.com/api/Vendors?PageNumber=${pageNumber}&PageSize=${pagesize}";
      //print("vendorelist"+url1.toString());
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



      //print("vendorelist response body"+responseBody);
      var resBody = json.decode(responseBody);

      setState(() {
        vendordropdown = resBody['data'][0]['vendorName'];
        vendorlist = resBody['data'];
        //  _isLoading = false;
      });

      //print("vendorlist legth 1 ${vendorlist.length}");

      for (int i = 0; i <= vendorlist.length; i++) {
        //print("vendorlist legth ${resBody['data'][i]['vendorName']}");
        //print("branchid legth ${resBody['data'][i]['srNo']}");
        VendorName.add(resBody['data'][i]['vendorName']);
        vendoreId.add(resBody['data'][i]['srNo']);
        //print("vendorName list" + VendorName.toString());
        //print("vendorName sr no*****"+vendoreId.toString());
      }
      //print("branch sr no----------"+vendoreId.length.toString());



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
      String url1 = Constant.vehiclelistUrl + "" + vendorid.toString() + "/" +
          branchid.toString();

      //print(url1);
      /*final response = await http.get(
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
            if (state is OverSpeedVehicleFilterLoadingState) {
              _isLoading=true;
              const Center(
                child: CircularProgressIndicator(),
              );
            } else if (state is OverSpeedVehicleFilterLoadedState) {
              if (state.overspeedvehiclefilterresponse.data != null) {
                //print("overspeed vehicle filter data is Loaded state");
                setState(() {
                  _isLoading=false;
                  osvfdata!.clear();
                  osvfdata!.addAll(state.overspeedvehiclefilterresponse.data!);
                });

                // overspeedfilter!.addAll(state.overspeedFilter.data!);
                osvfdata!.forEach((element) {
                  // //print("Overspeed vehicle filter element is Printed");
                });
              }
              if(state.overspeedvehiclefilterresponse.succeeded==false)
              {
                setState(() {
                  _isLoading=false;
                });
                Fluttertoast.showToast(msg: "Vehicle Not fount ",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              }
            } else if (state is OverSpeedVehicleFilterErorrState) {
              //print(
                //  "Something went Wrong  data OverSpeedVehicleFilterErorrState");
              Fluttertoast.showToast(
                msg: state.msg,
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );
            }

            if (state is OverSpeedFilterLoadingState) {
              setState(() {
                _isLoading = true;

              });
            } else if (state is OverSpeedFilterLoadedState) {
              setState(() {
                _isLoading = false;
                // overspeedfilterdetail!.clear();
                // fildatalist!.clear();

              });
              if(state.overspeedFilter.totalPages!=null){
                filtertotalpages = state.overspeedFilter.totalPages!;
                //print("filter total pages"+filtertotalpages.toString());
              }
              if (state.overspeedFilter.data != null) {
                //print("filter //print..");
                if(applyclicked==true&&filterexport==true){

                  setState(() {
                    _isLoading=false;
                    Eoverspeedfilterdetail!.clear();
                    Eoverspeedfilterdetail!.addAll(state.overspeedFilter.data!);

                    //print("overspeedfilterdetail...."+Eoverspeedfilterdetail!.length.toString());
                    shareDeviceData(
                        overspeedlist!,
                        Eoverspeedfilterdetail!,
                        applyclicked,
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

                  });

                }
                else{
                  setState(() {
                    _isLoading = false;
                    filtertotalrecords = state.overspeedFilter.totalRecords!;
                    overspeedfilterdetail!.addAll(state.overspeedFilter.data!);
                    //print("overspeedfilterdetail"+overspeedfilterdetail!.toString());
                    //print("overspeedfilterdetail"+overspeedfilterdetail!.length.toString());
                    foo=3;
                    filterpagenumber++;

                  });
                }


              }


              if(state.overspeedFilter.succeeded==false){
                setState(() {
                  _isLoading=false;
                  Fluttertoast.showToast(msg: state.overspeedFilter.message!,
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1
                  );
                });

              }
              /*setState(() {
                _isLoading = false;
                int len=0;
                int vehlen=0;
                groupbydate="";
                groupbyvehicle="";
                totaltraveldist="";
                fildatalist.addAll(state.overspeedFilter.fildatalist!);
                //print("filterlenght.."+fildatalist.length.toString());
                for(int i=0;i<=fildatalist!.length-1;i++){
                  groupbydate=fildatalist!.elementAt(i).groupByDateTotal!.elementAt(i)!.distanceTravel!.toString();
                  groupbyvehicle=fildatalist!.elementAt(i).groupByVehicleRegNoTotal!.elementAt(i)!.distanceTravel.toString();
                  totaltraveldist=fildatalist!.elementAt(i).totalOverSpeedTravel.toString();
                  //print("length-----------"+ fildatalist!.elementAt(i).groupByDateTotal!.length.toString());
                  datalen=fildatalist.elementAt(i).groupByDateTotal!.length.toString();
                  //print("datalength"+datalen);
                  len= int.parse(datalen);
                  //print("datalength"+len.toString());
                  vehdatalen=fildatalist.elementAt(i).groupByVehicleRegNoTotal!.length.toString();
                  //print("datalength"+vehdatalen);
                  vehlen= int.parse(vehdatalen);
                  //print("datalength"+vehlen.toString());
                }
                // for(int i=0;i<=len-1;i++){
                //   maindate=fildatalist!.elementAt(i).groupByDateTotal!.elementAt(i).transDate!.toString();
                //   //print("maindate"+maindate);
                // }
                // for(int i=0;i<=vehlen-1;i++){
                //   var groupByVehicleRegNoTotal1= fildatalist.elementAt(i).groupByVehicleRegNoTotal!.elementAt(i).vehicleRegNo.toString();
                //   //print("vehmaindate"+ groupByVehicleRegNoTotal1.toString());
                // }
                // for(int i =0;i<=overspeedfilterdetail!.length-1;i++){
                //
                // }
                groupbyfildatetotal!.addAll(state.overspeedFilter.fildata!);
                //print("groupbyfildatetotal!"+groupbyfildatetotal!.length.toString());
                for(int i=0;i<=groupbyfildatetotal!.length-1;i++){
                  maindate=groupbyfildatetotal!.elementAt(i).transDate.toString();
                  //print("maindate"+maindate);
                }
                groupbyvehfildatetotal!.addAll(state.overspeedFilter.filvehicledata!);
                //print("groupbyvehfildatetotal!"+groupbyvehfildatetotal!.length.toString());
                for(int i=0;i<=groupbyvehfildatetotal!.length-1;i++){
                  vehmaindate=groupbyvehfildatetotal!.elementAt(i).transDate.toString();
                  //print("vehdate"+vehmaindate);
                }

                // for (int i=0; i<groupbyvehfildatetotal!.length-1;i++){
                //   var groupbyvehdate = groupbyvehfildatetotal!.elementAt(i).transDate.toString();
                //   var groupbyvehregno = groupbyvehfildatetotal!.elementAt(i).vehicleRegNo.toString();
                //   for (int j=0;j<overspeedfilterdetail!.length-1;j++){
                //     var transdate = overspeedfilterdetail!.elementAt(j).transDate.toString();
                //     var vehregno = overspeedfilterdetail!.elementAt(j).vehicleRegNo.toString();
                //     if(groupbyvehdate==transdate&&groupbyvehregno==vehregno){
                //       var regno = overspeedfilterdetail!.elementAt(j).vehicleRegNo.toString();
                //       var add = overspeedfilterdetail!.elementAt(j).address.toString();
                //
                //       //print("vehregister number...."+regno+add+transdate);
                //   //    break;
                //
                //     }
                //  //   continue;
                //   }
                // }
               // indexList.clear();

                for (int i=0; i<groupbyvehfildatetotal!.length-1;i++){
                  var groupbyvehdate = groupbyvehfildatetotal!.elementAt(i).transDate.toString();
                  var groupbyvehregno = groupbyvehfildatetotal!.elementAt(i).vehicleRegNo.toString();
                  //print("i...."+i.toString());


                  for (int j=0;j<overspeedfilterdetail!.length-1;j++){
                    var transdate = overspeedfilterdetail!.elementAt(j).transDate.toString();
                    var vehregno = overspeedfilterdetail!.elementAt(j).vehicleRegNo.toString();
                    //&& groupbyvehregno==vehregno

                    if(groupbyvehdate==transdate ){
                      var regno = overspeedfilterdetail!.elementAt(j).vehicleRegNo.toString();
                      var add = overspeedfilterdetail!.elementAt(j).address.toString();
                      //print("transdate...."+transdate);

                      //print("vehregister number...."+regno+add+transdate);
                        //  break;
                      //print("j...."+j.toString());
                    //  indexList.add(j);
                    }

                  //  //print("jjjjjjjjjj...."+j.toString());
                  //  indexList.add(0);


                   // //print("---------------");
                      // continue;

                  }
               //    indexList.add(0000);

                // break;
                  // continue;

                  ////print("---------------");

                }
               // //print("index list length-----------"+indexList.length.toString());
              //  List<int> iList=[];
// for(int i=0;i<indexList.length;i++)
//   {    if(indexList.elementAt(i)==0)
//       {
//         iList.add(i);
//           int a=indexList!.elementAt(i);
//           //print("i element--"+i.toString());
//           //print("iffffffff-----------");
//
//       }
//       else
//         {
//           //print("else-----------");
//         }
//   }




               // for(int i=0;i<=overspeedfilterdetail!.length-1;i++){
                //   date= overspeedfilterdetail!.elementAt(i).transDate.toString();
                //   //print("date"+date);
                // }

               // var datelength = groupbyfildatetotal!.length;
               //  var vehiclelength = groupbyvehfildatetotal!.length;
               // for(int i=0;i<=datelength;i++){
               // for(int j=0;j<=vehiclelength;j++){
               //   if(maindate==vehmaindate){
               //     var date=groupbyvehfildatetotal!.elementAt(j).vehicleRegNo.toString();
               //     //print("match.."+date);
               //   }
               //
               // }
               // }


              });*/


            } else if (state is OverSpeedFilterErorrState) {
              //print("Something went Wrong  data OverSpeedFilterErorrState");
              Fluttertoast.showToast(
                msg: "Record not found in given period..!",
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );
              setState(() {
                _isLoading = false;
              });
            }
            //! Overspeed search Data is fetching------------------
            if (state is SearchOverSpeedCreateLoadingState) {
              setState(() {
                _isLoading = true;
              });
            } else if (state is SearchOverSpeedCreateLoadedState) {
              if(state.searchOverSpeedCreateResponse.totalPages!=null){

                setState(() {
                  searchtotalpages=state.searchOverSpeedCreateResponse.totalPages!;
                  //print("search loadede total pages..."+searchtotalpages.toString());
                });

              }
              /* setState(() {
                groupbydate="";
                groupbyvehicle="";
                totaltraveldist="";
                searchoverlist.addAll(state.searchOverSpeedCreateResponse.searchoverlist!);
                *//*for(int i=0;i<=searchoverlist.length-1;i++){
                  groupbydate=searchoverlist.elementAt(i).groupByDateTotal!.elementAt(i)!.distanceTravel!.toString();
                  groupbyvehicle=searchoverlist.elementAt(i).groupByVehicleRegNoTotal!.elementAt(i).distanceTravel.toString();
                  totaltraveldist = searchoverlist.elementAt(i).totalOverSpeedTravel.toString();

                }*//*
              });*/
              if (state.searchOverSpeedCreateResponse.data != null) {
                if(isSelected==true&&searchexport==true){
                  setState(() {
                    _isLoading=false;
                    EsearchData!.clear();
                    EsearchData!.addAll(state.searchOverSpeedCreateResponse.data!);

                    //print("searchData...."+EsearchData!.length.toString());
                    shareDeviceData(
                        overspeedlist!,
                        overspeedfilterdetail!,
                        applyclicked,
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

                  });

                }else{
                  setState(() {
                    // searchData!.clear();
                    _isLoading = false;
                    searchtotalrecords=state.searchOverSpeedCreateResponse.totalRecords!;
                    searchData!.addAll(state.searchOverSpeedCreateResponse.data!);
                    foo=2;
                    searchpagenumber++;
                    //print("search data.."+searchData!.length.toString());
                  });
                }


              }


              else
              if(state.searchOverSpeedCreateResponse.succeeded==false){
                setState(() {
                  _isLoading=false;
                  Fluttertoast.showToast(msg: state.searchOverSpeedCreateResponse.message.toString(),
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1);
                });

              }

              // else {
              //   setState(() {
              //     _isLoading = false;
              //   });
              // }
              // if(state.search_overspeed_response.data!=null){
              //   searchData!.addAll(state.search_overspeed_response.data!);
              // }
            } else if (state is SearchOverSpeedCreateErrorState) {
              setState(() {
                _isLoading = false;
              });
            }
            //! Overspeed all Data is fetching--------------------
            if (state is OverSpeedLoadingState) {
              setState(() {
                _isLoading = true;
              });
            } else if (state is OverSpeedLoadedState) {
              /*setState(() {
                _isLoading = false;
                // overspeedlist!.clear();
               //  timeData!.clear();
              });*/
/*
              setState(() {
                _isLoading = false;
                groupbydate="";
                groupbyvehicle="";
                totaltraveldist="";
                //print("overspeed data is Loaded state!!");
                //print(" timeDataAAAAAA--"+state.OverspeedReportResponse.timedata.toString());
                timeData!.addAll(state.OverspeedReportResponse.timedata!);
                for(int i=0;i<=timeData!.length-1;i++){
                  groupbydate=timeData!.elementAt(i).groupByDateTotal!.elementAt(i)!.distanceTravel!.toString();
                  groupbyvehicle=timeData!.elementAt(i).groupByVehicleRegNoTotal!.elementAt(i).distanceTravel.toString();
                  totaltraveldist= timeData!.elementAt(i).totalOverSpeedTravel.toString();
                }

              });
*/             //print("overspeed....");


              if (state.OverspeedReportResponse.data != null) {
                if(dataexport==true){
                  setState(() {
                    _isLoading=false;
                    Eoverspeedlist!.clear();
                    Eoverspeedlist!.addAll(state.OverspeedReportResponse.data!);

                    //print("overspeedlist...."+overspeedlist!.length.toString());
                    shareDeviceData(
                        Eoverspeedlist!,
                        overspeedfilterdetail!,
                        applyclicked,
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

                  });
                }
                else{
                  setState(() {
                    _isLoading = false;
                    datatotalrecord = state.OverspeedReportResponse.totalRecords!;
                    overspeedlist!.addAll(state.OverspeedReportResponse.data!);
                    foo=1;
                    overspeeddatapageno++;
                    //print("overspeedlist");
                  });
                }

              }else
              if(state.OverspeedReportResponse.succeeded==false){
                setState(() {
                  _isLoading=false;
                  Fluttertoast.showToast(msg: state.OverspeedReportResponse.message.toString(),
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1);
                });

              }

              if(state.OverspeedReportResponse.totalPages!=null){
                totalpages=state.OverspeedReportResponse.totalPages!;
                //print("total pages..."+totalpages.toString());
              }

            } else if (state is OverSpeedErrorState) {
              //print("Something went Wrong  data");
              setState(() {
                _isLoading = false;

              });

            }
            // filter search
            if (state is OverSpeedFilterSearchLoadingState) {
              //print("Entering in filter search loading state");
              setState(() {
                _isLoading = true;
              });
            } else if (state is OverSpeedFilterSearchLoadedState) {
              //print("Entering in filter search loaded state");
              // setState(() {
              //   groupbydate="";
              //   groupbyvehicle="";
              //   totaltraveldist="";
              //   filsearchlist!.addAll(state.overspeedvehiclefilterresponse.filsearchlist!);
              //   for(int i=0;i<=filsearchlist!.length-1;i++){
              //     groupbydate=filsearchlist!.elementAt(i).groupByDateTotal!.elementAt(i).distanceTravel!.toString();
              //     groupbyvehicle=filsearchlist!.elementAt(i)!.groupByVehicleRegNoTotal!.elementAt(i).distanceTravel.toString();
              //     totaltraveldist= filsearchlist!.elementAt(i).totalOverSpeedTravel.toString();
              //
              //   }
              //
              //   //print("filter group by date"+groupbydate);
              // });
              if(state.overspeedvehiclefilterresponse.succeeded==false){
                setState(() {
                  _isLoading=false;
                  Fluttertoast.showToast(msg: state.overspeedvehiclefilterresponse.message!,
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1);
                });

              }
              if(state.overspeedvehiclefilterresponse!=null){
                //print("filter group by date"+groupbydate);
                if(applyclicked==true&& isSelected==true&& filtersearchexport==true){
                  setState(() {
                    _isLoading=false;
                    EfiltersearchData!.clear();
                    EfiltersearchData!.addAll(state.overspeedvehiclefilterresponse.data!);

                    //print("filtersearchData...."+EfiltersearchData!.length.toString());
                    shareDeviceData(
                        overspeedlist!,
                        overspeedfilterdetail!,
                        applyclicked,
                        searchData!,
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

                  });
                }
                else{
                  setState(() {
                    _isLoading = false;
                    filtersearchData!.addAll(state.overspeedvehiclefilterresponse.data!);
                    filtersearchtotalrecords=state.overspeedvehiclefilterresponse.totalRecords!;
                    foo=4;
                    filtersearchpagenumber++;
                  });
                }

              }




            } else if (state is  OverSpeedFilterSearchErorrState) {
              //print("Overspeed filter search error state");
              setState(() {
                _isLoading = false;
              });
            }
          },
          child: isfilter
              ? SingleChildScrollView(
            // controller: notificationController,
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

                                  if(isInsideOneCompany==false){
                                    todateInput.text = "";
                                    fromdateInput.text = "";
                                    vwdvehiclenolisttiletext = "-Select-";
                                    osvfbranchlist="-Select-";
                                    osvfvendorelist="-Select-";
                                    getdata();
                                    getData();
                                    currentdatetime();
                                    getVendorelist();
                                    getdataOS();


                                  }else{
                                    todateInput.text = "";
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
                          onTap: () {},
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
                                    //int pageNumber1=1;
                                    overspeedfilterdetail!.clear();
                                    filterdata=true;
                                    searchController.text = "";
                                    //print("fromDateController"+fromDateController);
                                    //print("toDateController"+toDateController);
                                    //print("vendorid"+vendoreSr.toString());
                                    //print("branchid"+brancfSr.toString());
                                    //print("vehiclenumber"+vwdvehiclenolisttiletext);
                                    if (toDateController != null &&
                                        fromDateController != null &&
                                        vwdvehiclenolisttiletext != null

                                    ) {
                                      Validation();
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
                                osvfbranchlist ?? "-Select-"
                                    ,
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
                                osvfbranchlist
                                    ?? "-Select-"
                                    ,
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
                                      isfilter
                                          ? _mainBloc.add(OverSpeedVehicleFilterEvent(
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
                                       //   vwdvehiclenolisttiletext);
                                      //print("This is imeino - " +
                                      //    vwdvehicleno);

                                    });
                                  },
                                ),
                              );
                            },
                          ),
                        )
                            : SizedBox(),
                        Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: const [
                                  Text(
                                    "From Date",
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
                                    String fromDate =
                                    DateFormat('dd-MMM-yyyy', 'en_US')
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
                                      //print("fromatted date got"+fromdateInput.text);
                                    });
                                  } else {}
                                },

                                enabled: true,
                                readOnly: true,
                                controller:
                                fromdateInput, // to trigger disabledBorder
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
                                        color:
                                        MyColors.blackColorCode),
                                    errorText: ""),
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
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: const [
                                  Text(
                                    "To Date",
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
                                    String toDate =
                                    DateFormat('dd-MMM-yyyy', 'en_US')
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
                                      todateInput.text = toDateController;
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
                                          color:
                                          MyColors.buttonColorCode)),
                                  hintText: actualDate,
                                  suffixIcon: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 24,
                                    color: MyColors.dateIconColorCode,
                                  ),
                                  hintStyle: TextStyle(
                                      fontSize: 18,
                                      color:
                                      MyColors.blackColorCode),
                                  errorText: '',
                                ),
                                // controller: _text,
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
          )
              : SingleChildScrollView(
              controller: notificationController,
              child: Column(children: [
                Container(
                    decoration: const BoxDecoration(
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
                          decoration: const BoxDecoration(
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
                                    // List<String>? files = result?.files
                                    //     .map((file) => file.path)
                                    //     .cast<String>()
                                    //     .toList();
                                    // //print("File path------${files}");
                                    //    List<String>? files = [
                                    //   "/data/user/0/com.vts.gps/cache/file_picker/DTwisereport.pdf"
                                    // ];
                                    // //print("File path------${files}");
                                    // await Share.shareFiles(files!);
                                    if(fromDateController==toDateController){
                                      //print(" same date====");
                                      filtersearchexport=true;
                                      filterexport=true;
                                      searchexport=true;
                                      dataexport=true;

                                      if(applyclicked==true&&isSelected==true&&filtersearchexport==true){
                                        _mainBloc.add(OverSpeedFilterSearchEvents(
                                            token: token,
                                            vendorId: vendoreSr,
                                            barnchId: brancfSr,
                                            arainonarai: arai,
                                            fromDate: fromDateController,
                                            toDate: toDateController,
                                            imeino: vwdvehicleno,
                                            searchText: searchClass.searchStr,
                                            pageNumber: 1,
                                            pageSize: 50000));

                                      }else if(applyclicked==true&&filterexport==true){
                                        _mainBloc.add(OverSpeedFilterEvents(
                                          token: token,
                                          vendorid: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arai,
                                          fromDate:
                                          fromDateController == null
                                              ? ""
                                              : fromDateController,
                                          toDate: toDateController == null
                                              ? ""
                                              : toDateController,
                                          vehiclelist: vwdvehicleno,
                                          pagenumber: 1,
                                          pagesize: 50000,
                                        ));
                                      }else
                                      if(isSelected==true&&searchexport==true){
                                        _mainBloc.add(SearchOverSpeedCreateEvents(
                                            token: token,
                                            vendorId: vendorid,
                                            barnchId: branchid,
                                            arainonarai: arai,
                                            fromDate: actualDate,
                                            toDate: actualDate,
                                            searchText: searchClass.searchStr,
                                            pageNumber: 1,
                                            pageSize: 50000));
                                      }else{
                                        _mainBloc.add(OverSpeedEvents(
                                            token: token,
                                            vendorid: vendorid,
                                            branchid: branchid,
                                            arai: arainonari,
                                            fromDate: actualDate,
                                            toDate: actualDate,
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


                                    /* shareDeviceData(
                                        overspeedlist!,
                                        overspeedfilterdetail!,
                                        applyclicked,
                                        searchData!,
                                        filtersearchData!,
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
                        /*  GestureDetector(
                          onTap: () async {
                           _isLoading =true;
                            Fluttertoast.showToast(msg: "Please wait...",
                            toastLength: Toast.LENGTH_SHORT,
                            timeInSecForIosWeb: 1);

                           // pdffilterlist.clear();
                           // pdffilterlist.addAll(overspeedfilterdetail!);
                            pdfsearchlist.clear();
                            pdfsearchlist.addAll(searchData!);
                            pdffiltersearch.clear();
                            pdffiltersearch.addAll(filtersearchData!);
                            //print("filtersearch.."+pdffiltersearch.length.toString());
                          //  //print("filter search list.."+pdfsearchlist.toString());
                            setState(() {});
                     Future.delayed(const Duration(seconds: 1),() async {
                      _isLoading = false;

                       var status = await Permission.storage.status;
                        var downloadpages;
                        if(applyclicked==true){
                          downloadpages=filtertotalpages;
                        }else
                          {
                            downloadpages=totalpages;
                          }
                        //print("pdf..page"+downloadpages.toString());
                       pdfdatalist.addAll(overspeedlist!);
                       pdffilterlist.addAll(overspeedfilterdetail!);
                       //print("pdfdatalist!----------"+pdfdatalist!.length.toString());
                      //print("pdffilterlist!----------"+pdffilterlist!.length.toString());
                       if (await Permission.storage
                           .request()
                       .isGranted) {
                       final pdfFile = await PdfInvoiceApi.generate(
                       pdfdatalist,
                       pdffilterlist,
                       applyclicked,
                       pdfsearchlist,
                       isSelected,
                       pdffiltersearch,
                       fromDateController,
                       toDateController,
                       actualDate,
                       downloadpages);
                       //print("generate"+pdfdatalist.length.toString()+
                         "pdffilterlist-" + pdffilterlist.length.toString()+
                           "applyclicked--"+applyclicked.toString()+
                           "pdfsearchlist"+pdfsearchlist.length.toString()+
                           "isSelected"+isSelected.toString()+
                           "isSelected"+pdffiltersearch.length.toString()+
                          "fromDateController" +fromDateController.toString()
                       );
                       PdfApi.openFile(pdfFile);
                       } else {
                       //print("Request is not accepted");
                       await Permission.storage.request();
                       }

                     });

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
                              controller: searchController,
                              onChanged: onSearchTextChanged
                          ),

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
                                              style:
                                              TextStyle(fontSize: 18),
                                            ),

                                            Text(
                                                vwdvehiclenolisttiletext ==
                                                    null
                                                    ? "ALL"
                                                    : vwdvehiclenolisttiletext,
                                                style: TextStyle(
                                                    fontSize: 18)),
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
                                              "",
                                              style:
                                              TextStyle(fontSize: 18),
                                            ),
                                            Text("",
                                                style: TextStyle(
                                                    fontSize: 18)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          /*  Padding(
                            padding: EdgeInsets.all(8),
                            child: Column(
                              children: [
                                Text(
                                  "Group By(${osvfvehnolisttiletext ?? "ALL"}) Total :- " +groupbyvehicle+"Km",


                                  //   formatDuration(durationString),
                                  // gbvehregth==null ? "-" : gbvehregth,

                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  "Group By ( ${fromDateController ?? actualDate} ) Total :-" +
                                      groupbydate+"Km",
                                  // filgroupbydate+"Km",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  "Total OverSpeed Travel:-" +totaltraveldist+
                                      "Km",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),*/

                          BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return (applyclicked && isSelected)
                                  ? Text(
                                filtersearchData!.isEmpty
                                    ? ""
                                    : filtersearchtotalrecords
                                    .toString() +
                                    " Filter Search Records found",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              )
                                  : applyclicked
                                  ? Text(
                                overspeedfilterdetail!.isEmpty
                                    ? ""
                                    : filtertotalrecords
                                    .toString() +
                                    " Filter Records found",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              )
                                  : isSelected
                                  ? Text(
                                searchData!.isEmpty
                                    ? ""
                                    : searchtotalrecords
                                    .toString() +
                                    " Search Records found",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              )
                                  : Text(
                                overspeedlist!.isEmpty
                                    ? ""
                                    : datatotalrecord.toString()+
                                    " Total records found",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              );
                            },
                          ),

                          (applyclicked && isSelected)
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
                          // child: Text(
                          //     "Wait data is Loading.."))
                              : Padding(
                              padding: const EdgeInsets.only(
                                  top: 20.0),
                              child: BlocBuilder<MainBloc, MainState>(
                                  builder: (context, state) {
                                    return ListView.builder(
                                        shrinkWrap: true,
                                        controller:
                                        vehicleRecordController,
                                        itemCount:
                                        filtersearchData!.length,
                                        itemBuilder:
                                            (context, index) {
                                          //print(
                                              //"Enter in the overspeed filter search list");
                                          var article =
                                          filtersearchData![
                                          index];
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
                                              const EdgeInsets
                                                  .only(
                                                  top: 15,
                                                  left: 14,
                                                  right: 14,
                                                  bottom: 15),
                                              width: MediaQuery.of(
                                                  context)
                                                  .size
                                                  .width,
                                              decoration:
                                              const BoxDecoration(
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
                                                                      article.vehicleRegNo.toString(),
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
                                                                    article.transDate.toString(),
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
                                                                      article.transTime.toString(),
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
                                                                    article.speed.toString(),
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
                                                                      "Overspeed Kmph",
                                                                      style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      article.overSpeed.toString(),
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
                                                                    "Distance travel",
                                                                    style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    article.distancetravel.toString(),
                                                                    style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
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
                                                                      article.longitude.toString(),
                                                                      textAlign: TextAlign.left,
                                                                      style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                    ),
                                                                  ],
                                                                ))*/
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
                                                                  const Text(
                                                                    "Address",
                                                                    style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    article.address.toString(),
                                                                    style: const TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                  }))
                              :
                          applyclicked
                              ? overspeedfilterdetail!.isEmpty
                              ? Center(
                              child: Text(
                                ""
                                ,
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
                              child: BlocBuilder<MainBloc, MainState>(
                                  builder: (context, state) {
                                    return ListView.builder(
                                        shrinkWrap: true,
                                        controller:
                                        vehicleRecordController,
                                        itemCount:
                                        overspeedfilterdetail!.length,
                                        itemBuilder:
                                            (context, index) {
                                          //  //print(
                                          //    "Enter in the overspeed filter list");
                                          var article =
                                          overspeedfilterdetail![
                                          index];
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
                                              const EdgeInsets
                                                  .only(
                                                  top: 15,
                                                  left: 14,
                                                  right: 14,
                                                  bottom: 15),
                                              width: MediaQuery.of(
                                                  context)
                                                  .size
                                                  .width,
                                              decoration:
                                              const BoxDecoration(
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
                                                                      article.vehicleRegNo.toString(),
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
                                                                    article.transDate.toString(),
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
                                                                      article.transTime.toString(),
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
                                                                    article.speed.toString(),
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
                                                                      "OverSpeed Kmph",
                                                                      style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      article.distancetravel.toString(),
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
                                                                    "Distance",
                                                                    style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    article.distancetravel.toString(),
                                                                    style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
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
                                                                      article.longitude.toString(),
                                                                      textAlign: TextAlign.left,
                                                                      style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                    ),
                                                                  ],
                                                                ))*/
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
                                                                  const Text(
                                                                    "Address",
                                                                    style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    article.address.toString(),
                                                                    style: const TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                  }))
                              : !isSelected
                              ? BlocBuilder<MainBloc, MainState>(
                              builder: (context, state) {
                                return ListView.builder(
                                    shrinkWrap: true,
                                    controller:
                                    vehicleRecordController,
                                    itemCount: overspeedlist!.length,
                                    itemBuilder: (context, index) {
                                      var article =
                                      overspeedlist![index];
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
                                          padding:
                                          const EdgeInsets.only(
                                              top: 15,
                                              left: 14,
                                              right: 14,
                                              bottom: 15),
                                          width:
                                          MediaQuery.of(context)
                                              .size
                                              .width,
                                          decoration:
                                          const BoxDecoration(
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
                                                                      .vehicleRegNo
                                                                      .toString(),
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
                                                                    .transDate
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
                                                                  "Trans Time",
                                                                  style: TextStyle(
                                                                      color:
                                                                      MyColors.textprofiledetailColorCode,
                                                                      fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article
                                                                      .transTime
                                                                      .toString(),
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
                                                                    .speed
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
                                                                  "Overspeed Kmph",
                                                                  style: TextStyle(
                                                                      color:
                                                                      MyColors.textprofiledetailColorCode,
                                                                      fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article
                                                                      .overSpeed
                                                                      .toString(),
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
                                                                "Distance Travel",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .distancetravel
                                                                    .toString(),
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
                                                                Text(
                                                                  "Longitude",
                                                                  style: TextStyle(
                                                                      color:
                                                                      MyColors.textprofiledetailColorCode,
                                                                      fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article
                                                                      .longitude
                                                                      .toString(),
                                                                  textAlign:
                                                                  TextAlign.left,
                                                                  style: TextStyle(
                                                                      color:
                                                                      MyColors.text5ColorCode,
                                                                      fontSize: 18),
                                                                ),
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
                                                              const Text(
                                                                "Address",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .address
                                                                    .toString(),
                                                                style: const TextStyle(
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
                              : searchData!.isEmpty
                              ? Center(
                              child: Text(
                                "",
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w500),
                              ))
                          // : _isLoading
                          // ? Center(
                          // child: Text(
                          //     "Wait data is Loading.."))
                              : Padding(
                              padding:
                              const EdgeInsets.only(
                                  top: 20.0),
                              child: BlocBuilder<MainBloc,
                                  MainState>(
                                builder: (context, state) {
                                  return ListView.builder(
                                      shrinkWrap: true,
                                      controller:
                                      vehicleRecordController,
                                      itemCount: searchData!
                                          .length,
                                      itemBuilder:
                                          (context, index) {


                                        // //print("search data list item are---------------${searchData!.elementAt(index).distanceTravel.toString()}");
                                        var article =
                                        searchData!
                                            .elementAt(
                                            index);
                                        var sr = index + 1;
                                        return Card(
                                          margin: EdgeInsets
                                              .only(
                                              bottom:
                                              15),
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
                                            padding: EdgeInsets
                                                .only(
                                                top: 15,
                                                left:
                                                14,
                                                right:
                                                14,
                                                bottom:
                                                15),
                                            width: MediaQuery.of(
                                                context)
                                                .size
                                                .width,
                                            decoration:
                                            BoxDecoration(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(
                                                      10)),
                                            ),
                                            child:
                                            SingleChildScrollView(
                                              // controller: overSpeedScrollController,
                                              child:
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top:
                                                    20.0,
                                                    left:
                                                    15,
                                                    right:
                                                    15,
                                                    bottom:
                                                    20),
                                                child:
                                                Column(
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment
                                                      .start,
                                                  children: [
                                                    Padding(
                                                      padding: const EdgeInsets.only(
                                                          top: 15.0,
                                                          bottom: 15),
                                                      child:
                                                      Row(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment.spaceAround,
                                                        children: [
                                                          Expanded(
                                                            child: Column(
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
                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Text(
                                                                    "VehicleRegNo",
                                                                    style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "${article.vehicleRegNo}",
                                                                    textAlign: TextAlign.left,
                                                                    style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                  ),
                                                                ],
                                                              ))
                                                        ],
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets.only(
                                                          top: 15.0,
                                                          bottom: 15),
                                                      child:
                                                      Row(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment.spaceAround,
                                                        children: [
                                                          Expanded(
                                                            child: Column(
                                                              mainAxisAlignment: MainAxisAlignment.start,
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Text(
                                                                  "Trans Date",
                                                                  style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  "${article.transDate}",
                                                                  style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          Expanded(
                                                              child: Column(
                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Text(
                                                                    "Trans Time",
                                                                    style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "${article.transTime}",
                                                                    textAlign: TextAlign.left,
                                                                    style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                  ),
                                                                ],
                                                              ))
                                                        ],
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets.only(
                                                          top: 15.0,
                                                          bottom: 15),
                                                      child:
                                                      Row(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment.spaceAround,
                                                        children: [
                                                          Expanded(
                                                            child: Column(
                                                              mainAxisAlignment: MainAxisAlignment.start,
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Text(
                                                                  "Speed",
                                                                  style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  "${article.speed}",
                                                                  style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          Expanded(
                                                              child: Column(
                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Text(
                                                                    "OverSpeed Kmph",
                                                                    style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "${article.overSpeed}",
                                                                    textAlign: TextAlign.left,
                                                                    style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                  ),
                                                                ],
                                                              ))
                                                        ],
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets.only(
                                                          top: 15.0,
                                                          bottom: 15),
                                                      child:
                                                      Row(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment.spaceAround,
                                                        children: [
                                                          Expanded(
                                                            child: Column(
                                                              mainAxisAlignment: MainAxisAlignment.start,
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Text(
                                                                  "Distance Travel",
                                                                  style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  "${article.distancetravel}",
                                                                  style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          /* Expanded(
                                                              child: Column(
                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Text(
                                                                    "Longitude",
                                                                    style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "${article.longitude}",
                                                                    textAlign: TextAlign.left,
                                                                    style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                  ),
                                                                ],
                                                              ))*/
                                                        ],
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets.only(
                                                          top: 15.0,
                                                          bottom: 15),
                                                      child:
                                                      Row(
                                                        mainAxisAlignment:
                                                        MainAxisAlignment.spaceAround,
                                                        children: [
                                                          Expanded(
                                                            child: Column(
                                                              mainAxisAlignment: MainAxisAlignment.start,
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Text(
                                                                  "Address",
                                                                  style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article.address.toString(),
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
                                      });
                                },
                              ))
                        ]))
              ])),
        ));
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
    }else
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
      //print("fromDateController"+fromDateController);
      //print("toDateController"+toDateController);
      _mainBloc.add(OverSpeedFilterEvents(
        token: token,
        vendorid: vendoreSr,
        branchid: brancfSr,
        arai: arai,
        fromDate:
        fromDateController == null
            ? ""
            : fromDateController,
        toDate: toDateController == null
            ? ""
            : toDateController,
        vehiclelist: vwdvehicleno,
        pagenumber: pageNumber,
        pagesize: 200,
      ));
      /* if(filtertotalpages>1){
                                      }
                                       Future.delayed(const Duration(seconds: 7),(){
                                        int totalpagess= filtertotalpages;
                                        //print("filtertotalpages.."+filtertotalpages.toString());
                                        if(filtertotalpages>1){
                                          for(int i=2;i<=totalpagess;i++)
                                           {
                                            Future.delayed(const Duration(seconds: 3),()
                                             {
                                              //print("api calling--------------" + i.toString());
                                              getfilteroverspeed(i);
                                            });
                                           }

                                         }

                                       });*/
      setState(() {
        isfilter = false;
        applyclicked = true;
      });
    }

  }
  String convertDataToCsv(
      List<OverSpeeddDetail> data,
      List<OverSpeedFilterDetail> filterdata,
      bool applyclicked,
      List<OverSpeeddDetailItem> searchdata,
      List<OverSpeedFilterSearchData> filtersearchData,
      bool issearch) {
    List<List<dynamic>> rows = [];
    // Add headers
    applyclicked && issearch
        ?rows.add(["Overspeed Filter search"])
        :applyclicked
        ? rows.add(["Overspeed Filter "])
        : issearch
        ? rows.add(["Overspeed Search"])
        : rows.add(["Overspeed Data"]);
    rows.add([
      "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
    ]);
    rows.add([
      'VehicleRegNo'
          'IMEINo',
      'TransDate'
          'TransTime',
      'Speed',
      'Overspeed',
      'Distance Travel',
      'Latitude',
      'Longitude',
      'Address'
    ]);

    // Add data rows
    if (applyclicked && issearch) {
      for (var item in filtersearchData) {
        // //print("This is filter lenght");
        // //print("Filter data" + filterdata.toString());
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime,
          item.speed,
          item.overSpeed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address
        ]);
      }
    }else
    if (applyclicked) {
      for (var item in filterdata) {
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.length.toString());
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime,
          item.speed,
          item.overSpeed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address
        ]);
      }
    }
    else if (issearch) {
      for (var item in searchdata) {
        // //print("This is filter lenght");
        //print("Search data" + searchdata.toString());
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime,
          item.speed,
          item.overSpeed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address
        ]);
      }
    } else {
      for (var item in data) {
        // //print("This is filter lenght");
        //print("Filter data" + data.length.toString());
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime,
          item.speed,
          item.overSpeed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address
        ]);
      }
    }
    //return ListToCsvConverter().convert(rows);
    return csv.encode(rows);
  }

  Future<File> saveCsvFile(
      String csvFilterData, bool applyclicked, bool issearch) async {
    final directory = await getTemporaryDirectory();
    final filePath =
    applyclicked && issearch
        ?'${directory.path}/filtersearch_overspeed.csv'
        :issearch
        ? '${directory.path}/search_overspeed.csv'
        : applyclicked
        ? '${directory.path}/Filter_overspeed.csv'
        : '${directory.path}/overspeed.csv';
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
      List<OverSpeeddDetail> data,
      List<OverSpeedFilterDetail> filterdata,
      bool applyclicked,
      List<OverSpeeddDetailItem> searchdata,
      List<OverSpeedFilterSearchData> filtersearchData,
      bool issearch) async {
    String csvData =
    convertDataToCsv(data, filterdata, applyclicked, searchdata,filtersearchData, issearch);
    File csvFile = await saveCsvFile(csvData, applyclicked, issearch);
    //print("This is csv Filter data " + csvData);
    //print(" Filter data... " + filterdata!.length.toString());
    shareCsvFile(csvFile);
  }

  onSearchTextChanged(String text) async {
    if (text.isEmpty) {
      setState(() {
        isSelected = false;
      });
      return;
    } else

    {

      int searchpagenumber=1;
      setState(() {
        searchData!.clear();
        filtersearchData!.clear();
        searchpagenumber=1;
        filtersearchpagenumber=1;
        isSelected = true;
        searchClass.searchStr = text;
      });

      (applyclicked && isSelected)
          ? _mainBloc.add(OverSpeedFilterSearchEvents(
          token: token,
          vendorId: vendoreSr,
          barnchId: brancfSr,
          arainonarai: arai,
          fromDate: fromDateController,
          toDate: toDateController,
          imeino: vwdvehicleno,
          searchText: searchClass.searchStr,
          pageNumber: 1,
          pageSize: pageSize))
          : isSelected
          ? _mainBloc.add(SearchOverSpeedCreateEvents(
          token: token,
          vendorId: vendorid,
          barnchId: branchid,
          arainonarai: arai,
          fromDate: actualDate,
          toDate: actualDate,
          searchText: searchClass.searchStr,
          pageNumber: searchpagenumber,
          pageSize: pageSize))
          : Text("Error");

      Future.delayed(const Duration(seconds: 3),(){

        int searchtotalpagess= searchtotalpages;

        //print("searchtotalpages.."+searchtotalpagess.toString());
        if(searchtotalpages>1){

          for(int i=2;i<=searchtotalpagess;i++)
          {
            Future.delayed(const Duration(seconds: 3),()
            {
              // //print(" search api calling--------------" + i.toString());

              //  getsearchoverspeed(i);
            });
          }

        }

      });

    }
  }
/*  getsearchoverspeed(pageNumber){
    // searchData!.clear();
    _mainBloc.add(SearchOverSpeedCreateEvents(
        token: token,
        vendorId: vendorid,
        barnchId: branchid,
        arainonarai: arai,
        fromDate: actualDate,
        toDate: actualDate,
        searchText: searchClass.searchStr,
        pageNumber: pageNumber,
        pageSize: 200));

  }*/

}


class PdfInvoiceApi {
  static Future<File> generate(
      List<OverSpeeddDetail> pdflist,
      List<OverSpeedFilterDetail> pdffilter,
      bool applyclicked,
      List<OverSpeeddDetailItem> pdfsearch,
      bool issearch,
      List<OverSpeedFilterSearchData> pdffiltersearch,
      var fromDateController,
      var toDateController,
      actualDate,
      int totalpages) async {
    //print("download pages"+totalpages.toString());
    List pdffiltersublist=[];
    final pdf = pw.Document();

    // for(int i=0;i<pdffilter.length-1;i++){
    //   List<OverSpeedFilterDetail> pdffilterr=[];
    //   var previousdate = pdffilter.elementAt(i).transDate.toString();
    //
    //   var currentdate = pdffilter.elementAt(i+1).transDate.toString();
    //
    //
    //   if(previousdate==currentdate){
    //     var vehicle=pdffilter.elementAt(i).vehicleRegNo.toString();
    //     var date = pdffilter.elementAt(i).transDate.toString();
    //     //print("vehicles....."+vehicle+date);
    //     pdffilterr.add(pdffilter.elementAt(i));
    //     //print("pdffilterr....."+pdffilterr.length.toString());
    //
    //     final pdf = pw.Document();
    //     double fontsize = 8.0;
    //     DateTime current_date = DateTime.now();
    //     pdf.addPage(pw.MultiPage(
    //       maxPages: 10*(totalpages+1),
    //       footer: (pw.Context context) {
    //         return pw.Column(children: [
    //           pw.Row(
    //             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    //             children: [
    //               pw.Text(
    //                 "Printed by : Techno",
    //                 textAlign: pw.TextAlign.left,
    //                 style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
    //               ),
    //               pw.Text(
    //                 "Page : ${context.pageNumber} of ${context.pagesCount}",
    //                 textDirection: pw.TextDirection.ltr,
    //                 textAlign: pw.TextAlign.left,
    //                 style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
    //               ),
    //             ],
    //           ),
    //           pw.Row(
    //             children: [
    //               pw.Text(
    //                 "Printed on : " + current_date.toString(),
    //                 textAlign: pw.TextAlign.left,
    //                 style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
    //               )
    //             ],
    //           )
    //         ]);
    //       },
    //       pageFormat: PdfPageFormat.a4,
    //       build: (context) {
    //         return <pw.Widget>[
    //           pw.Center(
    //               child: pw.Text("OVER SPEED REPORT",
    //                   style: pw.TextStyle(
    //                       fontSize: 20.0, fontWeight: pw.FontWeight.bold))),
    //           pw.Center(
    //               child: pw.Text(
    //                   "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController :  actualDate}",
    //                   style: pw.TextStyle(fontSize: 18.0))),
    //           pw.Container(
    //             margin: const pw.EdgeInsets.only(top: 10.0),
    //             child: pw.Table(
    //               border: pw.TableBorder.all(color: PdfColors.black, width: 0.8),
    //               children: [
    //                 pw.TableRow(children: [
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "Date",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "Vehicle Reg No",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "IMEI No " ,
    //
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "Speed Limit",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //
    //                   //  pw.Padding(
    //                   // padding: pw.EdgeInsets.only(
    //                   //     top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
    //                   // child: pw.SizedBox(
    //                   //   width: 50,
    //                   //   child: pw.Text(
    //                   //     "Address",
    //                   //     style: pw.TextStyle(
    //                   //         fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                   //   ),
    //                   // )),
    //                 ])
    //               ],
    //             ),
    //           ),
    //
    //           pw.Container(
    //             margin: const pw.EdgeInsets.only(top: 10.0),
    //             child: pw.Table(
    //               border: pw.TableBorder.all(color: PdfColors.black, width: 0.8),
    //
    //               children: [
    //                 pw.TableRow(children: [
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "SrNo",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "Trans time",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "Speed",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "Over Speed",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "Distance Travel",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, right: 5.0, left: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "Latitude",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "Longi tude",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //                   pw.Padding(
    //                       padding: pw.EdgeInsets.only(
    //                           top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
    //                       child: pw.SizedBox(
    //                         width: 50,
    //                         child: pw.Text(
    //                           "Address",
    //                           style: pw.TextStyle(
    //                               fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                         ),
    //                       )),
    //                   //  pw.Padding(
    //                   // padding: pw.EdgeInsets.only(
    //                   //     top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
    //                   // child: pw.SizedBox(
    //                   //   width: 50,
    //                   //   child: pw.Text(
    //                   //     "Address",
    //                   //     style: pw.TextStyle(
    //                   //         fontSize: 12.0, fontWeight: pw.FontWeight.bold),
    //                   //   ),
    //                   // )),
    //                 ])
    //               ],
    //             ),
    //           ),
    //
    //           pw.ListView.builder(
    //               itemBuilder: (pw.Context context, int index) {
    //                 // var article = pdflist[index];
    //                 var sr = index + 1;
    //                 return pw.Table(
    //                     border:
    //                     pw.TableBorder.all(color: PdfColors.black, width: 0.8),
    //                     children: [
    //                       pw.TableRow(children: [
    //                         pw.Padding(
    //                           padding: pw.EdgeInsets.only(
    //                               left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
    //                           child: pw.SizedBox(
    //                             width: 50,
    //                             child: pw.Text(sr.toString(),
    //                                 style: pw.TextStyle(fontSize: fontsize)),
    //                           ),
    //                         ),
    //
    //                         pw.Padding(
    //                           padding: pw.EdgeInsets.only(
    //                               left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
    //                           child: pw.SizedBox(
    //                             width: 50,
    //                             child: pw.Text(
    //                                 applyclicked && issearch
    //
    //                                 // : issearch ?
    //                                     ?  pdffiltersearch[index].transTime.toString()
    //
    //                                     :   applyclicked
    //                                     ? pdffilter[i].transTime.toString()
    //                                     : issearch
    //                                     ? pdfsearch[index].transTime.toString()
    //
    //                                     : pdflist[index].transTime.toString(),
    //
    //                                 style: pw.TextStyle(fontSize: fontsize)),
    //                           ),
    //                         ),
    //                         pw.Padding(
    //                           padding: pw.EdgeInsets.only(
    //                               left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
    //                           child: pw.SizedBox(
    //                             width: 50,
    //                             child: pw.Text(
    //                                 applyclicked && issearch
    //
    //                                 // : issearch ?
    //                                     ?  pdffiltersearch[index].speed.toString()
    //                                     :applyclicked
    //                                     ? pdffilter[i].speed.toString()
    //                                     : issearch
    //                                     ? pdfsearch[index].speed.toString()
    //                                     : pdflist[index].speed.toString(),
    //                                 style: pw.TextStyle(fontSize: fontsize)),
    //                           ),
    //                         ),
    //                         pw.Padding(
    //                           padding: pw.EdgeInsets.only(
    //                               left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
    //                           child: pw.SizedBox(
    //                             width: 50,
    //                             child: pw.Text(
    //                                 applyclicked && issearch
    //
    //                                 // : issearch ?
    //                                     ?  pdffiltersearch[index].overSpeed.toString()
    //                                     : applyclicked
    //                                     ? pdffilter[i].overSpeed.toString()
    //                                     : issearch
    //                                     ? pdfsearch[index].overSpeed.toString()
    //                                     : pdflist[index].overSpeed.toString(),
    //                                 style: pw.TextStyle(fontSize: fontsize)),
    //                           ),
    //                         ),
    //                         pw.Padding(
    //                           padding: pw.EdgeInsets.only(
    //                               left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
    //                           child: pw.SizedBox(
    //                             width: 50,
    //                             child: pw.Text(
    //                                 applyclicked && issearch
    //
    //                                 // : issearch ?
    //                                     ?  pdffiltersearch[index].distancetravel.toString()
    //                                     : applyclicked
    //                                     ? pdffilter[i].distancetravel.toString()
    //                                     : issearch
    //                                     ? pdfsearch[index]
    //                                     .distancetravel
    //                                     .toString()
    //                                     : pdflist[index]
    //                                     .distancetravel
    //                                     .toString(),
    //                                 style: pw.TextStyle(fontSize: fontsize)),
    //                           ),
    //                         ),
    //                         pw.Padding(
    //                           padding: pw.EdgeInsets.only(
    //                               left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
    //                           child: pw.SizedBox(
    //                             width: 50,
    //                             child: pw.Text(
    //                                 applyclicked && issearch
    //
    //                                 // : issearch ?
    //                                     ?  pdffiltersearch[index].latitude.toString()
    //                                     : applyclicked
    //                                     ? pdffilter[i].latitude.toString()
    //                                     : issearch
    //                                     ? pdfsearch[index].latitude.toString()
    //                                     : pdflist[index].latitude.toString(),
    //                                 style: pw.TextStyle(fontSize: fontsize)),
    //                           ),
    //                         ),
    //                         pw.Padding(
    //                           padding: pw.EdgeInsets.only(
    //                               left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
    //                           child: pw.SizedBox(
    //                             width: 50,
    //                             child: pw.Text(
    //                                 applyclicked && issearch
    //
    //                                 // : issearch ?
    //                                     ?  pdffiltersearch[index].longitude.toString()
    //                                     : applyclicked
    //                                     ? pdffilter[i].longitude.toString()
    //                                     : issearch
    //                                     ? pdfsearch[index].longitude.toString()
    //                                     : pdflist[index].longitude.toString(),
    //                                 style: pw.TextStyle(fontSize: fontsize)),
    //                           ),
    //                         ),
    //                         pw.Padding(
    //                           padding: pw.EdgeInsets.only(
    //                               left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
    //                           child: pw.SizedBox(
    //                             width: 50,
    //                             child: pw.Text(
    //                                 applyclicked && issearch
    //
    //                                 // : issearch ?
    //                                     ?  pdffiltersearch[index].address.toString()
    //                                     : applyclicked
    //                                     ? pdffilter[i].address.toString()
    //                                     : issearch
    //                                     ? pdfsearch[index].address.toString()
    //                                     : pdflist[index].address.toString(),
    //                                 style: pw.TextStyle(fontSize: fontsize)),
    //                           ),
    //                         ),
    //                         //  pw.Padding(
    //                         //   padding: pw.EdgeInsets.only(
    //                         //       left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
    //                         //   child: pw.SizedBox(
    //                         //     width: 50,
    //                         //     child: pw.Text(article.address.toString(),
    //                         //         style: pw.TextStyle(fontSize: fontsize)),
    //                         //   ),
    //                         // ),
    //                       ])
    //                     ]);
    //               },
    //               itemCount:
    //               applyclicked && issearch?pdffiltersearch.length
    //                   :applyclicked
    //                   ? pdffilter.length
    //                   : issearch
    //                   ? pdfsearch.length
    //                   : pdflist.length)
    //           // ),
    //         ];
    //       },
    //     ));
    //
    //   }else{
    //     previousdate=currentdate;
    //     //print("Else========================");
    //     //break;
    //   }
    //
    //  continue;
    // }
    // return PdfApi.saveDocument(
    //     name: applyclicked
    //         ? 'OverSpeedFilterReport.pdf'
    //         : issearch
    //         ? 'OverSpeedSearchReport.pdf'
    //         : 'OverSpeedReport.pdf',
    //     pdf: pdf);


    double fontsize = 8.0;
    DateTime current_date = DateTime.now();
    pdf.addPage(pw.MultiPage(
      maxPages: 10*(totalpages+1),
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
              child: pw.Text("OVER SPEED REPORT",
                  style: pw.TextStyle(
                      fontSize: 20.0, fontWeight: pw.FontWeight.bold))),
          pw.Center(
              child: pw.Text(
                  "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController :  actualDate}",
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
                          "Date",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Vehicle Reg No",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "IMEI No " ,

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

                  //  pw.Padding(
                  // padding: pw.EdgeInsets.only(
                  //     top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
                  // child: pw.SizedBox(
                  //   width: 50,
                  //   child: pw.Text(
                  //     "Address",
                  //     style: pw.TextStyle(
                  //         fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                  //   ),
                  // )),
                ])
              ],
            ),
          ),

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
                          "SrNo",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),

                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Trans time",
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
                          "Over Speed",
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
                          "Latitude",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Longi tude",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Address",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  //  pw.Padding(
                  // padding: pw.EdgeInsets.only(
                  //     top: 8.0, bottom: 8.0, left: 5.0, right: 5.0),
                  // child: pw.SizedBox(
                  //   width: 50,
                  //   child: pw.Text(
                  //     "Address",
                  //     style: pw.TextStyle(
                  //         fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                  //   ),
                  // )),
                ])
              ],
            ),
          ),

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
                                    ?  pdffiltersearch[index].transTime.toString()

                                    :   applyclicked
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
                            width: 50,
                            child: pw.Text(
                                applyclicked && issearch

                                // : issearch ?
                                    ?  pdffiltersearch[index].speed.toString()
                                    :applyclicked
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
                            width: 50,
                            child: pw.Text(
                                applyclicked && issearch

                                // : issearch ?
                                    ?  pdffiltersearch[index].overSpeed.toString()
                                    : applyclicked
                                    ? pdffilter[index].overSpeed.toString()
                                    : issearch
                                    ? pdfsearch[index].overSpeed.toString()
                                    : pdflist[index].overSpeed.toString(),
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
                                    ?  pdffiltersearch[index].distancetravel.toString()
                                    : applyclicked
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
                            width: 50,
                            child: pw.Text(
                                applyclicked && issearch

                                // : issearch ?
                                    ?  pdffiltersearch[index].latitude.toString()
                                    : applyclicked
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
                            width: 50,
                            child: pw.Text(
                                applyclicked && issearch

                                // : issearch ?
                                    ?  pdffiltersearch[index].longitude.toString()
                                    : applyclicked
                                    ? pdffilter[index].longitude.toString()
                                    : issearch
                                    ? pdfsearch[index].longitude.toString()
                                    : pdflist[index].longitude.toString(),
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
                                    ?  pdffiltersearch[index].address.toString()
                                    : applyclicked
                                    ? pdffilter[index].address.toString()
                                    : issearch
                                    ? pdfsearch[index].address.toString()
                                    : pdflist[index].address.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        //  pw.Padding(
                        //   padding: pw.EdgeInsets.only(
                        //       left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                        //   child: pw.SizedBox(
                        //     width: 50,
                        //     child: pw.Text(article.address.toString(),
                        //         style: pw.TextStyle(fontSize: fontsize)),
                        //   ),
                        // ),
                      ])
                    ]);
              },
              itemCount:
              applyclicked && issearch?pdffiltersearch.length
                  :applyclicked
                  ? pdffilter.length
                  : issearch
                  ? pdfsearch.length
                  : pdflist.length)
          // ),
        ];
      },
    ));

    return PdfApi.saveDocument(
        name: applyclicked
            ? 'OverSpeedFilterReport.pdf'
            : issearch
            ? 'OverSpeedSearchReport.pdf'
            : 'OverSpeedReport.pdf',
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
