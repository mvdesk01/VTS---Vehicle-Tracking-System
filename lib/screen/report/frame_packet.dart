import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/FramePacketFilterdatapacketModel.dart';
import '../../model/report/FramepackethealthModel.dart';
import '../../model/report/FramepacketotaModel.dart';
import '../../model/report/FrampacketemrModel.dart';
import '../../model/report/Frampacketfiltersearchemrpacket.dart';
import '../../model/report/Frampacketfiltersearchhealthpacket.dart';
import '../../model/report/Frampacketfiltersearchloginpacket.dart';
import '../../model/report/Frampacketfiltersearchotapacket.dart';
import '../../model/report/frame_filter.dart';
import '../../model/report/frame_filtersearch.dart';
import '../../model/report/frame_packet_drivercode.dart';
import '../../model/report/frame_packet_report_response.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:file_picker/src/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import '../../model/report/frame_packetoption_grid.dart';
import '../../model/report/search_frame_pckt_report.dart';
import '../../model/report/vehicle_vsrno.dart';
import '../../model/searchString.dart';
import '../../util/constant.dart';
import '../../util/search_bar_field.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../HttpClientManager.dart';

class FramePacket extends StatefulWidget {
  const FramePacket({Key? key}) : super(key: key);

  @override
  _FramePacketState createState() => _FramePacketState();
}

class _FramePacketState extends State<FramePacket> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  late bool isSearch = false;
  bool isincrement = false;
  bool count = false;
  var foo=0;
  int datapacketfilterpagenumber=1;
  int loginpacketfilterpagenumber=1;
  int healthpacketfilterpagenumber=1;
  int emrpacketfilterpagenumber=1;
  int otapacketfilterpagenumber=1;
  int value = 0;
  late String srNo = "";
  late String vehicleRegNo = "";
  late String branchName = "", userType = "";
  //late SharedPreferences sharedPreferences;
  final storage = FlutterSecureStorage();

  late String token = "";
  String imeno ="ALL";
  var vendoreSr;
  List<DatewiseFramepacketData> pdfdatalist = [];
  List<FrameFilterData> pdffilterlist = [];
  List<DatewiseFramepacketDatum> pdfsearchlist = [];
  List<DatewiseFramepacketData>? framedata = [];
  List<FrameFilterData>? framefilterdata = [];
  List<dataDatewiseFramepacketData>?datapacketfilterdata=[];
  List<HDatewiseFramepacketData>?healthpacketfilterdata=[];
  List<ODatewiseFramepacketData>?otapacketfilterdata=[];
  List<EmrDatewiseFramepacketData>?emrpacketfilterdata=[];
  List<DatewiseFramepacketDatum>? searchdataList = [];
  List<FrameFilterSearchData>? filtersearchdata = [];
  List<LDatewiseFramepacketData>? loginfiltersearchdata = [];
  List<HealthDatewiseFramepacketData>? healthfiltersearchdata = [];
  List<OtaDatewiseFramepacketData>? otafiltersearchdata = [];
  List<emrfiltersearchDatewiseFramepacketData>? emrfiltersearchdata = [];
  // List<FramePktDriverData>? fpdcdata = [];
  bool isfpdc = false;
  bool applyclicked = false;
  bool datafiltersearchexport=false;
  bool loginfiltersearchexport=false;
  bool healthfiltersearchexport=false;
  bool emrfiltersearchexport=false;
  bool otafiltersearchexport=false;
  bool datafilterexport=false;
  bool loginfilterexport=false;
  bool healthfilterexport=false;
  bool otafilterexport=false;
  bool emrfilterexport=false;
  bool searchexport=false;
  bool dataexport=false;
  // List<VehicleVSrNoData>? osvfdata = [];
  List<FramePktDriverData>? osvfdata = [];
  var fpdcvehicleno;
  var fpdclisttiletext;

  List<FramePacketOptionData>? fpgdcdata = [];
  var fpgovehicleno="";

  var fpgolisttiletext;
  bool isfpgo = false;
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
  late String userType1 = "";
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
  var osvfbranchlist;
  bool isbranchsf=false;

  String vehicledropdown = "";
  List list = [];
  List<String> vehicleno=[];
  List<String> Imeino=[];
  var brancfSr;
  var osvfvendorelist;
  bool isvendoresf=false;
  bool isInsideOneCompany=false;
  bool isBranchListOneItem=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  TextEditingController fromdateInput = TextEditingController();
  TextEditingController todateInput = TextEditingController();
  TextEditingController fromTimeInput = TextEditingController();
  TextEditingController toTimrInput = TextEditingController();
  String fromdate = "01-sep-2022";
  String arainonari = "arai";
  String frampacketoption = "datapacket";
  String todate = "30-sep-2022";
  String searchtext = "MH12";
  String fromtime = "00:00";
  String totime = "23:59";
  String searchtotime = "15:30";
  String vehiclelist = "86,76";
  late bool _isLoading = false;
  bool isvwd = false;
  late bool _isContain = false;
  late MainBloc _mainBloc;
  int pageNumber = 1;
  int currentpagenumber=1;
  int searchcurrentpagenubmer=1;
  int datafiltersearchpagenumber=1;
  int loginfiltersearchpagenumber=1;
  int healthfiltersearchpagenumber=1;
  int otafiltersearchpagenumber=1;
  int emrfiltersearchpagenumber=1;
  int pageSize = 200;
  String branchdropdown = "";
  var vwdvehiclenolisttiletext;
  var vwdvehicleno;
  String vendorname="";

  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  String actualDate="";
  String SfromTime = "12%3A30";
  String StoTime = "18%3A30";
  String Sframpacketoption = "datapacket";
  List<String>branchname=[];
  List<int>branchId=[];
  List branchlist=[];
  bool excelButtonClick=false;
  // late SharedPreferences sharedPreferences;
  // late String token="";
  // late int branchid=0,vendorid=0;
  String superUser="";

  final HttpClient customClient = HttpClientManager().client;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getframedata();
    getdata();
    getData();
    currentdatetime();
    setState(() {
      // isvalue = false;
    });
    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {
        if(foo==1){
          _mainBloc.add(FrameFilterdatapacketEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arainonari,
              fromdate: fromDateController,
              fromtime: fromTimeController,
              todate: toDateController,
              totime: toTimeController,
              vehiclelist:
              vwdvehicleno == null
                  ? "ALL"
                  : vwdvehicleno,
              framepacketoption:
              fpgovehicleno == null
                  ? "ALL"
                  : fpgovehicleno,
              pagenumber: datapacketfilterpagenumber,
              pagesize: 200));

        }
        else
        if(foo==2){
          //print("health packe...");
          //print("health packe...."+healthpacketfilterpagenumber.toString());
          //print("health packe....."+vwdvehicleno.toString());
          _mainBloc.add(FrameFilterhealthpacketEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arainonari,
              fromdate: fromDateController,
              fromtime: fromTimeController,
              todate: toDateController,
              totime: toTimeController,
              vehiclelist:
              vwdvehicleno == null
                  ? "ALL"
                  : vwdvehicleno,
              framepacketoption:
              fpgovehicleno == null
                  ? "ALL"
                  : fpgovehicleno,
              pagenumber: healthpacketfilterpagenumber,
              pagesize: 200));

        }
        else
        if(foo==3){
          _mainBloc.add( FrameFilterotapacketEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arainonari,
              fromdate: fromDateController,
              fromtime: fromTimeController,
              todate: toDateController,
              totime: toTimeController,
              vehiclelist:
              vwdvehicleno == null
                  ? "ALL"
                  : vwdvehicleno,
              framepacketoption:
              fpgovehicleno == null
                  ? "ALL"
                  : fpgovehicleno,
              pagenumber: otapacketfilterpagenumber,
              pagesize: 200));

        }else
        if(foo==4){
          _mainBloc.add(FrameFilteremrpacketEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arainonari,
              fromdate: fromDateController,
              fromtime: fromTimeController,
              todate: toDateController,
              totime: toTimeController,
              vehiclelist:
              vwdvehicleno == null
                  ? "ALL"
                  : vwdvehicleno,
              framepacketoption:
              fpgovehicleno == null
                  ? "ALL"
                  : fpgovehicleno,
              pagenumber: emrpacketfilterpagenumber,
              pagesize: 200));

        }else
        if(foo==5){
          _mainBloc.add(FrameFilterEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arainonari,
              fromdate: fromDateController,
              fromtime: fromTimeController,
              todate: toDateController,
              totime: toTimeController,
              vehiclelist:
              vwdvehicleno == null
                  ? "ALL"
                  : vwdvehicleno,
              framepacketoption:
              fpgovehicleno == null
                  ? "ALL"
                  : fpgovehicleno,
              pagenumber: loginpacketfilterpagenumber,
              pagesize: 200));

        }
        else
        if(foo==6){
          _mainBloc.add(FramePacketEvents(
              token: token,
              vendorId: vendorid,
              branchId: branchid,
              araiNonarai: arainonari,
              fromDate: actualDate,
              formTime: fromtime,
              toDate: actualDate,
              toTime: totime,
              imeno: imeno,
              framepacketoption: frampacketoption,
              pageNumber: currentpagenumber,
              pageSize: pageSize));
        }else
        if(foo==7){
          _mainBloc.add(SearchFramePacktReportEvent(
            token: token,
            vendorId: vendorid,
            branchId: branchid,
            araiNonarai: arainonari,
            fromDate: actualDate,
            toDate: actualDate,
            toTime: totime,
            formTime: fromtime,
            framepacketoption: frampacketoption,
            pageNumber: pageNumber,
            pageSize: searchcurrentpagenubmer,
            searchText: searchClass.searchStr,
          ));
        }else
        if(foo==8){
          _mainBloc.add(FrameFilterSearchotapacketEvent(
            token: token,
            vendorId: vendoreSr,
            branchId: brancfSr,
            araiNonarai: arainonari,
            fromDate: fromDateController,
            formTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            imeino: vwdvehicleno,
            searchText: searchClass.searchStr,
            framepacketoption: Sframpacketoption,
            pageNumber: otafiltersearchpagenumber,
            pageSize: 200,
          ));
        }else
        if(foo==9){
          _mainBloc.add(FrameFilterSearchhealthpacketEvent(
            token: token,
            vendorId: vendoreSr,
            branchId: brancfSr,
            araiNonarai: arainonari,
            fromDate: fromDateController,
            formTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            imeino: vwdvehicleno,
            searchText: searchClass.searchStr,
            framepacketoption: Sframpacketoption,
            pageNumber: healthfiltersearchpagenumber,
            pageSize: 200,
          ));
        }else
        if(foo==10){
          _mainBloc.add(FrameFilterSearchloginpacketEvent(
            token: token,
            vendorId: vendoreSr,
            branchId: brancfSr,
            araiNonarai: arainonari,
            fromDate: fromDateController,
            formTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            imeino: vwdvehicleno,
            searchText: searchClass.searchStr,
            framepacketoption: Sframpacketoption,
            pageNumber: loginfiltersearchpagenumber,
            pageSize: 200,
          ));
        }else
        if(foo==11){
          _mainBloc.add(FrameFilterSearchEvent(
            token: token,
            vendorId: vendoreSr,
            branchId: brancfSr,
            araiNonarai: arainonari,
            fromDate: fromDateController,
            formTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            imeino: vwdvehicleno,
            searchText: searchClass.searchStr,
            framepacketoption: Sframpacketoption,
            pageNumber: datafiltersearchpagenumber,
            pageSize: 200,
          ));
        }
        else
        if(foo==12){
          _mainBloc.add(FrameFilterSearchemrpacketEvent(
            token: token,
            vendorId: vendoreSr,
            branchId: brancfSr,
            araiNonarai: arainonari,
            fromDate: fromDateController,
            formTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            imeino: vwdvehicleno,
            searchText: searchClass.searchStr,
            framepacketoption: Sframpacketoption,
            pageNumber: datafiltersearchpagenumber,
            pageSize: 200,
          ));
        }
        else{
          //print("..");
        }
        setState(() {

          // getallbranch();
        });
      }
    });
    _mainBloc = BlocProvider.of(context);
  }

  getframedata() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

    if (token != "" || vendorid != 0 || branchid != 0) {
      //print(token);
      //getallbranch();
      setState(() {});
    } else {
      //print("null");
    }
    if (token != "" || vendorid != 0 || branchid != 0 || searchText != "") {
      // getSearchData();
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
    }*/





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
    _mainBloc.add(FramePacketEvents(
        token: token,
        vendorId: vendorid,
        branchId: branchid,
        araiNonarai: arainonari,
        fromDate: actualDate,
        formTime: fromtime,
        toDate: actualDate,
        toTime: totime,
        imeno: imeno,
        framepacketoption: frampacketoption,
        pageNumber: pageNumber,
        pageSize: pageSize));
  }

  // getSearchData() {
  //   _mainBloc.add(SearchFramePacktReportEvent(
  //       token: token,
  //       vendorId: vendorid,
  //       branchId: branchid,
  //       araiNonarai: arainonari,
  //       fromDate: fromdate,
  //       formTime: SfromTime,
  //       toDate: todate,
  //       toTime: StoTime,
  //       searchText: searchClass.searchStr,
  //       framepacketoption: Sframpacketoption,
  //       pageNumber: pageNumber,
  //       pageSize: pageSize));
  // }
  //
  // String formatDuration(String durationString) {
  //   List<String> components = durationString.split(', ');
  //
  //   int hours = int.parse(components[0].split(' ')[0]);
  //   int minutes = int.parse(components[1].split(' ')[0]);
  //   int seconds = int.parse(components[2].split(' ')[0]);
  //
  //   return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  // }
  //
  // String durationString = frametotalhrs ?? "585 Hours, 45 Minutes, 02 Seconds";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer() /*.getMenuDrawer(context)*/,
      appBar: AppBar(
        title: !isfilter ? Text("FRAME PACKET REPORT") : Text("Filter"),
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
                fpdclisttiletext = "";
                fpgolisttiletext = "-Select-";
                toTimeController="";
                fromTimeController="";
                fpgovehicleno="-Select-";
                fpgolisttiletext="-Select-";
                osvfbranchlist="-Select-";
                osvfvendorelist="-Select-";
                vwdvehiclenolisttiletext = "ALL";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;
                vwdvehicleno="ALL";
                // fpgovehicleno="DATAPACKET";
                // _mainBloc.add(VehicleVSrNoEvent(
                //     token: token, vendorId: 1, branchId: 1))
                isfilter
                    ? _mainBloc.add(FramepacketDriverCodeEvent(
                    token: token, vendorId: vendorid, branchId: branchid))
                    : Text("Driver code not loaded");
                getBranchList(
                    vendoreSr);
              });
              setState(() {
                isfilter = true;
                todateInput.text = "";
                fromdateInput.text = "";
                fromTimeInput.text = "";
                toTimrInput.text = "";
                fpdclisttiletext = "";
                fpgolisttiletext = "";
                isfilter
                    ? _mainBloc.add(FramePacketOptionGridEvent(
                  token: token,
                  arai: "arai",
                ))
                    : Text("Frame options not loaded");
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

    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);

    String? userTypee = await storage.read(key: 'UserType');
    userType1=userTypee!;

    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;

    String? vendorNamee1 = await storage.read(key: 'VendorName');
    vendorName=vendorNamee1!;


    String? branchNamee1 = await storage.read(key: 'BranchName');
    branchnamee=branchNamee1!;


  //  superUser = sharedPreferences.getString("superUser")!;
    //print("superUser----"+superUser.toString());
   // vendorName = sharedPreferences.getString("VendorName")!;
   // branchnamee = sharedPreferences.getString("BranchName")!;
    vendoreSr=vendorid;
    brancfSr=branchid;
    vwdvehicleno="ALL";
    fromDateController=actualDate;
    toDateController=actualDate;
    ////print(""+vendorid.toString()+" "+branchid.toString()+" "+userName+" "+vendorName+" "+branchName+" "+userType);

    if (token != "" || vehicleRegNo != 0 || imeno != 0 || transDate != "") {}
    getCompanylist();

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
          // if (state is VehicleVSrNoLoadingState) {
          //   const Center(
          //     child: CircularProgressIndicator(),
          //   );
          // } else if (state is VehicleVSrNoLoadedState) {
          //   if (state.vehiclevsrnoresponse.data != null) {
          //     //print("overspeed vehicle filter data is Loaded state");
          //     osvfdata!.clear();
          //     osvfdata!.addAll(state.vehiclevsrnoresponse.data!);

          //     // overspeedfilter!.addAll(state.overspeedFilter.data!);
          //     osvfdata!.forEach((element) {
          //       //print("Overspeed vehicle filter element is Printed");
          //     });
          //   }
          // } else if (state is VehicleVSrNoErorrState) {
          //   //print("Something went Wrong  data VehicleVSrNoErorrState");
          //   Fluttertoast.showToast(
          //     msg: state.msg,
          //     toastLength: Toast.LENGTH_SHORT,
          //     timeInSecForIosWeb: 1,
          //   );
          // }
          if (state is FramePacketOptiongridLoadingState) {
            //print("Frame grid option loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is FramePacketOptiongridLoadedState) {
            if(state.vehiclevsrnoresponse.data!=null){
              setState(() {
                _isLoading = false;
              });
              //print("Frame grid option loaded");
              fpgdcdata!.clear();
              fpgdcdata!.addAll(state.vehiclevsrnoresponse.data!);
              //print("Frame grid filter driver code loaded total records = " +
               //   fpgdcdata!.length.toString());
            }
            if(state.vehiclevsrnoresponse.succeeded==false){
              setState(() {
                _isLoading = false;
              });
              Fluttertoast.showToast(msg: "packet not found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }

          }
          else if (state is FramePacketOptiongridErorrState) {
            setState(() {
              _isLoading = false;
            });
            //print("Frame Packet Option grid Erorr State");
          }
          // Frame packet driver code
          if (state is FramePacketDriverCodeLoadingState) {
            _isLoading=true;
            //print("Entering in frame packet Filter loading state");
          } else if (state is FramePacketDriverCodeLoadedState) {
            if (state.dmfdriverCoderesponse.data != null) {
              //print("Frame packet Filter driver code loaded");
              setState(() {
                _isLoading=false;
                osvfdata!.clear();
                osvfdata!.addAll(state.dmfdriverCoderesponse.data!);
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
          } else if (state is FramePacketDriverCodeErorrState) {
            //print("Frame packet Filter driver code error state");
          }
          //DATA packet filter
          if(state is FrameFilterdatapacketLoadingState ){
            setState(() {
              _isLoading = true;
            });
            //print("FrameFilterdatapacketLoadingState");
          }
          else if(state is FrameFilterdatapacketLoadedState){


            if(state.frameFilterresponse.data==null){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if(state.frameFilterresponse.data!.first.datewiseFramepacketData!=null){
              if(applyclicked==true&&datafilterexport==true){
                setState(() {
                  _isLoading=false;
                  datapacketfilterdata!.clear();
                  datapacketfilterdata!.addAll(state.frameFilterresponse.data!.first.datewiseFramepacketData!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;

                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading=false;
                  int datapacketrecords=state.frameFilterresponse.totalRecords!;
                  //print("datapacketrecords"+datapacketrecords.toString());
                  datapacketfilterdata!.addAll(state.frameFilterresponse.data!.first.datewiseFramepacketData!);
                  //print("datapacketfilterdata"+datapacketfilterdata!.length.toString());
                  foo=1;
                  datapacketfilterpagenumber++;
                });
              }

            }

            else{
              Fluttertoast.showToast(msg: "No records found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }

          }else
          if(state is FrameFilterdatapacketErorrState){
            setState((){
              _isLoading=false;
            });
            List<String> result = state.msg.split("message");
            Fluttertoast.showToast( msg: result.last);
          }

          //heathpacket filter
          if(state is FrameFilterhealthpacketLoadingState ){
            //print("FrameFilterdatapacketLoadingState");
            _isLoading=true;
          }
          else if(state is FrameFilterhealthpacketLoadedState){
            if(state.frameFilterresponse.data==null){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if(state.frameFilterresponse.data!.first.datewiseFramepacketData!=null){
              if(applyclicked==true&&healthfilterexport==true){
                setState(() {
                  _isLoading=false;
                  healthpacketfilterdata!.clear();
                  healthpacketfilterdata!.addAll(state.frameFilterresponse.data!.first.datewiseFramepacketData!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;

                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading=false;

                  int healthpacketrecords=state.frameFilterresponse.totalRecords!;
                  //print("healthpacketrecords"+healthpacketrecords.toString());
                  healthpacketfilterdata!.addAll(state.frameFilterresponse.data!.first.datewiseFramepacketData!);
                  //print("healthpacketfilterdata"+healthpacketfilterdata!.length.toString());
                  foo=2;
                  healthpacketfilterpagenumber++;
                });
              }

            }
            else{
              Fluttertoast.showToast(msg: "No records found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }
          }else
          if(state is FrameFilterhealthpacketErorrState){
            _isLoading=false;
          }
          //ota packet filter
          if(state is FrameFilterotapacketLoadingState ){
            //print("FrameFilterdatapacketLoadingState");
            _isLoading=true;
          }
          else if(state is FrameFilterotapacketLoadedState){
            if(state.frameFilterresponse.data==null){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if(state.frameFilterresponse.data!.first.datewiseFramepacketData!=null){
              if(applyclicked==true&&otafilterexport==true){
                setState(() {
                  _isLoading=false;
                  otapacketfilterdata!.clear();
                  otapacketfilterdata!.addAll(state.frameFilterresponse.data!.first.datewiseFramepacketData!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;

                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading=false;
                  int otapacketrecords=state.frameFilterresponse.totalRecords!;
                  //print("otapacketrecords"+otapacketrecords.toString());
                  otapacketfilterdata!.addAll(state.frameFilterresponse.data!.first.datewiseFramepacketData!);
                  //print("otapacketfilterdata"+otapacketfilterdata!.length.toString());
                  foo=3;
                  otapacketfilterpagenumber++;
                });
              }

            }

            else{
              Fluttertoast.showToast(msg: "No records found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }
          }else
          if(state is FrameFilterotapacketErorrState){
            _isLoading=false;
          }
          //fram emr packet option
          if(state is FrameFilteremrpacketLoadingState ){
            //print("FrameFilterdatapacketLoadingState");
            _isLoading=true;
          }
          else if(state is FrameFilteremrpacketLoadedState){
            if(state.frameFilterresponse.data==null)
            {
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }
            else
            if(state.frameFilterresponse.data!.first.datewiseFramepacketData!=null){
              if(applyclicked==true&&emrfilterexport==true){
                setState(() {
                  _isLoading=false;
                  emrpacketfilterdata!.clear();
                  emrpacketfilterdata!.addAll(state.frameFilterresponse.data!.first.datewiseFramepacketData!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,

                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;

                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading=false;

                  int emrtottalrecords=state.frameFilterresponse.totalRecords!;
                  //print("emrtottalrecords"+emrtottalrecords.toString());
                  emrpacketfilterdata!.addAll(state.frameFilterresponse.data!.first.datewiseFramepacketData!);
                  //print("emrpacketfilterdata"+emrpacketfilterdata!.length.toString());
                  foo=4;
                  emrpacketfilterpagenumber++;
                });
              }

            }
            else{
              Fluttertoast.showToast(msg: "No records found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }
          }else
          if(state is FrameFilteremrpacketErorrState){
            _isLoading=false;
          }

          if (state is FrameFilterLoadingState) {
            //print("Entering in frame packet Filter loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is FrameFilterLoadedState) {
            if (state.frameFilterresponse.data == null) {
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }

            if (state.frameFilterresponse.data != null) {
              //print("Frame packet data loaded");
              if(applyclicked==true&&loginfilterexport==true){
                setState(() {
                  _isLoading=false;
                  framefilterdata!.clear();
                  framefilterdata!.addAll(state.frameFilterresponse.data!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;

                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading = false;
                  framefilterdata!.clear();
                  value = state.frameFilterresponse.totalRecords!;
                  framefilterdata!.addAll(state.frameFilterresponse.data!);
                  foo=5;
                  loginpacketfilterpagenumber++;
                });
              }


            } else {
              setState(() {
                _isLoading = false;
              });
            }
          } else if (state is FrameFilterErorrState) {
            //print("Frame packet Filter data error state");
            setState(() {
              _isLoading = false;
            });
          }
          if (state is FramePacketLoadingState) {
            //print("Entering in frame packet loading state");
            setState(() {
              _isLoading = true;
              // if (pagenumber > 1) {
              //   isincrement = true;
              //   pagenumber++;
              // }
            });
          } else if (state is FramePacketLoadedState) {
            if (state.FramePacketResponse.succeeded == false) {
              setState((){
                _isLoading = false;
              });
              Fluttertoast.showToast(msg: "No records for given period");
            }
            // if (state.FramePacketResponse.data != null) {
            //   //print("Frame packet data loaded");
            //   setState(() {
            //    // pageNumber++;
            //     _isLoading = false;
            //     value = state.FramePacketResponse.totalRecords!;
            //   });
            //  framedata!.addAll(state.FramePacketResponse.data!);
            //   for(int i=0; i<state.FramePacketResponse.data!.length-1;i++)
            //   {
            //     //print("i=========="+i.toString());
            //     framedata!.add(state.FramePacketResponse.data!.elementAt(i));
            //
            //   }
            //
            //   if(excelButtonClick==true){
            //
            //      //print("IF####");
            //        shareDeviceData(
            //
            //           framedata!,
            //            framefilterdata!,
            //            applyclicked,
            //            searchdataList!,
            //            isSearch);
            //       Navigator.of(context).popUntil(
            //               (route) => route.isCurrent);
            //
            //
            //   }
            //   else
            //     {
            //       //print("ELSE########");
            //     }
            //
            // }              //print("dataexport"+dataexport.toString());
            //print("FramePacketLoadedState"+dataexport.toString());

            else if (state.FramePacketResponse.data != null) {

              //print("dataexport"+dataexport.toString());
              if(dataexport==true){
                //print("dataexportcalled");
                setState(() {
                  _isLoading=false;
                  framedata!.clear();
                  framedata!.addAll(state.FramePacketResponse.data!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;

                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading = false;
                  // framedata!.clear();

                  //print("Data-------"+state.FramePacketResponse.data!.length.toString());
                  int length=state.FramePacketResponse.data!.length;
                  for(int i=0;i<length;i++)
                  {
                    //print("i----"+i.toString());
                    framedata!.add(state.FramePacketResponse.data!.elementAt(i));
                    //  //print("data entered..."+framedata!.length.toString());
                  }
                  foo=6;
                  currentpagenumber++;



                });
              }

            }
          } else if (state is FramePacketErrorState) {
            //print("Frame packet data error state");
            setState(() {
              _isLoading = false;
            });
            Fluttertoast.showToast(
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
              msg: "Something went wrong,Please try again",
            );
          }
          //! Search FramePacket States-----------------------------
          if (state is SearchFramePacketLoadingState) {
            //print("Entering in frame packet loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is SearchFramePacketLoadedState) {
            if(state.searchFramePacket.data!=null){
              if(searchexport==true&&isSearch==true){
                setState(() {
                  _isLoading=false;
                  searchdataList!.clear();
                  searchdataList!.addAll(state.searchFramePacket.data!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;

                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading = false;
                  searchdataList!.addAll(state.searchFramePacket.data!);
                  foo=7;
                  searchcurrentpagenubmer++;
                });
              }
            }



          } else if (state is SearchFramePacketErrorState) {
            //print("Frame packet data error state");
            setState(() {
              _isLoading = false;

            });
          }
          // filter search emr packet
          if (state is FrameFilterSearchemrLoadingState) {
            //print("Entering in frame packet loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FrameFilterSearchemrLoadedState) {
            if(state.searchFramePacket.data==null){
              _isLoading=false;
              Fluttertoast.showToast(msg: "No records found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }else
            if(state.searchFramePacket.data!.first.datewiseFramepacketData!=null){
              if(applyclicked==true&&isSearch==true&&emrfiltersearchexport==true){
                setState(() {
                  _isLoading=false;
                  emrfiltersearchdata!.clear();
                  emrfiltersearchdata!.addAll(state.searchFramePacket.data!.first.datewiseFramepacketData!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;
                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading = false;
                  int otafiltersearchdatarecords=state.searchFramePacket.totalRecords!;
                  //print("otafiltersearchdatarecords"+otafiltersearchdatarecords!.toString());
                  emrfiltersearchdata!.addAll(state.searchFramePacket.data!.first.datewiseFramepacketData!);
                  foo=12;
                  emrfiltersearchpagenumber++;

                });
              }

            }



          }
          else if (state is FrameFilterSearchemrErrorState) {
            //print("Frame packet data error state");
            setState(() {
              _isLoading = false;

            });
          }
          // filter search ota packet
          if (state is FrameFilterSearchotaLoadingState) {
            //print("Entering in frame packet loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FrameFilterSearchotaLoadedState) {
            if(state.searchFramePacket.data==null){
              _isLoading=false;
              Fluttertoast.showToast(msg: "No records found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }else
            if(state.searchFramePacket.data!.first.datewiseFramepacketData!=null){
              if(applyclicked==true&&isSearch==true&&otafiltersearchexport==true){
                setState(() {
                  _isLoading=false;
                  otafiltersearchdata!.clear();
                  otafiltersearchdata!.addAll(state.searchFramePacket.data!.first.datewiseFramepacketData!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;
                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading = false;
                  int otafiltersearchdatarecords=state.searchFramePacket.totalRecords!;
                  //print("otafiltersearchdatarecords"+otafiltersearchdatarecords!.toString());
                  otafiltersearchdata!.addAll(state.searchFramePacket.data!.first.datewiseFramepacketData!);
                  foo=8;
                  otafiltersearchpagenumber++;

                });
              }

            }



          }
          else if (state is FrameFilterSearchotaErrorState) {
            //print("Frame packet data error state");
            setState(() {
              _isLoading = false;

            });
          }
          //Filter search health paclet
          if (state is FrameFilterSearchhealthLoadingState) {
            //print("Entering in frame packet loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FrameFilterSearchhealthLoadedState) {
            if(state.searchFramePacket.data==null){
              _isLoading=false;
              Fluttertoast.showToast(msg: "No records found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }else
            if(state.searchFramePacket.data!.first.datewiseFramepacketData!=null){
              if(applyclicked==true&&isSearch==true&&healthfiltersearchexport==true){
                setState(() {
                  _isLoading=false;
                  healthfiltersearchdata!.clear();
                  healthfiltersearchdata!.addAll(state.searchFramePacket.data!.first.datewiseFramepacketData!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;
                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading = false;
                  int healthfiltersearchdatarecords=state.searchFramePacket.totalRecords!;
                  //print("healthfiltersearchdatarecords"+healthfiltersearchdatarecords.toString());
                  healthfiltersearchdata!.addAll(state.searchFramePacket.data!.first.datewiseFramepacketData!);
                  //print("healthfiltersearchdata"+healthfiltersearchdata!.length.toString());
                  foo=9;
                  healthfiltersearchpagenumber++;
                });
              }

            }



          }
          else if (state is FrameFilterSearchhealthErrorState) {
            //print("Frame packet data error state");
            setState(() {
              _isLoading = false;
              filtersearchdata!.clear();
            });
          }
          // Filter search login paclet
          if (state is FrameFilterSearchloginLoadingState) {
            //print("Entering in frame packet loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FrameFilterSearchloginLoadedState) {
            //print("Entering in frame packet loading state");
            if(state.searchFramePacket.data==null){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });

            }else
            if(state.searchFramePacket.data!.first.datewiseFramepacketData!=null){
              if(applyclicked==true&&isSearch==true&&loginfiltersearchexport==true){
                setState(() {
                  _isLoading=false;
                  loginfiltersearchdata!.clear();
                  loginfiltersearchdata!.addAll(state.searchFramePacket.data!.first.datewiseFramepacketData!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;

                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading = false;
                  int loginfiltersearchdatarecords=state.searchFramePacket.totalRecords!;
                  //print("loginfiltersearchdatarecords"+loginfiltersearchdatarecords.toString());
                  loginfiltersearchdata!.addAll(state.searchFramePacket.data!.first.datewiseFramepacketData!);
                  //print("loginfiltersearchdata"+loginfiltersearchdata!.length.toString());
                  foo=10;
                  loginfiltersearchpagenumber++;
                });
              }

            }



          }
          else if (state is FrameFilterSearchloginErrorState) {
            //print("Frame packet data error state");
            setState(() {
              _isLoading = false;
              filtersearchdata!.clear();
            });
          }
          // Filter search data paclet
          if (state is FrameFilterSearchLoadingState) {
            //print("Entering in frame packet loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FrameFilterSearchLoadedState) {
            if(state.searchFramePacket.data==null){
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: "Record not found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }
            else
            if(state.searchFramePacket.data!=null){
              if(applyclicked==true&&isSearch==true&&datafiltersearchexport==true){
                setState(() {
                  _isLoading=false;
                  filtersearchdata!.clear();
                  filtersearchdata!.addAll(state.searchFramePacket.data!);
                  shareDeviceData(
                      framedata!,
                      framefilterdata!,
                      applyclicked,
                      searchdataList!,
                      datapacketfilterdata!,
                      healthpacketfilterdata!,
                      otapacketfilterdata!,
                      emrpacketfilterdata!,
                      otafiltersearchdata!,
                      healthfiltersearchdata!,
                      loginfiltersearchdata!,
                      emrfiltersearchdata!,
                      filtersearchdata!,
                      isSearch);
                  Navigator.of(context).popUntil(
                          (route) => route.isCurrent);
                  datafiltersearchexport=false;
                  loginfiltersearchexport=false;
                  healthfiltersearchexport=false;
                  emrfiltersearchexport=false;
                  otafiltersearchexport=false;
                  datafilterexport=false;
                  loginfilterexport=false;
                  healthfilterexport=false;
                  otafilterexport=false;
                  emrfilterexport=false;
                  searchexport=false;
                  dataexport=false;
                  setState(() {
                    _isLoading=false;
                  });

                });
              }
              else{
                setState(() {
                  _isLoading = false;

                  filtersearchdata!.addAll(state.searchFramePacket.data!);
                  //print("filtersearchdata"+filtersearchdata!.length.toString());
                  foo=11;
                  datafiltersearchpagenumber++;
                });
              }

            }


          }
          else if (state is FrameFilterSearchErrorState) {
            //print("Frame packet data error state");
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
                                  if(isInsideOneCompany==false){
                                    toTimrInput.text = "";
                                    todateInput.text = "";
                                    fromTimeInput.text = "";
                                    fromdateInput.text = "";
                                    fpgolisttiletext = "";
                                    fpdclisttiletext = "";
                                    osvfvendorelist="-Select-";
                                    osvfbranchlist="-Select-";
                                    vwdvehiclenolisttiletext="-Select-";
                                    fpgolisttiletext == "-Select-";
                                    getframedata();
                                    getdata();
                                    getData();
                                    currentdatetime();
                                  }else{
                                    toTimrInput.text = "";
                                    todateInput.text = "";
                                    fromTimeInput.text = "";
                                    fromdateInput.text = "";
                                    fpgolisttiletext = "";
                                    fpdclisttiletext = "";
                                    osvfbranchlist=branchnamee;
                                    osvfvendorelist=vendorName;
                                    vwdvehiclenolisttiletext="-Select-";
                                    fpgolisttiletext == "-Select-";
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
                                borderRadius: BorderRadius.circular(50.0),
                                color: /*isapplybtnvisible ?*/ Colors
                                    .blue, /*: MyColors.blueColorCode.withOpacity(0.5)*/
                              ),
                              child: TextButton(
                                  child: const Text("Apply",
                                      style:
                                      TextStyle(color: Colors.white)),
                                  onPressed: () {
                                    datapacketfilterdata!.clear();
                                    healthpacketfilterdata!.clear();
                                    otapacketfilterdata!.clear();
                                    emrpacketfilterdata!.clear();
                                    framefilterdata!.clear();
                                    //print("Applyy clicked");
                                    //print("vendoreSr"+vendoreSr.toString());
                                    //print("brancfSr"+brancfSr.toString());
                                    //print("arainonari"+arainonari.toString());
                                    //print("fromDateController"+fromDateController.toString());
                                    //print("fromTimeController"+fromTimeController.toString());
                                    //print("toDateController"+toDateController.toString());
                                    //print("toTimeController"+toTimeController.toString());
                                    //print("fpdcvehicleno"+vwdvehiclenolisttiletext.toString());
                                    //print("fpgovehicleno"+fpgovehicleno.toString());


                                    searchController.text = "";
                                    if(fpgovehicleno=="-Select-"){
                                      Fluttertoast.showToast(
                                        msg: "Select packet",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1,
                                      );
                                    }else
                                    if(fromTimeController==""){
                                      Fluttertoast.showToast(
                                        msg: "Select From time",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1,
                                      );
                                    }else
                                    if(toTimeController==""){
                                      Fluttertoast.showToast(
                                        msg: "Select To time",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1,
                                      );
                                    }else
                                    if (toDateController != null &&
                                        fromDateController != null &&
                                        toTimeController != null &&
                                        fromTimeController != null &&
                                        vwdvehicleno != null &&
                                        fpgovehicleno != null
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
                              isvendoresf = false;

                            }else{
                              isvendoresf = true;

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
                                      isfilter
                                          ? _mainBloc.add(FramepacketDriverCodeEvent(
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
                                    "Frame Packet",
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
                                fpgolisttiletext == ""
                                    ? "-Select-"
                                    : fpgolisttiletext,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400),
                              ),
                              trailing: isfpgo
                                  ? IconButton(
                                icon: Icon(
                                  Icons.keyboard_arrow_up,
                                ),
                                onPressed: () {
                                  isfpgo = false;
                                  setState(() {});
                                },
                              )
                                  : IconButton(
                                icon: Icon(
                                  Icons.keyboard_arrow_down,
                                ),
                                onPressed: () {
                                  isfpgo = true;
                                  setState(() {});
                                },
                              ),
                            )),
                        isfpgo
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
                            itemCount: fpgdcdata!.length,
                            itemBuilder:
                                (BuildContext context, int index) {
                              var article = fpgdcdata![index];
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: GestureDetector(
                                  child: Text(
                                    article.framePacketName!
                                        .toString(),
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight:
                                        FontWeight.w400),
                                  ),
                                  onTap: () {
                                    //print(article.framePacketName);
                                    isfpgo = false;
                                    setState(() {
                                      fpgovehicleno = article
                                          .framePacketId
                                          .toString();
                                      //print(
                                       //   "This is vehicleregno.... - " +
                                          //    fpgovehicleno);
                                      fpgolisttiletext = article
                                          .framePacketName
                                          .toString();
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
                          width: MediaQuery.of(context).size.width - 20,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: const EdgeInsets.only(
                                      top: 2.0, bottom: 10),
                                  child: Text(
                                    "From Date/Time",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18),
                                  ),
                                ),
                                Row(
                                  // ignore: prefer_const_literals_to_create_immutables
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: TextField(
                                        // onChanged: (value) {
                                        //   fromDateController = value;
                                        // },
                                        onTap: () async {
                                          DateTime? pickedDate =
                                          await showDatePicker(
                                              context: context,
                                              initialDate:
                                              DateTime.now(),
                                              firstDate:
                                              DateTime(1950),
                                              lastDate:
                                              DateTime(2100));

                                          if (pickedDate != null) {
                                            //print(pickedDate);
                                            selectedDate=pickedDate;
                                            String formattedDate =
                                            DateFormat('dd-MMM-yyyy',
                                                'en_US')
                                                .format(pickedDate);
                                            formattedDate = formattedDate
                                                .replaceRange(
                                                3,
                                                6,
                                                formattedDate
                                                    .substring(3, 6)
                                                    .toLowerCase());
                                            //print(
                                                //"FormatDate is Set-----------");
                                            //print(formattedDate);
                                            fromDateController =
                                                formattedDate;
                                            setState(() {
                                              fromdateInput.text =
                                                  fromDateController;
                                            });
                                          } else {}
                                        },
                                        controller: fromdateInput,
                                        enabled: true,
                                        readOnly: true,
                                        decoration:  InputDecoration(
                                          filled: true,
                                          fillColor:
                                          MyColors.whiteColorCode,
                                          focusedBorder:
                                          OutlineInputBorder(
                                            borderRadius:
                                            BorderRadius.all(
                                                Radius.circular(4)),
                                            borderSide: BorderSide(
                                                width: 1,
                                                color: MyColors
                                                    .buttonColorCode),
                                          ),
                                          disabledBorder:
                                          OutlineInputBorder(
                                            borderRadius:
                                            BorderRadius.all(
                                                Radius.circular(4)),
                                            borderSide: BorderSide(
                                                width: 1,
                                                color: Colors.orange),
                                          ),
                                          enabledBorder:
                                          OutlineInputBorder(
                                            borderRadius:
                                            BorderRadius.all(
                                                Radius.circular(4)),
                                            borderSide: BorderSide(
                                                width: 1,
                                                color: MyColors
                                                    .textColorCode),
                                          ),
                                          border: OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(4)),
                                              borderSide: BorderSide(
                                                width: 1,
                                              )),
                                          errorBorder: OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(4)),
                                              borderSide: BorderSide(
                                                  width: 1,
                                                  color: MyColors
                                                      .textBoxBorderColorCode)),
                                          focusedErrorBorder:
                                          OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(
                                                      4)),
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: MyColors
                                                      .buttonColorCode)),
                                          hintText: actualDate,
                                          suffixIcon: Icon(
                                            Icons.calendar_today_outlined,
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
                                        padding: const EdgeInsets.only(
                                            left: 4.0),
                                        child: TextField(
                                          // onChanged: (value) {
                                          //   fromTimeController = value;
                                          // },
                                          onTap: () async {
                                            final DateFormat formatter =
                                            DateFormat(
                                                'H:mm',
                                                Localizations
                                                    .localeOf(
                                                    context)
                                                    .toLanguageTag());
                                            final TimeOfDay? picked =
                                            await showTimePicker(
                                                context: context,
                                                initialTime:
                                                TimeOfDay.now());
                                            builder:
                                                (BuildContext context,
                                                Widget? child) {
                                              return MediaQuery(
                                                  data: MediaQuery.of(
                                                      context)
                                                      .copyWith(
                                                      alwaysUse24HourFormat:
                                                      true),
                                                  child: child!);
                                            };
                                            if (picked != null) {
                                              final String fromTime =
                                              formatter.format(
                                                  DateTime(
                                                      0,
                                                      1,
                                                      1,
                                                      picked.hour,
                                                      picked.minute));
                                              fromTimeController =
                                                  fromTime;
                                              setState(() {
                                                fromTimeInput.text =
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
                                            fillColor:
                                            MyColors.whiteColorCode,
                                            focusedBorder:
                                            OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(4)),
                                              borderSide: BorderSide(
                                                  width: 1,
                                                  color: MyColors
                                                      .buttonColorCode),
                                            ),
                                            disabledBorder:
                                            OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(4)),
                                              borderSide: BorderSide(
                                                  width: 1,
                                                  color: Colors.orange),
                                            ),
                                            enabledBorder:
                                            OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(4)),
                                              borderSide: BorderSide(
                                                  width: 1,
                                                  color: MyColors
                                                      .textColorCode),
                                            ),
                                            border: OutlineInputBorder(
                                                borderRadius:
                                                BorderRadius.all(
                                                    Radius.circular(
                                                        4)),
                                                borderSide: BorderSide(
                                                  width: 1,
                                                )),
                                            errorBorder: OutlineInputBorder(
                                                borderRadius:
                                                BorderRadius.all(
                                                    Radius.circular(
                                                        4)),
                                                borderSide: BorderSide(
                                                    width: 1,
                                                    color: MyColors
                                                        .textBoxBorderColorCode)),
                                            focusedErrorBorder:
                                            OutlineInputBorder(
                                                borderRadius:
                                                BorderRadius.all(
                                                    Radius
                                                        .circular(
                                                        4)),
                                                borderSide: BorderSide(
                                                    width: 2,
                                                    color: MyColors
                                                        .buttonColorCode)),
                                            hintText: "hh:mm:AM",
                                            suffixIcon: Icon(
                                              Icons.watch_later_outlined,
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
                                          controller: fromTimeInput,
                                          // controller: _passwordController,
                                          // onChanged: _authenticationFormBloc.onPasswordChanged,
                                          obscureText: false,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Padding(
                                  padding: EdgeInsets.only(
                                      top: 2.0, bottom: 10),
                                  child: Text(
                                    "To Date/Time",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18),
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
                                              context: context,
                                              initialDate:
                                              DateTime.now(),
                                              firstDate:
                                              DateTime(1950),
                                              lastDate:
                                              DateTime(2100));

                                          if (pickedDate != null) {
                                            //print(pickedDate);
                                            selectedToDate=pickedDate;
                                            String toDate = DateFormat(
                                                'dd-MMM-yyyy',
                                                'en_US')
                                                .format(pickedDate);
                                            toDate = toDate.replaceRange(
                                                3,
                                                6,
                                                toDate
                                                    .substring(3, 6)
                                                    .toLowerCase());
                                            //print(
                                               // "toDate is Set-----------");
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
                                        decoration:  InputDecoration(
                                          filled: true,
                                          fillColor:
                                          MyColors.whiteColorCode,
                                          focusedBorder:
                                          OutlineInputBorder(
                                            borderRadius:
                                            BorderRadius.all(
                                                Radius.circular(4)),
                                            borderSide: BorderSide(
                                                width: 1,
                                                color: MyColors
                                                    .buttonColorCode),
                                          ),
                                          disabledBorder:
                                          OutlineInputBorder(
                                            borderRadius:
                                            BorderRadius.all(
                                                Radius.circular(4)),
                                            borderSide: BorderSide(
                                                width: 1,
                                                color: Colors.orange),
                                          ),
                                          enabledBorder:
                                          OutlineInputBorder(
                                            borderRadius:
                                            BorderRadius.all(
                                                Radius.circular(4)),
                                            borderSide: BorderSide(
                                                width: 1,
                                                color: MyColors
                                                    .textColorCode),
                                          ),
                                          border: OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(4)),
                                              borderSide: BorderSide(
                                                width: 1,
                                              )),
                                          errorBorder: OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(4)),
                                              borderSide: BorderSide(
                                                  width: 1,
                                                  color: MyColors
                                                      .textBoxBorderColorCode)),
                                          focusedErrorBorder:
                                          OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(
                                                      4)),
                                              borderSide: BorderSide(
                                                  width: 2,
                                                  color: MyColors
                                                      .buttonColorCode)),
                                          hintText: actualDate,
                                          suffixIcon: Icon(
                                            Icons.calendar_today_outlined,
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
                                        padding: const EdgeInsets.only(
                                            left: 4.0),
                                        child: TextField(
                                          onTap: () async {
                                            final DateFormat formatter =
                                            DateFormat(
                                                'H:mm',
                                                Localizations
                                                    .localeOf(
                                                    context)
                                                    .toLanguageTag());
                                            final TimeOfDay? picked =
                                            await showTimePicker(
                                                context: context,
                                                initialTime:
                                                TimeOfDay.now());
                                            builder:
                                                (BuildContext context,
                                                Widget? child) {
                                              return MediaQuery(
                                                  data: MediaQuery.of(
                                                      context)
                                                      .copyWith(
                                                      alwaysUse24HourFormat:
                                                      true),
                                                  child: child!);
                                            };
                                            if (picked != null) {
                                              final String toTime =
                                              formatter.format(
                                                  DateTime(
                                                      0,
                                                      1,
                                                      1,
                                                      picked.hour,
                                                      picked.minute));
                                              toTimeController = toTime;
                                              setState(() {
                                                toTimrInput.text =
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
                                            fillColor:
                                            MyColors.whiteColorCode,
                                            focusedBorder:
                                            OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(4)),
                                              borderSide: BorderSide(
                                                  width: 1,
                                                  color: MyColors
                                                      .buttonColorCode),
                                            ),
                                            disabledBorder:
                                            OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(4)),
                                              borderSide: BorderSide(
                                                  width: 1,
                                                  color: Colors.orange),
                                            ),
                                            enabledBorder:
                                            OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.all(
                                                  Radius.circular(4)),
                                              borderSide: BorderSide(
                                                  width: 1,
                                                  color: MyColors
                                                      .textColorCode),
                                            ),
                                            border: OutlineInputBorder(
                                                borderRadius:
                                                BorderRadius.all(
                                                    Radius.circular(
                                                        4)),
                                                borderSide: BorderSide(
                                                  width: 1,
                                                )),
                                            errorBorder: OutlineInputBorder(
                                                borderRadius:
                                                BorderRadius.all(
                                                    Radius.circular(
                                                        4)),
                                                borderSide: BorderSide(
                                                    width: 1,
                                                    color: MyColors
                                                        .textBoxBorderColorCode)),
                                            focusedErrorBorder:
                                            OutlineInputBorder(
                                                borderRadius:
                                                BorderRadius.all(
                                                    Radius
                                                        .circular(
                                                        4)),
                                                borderSide: BorderSide(
                                                    width: 2,
                                                    color: MyColors
                                                        .buttonColorCode)),
                                            hintText: "hh:mm:AM",
                                            suffixIcon: Icon(
                                              Icons.watch_later_outlined,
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
                                          controller: toTimrInput,
                                          obscureText: false,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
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
                                excelButtonClick=true;
                                //print("excelButtonClick"+excelButtonClick.toString());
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
                                    datafiltersearchexport=true;
                                    loginfiltersearchexport=true;
                                    healthfiltersearchexport=true;
                                    emrfiltersearchexport=true;
                                    otafiltersearchexport=true;
                                    datafilterexport=true;
                                    loginfilterexport=true;
                                    healthfilterexport=true;
                                    otafilterexport=true;
                                    emrfilterexport=true;
                                    searchexport=true;
                                    dataexport=true;

                                    if(applyclicked==true&&isSearch==true&&datafiltersearchexport==true){
                                      _mainBloc.add(FrameFilterSearchEvent(
                                        token: token,
                                        vendorId: vendorid,
                                        branchId: branchid,
                                        araiNonarai: arainonari,
                                        fromDate: fromDateController,
                                        formTime: fromTimeController,
                                        toDate: toDateController,
                                        toTime: toTimeController,
                                        imeino: vwdvehicleno,
                                        searchText: searchClass.searchStr,
                                        framepacketoption: Sframpacketoption,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));

                                    }else
                                    if(applyclicked==true&&isSearch==true&&loginfiltersearchexport==true){
                                      _mainBloc.add(FrameFilterSearchloginpacketEvent(
                                        token: token,
                                        vendorId: vendorid,
                                        branchId: branchid,
                                        araiNonarai: arainonari,
                                        fromDate: fromDateController,
                                        formTime: fromTimeController,
                                        toDate: toDateController,
                                        toTime: toTimeController,
                                        imeino: vwdvehicleno,
                                        searchText: searchClass.searchStr,
                                        framepacketoption: Sframpacketoption,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));
                                    }else
                                    if(applyclicked==true&&isSearch==true&&healthfiltersearchexport==true){
                                      _mainBloc.add(FrameFilterSearchhealthpacketEvent(
                                        token: token,
                                        vendorId: vendorid,
                                        branchId: branchid,
                                        araiNonarai: arainonari,
                                        fromDate: fromDateController,
                                        formTime: fromTimeController,
                                        toDate: toDateController,
                                        toTime: toTimeController,
                                        imeino: vwdvehicleno,
                                        searchText: searchClass.searchStr,
                                        framepacketoption: Sframpacketoption,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));
                                    }else
                                    if(applyclicked==true&&isSearch==true&&otafiltersearchexport==true){
                                      _mainBloc.add(FrameFilterSearchotapacketEvent(
                                        token: token,
                                        vendorId: vendorid,
                                        branchId: branchid,
                                        araiNonarai: arainonari,
                                        fromDate: fromDateController,
                                        formTime: fromTimeController,
                                        toDate: toDateController,
                                        toTime: toTimeController,
                                        imeino: vwdvehicleno,
                                        searchText: searchClass.searchStr,
                                        framepacketoption: Sframpacketoption,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));
                                    }

                                    else if(applyclicked==true&&datafilterexport==true){
                                      _mainBloc.add(FrameFilterdatapacketEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arainonari,
                                          fromdate: fromDateController,
                                          fromtime: fromTimeController,
                                          todate: toDateController,
                                          totime: toTimeController,
                                          vehiclelist:
                                          vwdvehicleno == null
                                              ? "ALL"
                                              : vwdvehicleno,
                                          framepacketoption:
                                          fpgovehicleno == null
                                              ? "ALL"
                                              : fpgovehicleno,
                                          pagenumber: 1,
                                          pagesize: 50000));
                                    }
                                    else if(applyclicked==true&&loginfilterexport==true){
                                      _mainBloc.add(FrameFilterEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arainonari,
                                          fromdate: fromDateController,
                                          fromtime: fromTimeController,
                                          todate: toDateController,
                                          totime: toTimeController,
                                          vehiclelist:
                                          vwdvehicleno == null
                                              ? "ALL"
                                              : vwdvehicleno,
                                          framepacketoption:
                                          fpgovehicleno == null
                                              ? "ALL"
                                              : fpgovehicleno,
                                          pagenumber: 1,
                                          pagesize: 50000));
                                    }
                                    else if(applyclicked==true&&otafilterexport==true){
                                      _mainBloc.add( FrameFilterotapacketEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arainonari,
                                          fromdate: fromDateController,
                                          fromtime: fromTimeController,
                                          todate: toDateController,
                                          totime: toTimeController,
                                          vehiclelist:
                                          vwdvehicleno == null
                                              ? "ALL"
                                              : vwdvehicleno,
                                          framepacketoption:
                                          fpgovehicleno == null
                                              ? "ALL"
                                              : fpgovehicleno,
                                          pagenumber: 1,
                                          pagesize: 50000));
                                    }
                                    else if(applyclicked==true&&emrfilterexport==true){
                                      _mainBloc.add(FrameFilteremrpacketEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arainonari,
                                          fromdate: fromDateController,
                                          fromtime: fromTimeController,
                                          todate: toDateController,
                                          totime: toTimeController,
                                          vehiclelist:
                                          vwdvehicleno == null
                                              ? "ALL"
                                              : vwdvehicleno,
                                          framepacketoption:
                                          fpgovehicleno == null
                                              ? "ALL"
                                              : fpgovehicleno,
                                          pagenumber:1,
                                          pagesize: 50000));
                                    }
                                    else if(applyclicked==true&&healthfilterexport==true){
                                      _mainBloc.add(FrameFilterhealthpacketEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arainonari,
                                          fromdate: fromDateController,
                                          fromtime: fromTimeController,
                                          todate: toDateController,
                                          totime: toTimeController,
                                          vehiclelist:
                                          vwdvehicleno == null
                                              ? "ALL"
                                              : vwdvehicleno,
                                          framepacketoption:
                                          fpgovehicleno == null
                                              ? "ALL"
                                              : fpgovehicleno,
                                          pagenumber: 1,
                                          pagesize: 50000));
                                    }
                                    else
                                    if(isSearch==true&&searchexport==true){
                                      _mainBloc.add(SearchFramePacktReportEvent(
                                        token: token,
                                        vendorId: vendorid,
                                        branchId: branchid,
                                        araiNonarai: arainonari,
                                        fromDate: actualDate,
                                        toDate: actualDate,
                                        toTime: totime,
                                        formTime: fromtime,
                                        framepacketoption: frampacketoption,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                        searchText: searchClass.searchStr,
                                      ));
                                    }else
                                    if(dataexport==true)
                                    {
                                      _mainBloc.add(FramePacketEvents(
                                          token: token,
                                          vendorId: vendorid,
                                          branchId: branchid,
                                          araiNonarai: arainonari,
                                          fromDate: actualDate,
                                          formTime: fromtime,
                                          toDate: actualDate,
                                          toTime: totime,
                                          imeno: imeno,
                                          framepacketoption: frampacketoption,
                                          pageNumber: 1,
                                          pageSize: 50000));
                                    }
                                    else{
                                      //print("..");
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
                                  // //print("File path------${files}");excelButtonClick=true;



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
                      /*   GestureDetector(
                              onTap: () async {
                                pdfdatalist.clear();
                                pdfdatalist.addAll(framedata!);
                                pdffilterlist.clear();
                                pdffilterlist.addAll(framefilterdata!);
                                pdfsearchlist.clear();
                                pdfsearchlist.addAll(searchdataList!);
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
                    (applyclicked && isSearch)
                        ? BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            /* filtersearchdata!.isEmpty
                                        ? ""
                                        : filtersearchdata!.length.toString() +*/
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
                            /*   framefilterdata!.isEmpty
                                        ? ""
                                        : framefilterdata!.length.toString() +*/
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
                            /*  searchdataList!.isEmpty
                                            ? ""
                                            : searchdataList!.length
                                                    .toString() +*/
                            " Search Records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        })
                        : BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            //   framedata!.length.toString() +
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
                                      : actualDate + "  -  ",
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
                                          fpdclisttiletext == null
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
                    //  Padding(
                    //   padding: EdgeInsets.all(8),
                    //   child: Column(
                    //     children: [
                    //       Text(
                    //         "Group By(${fpdclisttiletext ?? "-"}) Total :- " +
                    //                       formatDuration(
                    //                           durationString),
                    //         style: TextStyle(
                    //             fontSize: 18,
                    //             fontWeight: FontWeight.w600),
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

                    ( applyclicked && isSearch )
                        ? Sframpacketoption=="LOGINPACKET"
                        ?loginfiltersearchdata!.isEmpty?
                    Center(
                        child: Text(
                          " ",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        )):
                    Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  framefilterdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    framefilterdata![index];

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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.header == null
                                                                    ? "nodata"
                                                                    : article.header!,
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
                                                              "Vehicle Reg No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleRegNo!,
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imei!,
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
                                                              "FirmwareversionHardware",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.firmwareversionHardware!,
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
                                                                "Firmwareversionsoftware",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.firmwareversionSoftware!,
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
                                                              "Latitude",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.latitude!,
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
                                                                "Longitude",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.longitude!,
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
                                                              "LattitudeDir",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.latitudeDir!,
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
                                                                "LongitudeDir",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .longitudeDir!,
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
                                                /* Padding(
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
                                                                            "-",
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
                                                                          "Network Op Name",
                                                                          style: TextStyle(
                                                                              color: MyColors.textprofiledetailColorCode,
                                                                              fontSize: 18),
                                                                        ),
                                                                        Text(
                                                                          "-",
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
                                                                            "Ignition",
                                                                            style:
                                                                                TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                          ),
                                                                          Text(
                                                                            "1",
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
                                                                          "Man Ppower Status",
                                                                          style: TextStyle(
                                                                              color: MyColors.textprofiledetailColorCode,
                                                                              fontSize: 18),
                                                                        ),
                                                                        Text(
                                                                          "-",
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
                                                                            "GSM Signal Strength",
                                                                            style:
                                                                                TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                          ),
                                                                          Text(
                                                                            "-",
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
                                                                          "Frame Number",
                                                                          style: TextStyle(
                                                                              color: MyColors.textprofiledetailColorCode,
                                                                              fontSize: 18),
                                                                        ),
                                                                        Text(
                                                                          "-",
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
                                                                            "Distance Travel",
                                                                            style:
                                                                                TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                          ),
                                                                          Text(
                                                                            "-",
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
                                                                          "Address",
                                                                          style: TextStyle(
                                                                              color: MyColors.textprofiledetailColorCode,
                                                                              fontSize: 18),
                                                                        ),
                                                                        Text(
                                                                          "-",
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
                                                              ),*/
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  });
                            }))
                        :

                    Sframpacketoption=="HEALTHPACKET"

                        ?healthfiltersearchdata!.isEmpty?
                    Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        )):
                    Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  healthfiltersearchdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    healthfiltersearchdata![index];
                                    // //print("healthpacketfilterdata packet list*****************");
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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.header == null
                                                                    ? "nodata"
                                                                    : article.header!,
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
                                                              "Vendor Id",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vendorID!,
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imei!,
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
                                                              "Vehicle Reg No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleRegNo!,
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
                                                                "Batterypercentage",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.batteryPercentage!,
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
                                                              "MemoryPercentage",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.memoryPercentage!,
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
                                                                "LowBattrythresholdvalue",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.lowBatteryThresholdValue!,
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
                                                              "Updated On",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.updatedOn!,
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                                                ))*/
                                                    ],
                                                  ),
                                                ),
                                                /* Padding(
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
                                                                    "-",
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
                                                                      "Network Op Name",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "Ignition",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "1",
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
                                                                      "Man Ppower Status",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "GSM Signal Strength",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Frame Number",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "Distance Travel",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Address",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                      ),*/
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  });
                            }))
                        :
                    Sframpacketoption=="EMRPACKET"

                        ?emrpacketfilterdata!.isEmpty?
                    Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        )):
                    Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  emrpacketfilterdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    emrpacketfilterdata![index];
                                    //print("emrpacketfilterdata packet list*****************");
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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.packetHeader== null
                                                                    ? "nodata"
                                                                    : article.packetHeader!,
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
                                                              "Packet Type",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.packetType!,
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imeiNo!,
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
                                                              "Vehicle Reg No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleRegNo!,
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
                                                                "Date",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.date!,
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
                                                              "Time",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.time!,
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
                                                                "Latitude Direction",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.latitudeDirection!,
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
                                                              "Lattitude",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.latitude!,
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
                                                                "Longitude",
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
                                                              "Longitude Direction",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.longitudeDirection!,
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                                                      "Network Op Name",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
                                                                      textAlign:
                                                                      TextAlign.left,
                                                                      style: TextStyle(
                                                                          color: MyColors.text5ColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                  ],
                                                                ))*/
                                                    ],
                                                  ),
                                                ),
                                                /*  Padding(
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
                                                                    "Ignition",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "1",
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
                                                                      "Man Ppower Status",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "GSM Signal Strength",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Frame Number",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "Distance Travel",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Address",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                      ),*/
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  });
                            })):
                    Sframpacketoption=="OTAPACKET"

                        ?otafiltersearchdata!.isEmpty?
                    Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        )):
                    Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  otafiltersearchdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    otafiltersearchdata![index];
                                    //print("otapacketfilterdata packet list*****************");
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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.header == null
                                                                    ? "nodata"
                                                                    : article.header!,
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
                                                              "Trans Id",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.transID.toString(),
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imei!,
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
                                                              "Vehicle Reg No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleRegNo!,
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
                                                                "Mobile No",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.iporMobile!,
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
                                                              "Data",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.data!,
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
                                                                "Updated on",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.updatedOn!,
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
                                                /* Padding(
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
                                                                    "Lattitude",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    article.araINONARAI!,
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
                                                                      "Longitude",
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
                                                                    "Speed",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Network Op Name",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "Ignition",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "1",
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
                                                                      "Man Ppower Status",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "GSM Signal Strength",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Frame Number",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "Distance Travel",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Address",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                      ),*/
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  });
                            })):

                    filtersearchdata!.isEmpty
                        ? Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))

                        : Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  filtersearchdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    filtersearchdata![index];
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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.header == null
                                                                    ? "nodata"
                                                                    : article.header!,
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
                                                              "Vendor Id",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              "-",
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imei!,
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
                                                              "Vehicle Reg No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleRegNo!,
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
                                                                "GPSFix",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                "1",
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
                                                              "Date",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              "-",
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
                                                                "Time",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                "-",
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
                                                              "Lattitude",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.latitude!,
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
                                                                "Longitude",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .longitude!,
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
                                                              "-",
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
                                                                "Network Op Name",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                "-",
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
                                                              "Ignition",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              "1",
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
                                                                "Man Ppower Status",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                "-",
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
                                                              "GSM Signal Strength",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              "-",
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
                                                                "Frame Number",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                "-",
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
                                                              "Distance Travel",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              "-",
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
                                                                "Address",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                "-",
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

                        ?
                    fpgovehicleno=="OTAPACKET"

                        ?otapacketfilterdata!.isEmpty?
                    Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        )):
                    Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  otapacketfilterdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    otapacketfilterdata![index];
                                    //print("otapacketfilterdata packet list*****************");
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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.header == null
                                                                    ? "nodata"
                                                                    : article.header!,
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
                                                              "Trans Id",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.transID.toString(),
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imei!,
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
                                                              "Vehicle Reg No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleRegNo!,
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
                                                                "Mobile No",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.iporMobile!,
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
                                                              "Data",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.data!,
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
                                                                "Updated on",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.updatedOn!,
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
                                                /* Padding(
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
                                                                    "Lattitude",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    article.araINONARAI!,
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
                                                                      "Longitude",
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
                                                                    "Speed",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Network Op Name",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "Ignition",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "1",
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
                                                                      "Man Ppower Status",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "GSM Signal Strength",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Frame Number",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "Distance Travel",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Address",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                      ),*/
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  });
                            })):
                    fpgovehicleno=="EMRPACKET"

                        ?emrpacketfilterdata!.isEmpty?
                    Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        )):
                    Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  emrpacketfilterdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    emrpacketfilterdata![index];
                                    //print("emrpacketfilterdata packet list*****************");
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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.packetHeader== null
                                                                    ? "nodata"
                                                                    : article.packetHeader!,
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
                                                              "Packet Type",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.packetType!,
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imeiNo!,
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
                                                              "Vehicle Reg No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleRegNo!,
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
                                                                "Date",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.date!,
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
                                                              "Time",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.time!,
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
                                                                "Latitude Direction",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.latitudeDirection!,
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
                                                              "Lattitude",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.latitude!,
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
                                                                "Longitude",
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
                                                              "Longitude Direction",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.longitudeDirection!,
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                                                      "Network Op Name",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
                                                                      textAlign:
                                                                      TextAlign.left,
                                                                      style: TextStyle(
                                                                          color: MyColors.text5ColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                  ],
                                                                ))*/
                                                    ],
                                                  ),
                                                ),
                                                /*  Padding(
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
                                                                    "Ignition",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "1",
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
                                                                      "Man Ppower Status",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "GSM Signal Strength",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Frame Number",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "Distance Travel",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Address",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                      ),*/
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  });
                            })):
                    fpgovehicleno=="HEALTHPACKET"

                        ?healthpacketfilterdata!.isEmpty?
                    Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        )):
                    Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  healthpacketfilterdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    healthpacketfilterdata![index];
                                    //print("healthpacketfilterdata packet list*****************");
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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.header == null
                                                                    ? "nodata"
                                                                    : article.header!,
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
                                                              "Vendor Id",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vendorID!,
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imei!,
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
                                                              "Vehicle Reg No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleRegNo!,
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
                                                                "Batterypercentage",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.batteryPercentage!,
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
                                                              "MemoryPercentage",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.memoryPercentage!,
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
                                                                "LowBattrythresholdvalue",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.lowBatteryThresholdValue!,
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
                                                              "Updated On",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.updatedOn!,
                                                              style:
                                                              TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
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
                                                                ))*/
                                                    ],
                                                  ),
                                                ),
                                                /* Padding(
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
                                                                    "-",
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
                                                                      "Network Op Name",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "Ignition",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "1",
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
                                                                      "Man Ppower Status",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "GSM Signal Strength",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Frame Number",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                                    "Distance Travel",
                                                                    style:
                                                                    TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                  ),
                                                                  Text(
                                                                    "-",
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
                                                                      "Address",
                                                                      style: TextStyle(
                                                                          color: MyColors.textprofiledetailColorCode,
                                                                          fontSize: 18),
                                                                    ),
                                                                    Text(
                                                                      "-",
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
                                                      ),*/
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  });
                            }))
                        :


                    fpgovehicleno=="DATAPACKET"

                        ?datapacketfilterdata!.isEmpty?
                    Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        )):
                    Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  datapacketfilterdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    datapacketfilterdata![index];
                                    //print("data packet list*****************");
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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.header == null
                                                                    ? "nodata"
                                                                    : article.header!,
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
                                                              "Vendor Id",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vendorID!,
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imei!,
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
                                                              "Vehicle Reg No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleRegNo!,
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
                                                                "GPSFix",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.gpsFix!,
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
                                                              "Date",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.date!,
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
                                                                "Time",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.time!,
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
                                                              "Lattitude",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.latitude!,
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
                                                                "Longitude",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .longitude!,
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
                                                              article.speed!.toString(),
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
                                                                "Network Op Name",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.networkOperatorName!,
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
                                                              "Ignition",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.ignition!,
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
                                                                "Main power Status",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.mainPowerStatus!,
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
                                                              "GSM Signal Strength",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.gsmSignalStrength!,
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
                                                                "Frame Number",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.frameNumber!,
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
                                                              "Distance Travel",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.distancetravel!,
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
                                                                "Address",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.address!,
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
                            })):

                    framefilterdata!.isEmpty
                        ? Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))

                        : Padding(
                        padding:
                        const EdgeInsets.only(top: 20.0),
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  framefilterdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    framefilterdata![index];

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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.header == null
                                                                    ? "nodata"
                                                                    : article.header!,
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
                                                              "Vehicle Reg No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vehicleRegNo!,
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imei!,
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
                                                              "FirmwareversionHardware",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.firmwareversionHardware!,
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
                                                                "Firmwareversionsoftware",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.firmwareversionSoftware!,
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
                                                              "Latitude",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.latitude!,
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
                                                                "Longitude",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.longitude!,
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
                                                              "LattitudeDir",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.latitudeDir!,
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
                                                                "LongitudeDir",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .longitudeDir!,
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
                                                /* Padding(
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
                                                                            "-",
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
                                                                          "Network Op Name",
                                                                          style: TextStyle(
                                                                              color: MyColors.textprofiledetailColorCode,
                                                                              fontSize: 18),
                                                                        ),
                                                                        Text(
                                                                          "-",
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
                                                                            "Ignition",
                                                                            style:
                                                                                TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                          ),
                                                                          Text(
                                                                            "1",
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
                                                                          "Man Ppower Status",
                                                                          style: TextStyle(
                                                                              color: MyColors.textprofiledetailColorCode,
                                                                              fontSize: 18),
                                                                        ),
                                                                        Text(
                                                                          "-",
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
                                                                            "GSM Signal Strength",
                                                                            style:
                                                                                TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                          ),
                                                                          Text(
                                                                            "-",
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
                                                                          "Frame Number",
                                                                          style: TextStyle(
                                                                              color: MyColors.textprofiledetailColorCode,
                                                                              fontSize: 18),
                                                                        ),
                                                                        Text(
                                                                          "-",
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
                                                                            "Distance Travel",
                                                                            style:
                                                                                TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                                          ),
                                                                          Text(
                                                                            "-",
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
                                                                          "Address",
                                                                          style: TextStyle(
                                                                              color: MyColors.textprofiledetailColorCode,
                                                                              fontSize: 18),
                                                                        ),
                                                                        Text(
                                                                          "-",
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
                                                              ),*/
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
                        padding: const EdgeInsets.only(top: 20.0),
                        child: BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller: vehicleRecordController,
                                  itemCount: framedata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article = framedata![index];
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
                                                                "Header",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article.header ==
                                                                    null
                                                                    ? "nodata"
                                                                    : article
                                                                    .header!,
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
                                                                  .vehicleRegNo!,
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
                                                                "IMEI",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .imei!,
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
                                                      /*  Expanded(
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
                                                                  .vehicleRegNo!,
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
                                                                "GPSFix",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .gpsFix!,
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
                                                              "Date",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .date!,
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
                                                                "Time",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .time!,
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
                                                              "Lattitude",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .latitude!,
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
                                                                "Longitude",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .longitude!,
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
                                                                "Network Op Name",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .networkOperatorName!,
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
                                                              "Ignition",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .ignition!,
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
                                                                "Man Ppower Status",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .mainPowerStatus!,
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
                                                              "GSM Signal Strength",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .gsmSignalStrength!,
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
                                                                "Frame Number",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .frameNumber!,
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
                                                              "Distance Travel",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .distancetravel!,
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
                        : searchdataList!.isEmpty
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
                        child: searchdataList!.length != 0
                            ? BlocBuilder<MainBloc,
                            MainState>(
                          builder:
                              (context, state) {
                            return ListView.builder(
                                shrinkWrap: true,
                                controller:
                                vehicleRecordController,
                                itemCount:
                                searchdataList!
                                    .length,
                                itemBuilder:
                                    (context,
                                    index) {
                                  var sr =
                                      index + 1;
                                  var article =
                                  searchdataList![
                                  index];
                                  // //print(
                                  //     "Search dat list is ----> ${searchdataList!.elementAt(index).vendorID}");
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
                                    child:
                                    Container(
                                      padding: EdgeInsets.only(
                                          top: 15,
                                          left: 14,
                                          right: 14,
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
                                            Radius.circular(10)),
                                      ),
                                      child:
                                      SingleChildScrollView(
                                        // controller: overSpeedScrollController,
                                        child:
                                        Padding(
                                          padding: const EdgeInsets
                                              .only(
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
                                            CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding:
                                                const EdgeInsets.only(top: 15.0, bottom: 15),
                                                child:
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                                                              "Header",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.header!,
                                                              textAlign: TextAlign.left,
                                                              style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ))
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                const EdgeInsets.only(top: 15.0, bottom: 15),
                                                child:
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "Vendor Id",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.vendorID!.toString(),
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
                                                              "IMEI",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.imei!,
                                                              textAlign: TextAlign.left,
                                                              style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ))
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                const EdgeInsets.only(top: 15.0, bottom: 15),
                                                child:
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "Vehicle Reg No",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.vehicleRegNo!,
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
                                                              "GPSFix",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.gpsFix!,
                                                              textAlign: TextAlign.left,
                                                              style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ))
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                const EdgeInsets.only(top: 15.0, bottom: 15),
                                                child:
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "Date",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.date!,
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
                                                              "Time",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.time!,
                                                              textAlign: TextAlign.left,
                                                              style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ))
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                const EdgeInsets.only(top: 15.0, bottom: 15),
                                                child:
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "Lattitude",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.latitude!,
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
                                                              "Longitude",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.longitude!,
                                                              textAlign: TextAlign.left,
                                                              style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ))
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                const EdgeInsets.only(top: 15.0, bottom: 15),
                                                child:
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                                                            article.speed!,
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
                                                              "Network Op Name",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.networkOperatorName!,
                                                              textAlign: TextAlign.left,
                                                              style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ))
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                const EdgeInsets.only(top: 15.0, bottom: 15),
                                                child:
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "Ignition",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.ignition!,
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
                                                              "Man Power Status",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.mainPowerStatus!,
                                                              textAlign: TextAlign.left,
                                                              style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ))
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                const EdgeInsets.only(top: 15.0, bottom: 15),
                                                child:
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "GSM Signal Strength",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.gsmSignalStrength!,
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
                                                              "Frame Number",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.frameNumber!,
                                                              textAlign: TextAlign.left,
                                                              style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ))
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                const EdgeInsets.only(top: 15.0, bottom: 15),
                                                child:
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                                                            article.distancetravel!,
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
                          },
                        )
                            : Center(
                            child: Text(
                              "Data Not Found..",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight.bold),
                            )))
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

    else
    if( fpgolisttiletext == "-Select-" ){
      Fluttertoast.showToast(
        msg:
        "Please Select the packet",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else{
      //print("else api call..");
      if(fpgovehicleno=="DATAPACKET"){

        //print("datapacketcalled");
        _mainBloc.add(FrameFilterdatapacketEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            arai: arainonari,
            fromdate: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist:
            vwdvehicleno == null
                ? "ALL"
                : vwdvehicleno,
            framepacketoption:
            fpgovehicleno == null
                ? "ALL"
                : fpgovehicleno,
            pagenumber: 1,
            pagesize: 200));
        setState(() {
          isfilter = false;
          applyclicked = true;
        });
      }else
      if(fpgovehicleno=="HEALTHPACKET"){
        //print("healthcalled");
        _mainBloc.add(FrameFilterhealthpacketEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            arai: arainonari,
            fromdate: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist:
            vwdvehicleno == null
                ? "ALL"
                : vwdvehicleno,
            framepacketoption:
            fpgovehicleno == null
                ? "ALL"
                : fpgovehicleno,
            pagenumber: 1,
            pagesize: 200));
        setState(() {
          isfilter = false;
          applyclicked = true;
        });
      }else
      if(fpgovehicleno=="EMRPACKET"){
        //print("emrpacketcalled");
        _mainBloc.add(FrameFilteremrpacketEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            arai: arainonari,
            fromdate: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist:
            vwdvehicleno == null
                ? "ALL"
                : vwdvehicleno,
            framepacketoption:
            fpgovehicleno == null
                ? "ALL"
                : fpgovehicleno,
            pagenumber: 1,
            pagesize: 200));
        setState(() {
          isfilter = false;
          applyclicked = true;
        });
      }
      else
      if(fpgovehicleno=="OTAPACKET"){
        //print("otapacketcalled");
        _mainBloc.add( FrameFilterotapacketEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            arai: arainonari,
            fromdate: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist:
            vwdvehicleno == null
                ? "ALL"
                : vwdvehicleno,
            framepacketoption:
            fpgovehicleno == null
                ? "ALL"
                : fpgovehicleno,
            pagenumber: 1,
            pagesize: 200));
        setState(() {
          isfilter = false;
          applyclicked = true;
        });

      }
      else if(fpgovehicleno=="LOGINPACKET"){
        //print("loginpacketcalled");
        _mainBloc.add(FrameFilterEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            arai: arainonari,
            fromdate: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist:
            vwdvehicleno == null
                ? "ALL"
                : vwdvehicleno,
            framepacketoption:
            fpgovehicleno == null
                ? "ALL"
                : fpgovehicleno,
            pagenumber: 1,
            pagesize: 200));
        setState(() {
          isfilter = false;
          applyclicked = true;
        });
      }
      else{
        //print("not match");
      }
    }

  }
  String convertDataToCsv(
      List<DatewiseFramepacketData> deviceData,
      List<FrameFilterData> filterdata,
      bool applyclicked,
      List<DatewiseFramepacketDatum> searchdata,
      List<dataDatewiseFramepacketData>datapacketfilterdata,
      List<HDatewiseFramepacketData>healthpacketfilterdata,
      List<ODatewiseFramepacketData>otapacketfilterdata,
      List<EmrDatewiseFramepacketData>emrpacketfilterdata,
      List<OtaDatewiseFramepacketData> otafiltersearchdata,
      List<HealthDatewiseFramepacketData> healthfiltersearchdata,
      List<LDatewiseFramepacketData> loginfiltersearchdata,
      List<emrfiltersearchDatewiseFramepacketData> emrfiltersearchdata,
      List<FrameFilterSearchData> filtersearchdata,
      bool issearch) {
    List<List<dynamic>> rows = [];
    // Add headers

    if( applyclicked &&issearch){
      if(Sframpacketoption=="LOGINPACKET")
      {
        rows.add(["LOGINPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude','FirmwareversionSoftware','firmwareversionHardware']);
        for (var item in loginfiltersearchdata) {
          // //print("This is filter lenght");
          //print("Search data" + loginfiltersearchdata.toString());
          rows.add([
            item.header,
            item.imei,
            item.vehicleRegNo,
            item.latitude,
            item.longitude,
            item.firmwareversionSoftware,
            item.firmwareversionHardware
          ]);
        }
      }
      else if(Sframpacketoption=="DATAPACKET"){
        rows.add(["DATAPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude','MainPowerStatus', 'Distancetravel', 'Ignition', 'NetworkOperatorName', 'Address']);
        for (var item in filtersearchdata) {
          // //print("This is filter lenght");
          //print("Search data" + loginfiltersearchdata.toString());
          rows.add([
            item.header,
            item.imei,
            item.vehicleRegNo,
            item.latitude,
            item.longitude,
            item.mainPowerStatus,
            item.distancetravel,
            item.vendorID,
            item.ignition,
            item.networkOperatorName,
            item.address
          ]);
        }
      }
      else if(Sframpacketoption=="HEALTHPACKET"){
        rows.add(["HEALTHPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'VendorID', 'BatteryPercentage','UpdatedOn','MemoryPercentage','FirmwareVersion']);
        for (var item in healthfiltersearchdata) {
          // //print("This is filter lenght");
          //print("Search data" + loginfiltersearchdata.toString());
          rows.add([
            item.header,
            item.imei,
            item.vehicleRegNo,
            item.vendorID,
            item.batteryPercentage,
            item.updatedOn,
            item.memoryPercentage,
            item.firmwareVersion,

          ]);
        }
      }
      else if(Sframpacketoption=="EMRPACKET"){
        rows.add(["EMRPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude','UpdatedOn','Date','Time','Speed','Distanec']);
        for (var item in emrfiltersearchdata) {
          // //print("This is filter lenght");
          //print("Search data" + loginfiltersearchdata.toString());
          rows.add([
            item.packetHeader,
            item.imeiNo,
            item.vehicleRegNo,
            item.latitude,
            item.longitude,
            item.updatedOn,
            item.date,
            item.time,
            item.speed,
            item.distance

          ]);
        }
      }
      else if(Sframpacketoption=="OTAPACKET"){

        rows.add(["OTAPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Mobile', 'TransID','UpdatedOn']);
        for (var item in otafiltersearchdata) {
          // //print("This is filter lenght");
          //print("Search data" + loginfiltersearchdata.toString());
          rows.add([
            item.header,
            item.imei,
            item.vehicleRegNo,
            item.iporMobile,
            item.transID,
            item.updatedOn,


          ]);
        }
      }else{
        //print("...");
      }

    }else
    if(applyclicked){

      if(fpgovehicleno=="LOGINPACKET")
      {
        rows.add(["LOGINPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude','FirmwareversionSoftware','firmwareversionHardware']);
        for (var item in filterdata) {
          // //print("This is filter lenght");
          //print("Search data" + loginfiltersearchdata.toString());
          rows.add([
            item.header,
            item.imei,
            item.vehicleRegNo,
            item.latitude,
            item.longitude,
            item.firmwareversionSoftware,
            item.firmwareversionHardware
          ]);
        }
      }
      else if(fpgovehicleno=="DATAPACKET"){
        rows.add(["DATAPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude','MainPowerStatus', 'Distancetravel', 'Ignition', 'NetworkOperatorName', 'Address']);
        for (var item in datapacketfilterdata) {
          // //print("This is filter lenght");
          //print("Search data" + loginfiltersearchdata.toString());
          rows.add([
            item.header,
            item.imei,
            item.vehicleRegNo,
            item.latitude,
            item.longitude,
            item.mainPowerStatus,
            item.distancetravel,
            item.vendorID,
            item.ignition,
            item.networkOperatorName,
            item.address
          ]);
        }
      }
      else if(fpgovehicleno=="HEALTHPACKET"){
        rows.add(["HEALTHPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'VendorID', 'BatteryPercentage','UpdatedOn','MemoryPercentage','FirmwareVersion']);
        for (var item in healthpacketfilterdata) {
          // //print("This is filter lenght");
          //print("Search data" + loginfiltersearchdata.toString());
          rows.add([
            item.header,
            item.imei,
            item.vehicleRegNo,
            item.vendorID,
            item.batteryPercentage,
            item.updatedOn,
            item.memoryPercentage,
            item.firmwareVersion,

          ]);
        }
      }
      else if(fpgovehicleno=="EMRPACKET"){
        rows.add(["EMRPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude','UpdatedOn','Date','Speed']);
        for (var item in emrpacketfilterdata) {
          // //print("This is filter lenght");
          //print("Search data" + loginfiltersearchdata.toString());
          rows.add([
            item.packetHeader,
            item.imeiNo,
            item.vehicleRegNo,
            item.latitude,
            item.longitude,
            item.updatedOn,
            item.date,
            item.speed,

          ]);
        }
      }
      else if(fpgovehicleno=="OTAPACKET"){

        rows.add(["OTAPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Mobile', 'TransID','UpdatedOn']);
        for (var item in otapacketfilterdata) {
          // //print("This is filter lenght");
          //print("Search data" + loginfiltersearchdata.toString());
          rows.add([
            item.header,
            item.imei,
            item.vehicleRegNo,
            item.iporMobile,
            item.transID,
            item.updatedOn,


          ]);
        }
      }else{
        //print("...");
      }
    }
    else
    if(issearch){
      rows.add([" Filter search data"]);
      rows.add([
        "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
      ]);
      rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude','Address']);
      for (var item in searchdata) {
        // //print("This is filter lenght");
        //print("Search data" + loginfiltersearchdata.toString());
        rows.add([
          item.header,
          item.imei,
          item.vehicleRegNo,
          item.latitude,
          item.longitude,
          item.address,


        ]);
      }
    }else {
      rows.add([" Filter data"]);
      rows.add([
        "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
      ]);
      rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude','Address']);
      for (var item in deviceData) {
        //print("This is filter lenght");
        rows.add([
          item.header,
          item.imei,
          item.vehicleRegNo,
          item.latitude,
          item.longitude,
        ]);
      }
    }

    /* applyclicked &&issearch ?
    Sframpacketoption=="LOGINPACKET"
        ? rows.add(["LOGINPACKET  Filter"])
           : Sframpacketoption=="DATAPACKET"
        ? rows.add(["DATAPACKET  Filter"])
        : Sframpacketoption=="HEALTHPACKET"
        ? rows.add(["HEALTHPACKET  Filter"])
        : Sframpacketoption=="EMRPACKET"
        ? rows.add(["EMRPACKET  Filter"])
        : Sframpacketoption=="OTAPACKET"
        ? rows.add(["OTAPACKET  Filter"])
        :rows.add(["Frame Packet Filter"])
    :applyclicked
        ? rows.add(["Frame Packet Filter"])

        : issearch
            ? rows.add(["Frame Packet Search"])

            : rows.add(["Frame Packet Data"]);


    rows.add([
      "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
    ]);
    rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude']);*/

    // Add data rows
    /*if (applyclicked) {
      for (var item in filterdata) {
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.toString());
        rows.add([
          item.header,
          item.imei,
          item.vehicleRegNo,
          "-",
          "-",
        ]);
      }
    } else if (isSearch) {
      for (var item in searchdata) {
        // //print("This is filter lenght");
        //print("Search data" + searchdata.toString());
        rows.add([
          item.header,
          item.imei,
          item.vehicleRegNo,
          "-",
          "-",
        ]);
      }
    } else {
      for (var item in deviceData) {
         //print("This is filter lenght");
        rows.add([
          item.header,
          item.imei,
          item.vehicleRegNo,
          item.latitude,
          item.longitude,
        ]);
      }
    }*/
    //return ListToCsvConverter().convert(rows);
    return csv.encode(rows);
  }

  Future<File> saveCsvFile(
      String csvFilterData, bool applyclicked, bool issearch) async {
    final directory = await getTemporaryDirectory();
    final filePath =
    applyclicked && issearch
        ? '${directory.path}/filtersearch_framepacket.csv'
        :issearch
        ? '${directory.path}/search_framepacket.csv'
        : applyclicked
        ? '${directory.path}/Filter_framepacket.csv'
        : '${directory.path}/framepacketdata.csv';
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
      List<DatewiseFramepacketData> deviceData,
      List<FrameFilterData> filterdata,
      bool applyclicked,
      List<DatewiseFramepacketDatum> searchdata,
      List<dataDatewiseFramepacketData>datapacketfilterdata,
      List<HDatewiseFramepacketData>healthpacketfilterdata,
      List<ODatewiseFramepacketData>otapacketfilterdata,
      List<EmrDatewiseFramepacketData>emrpacketfilterdata,
      List<OtaDatewiseFramepacketData> otafiltersearchdata,
      List<HealthDatewiseFramepacketData> healthfiltersearchdata,
      List<LDatewiseFramepacketData> loginfiltersearchdata,
      List<emrfiltersearchDatewiseFramepacketData> emrfiltersearchdata,
      List<FrameFilterSearchData> filtersearchdata,
      bool issearch) async {
    String csvData = convertDataToCsv(
        deviceData, filterdata, applyclicked, searchdata,datapacketfilterdata,
        healthpacketfilterdata,otapacketfilterdata,emrpacketfilterdata,otafiltersearchdata,
        healthfiltersearchdata,loginfiltersearchdata,emrfiltersearchdata,filtersearchdata,
        issearch);
    File csvFile = await saveCsvFile(csvData, applyclicked, issearch);
    //print("This is csv Filter data " + csvData);

    shareCsvFile(csvFile);
  }

  onSearchTextChanged(String? text) async {
    if (text!.isEmpty || text.length < 0) {
      setState(() {
        isSearch = false;
      });
      return;
    } else {
      if (text.isNotEmpty || text.length > 0) {
        setState(() {
          isSearch = true;
          searchClass.searchStr = text;
          Sframpacketoption= fpgovehicleno;
        });
        if(applyclicked && isSearch){
          if(Sframpacketoption=="LOGINPACKET"){
            //print("loginpacket"+Sframpacketoption.toString());
            _mainBloc.add(FrameFilterSearchloginpacketEvent(
              token: token,
              vendorId: vendoreSr,
              branchId: brancfSr,
              araiNonarai: arainonari,
              fromDate: fromDateController,
              formTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeino: vwdvehicleno,
              searchText: searchClass.searchStr,
              framepacketoption: Sframpacketoption,
              pageNumber: 1,
              pageSize: pageSize,
            ));
          }
          else if(Sframpacketoption=="HEALTHPACKET"){
            //print("healthpacket"+Sframpacketoption.toString());
            _mainBloc.add(FrameFilterSearchhealthpacketEvent(
              token: token,
              vendorId: vendoreSr,
              branchId: brancfSr,
              araiNonarai: arainonari,
              fromDate: fromDateController,
              formTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeino: vwdvehicleno,
              searchText: searchClass.searchStr,
              framepacketoption: Sframpacketoption,
              pageNumber: 1,
              pageSize: pageSize,
            ));
          }
          else
          if(Sframpacketoption=="OTAPACKET"){
            //print("otapacket"+Sframpacketoption.toString());
            _mainBloc.add(FrameFilterSearchotapacketEvent(
              token: token,
              vendorId: vendoreSr,
              branchId: brancfSr,
              araiNonarai: arainonari,
              fromDate: fromDateController,
              formTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeino: vwdvehicleno,
              searchText: searchClass.searchStr,
              framepacketoption: Sframpacketoption,
              pageNumber: 1,
              pageSize: pageSize,
            ));
          }
          else if(Sframpacketoption=="DATAPACKET"){
            //print("datapacket"+Sframpacketoption.toString());
            _mainBloc.add(FrameFilterSearchEvent(
              token: token,
              vendorId: vendoreSr,
              branchId: brancfSr,
              araiNonarai: arainonari,
              fromDate: fromDateController,
              formTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeino: vwdvehicleno,
              searchText: searchClass.searchStr,
              framepacketoption: Sframpacketoption,
              pageNumber: 1,
              pageSize: pageSize,
            ));
          }
          else
          if(Sframpacketoption=="EMRPACKET"){
            //print("otapacket"+Sframpacketoption.toString());
            _mainBloc.add(FrameFilterSearchemrpacketEvent(
              token: token,
              vendorId: vendoreSr,
              branchId: brancfSr,
              araiNonarai: arainonari,
              fromDate: fromDateController,
              formTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeino: vwdvehicleno,
              searchText: searchClass.searchStr,
              framepacketoption: Sframpacketoption,
              pageNumber: 1,
              pageSize: pageSize,
            ));
          }
        }else if(isSearch){
          //print("search call..");
          _mainBloc.add(SearchFramePacktReportEvent(
            token: token,
            vendorId: vendorid,
            branchId: branchid,
            araiNonarai: arainonari,
            fromDate: actualDate,
            toDate: actualDate,
            toTime: totime,
            formTime: fromtime,
            framepacketoption: frampacketoption,
            pageNumber: pageNumber,
            pageSize: pageSize,
            searchText: searchClass.searchStr,
          ));
        }else{
          Text("Filter Search error");
        }
        /* (applyclicked && isSearch)
            ?
              _mainBloc.add(FrameFilterSearchEvent(
                token: token,
                vendorId: vendorid,
                branchId: branchid,
                araiNonarai: arainonari,
                fromDate: fromDateController,
                formTime: fromTimeController,
                toDate: toDateController,
                toTime: toTimeController,
                imeino: fpdcvehicleno,
                searchText: searchClass.searchStr,
                framepacketoption: Sframpacketoption,
                pageNumber: 1,
                pageSize: pageSize,
              ))
            : isSearch
                ? _mainBloc.add(SearchFramePacktReportEvent(
                    token: token,
                    vendorId: vendorid,
                    branchId: branchid,
                    araiNonarai: arainonari,
                    fromDate: actualDate,
                    toDate: actualDate,
                    toTime: totime,
                    formTime: fromtime,
                    framepacketoption: frampacketoption,
                    pageNumber: pageNumber,
                    pageSize: pageSize,
                    searchText: searchClass.searchStr,
                  ))
                : Text("Filter Search error");*/
      }
    }
  }
}

class PdfInvoiceApi {
  static Future<File> generate(
      List<DatewiseFramepacketData> pdflist,
      List<FrameFilterData> pdffilter,
      bool applyclicked,
      List<DatewiseFramepacketDatum> pdfsearch,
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
              child: pw.Text("FRAME PACKET REPORT",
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
                          "Header",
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
                                applyclicked
                                    ? pdffilter[index].header.toString()
                                    : issearch
                                    ? pdfsearch[index].header.toString()
                                    : pdflist[index].header.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                applyclicked
                                    ? pdffilter[index].imei.toString()
                                    : issearch
                                    ? pdfsearch[index].imei.toString()
                                    : pdflist[index].imei.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                applyclicked
                                    ? pdffilter[index].vehicleRegNo.toString()
                                    : issearch
                                    ? pdfsearch[index]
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
                            width: 50,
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
                            width: 50,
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
              itemCount: pdflist.length),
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
            ? 'FramePacketFilterreport.pdf'
            : issearch
            ? 'FramePacketSearchreport.pdf'
            : 'FramePacketreport.pdf',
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



