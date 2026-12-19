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
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../model/device_master/filtersearch.dart';
import '../../model/device_master/search_device_master_report.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/device_master_filter.dart';
import '../../model/report/device_master_filter_drivercode.dart';
import '../../model/report/device_master_report.dart';
import '../../model/report/over_speed_report_response.dart';
import '../../model/searchString.dart';
import '../../util/constant.dart';
import '../../util/search_bar_field.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DeviceMasterReportScreen extends StatefulWidget {
  const DeviceMasterReportScreen({Key? key}) : super(key: key);

  @override
  _DeviceMasterReportScreenState createState() =>
      _DeviceMasterReportScreenState();
}

class _DeviceMasterReportScreenState extends State<DeviceMasterReportScreen> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  ScrollController filnotificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  late bool isSearch = false;
  bool applyclicked = false;
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  var osvfbranchlist;
  bool isbranchsf=false;
  int pageSize = 200;
  int pagesize=10;
  int value = 0;
  var brancfSr;
  var vendoreSr;
  var osvfvendorelist;
  bool isvendoresf=false;
  bool isInsideOneCompany=false;
  late String userType1 = "";
  bool isBranchListOneItem=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  String spacestr =" ";
  String deviceno = "DC00001";
  late String srNo = "";
  late String vehicleRegNo = "";
  late String imeino = "", branchName = "", userType = "";
  final storage = FlutterSecureStorage();
  late String token = "";
  late int branchid = 1, vendorid = 1;
  List<DeviceMasterData>? devicemasterdata = [];
  List<DeviceMasterData>? Edevicemasterdata = [];
  List<DeviceMasterFilterSearchData>? filtersearchdata = [];
  List<DeviceMasterFilterSearchData>? Efiltersearchdata = [];
  bool filtedataLoaded=false;
  bool applyfiltedataLoaded=false;
  List<DMDFData>? dmdfdata = [];
  List<DeviceData>? data = [];
  List<DeviceData>? Edata = [];
  bool isfilterexport=false;
  bool isalldataexport=false;
  bool issearchexport=false;
  bool isfiltersearchexport=false;
  List<DeviceData>? alldata = [];
  List<DeviceMasterFilterSearchData>pdffiltersearch=[];
  List<DeviceData> pdfdatalist = [];
  List<DeviceMasterData> pdffilterlist = [];
  List<SearchDMReportData> pdfsearchlist = [];
  List<SearchDMReportData>? searchData = [];
  List<SearchDMReportData>? EsearchData = [];
  List<SearchDMReportData>? searchallData = [];
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  int dmfiltersearchpagenumber = 1;
  int dmreportsearchpagenumber=1;
  int dmreportpageNumber = 1;
  int dmfilterpageNumber=1;
  int pageNumber = 1;
  var foo=0;
  var searchtotalrecords;
  var filtersearchtotalrecords;
  var filtertotalrecords;
  var totalrecords;
  bool isfilter = false;
  bool isdmdf = false;
  var dmdfdeviceno;
  var dmdfdevicenolisttext;
  var vendoritems = [
    'M-Tech',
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
  String branchdropdown = "";
  // late bool isSearch = false;
  late int totalgeofenceCreateRecords = 0, deleteposition = 0;
  // List<Datum>? allVehicleDetaildatalist = [];
  // List<Data>? searchData=[];
  String vendorname="";
  bool isDataAvailable = false;
  List<String> items = List.generate(15, (index) => 'Item ${index + 1}');
  bool notifycon=false;
  List<String>branchname=[];
  List<int>branchId=[];
  late String branchnamee="";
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
    getdata();
    getCompanylist();
    getBranchlist();
    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {
        setState(() {
          //print("filtedataLoaded notificationController block "+filtedataLoaded.toString());

          if(foo==1) {

            _mainBloc.add(DeviceMasterFilter(
                token: token,
                vendorid: vendoreSr,
                branchid: brancfSr,
                deviceno: dmdfdeviceno == ""
                    ? "All"
                    : dmdfdeviceno,
                pagenumber: dmfilterpageNumber,
                pagesize: pageSize));

            //print("filtedataLoaded "+filtedataLoaded.toString());
          }
          else
          if( foo==2){

            //print("else blockkkk.........");
            _mainBloc.add(DeviceMasterFilterSearchEvent(
              token: token,
              vendorid: vendoreSr,
              branchid: brancfSr,
              deviceno: dmdfdeviceno == ""
                  ? "All"
                  : dmdfdeviceno,
              searchText: searchClass.searchStr,
              pageNumber: dmfiltersearchpagenumber,
              pageSize: pageSize,
            ));
            // dmfiltersearchpagenumber++;
          }
          else
          if( foo==3){


            _mainBloc.add(SearchDeviceMasterReportDetailsEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              searchText: searchClass.searchStr,
              pageNumber: dmreportsearchpagenumber,
              pageSize: pageSize,


            ));
            //  dmreportsearchpagenumber++;
          }else
          if(foo==4){
            _mainBloc.add(DeviceMasterReportEvent(
                token: token,
                vendorid: vendorid,
                branchid: branchid,
                pagenumber: dmreportpageNumber,
                pagesize: pageSize));
          }

          else{
            //print("notificationController called");

            // setState(() {

            //getallbranch();
            // filtedataLoaded=false;
            //  });
          }
        });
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


    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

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


    vendoreSr=vendorid;
    brancfSr=branchid;
    dmdfdeviceno="ALL";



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
    //print("vender id...."+vendorid.toString());

    if(sharedPreferences.getString("VendorName")!=null){
      vendorname=sharedPreferences.getString("VendorName")!;
    }
    if (sharedPreferences.getString("UserType") != null) {
      userType1 = sharedPreferences.getString("UserType")!;
    }*/
    //print("vendore name.."+vendorname);
    vendoritems.clear();
    vendoritems.add(vendorname);
    branchitems.clear();
    branchitems.addAll(branchname);
    //print("branchitems"+branchitems.length.toString());
    //getallbranch();
    getBranchlist();
  }
  Future<String> getBranchlist() async {
    try {
      setState(() {
        //  _isLoading = true;
      });
      String url1 = "https://vtsgpsapiv2.m-techinnovations.com/api/Branch?VendorId=${vendorid}&PageNumber=${pageNumber}&PageSize=${pagesize}";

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

      //print(responseBody);
      var resBody = json.decode(responseBody);
      if(response.statusCode==404){
        setState(() {
          //  _isLoading=false;
        });
      /*  Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: resBody['message'],
        );*/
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
  getallbranch() {
    //print("vender id...."+vendorid.toString());
    //print("vender id...."+branchid.toString());


    _mainBloc.add(DeviceMasterReportEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        pagenumber: pageNumber,
        pagesize: pageSize));
  }
  /*getallsearchdata(){
    _mainBloc.add(SearchDeviceReportDetailsEvent(
      token: token,
      vendorid: vendorid,
      branchid: branchid,
      searchText: searchClass.searchStr,
      pageNumber: pageNumber,
      pageSize: pageSize,
    ));
  }
  getallbranchdata() {

    _mainBloc.add(DevicemasterReportEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        pagenumber: pageNumber,
        pagesize: pageSize));
  }*/
  getfilter() {
    _mainBloc.add(DeviceMasterFilter(
        token: token,
        vendorid: vendoreSr,
        branchid: brancfSr,
        deviceno: dmdfdeviceno == null ? "All" : dmdfdeviceno,
        pagenumber: pageNumber,
        pagesize: pageSize
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer() /*.getMenuDrawer(context)*/,
      appBar: AppBar(
        title: !isfilter ? Text("DEVICE MASTER REPORT") : Text("Filter"),
        actions: [
          GestureDetector(
            onTap: () {
              setState(() {
                isfilter = true;
                isSearch = false;
                dmdfdeviceno = "";
                dmdfdevicenolisttext = "ALL";
                osvfbranchlist="-Select-";
                osvfvendorelist="-Select-";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;
                dmdfdeviceno="ALL";
                isfilter
                    ? _mainBloc.add(DeviceMasterDrivercode(
                    token: token, vendorId:vendorid, branchId: branchid))
                    : Text("Driver code not loaded");
                getBranchList(
                    vendoreSr);
                //print("look the vendore id..."+vendorid.toString()
                //);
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
  /*  sharedPreferences = await SharedPreferences.getInstance();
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
    vendorName = sharedPreferences.getString("VendorName")!;
    branchnamee = sharedPreferences.getString("BranchName")!;
    vendoreSr=vendorid;
    brancfSr=branchid;
    dmdfdeviceno="ALL";
    superUser = sharedPreferences.getString("superUser")!;
    //print("superUser----"+superUser.toString());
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
      //getCompanylist();

   // }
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
    String url1 =
        Constant.getLiveTrackingBranchUrl + "" + vendoreSr.toString();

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




    var resBody = json.decode(responseBody);

    //print(responseBody);
    if (response.statusCode == 404) {
      setState(() {
        _isLoading = false;
      });
      /*//print("Succeed value : ${resBody["succeeded"].toString()}");
      if (resBody["succeeded"] == false) {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: resBody['message'],
        );
      }*/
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
          if (state is SearchDeviceMasterReportLoadingState) {
            _isLoading=true;
            //print("Search Device Master filter is enter in the loading state");
          }
          else if (state is SearchDeviceMasterReportLoadedState) {
            //print("Search Device Master Filter Loaded Satet is enter");
            if (state.searchdmReportResponse.data != null ) {
              //print(" if block............");

              if(isSearch==true&&issearchexport==true){
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();
                  EsearchData!.clear();
                  EsearchData!.addAll(state.searchdmReportResponse.data!);
                  //print("search data"+searchData!.length.toString());

                  shareDeviceData(data!, devicemasterdata!,
                      applyclicked, EsearchData!,filtersearchdata!, isSearch);
                  Navigator.of(context)
                      .popUntil((route) => route.isCurrent);
                  isalldataexport=false;
                  issearchexport=false;
                  isfilterexport=false;
                  isfiltersearchexport=false;
                  setState(() {
                    _isLoading=false;
                  });
                });

              }
              else{
                setState(() {
                  //searchpagenumber++;
                  _isLoading=false;
                  // searchData!.clear();
                  searchtotalrecords=state.searchdmReportResponse.totalRecords!;
                  searchData!.addAll(state.searchdmReportResponse.data!);
                  foo = 3;
                  dmreportsearchpagenumber++;
                });
              }

            }

            else{
              //print("else  block1............");

            }
            if(state.searchdmReportResponse.message =="Records not found for given input..."){
              //print("else if serac block2..");
              Fluttertoast.showToast(
                msg: state.searchdmReportResponse.message.toString(),
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );
              // dmreportsearchpagenumber=1;
              //print("reportmsg..."+state.searchdmReportResponse.message.toString(),);
              setState(() {
                _isLoading = false;

              });

            }

          }
          else if (state is SearchDeviceMasterReportErrorState) {
            //print("Search Device master error");
            setState(() {
              _isLoading = false;
            });
          }

          // filter search
          if (state is DeviceMasterFilterSearchLoadingState) {
            _isLoading=true;
            //print(
              //  "Search Device Master filter search is enter in the loading state");
          } else if (state is DeviceMasterFilterSearchLoadedState) {
            //print("Search Device Master Filter search Loaded Satet is enter");
            if(state.searchdmfReportResponse.data != null) {
              if(applyclicked==true&&isSearch==true&&isfiltersearchexport==true){
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();
                  Efiltersearchdata!.clear();
                  Efiltersearchdata!.addAll(state.searchdmfReportResponse.data!);
                  //print("filter data"+Efiltersearchdata!.length.toString());

                  shareDeviceData(data!, devicemasterdata!,
                      applyclicked, searchData!,Efiltersearchdata!, isSearch);
                  Navigator.of(context)
                      .popUntil((route) => route.isCurrent);
                  isalldataexport=false;
                  issearchexport=false;
                  isfilterexport=false;
                  isfiltersearchexport=false;
                  setState(() {
                    _isLoading=false;
                  });
                });

              }else{
                setState(() {
                  _isLoading=false;
                  // filtersearchdata!.clear();
                  //data!.clear();
                  filtersearchtotalrecords=state.searchdmfReportResponse.totalRecords!;
                  filtersearchdata!.addAll(state.searchdmfReportResponse.data!);
                  foo = 2;
                  dmfiltersearchpagenumber++;
                  //
                });
              }

            }




            if(state.searchdmfReportResponse.succeeded==false){
              _isLoading=false;
              //print("else if block2..");
              Fluttertoast.showToast(
                msg: state.searchdmfReportResponse.message.toString(),
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );
              // dmfiltersearchpagenumber=1;
              //print("filtermsg.." + state.searchdmfReportResponse.message.toString());
              setState(() {
                _isLoading = false;

              });

            }

          }

          else if (state is DeviceMasterFilterSearchErrorState) {
            //print("Search Device master filter search error");
            setState(() {
              _isLoading = false;
            });
          }
          // device master driver code filter
          if (state is DMFDriverCodeLoadingState) {
            //print(
             //   "Device Master filter driver code is enter in the loading state");
            _isLoading=true;
          } else if (state is DMFDriverCodeLoadedState) {
            //print("Device Master Filter driver code Loaded Satet is enter");

            if(state.dmfdriverCoderesponse.data!=null)
            {
              _isLoading=false;
              setState(() {
                dmdfdata!.clear();
                dmdfdata!.addAll(state.dmfdriverCoderesponse.data!);
                //print("dmdfdata"+dmdfdata!.length.toString());
              });
            }
            if(state.dmfdriverCoderesponse.succeeded==false){
              setState(() {
                _isLoading=false;
              });
              Fluttertoast.showToast(msg: "Device not found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }

          }
          else if(state is DMFDriverCodeErorrState){
            setState(() {
              _isLoading=false;
            });

          }
          if (state is DeviceMasterFilterLoadingState) {
            //print("Device Master filter is enter in the loading state");
            setState(() {
              _isLoading = true;
            });

          } else if (state is DeviceMasterFilterLoadedState) {
            //print("Device Master Filter Loaded Satet is enter");
            if (state.deviceMasterFilter.data != null) {

              //print("Device master data loaded");
              {

              }
              if(applyclicked==true&&isfilterexport==true){
                //print("ifffff");
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();
                  Edevicemasterdata!.clear();
                  filtertotalrecords = state.deviceMasterFilter.totalRecords!;
                  Edevicemasterdata!.addAll(state.deviceMasterFilter.data!);
                  //print("filter data"+Edevicemasterdata!.length.toString());

                  shareDeviceData(alldata!, Edevicemasterdata!,
                      applyclicked, searchallData!,filtersearchdata!, isSearch);
                  Navigator.of(context)
                      .popUntil((route) => route.isCurrent);
                  isalldataexport=false;
                  isfilterexport=false;
                  issearchexport=false;
                  isfiltersearchexport=false;
                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{

                setState(() {
                  //print("filter page no" +dmfilterpageNumber.toString());
                  _isLoading = false;
                  // filtersearchdata!.clear();
                  // devicemasterdata!.clear();
                  filtertotalrecords = state.deviceMasterFilter.totalRecords!;
                  devicemasterdata!.addAll(state.deviceMasterFilter.data!);
                  //print("filter data"+devicemasterdata!.length.toString());
                  //filtedataLoaded=true;
                  foo=1;
                  dmfilterpageNumber++;


                });
              }


            }
            if(state.deviceMasterFilter.message!=null ){
              //print("else if block..");
              Fluttertoast.showToast(
                msg: state.deviceMasterFilter.message.toString(),
                toastLength: Toast.LENGTH_LONG,
                timeInSecForIosWeb: 1,
              );
              setState(() {
                _isLoading = false;

              });

            }
            else {
              setState(() {
                _isLoading = false;
              });
            }
          } else if (state is DeviceMasterFilterErorrState) {
            //print("Device master filter error");
            setState(() {
              _isLoading = false;
            });
          }

          else if (state is DeviceMasterReportLoadingState) {
            //print("Device Master is enter in the loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is DeviceMasterReportLoadedState) {

            if (state.deviceData.data != null) {

              //print("Device master data loaded");
              if(isalldataexport==true){
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();
                  Edata!.clear();
                  Edata!.addAll(state.deviceData.data!);
                  //print("filter data"+devicemasterdata!.length.toString());

                  shareDeviceData(Edata!, devicemasterdata!,
                      applyclicked, searchallData!,filtersearchdata!, isSearch);
                  Navigator.of(context)
                      .popUntil((route) => route.isCurrent);
                  isalldataexport=false;
                  isfilterexport=false;
                  issearchexport=false;
                  isfiltersearchexport=false;
                  setState(() {
                    _isLoading=false;
                  });

                });

              }else{
                setState(() {
                  //
                  _isLoading = false;
                  totalrecords = state.deviceData.totalRecords!;
                  data!.addAll(state.deviceData.data!);
                  foo=4;
                  dmreportpageNumber++;
                });
              }


            }


            if(state.deviceData.message!=null ){
              _isLoading=false;
              //print("else if block..");
              Fluttertoast.showToast(
                msg: state.deviceData.message.toString(),
                toastLength: Toast.LENGTH_LONG,
                timeInSecForIosWeb: 1,
              );
              setState(() {
                _isLoading = false;

              });

            }
          }
          else if (state is DeviceMasterReportErorrState) {
            //print("Device master error");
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
                                  dmdfdeviceno = "";
                                  dmdfdevicenolisttext = "";
                                  if(isInsideOneCompany==false){
                                    dmdfdeviceno = "";
                                    dmdfdevicenolisttext = "-Select-";
                                    osvfbranchlist="-Select-";
                                    osvfvendorelist="-Select-";
                                    getData();

                                    getdataVS();
                                    getdata();
                                    getCompanylist();
                                    getBranchlist();
                                  }else{
                                    dmdfdevicenolisttext = "-Select-";
                                    osvfbranchlist=branchnamee;
                                    osvfvendorelist=vendorName;
                                  }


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
                                    devicemasterdata!.clear();
                                    searchController.text = "";
                                    //print("dmdfdeviceno"+dmdfdeviceno.toString());
                                    if(dmdfdevicenolisttext == "-Select-")
                                    {
                                      Fluttertoast.showToast(
                                        msg: "Please select device name..!",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1,
                                      );
                                    }else
                                    if (dmdfdeviceno != "") {
                                      _mainBloc.add(DeviceMasterFilter(
                                          token: token,
                                          vendorid: vendoreSr,
                                          branchid: brancfSr,
                                          deviceno: dmdfdeviceno == ""
                                              ? "ALL"
                                              : dmdfdeviceno,
                                          pagenumber: pageNumber,
                                          pagesize: pageSize));
                                      setState(() {
                                        isfilter = false;
                                        applyclicked = true;


                                      });
                                    } else {
                                      Fluttertoast.showToast(
                                        msg: "Enter device name..!",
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
                        /*  Container(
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
                            ?
                        Card(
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
                                        dmdfdevicenolisttext="-Select-";
                                        dmdfdata!.clear();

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
                        // Container(
                        //     height: 50,
                        //     decoration: BoxDecoration(
                        //         color: MyColors.boxBackgroundColorCode,
                        //         border: Border.all(
                        //             color:
                        //             MyColors.textBoxBorderColorCode,
                        //             width: 2)),
                        //     child: IgnorePointer(
                        //       ignoring: true,
                        //       child: DropdownButtonFormField(
                        //         isExpanded: true,
                        //         value: dropdownvalue2,
                        //         menuMaxHeight: 300,
                        //         onChanged: (value) {
                        //           // setState(() {
                        //           //   dropdownvalue2 = value!.toString();
                        //           //   isvalue = true;
                        //           // });
                        //           // _mainBloc.add(FilterDeviceMasterReportEvent(
                        //           //     token: token,
                        //           //     vendorid: vendorid,
                        //           //     branchid: branchid,
                        //           //     pageNumber: pageNumber,
                        //           //     pageSize: pagesize,
                        //           //     deviceNumber: deviceNo));
                        //         },
                        //         items: branchitems.map((String items) {
                        //           return DropdownMenuItem(
                        //             enabled: false,
                        //             value: items,
                        //             child: Container(
                        //                 padding:
                        //                 EdgeInsets.only(left: 10),
                        //                 width: MediaQuery.of(context)
                        //                     .size
                        //                     .width -
                        //                     58,
                        //                 child: Text(items,
                        //                     style:
                        //                     TextStyle(fontSize: 18))),
                        //           );
                        //         }).toList(),
                        //       ),
                        //     )),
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
                                      dmdfdata!.clear();
                                      //print("vendoreSr"+vendoreSr.toString());
                                      //print("brancfSr"+brancfSr.toString());
                                      //  dmdfdevicenolisttext="-Select-";

                                      isfilter
                                          ? _mainBloc.add(DeviceMasterDrivercode(
                                          token: token, vendorId:vendoreSr, branchId: brancfSr))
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
                                    "Device Name",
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
                                dmdfdevicenolisttext == ""
                                    ? "-Select-"
                                    : dmdfdevicenolisttext,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400),
                              ),
                              trailing: isdmdf
                                  ? IconButton(
                                icon: Icon(
                                  Icons.keyboard_arrow_up,
                                ),
                                onPressed: () {
                                  isdmdf = false;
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
                                  }else if(dmdfdata!.isEmpty){
                                    //print("dmdfdata"+dmdfdata!.length.toString());
                                    isdmdf = false;
                                    Fluttertoast.showToast(msg: "Device not found",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1);
                                    //  osvfbranchlist="-Select-";
                                    //  osvfvendorelist="-Select-";
                                  }else{
                                    isdmdf = true;
                                  }

                                  setState(() {});
                                },
                              ),
                            )),
                        isdmdf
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
                            shrinkWrap: true,
                            controller: vehicleRecordController,
                            itemCount: dmdfdata!.length,
                            itemBuilder:
                                (BuildContext context, int index) {
                              var article = dmdfdata![index];
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: GestureDetector(
                                  child: Text(
                                    article.deviceName!.toString(),
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight:
                                        FontWeight.w400),
                                  ),
                                  onTap: () {
                                    //print(article.deviceNo);
                                    isdmdf = false;
                                    setState(() {
                                      dmdfdeviceno =
                                          article.deviceNo;
                                      dmdfdevicenolisttext =
                                          article.deviceName;
                                    });
                                  },
                                ),
                              );
                            },
                          ),
                        )
                            : SizedBox()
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


                                //print("get length " +
                                  //  data!.length.toString());
                                //print("Filter length " +
                                 //   devicemasterdata!.length.toString());
                                isfilterexport=true;
                                isalldataexport=true;
                                issearchexport=true;
                                isfiltersearchexport=true;
                                if(applyclicked==true &&isSearch==true && isfiltersearchexport==true){
                                  _mainBloc.add(DeviceMasterFilterSearchEvent(
                                    token: token,
                                    vendorid: vendoreSr,
                                    branchid: brancfSr,
                                    deviceno: dmdfdeviceno == ""
                                        ? "All"
                                        : dmdfdeviceno,
                                    searchText: searchClass.searchStr,
                                    pageNumber:1,
                                    pageSize: 50000,
                                  ));
                                }

                                else
                                if(applyclicked==true&&isfilterexport==true){

                                  _mainBloc.add(DeviceMasterFilter(
                                      token: token,
                                      vendorid: vendoreSr,
                                      branchid: brancfSr,
                                      deviceno: dmdfdeviceno == ""
                                          ? "All"
                                          : dmdfdeviceno,
                                      pagenumber:1,
                                      pagesize: 50000));
                                }

                                else

                                if(isSearch==true&&issearchexport==true){
                                  _mainBloc.add(SearchDeviceMasterReportDetailsEvent(
                                    token: token,
                                    vendorid: vendorid,
                                    branchid: branchid,
                                    searchText: searchClass.searchStr,
                                    pageNumber: 1,
                                    pageSize: 50000,
                                  ));
                                }
                                else {
                                  _mainBloc.add(DeviceMasterReportEvent(
                                      token: token,
                                      vendorid: vendorid,
                                      branchid: branchid,
                                      pagenumber: 1,
                                      pagesize: 50000));


                                }

                                /* final result = await FilePicker.platform
                                          .pickFiles(
                                              type: FileType.custom,
                                              allowedExtensions: ['pdf']);
                                      // FilePicker.platform.pickFiles(allowMultiple: false,allowedExtensions:FileType.custom(), );
                                      try {
                                        List<String>? files = result?.files
                                            .map((file) => file.path)
                                            .cast<String>()
                                            .toList();
                                        //print("File path------${files}");
                                        //    List<String>? files = [
                                        //   "/data/user/0/com.vts.gps/cache/file_picker/DTwisereport.pdf"
                                        // ];
                                        // //print("File path------${files}");
                                        await Share.shareFiles(files!);
                                        Navigator.of(context).popUntil(
                                            (route) => route.isCurrent);
                                      } catch (e) {
                                        Fluttertoast.showToast(
                                          msg: "Download the pdf first",
                                          toastLength: Toast.LENGTH_SHORT,
                                          timeInSecForIosWeb: 1,
                                        );
                                      } */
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
                          pdfdatalist.addAll(data!);
                          pdffilterlist.clear();
                          pdffilterlist.addAll(devicemasterdata!);
                          pdfsearchlist.clear();
                          pdfsearchlist.addAll(searchData!);
                          pdffiltersearch.clear();
                          pdffiltersearch.addAll(filtersearchdata!);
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
                                pdffiltersearch,
                                isSearch,
                            );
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
                        controller: searchController,
                        onChanged: onSearchTextChanged),
                    BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            applyclicked && isSearch
                                ? filtersearchdata!.isEmpty
                                ? ""
                                : filtersearchtotalrecords.toString() +
                                " Filter Records found"
                                : applyclicked
                                ? devicemasterdata!.isEmpty
                                ? ""
                                : filtertotalrecords
                                .toString() +
                                " Filter Records found"
                                : !isSearch
                                ? data!.length != 0
                                ? "${totalrecords} Records found"
                                : " Records found"
                                : searchData!.isEmpty
                                ? ""
                                : "${searchtotalrecords} Search Records found",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          );
                        }),
                    (applyclicked && isSearch)
                        ? filtersearchdata!.isEmpty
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
                        child: BlocBuilder<MainBloc, MainState>(builder: (context, state) {
                          return ListView.builder(
                              shrinkWrap: true,
                              controller:
                              vehicleRecordController,
                              itemCount:
                              filtersearchdata!.length,
                              itemBuilder: (context, index) {
                                // //print(
                                //   "Enter in the filter list");
                                var article =
                                filtersearchdata![index];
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
                                                            "Device No",
                                                            style: TextStyle(
                                                                color: MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .deviceNo
                                                                .toString(),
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
                                                          "Model No",
                                                          style:
                                                          TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                        ),
                                                        Text(
                                                          article.modelNo.toString(),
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
                                                            "Device Name",
                                                            style: TextStyle(
                                                                color: MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .deviceName
                                                                .toString(),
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
                                                          "IMEINo",
                                                          style:
                                                          TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                        ),
                                                        Text(
                                                          article.imeino.toString(),
                                                          style:
                                                          TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                        : applyclicked
                        ? devicemasterdata!.isEmpty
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
                                  itemCount: devicemasterdata!
                                      .length,
                                  itemBuilder:
                                      (context, index) {
                                    //print(
                                      //  "Enter in the filter list");
                                    var article =
                                    devicemasterdata![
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
                                                                "Device No",
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.deviceNo.toString(),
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
                                                              "Model No",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.modelNo.toString(),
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
                                                                "Device Name",
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.deviceName.toString(),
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
                                                              "IMEINo",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.imeino.toString(),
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
                            }))
                        : !isSearch
                        ? BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return ListView.builder(
                              shrinkWrap: true,
                              controller:
                              vehicleRecordController,
                              itemCount: data!.length,
                              itemBuilder: (context, index) {
                                var sr = index + 1;
                                var article = data![index];
                                // //print("Enter in the filter list");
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
                                                          article
                                                              .srNo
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
                                                            "Device No",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .deviceNo!,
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
                                                          "Model No",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .modelNo!,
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
                                                            "Device Name",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .deviceName!,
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
                                                          "IMEINo",
                                                          style: TextStyle(
                                                              color: MyColors.textprofiledetailColorCode,
                                                              fontSize: 18),
                                                        ),
                                                        Text(
                                                          article
                                                              .imeino!,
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
                        : searchData!.isEmpty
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
                        : BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return ListView.builder(
                              shrinkWrap: true,
                              controller:
                              vehicleRecordController,
                              itemCount:
                              searchData!.length,
                              itemBuilder:
                                  (context, index) {
                                var sr = index + 1;
                                var article =
                                searchData![index];
                                // //print("Enter in the filter list");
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
                                                            "Device No",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.deviceNo!,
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
                                                          "Model No",
                                                          style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                        ),
                                                        Text(
                                                          article.modelNo!,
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
                                                            "Device Name",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.deviceName!,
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
                                                          "IMEINo",
                                                          style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                        ),
                                                        Text(
                                                          article.imeino!,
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
                        })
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
      List<DeviceData> data,
      List<DeviceMasterData> filterdata,
      bool applyclicked,
      List<SearchDMReportData> searchdata,
      List<DeviceMasterFilterSearchData>filtersearchdata,
      bool issearch) {
    //print("csvfilter"+filterdata.length.toString());
    List<List<dynamic>> rows = [];
    // Add headers
    applyclicked && isSearch
        ? rows.add(["Device Master Filter Search"])
        :applyclicked
        ? rows.add(["Device Master Filter "])
        : isSearch
        ? rows.add(["Device Master Search"])
        : rows.add(["Device Master Data"]);
    rows.add(['SrNo', 'DeviceNo', 'ModelNo', 'DeviceName', 'IMEINo']);
    if(applyclicked && isSearch){
      for (var fitem in filtersearchdata) {
        // //print("This is filter lenght");
        //print("Filter data" + filtersearchdata.toString());
        rows.add([
          fitem.srNo,
          fitem.deviceNo,
          fitem.modelNo,
          fitem.deviceName,
          fitem.imeino
        ]);
      }
    }else
      // Add data rows
    if (applyclicked) {
      for (var fitem in filterdata) {
        // //print("This is filter lenght");
        //  //print("Filter data" + filterdata.toString());
        rows.add([
          fitem.srNo,
          fitem.deviceNo,
          fitem.modelNo,
          fitem.deviceName,
          fitem.imeino
        ]);
      }
    } else if (isSearch) {
      for (var item in searchdata) {
        // //print("This is filter lenght");
        //print("Search data" + searchdata.toString());
        rows.add([
          item.srNo,
          item.deviceNo,
          item.modelNo,
          item.deviceName,
          item.imeino
        ]);
      }
    } else {
      for (var item in data) {
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.toString());
        rows.add([
          item.srNo,
          item.deviceNo,
          item.modelNo,
          item.deviceName,
          item.imeino
        ]);
      }
    }
    // return ListToCsvConverter().convert(rows);
    return csv.encode(rows);
  }

  Future<File> saveCsvFile(
      String csvFilterData, bool applyclicked, bool issearch) async {
    final directory = await getTemporaryDirectory();
    final filePath =
    applyclicked && isSearch
        ? '${directory.path}/filtersearch_master.csv'
        :isSearch
        ? '${directory.path}/search_master.csv'
        : applyclicked
        ? '${directory.path}/Filter_master.csv'
        : '${directory.path}/device_master.csv';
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
      List<DeviceData> deviceData,
      List<DeviceMasterData> filterdata,
      bool applyclicked,
      List<SearchDMReportData> searchdata,
      List<DeviceMasterFilterSearchData>filtersearchdata,
      bool issearch) async {
    String csvData = convertDataToCsv(
        deviceData, filterdata, applyclicked, searchdata,filtersearchdata, issearch);
    File csvFile = await saveCsvFile(csvData, applyclicked, issearch);
    //print("This is csv Filter data " + csvData);
    //print("This is csv Filter data.."+filterdata.length.toString());

    shareCsvFile(csvFile);
  }
  //||text.contains(' ')
  onSearchTextChanged(String text) async {
    if (text.isEmpty    ) {

      setState(() {

        isSearch = false;
      });
      return;
    }

    else {
      setState(() {
        isSearch = true;
        searchClass.searchStr = text;
        filtersearchdata!.clear();
        searchData!.clear();
        dmfiltersearchpagenumber=1;
        dmreportsearchpagenumber=1;
        //devicemasterdata!.clear();
      });
      (applyclicked && isSearch)
          ? _mainBloc.add(DeviceMasterFilterSearchEvent(
        token: token,
        vendorid: vendoreSr,
        branchid: brancfSr,
        deviceno: dmdfdeviceno == ""
            ? "All"
            : dmdfdeviceno,
        searchText: searchClass.searchStr,
        pageNumber:1,
        pageSize: 200,
      ))
          : isSearch
          ? _mainBloc.add(SearchDeviceMasterReportDetailsEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        searchText: searchClass.searchStr,
        pageNumber: 1,
        pageSize: 200,
      ))
          : Text("No data");
    }
  }
}

class PdfInvoiceApi {
  static Future<File> generate(
      List<DeviceData> pdflist,
      List<DeviceMasterData> pdffilter,
      bool applyclicked,
      List<SearchDMReportData> pdfsearch,
      List<DeviceMasterFilterSearchData>pdffiltersearch,
      bool issearch) async {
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
              child: pw.Text("DEVICE MASTER REPORT",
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
                          "Device No",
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
                          "Model No",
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
                          "Device Name",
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
                          "IMEI No",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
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
                                applyclicked && issearch ? pdffiltersearch[index].deviceNo.toString()
                                    :applyclicked
                                    ? pdffilter[index].deviceNo.toString()
                                    : issearch
                                    ? pdfsearch[index].deviceNo.toString()
                                    : pdflist[index].deviceNo.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 20,
                            child: pw.Text(
                                applyclicked && issearch ? pdffiltersearch[index].modelNo.toString()
                                    :applyclicked
                                    ? pdffilter[index].modelNo.toString()
                                    : issearch
                                    ? pdfsearch[index].modelNo.toString()
                                    : pdflist[index].modelNo.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 20,
                            child: pw.Text(
                                applyclicked && issearch ? pdffiltersearch[index].deviceName.toString()
                                    :applyclicked
                                    ? pdffilter[index].deviceName.toString()
                                    : issearch
                                    ? pdfsearch[index].deviceName.toString()
                                    : pdflist[index].deviceName.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 20,
                            child: pw.Text(
                                applyclicked && issearch ? pdffiltersearch[index].imeino.toString()
                                    :applyclicked
                                    ? pdffilter[index].imeino.toString()
                                    : issearch
                                    ? pdfsearch[index].imeino.toString()
                                    : pdflist[index].imeino.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                      ])
                    ]);
              },
              itemCount:
              applyclicked && issearch ? pdffiltersearch.length
                  :applyclicked
                  ? pdffilter.length
                  : issearch
                  ? pdfsearch.length
                  : pdflist.length),
        ];
      },
    ));

    return PdfApi.saveDocument(
        name: applyclicked
            ? 'DeviceMasterFilterreport.pdf'
            : issearch
            ? 'DeviceMasterSearchreport.pdf'
            : 'DeviceMasterreport.pdf',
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
