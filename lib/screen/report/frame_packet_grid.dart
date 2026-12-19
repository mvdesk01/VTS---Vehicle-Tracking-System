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
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:file_picker/src/file_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/alert/all_alert_master_response.dart';
import 'package:flutter_vts/model/report/search_overspeed_response.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
//import '../../model/report/FrameGridFilterSearchModel.dart';
import '../../model/report/SearchFramepacketgrid.dart';
import '../../model/report/emrfiltersearchgridview.dart';
import '../../model/report/emrpacketgridviewModel.dart';
import '../../model/report/frame_grid_filter.dart';
import '../../model/report/frame_packetgrid_drivercode.dart';
import '../../model/report/frame_packetoption_grid.dart';
import '../../model/report/framegrid_filtersearch.dart';
import '../../model/report/framepacketgrid.dart';
import '../../model/report/healthfiltersearchgridview.dart';
import '../../model/report/healthpacketgridviewModel.dart';
import '../../model/report/loginfiltersearchgridview.dart';
import '../../model/report/loginpacketgridviewModel.dart';
import '../../model/report/otafiltersearchgridview.dart';
import '../../model/report/otapacketgridviewModel.dart';
import '../../model/report/vehicle_vsrno.dart';
import '../../model/searchString.dart';
import '../../util/constant.dart';
import '../../util/search_bar_field.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_vts/model/report/framepacketgrid.dart';
class FramePacketGrid extends StatefulWidget {
  const FramePacketGrid({Key? key}) : super(key: key);

  @override
  _FramePacketGridState createState() => _FramePacketGridState();
}

class _FramePacketGridState extends State<FramePacketGrid> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  late bool isSearch = false;
  int value = 0;
  var foo=0;
  int currentdatapagenumber=1;
  int searchcurrentdatapagenumber=1;
  int loginfilterpagenumber=1;
  int datafilterpagenumber=1;
  int healthfilterpagenumber=1;
  int emrfilterpagenumber=1;
  int otafilterpagenumber=1;
  int loginfilsearchpagenumber=1;
  int datafilsearchpagenumber=1;
  int healthfilsearchpagenumber=1;
  int emrfilsearchpagenumber=1;
  int otafilsearchpagenumber=1;
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  late String srNo = "";
  late String vehicleRegNo = "";
  late String imeino = "", branchName = "", userType = "";
 // late SharedPreferences sharedPreferences;
  final storage = FlutterSecureStorage();

  late String token = "";
  var osvfvendorelist;
  bool isbranchsf=false;
  bool isvendoresf=false;
  var vendoreSr;
  var brancfSr;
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
  bool isInsideOneCompany=false;
  bool isBranchListOneItem=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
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
  String superUser="";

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
  var osvfbranchlist;
  late String userName = "";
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
      fromDate = "01-sep-2022",
      toDate = "30-sep-2022",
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
  String actualDate="";
  int pagesize = 10;
  TextEditingController fromdateInput = TextEditingController();
  TextEditingController todateInput = TextEditingController();
  TextEditingController fromTimeInput = TextEditingController();
  TextEditingController toTimrInput = TextEditingController();
  String fromdate = "01-sep-2022";
  String frampacketoption = "datapacket";
  String todate = "30-sep-2022";
  String searchtext = "MH12";
  String fromtime = "00:00";
  String totime = "23:59";
  String searchtotime = "15:30";
  String vehiclelist = "86,76";
  int pageNumber = 1;
  int pageSize = 10;
  String arai = "arai";
  String vehicleList = "ALL";
  String sframePacketOption = "healthpacket";

  String sfromTime = "12%3A30";
  String stoTime = "18%3A30";

  // https://vtsgpsapiv2.m-techinnovations.com/api/FramePacketGridviewReport/FilterFramePacketGridViewReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=10:20&ToDate=30-sep-2022&ToTime=19:30&VehicleList=86,76&FramePacketOption=healthpacket&PageNumber=1&PageSize=10

  // late bool isSearch = false;
  late int totalgeofenceCreateRecords = 0, deleteposition = 0;
  //List<DatewiseFramePacketGridViewData> pdfdatalist = [];
  // List<FrameGridFilterData> pdffilterdatalist = [];
//  List<DatewiseFramePacketGridViewItem> pdfsearchdatalist = [];
  List<DatewiseFramePacketGridViewData>? framepacketgriddata = [];
  List<datafilterDatewiseFramePacketGridViewData>? dataframefiltergriddata = [];
  List<loginDatewiseFramePacketGridViewData>? loginframefiltergriddata = [];
  List<healthDatewiseFramePacketGridViewData>? healthframefiltergriddata = [];
  List<otaDatewiseFramePacketGridViewData>? otaframefiltergriddata = [];
  List<emrDatewiseFramePacketGridViewData>? emrframefiltergriddata = [];
  List<searchDatewiseFramePacketGridViewData>? searchdatalist = [];
  List<datapacketDatewiseFramePacketGridViewData>? filtersearchdata = [];
  List<loginfilsearchDatewiseFramePacketGridViewData>? loginfiltersearchdata = [];
  List<healthfilsearchDatewiseFramePacketGridViewData>? healthfiltersearchdata = [];
  List<emrfilsearchDatewiseFramePacketGridViewData>? emrfiltersearchdata = [];
  List<otafilsearchDatewiseFramePacketGridViewData>? otafiltersearchdata = [];
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  List<FramePacketOptionData>? fpgdcdata = [];
  var fpgovehicleno="-Select-";
  var fpgolisttiletext;
  bool isfpgo = false;
  List<FramePktGrdDriverData>? osvfdata = [];
  var fpgdcvehicleno;
  var fpgdclisttiletext;
  bool isfpgdc = false;
  bool isDataAvailable = false;
  late String userType1 = "";

  final HttpClient customClient = HttpClientManager().client;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getdataDM();
    currentdatetime();
    getData();

    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {
        if(foo==1){
          _mainBloc.add(FrameGridFilterEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arai,
              fromdate: fromDateController,
              fromtime: fromTimeController,
              todate: toDateController,
              totime: toTimeController,
              vehiclelist:
              fpgdcvehicleno == null
                  ? "ALL"
                  : fpgdcvehicleno,
              framepacketoption:
              fpgovehicleno == null
                  ? "ALL"
                  : fpgovehicleno,
              pagenumber: datafilterpagenumber,
              pagesize: 200));
        }else
        if(foo==2){
          _mainBloc.add(loginFrameGridFilterEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arai,
              fromdate: fromDateController,
              fromtime: fromTimeController,
              todate: toDateController,
              totime: toTimeController,
              vehiclelist:
              fpgdcvehicleno == null
                  ? "ALL"
                  : fpgdcvehicleno,
              framepacketoption:
              fpgovehicleno == null
                  ? "ALL"
                  : fpgovehicleno,
              pagenumber: loginfilterpagenumber,
              pagesize: 200));
        }
        else
        if(foo==3){
          _mainBloc.add(healthFrameGridFilterEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arai,
              fromdate: fromDateController,
              fromtime: fromTimeController,
              todate: toDateController,
              totime: toTimeController,
              vehiclelist:
              fpgdcvehicleno == null
                  ? "ALL"
                  : fpgdcvehicleno,
              framepacketoption:
              fpgovehicleno == null
                  ? "ALL"
                  : fpgovehicleno,
              pagenumber: healthfilterpagenumber,
              pagesize: 200));
        }
        else
        if(foo==4){
          _mainBloc.add(otaFrameGridFilterEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arai,
              fromdate: fromDateController,
              fromtime: fromTimeController,
              todate: toDateController,
              totime: toTimeController,
              vehiclelist:
              fpgdcvehicleno == null
                  ? "ALL"
                  : fpgdcvehicleno,
              framepacketoption:
              fpgovehicleno == null
                  ? "ALL"
                  : fpgovehicleno,
              pagenumber: otafilterpagenumber,
              pagesize: 200));
        }
        else
        if(foo==5){
          _mainBloc.add(emrFrameGridFilterEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              arai: arai,
              fromdate: fromDateController,
              fromtime: fromTimeController,
              todate: toDateController,
              totime: toTimeController,
              vehiclelist:
              fpgdcvehicleno == null
                  ? "ALL"
                  : fpgdcvehicleno,
              framepacketoption:
              fpgovehicleno == null
                  ? "ALL"
                  : fpgovehicleno,
              pagenumber: emrfilterpagenumber,
              pagesize: 200));
        }
        else
        if(foo==6){
          _mainBloc.add(FramePacketGridEvents(
              token: token,
              vendorId: vendorid,
              branchId: branchid,
              araiNonarai: arai,
              fromDate: actualDate,
              formTime: fromtime,
              toDate: actualDate,
              toTime: totime,
              imeino: vehicleList,
              framepacketoption: frampacketoption,
              pageNumber: currentdatapagenumber,
              pageSize: 200));
        }
        else
        if(foo==7){
          _mainBloc.add(SearchFramePacktGridEvent(
            token: token,
            vendorId: vendorid,
            branchId: branchid,
            araiNonarai: arai,
            fromDate: actualDate,
            formTime: fromtime,
            toDate: actualDate,
            toTime: totime,
            searchText: searchClass.searchStr,
            framepacketoption: "datapacket",
            pageNumber: searchcurrentdatapagenumber,
            pageSize: 200,
          ));
        }
        else
        if(foo==8){
          _mainBloc.add(FrameGridFilterSearchEvent(
            token: token,
            vendorId: vendoreSr,
            branchId: brancfSr,
            araiNonarai: arai,
            fromDate: fromDateController,
            formTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            imeino: fpgdcvehicleno,
            searchText: searchClass.searchStr,
            framepacketoption: fpgovehicleno,
            pageNumber: datafilsearchpagenumber,
            pageSize: 200,
          ));
        }
        else
        if(foo==9){
          _mainBloc.add(loginFrameGridFilterSearchEvent(
            token: token,
            vendorId: vendoreSr,
            branchId: brancfSr,
            araiNonarai: arai,
            fromDate: fromDateController,
            formTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            imeino: fpgdcvehicleno,
            searchText: searchClass.searchStr,
            framepacketoption: fpgovehicleno,
            pageNumber: loginfilsearchpagenumber,
            pageSize: 200,
          ));
        }
        else
        if(foo==10){
          _mainBloc.add(healthFrameGridFilterSearchEvent(
            token: token,
            vendorId: vendoreSr,
            branchId: brancfSr,
            araiNonarai: arai,
            fromDate: fromDateController,
            formTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            imeino: fpgdcvehicleno,
            searchText: searchClass.searchStr,
            framepacketoption: fpgovehicleno,
            pageNumber: healthfilsearchpagenumber,
            pageSize: 200,
          ));
        }
        else
        if(foo==11){
          _mainBloc.add(emrFrameGridFilterSearchEvent(
            token: token,
            vendorId: vendoreSr,
            branchId: brancfSr,
            araiNonarai: arai,
            fromDate: fromDateController,
            formTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            imeino: fpgdcvehicleno,
            searchText: searchClass.searchStr,
            framepacketoption: fpgovehicleno,
            pageNumber: emrfilsearchpagenumber,
            pageSize: 200,
          ));
        }
        else
        if(foo==12){
          _mainBloc.add(otaFrameGridFilterSearchEvent(
            token: token,
            vendorId: vendoreSr,
            branchId: brancfSr,
            araiNonarai: arai,
            fromDate: fromDateController,
            formTime: fromTimeController,
            toDate: toDateController,
            toTime: toTimeController,
            imeino: fpgdcvehicleno,
            searchText: searchClass.searchStr,
            framepacketoption: fpgovehicleno,
            pageNumber: otafilsearchpagenumber,
            pageSize: 200,
          ));
        }else{
          setState(() {

          });
        }

      }
    });
    _mainBloc = BlocProvider.of(context);
  }

  getdataDM() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");
    if (token != "" || vendorid != 0 || branchid != 0) {

      // getTravelSummaryFilter();
      setState(() {});
    } else {
      //print("null");
    }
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
    _mainBloc.add(FramePacketGridEvents(
        token: token,
        vendorId: vendorid,
        branchId: branchid,
        araiNonarai: arai,
        fromDate: actualDate,
        formTime: fromtime,
        toDate: actualDate,
        toTime: totime,
        imeino: vehicleList,
        framepacketoption: frampacketoption,
        pageNumber: 1,
        pageSize: 200));
  }

  String formatDuration(String durationString) {
    List<String> components = durationString.split(', ');

    int hours = int.parse(components[0].split(' ')[0]);
    int minutes = int.parse(components[1].split(' ')[0]);
    int seconds = int.parse(components[2].split(' ')[0]);

    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String durationString =
      framegridtotalhrs ?? "585 Hours, 45 Minutes, 02 Seconds";

  // late SharedPreferences sharedPreferences;
  // late String token="";
  // late int branchid=0,vendorid=0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer() /*.getMenuDrawer(context)*/,
      appBar: AppBar(
        title: !isfilter ? Text("FRAME PACKET GRID DATA") : Text("Filter"),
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
                fpgdclisttiletext = "";
                fpgolisttiletext = "";
                osvfbranchlist="-Select-";
                osvfvendorelist="-Select-";
                toTimeController="";
                fromTimeController="";
                fpgovehicleno="-Select-";
                fpgolisttiletext="-Select-";
                osvfbranchlist="-Select-";
                osvfvendorelist="-Select-";
                fpgdclisttiletext = "ALL";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;
                fpgdcvehicleno="-Select-";
                fpgdcvehicleno="ALL";
                //print("isInsideOneCompany"+isInsideOneCompany.toString());
                getBranchList(
                    vendorid);
                //print("isBranchListOneItem"+isBranchListOneItem.toString());
                isfilter
                    ? _mainBloc.add(FramepacketGridDriverCodeEvent(
                    token: token, vendorId: vendorid, branchId: branchid))
                    : Text("Driver code not loaded");
              });
              setState(() {
                isfilter = true;
                isfilter
                    ? _mainBloc.add(FramePacketOptionGridEvent(
                  token: token,
                  arai: "arai",
                ))
                    : Text("Driver code not loaded");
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

  getData() async {

    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);

    String? userTypee = await storage.read(key: 'UserType');
    userType1=userTypee!;
    String? vendorNamee1 = await storage.read(key: 'VendorName');
    vendorName=vendorNamee1!;


    String? branchNamee1 = await storage.read(key: 'BranchName');
    branchnamee=branchNamee1!;

    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;

  /*  sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
      //print("token ${token}");
    }
    vendorid = sharedPreferences.getInt("VendorId")!;
    branchid = sharedPreferences.getInt("BranchId")!;


    if (sharedPreferences.getString("UserType") != null) {
      userType1 = sharedPreferences.getString("UserType")!;
    }
    vendorName = sharedPreferences.getString("VendorName")!;
    branchnamee = sharedPreferences.getString("BranchName")!;*/
    //print("branchid ${branchid}   Vendor id   ${vendorid}");
   // superUser = sharedPreferences.getString("superUser")!;
    //print("superUser----"+superUser.toString());
    ////print(""+vendorid.toString()+" "+branchid.toString()+" "+userName+" "+vendorName+" "+branchName+" "+userType);
    vendoreSr=vendorid;
    brancfSr=branchid;
    fpgdcvehicleno="ALL";
    fromDateController=actualDate;
    toDateController=actualDate;
    if (token != "" ||
        vehicleRegNo != 0 ||
        imeino != 0 ||
        transDate != "" ||
        overSpeed != "") {
      // _getOverSpeedCreatedetail();
      getallbranch();
      getCompanylist();
    }
  }
  Future<String> getCompanylist() async {

    // String url = Constant.getLiveTrackingCompanyUrl;
    String url1  ="https://vtsgpsapiv2.m-techinnovations.com/api/VehicleWiseTravelHistoryReport/FillVendor";
    //print(url1);

  /*  final response = await http.get(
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
      //print("userType1"+userType1);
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
          if (state is FramePacketGridDriverCodeLoadingState) {
            _isLoading=true;
            const Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is FramePacketGridDriverCodeLoadedState) {
            if(state.dmfdriverCoderesponse.data==null){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No vehicles",toastLength: Toast.LENGTH_SHORT,timeInSecForIosWeb: 1);
              });
            }
            if (state.dmfdriverCoderesponse.data != null) {
              //print("overspeed vehicle filter data is Loaded state");
              setState(() {
                _isLoading=false;
                osvfdata!.clear();
                osvfdata!.addAll(state.dmfdriverCoderesponse.data!);
              });


              // overspeedfilter!.addAll(state.overspeedFilter.data!);
              osvfdata!.forEach((element) {
                //print("Overspeed vehicle filter element is Printed");
              });
            }
          } else if (state is FramePacketGridDriverCodeErorrState) {
            //print("Something went Wrong  data VehicleVSrNoErorrState");
            _isLoading=false;
            Fluttertoast.showToast(
              msg: state.msg,
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
            );
          }
          //! frame packet grid driver code-----------------
          if (state is FramePacketOptiongridLoadingState) {
            //print("Frame grid option loading state");
          } else if (state is FramePacketOptiongridLoadedState) {
            //print("Frame grid option loaded");
            fpgdcdata!.clear();
            fpgdcdata!.addAll(state.vehiclevsrnoresponse.data!);
            //print("Frame grid filter driver code loaded total records = " +
            //    fpgdcdata!.length.toString());
          } else if (state is FramePacketOptiongridErorrState) {
            //print("Frame Packet Option grid Erorr State");
          }
          if (state is FrameGridFilterLoadingState) {
            //print("Frame grid filter loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FrameGridFilterLoadedState) {
            //print("Frame grid filter loaded");
            if(state.framegridFilterresponse.succeeded==false){
              setState(() {
                _isLoading=false;
              });
              Fluttertoast.showToast(msg: "Record not found",toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1);
            }else
            if (state.framegridFilterresponse.data != null) {
              //print("Frame grid  loaded");
              if(applyclicked==true&&datafilterexport==true){
                setState(() {
                  _isLoading=false;
                  dataframefiltergriddata!.clear();
                  dataframefiltergriddata!.addAll(state.framegridFilterresponse.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              else{
                setState(() {
                  _isLoading = false;
                  // framefiltergriddata!.clear();
                  value = state.framegridFilterresponse.totalRecords!;
                  dataframefiltergriddata!.addAll(state.framegridFilterresponse.data!.first.datewiseFramePacketGridViewData!);
                  // framepacketgriddata!.clear();
                  foo=1;
                  datafilterpagenumber++;
                });
              }


            } else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is FrameGridFilterErorrState) {
            //print("Frame grid filter error");
            setState(() {
              _isLoading = false;
            });
          }
          // login packet filter
          if (state is FrameloginGridFilterLoadingState) {
            //print("Frame grid filter loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FrameloginGridFilterLoadedState) {
            //print("Frame grid filter loaded");
            if(state.framegridFilterresponse.succeeded==false){

              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records founds",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if (state.framegridFilterresponse.data != null) {
              //print("Frame grid  loaded");
              if(applyclicked==true&&loginfilterexport==true){
                setState(() {
                  _isLoading=false;
                  loginframefiltergriddata!.clear();
                  loginframefiltergriddata!.addAll(state.framegridFilterresponse.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              else{
                setState(() {
                  _isLoading = false;
                  // loginframefiltergriddata!.clear();
                  value = state.framegridFilterresponse.totalRecords!;
                  // framepacketgriddata!.clear();
                  loginframefiltergriddata!.addAll(state.framegridFilterresponse.data!.first.datewiseFramePacketGridViewData!);
                  foo=2;
                  loginfilterpagenumber++;
                });
              }


            }
            else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is FrameloginGridFilterErorrState) {
            //print("Frame grid filter error");
            setState(() {
              _isLoading = false;
            });
          }
          // health packet filter
          if (state is FramehealthGridFilterLoadingState) {
            //print("Frame grid filter loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FramehealthGridFilterLoadedState) {
            //print("Frame grid filter loaded");
            if(state.framegridFilterresponse.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records founds",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if (state.framegridFilterresponse.data != null) {
              if(applyclicked==true&&healthfilterexport==true){
                setState(() {
                  _isLoading=false;
                  healthframefiltergriddata!.clear();
                  healthframefiltergriddata!.addAll(state.framegridFilterresponse.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              else{

                //print("Frame grid  loaded");
                setState(() {
                  _isLoading = false;
                  //healthframefiltergriddata!.clear();
                  value = state.framegridFilterresponse.totalRecords!;
                  // framepacketgriddata!.clear();
                  healthframefiltergriddata!.addAll(state.framegridFilterresponse.data!.first.datewiseFramePacketGridViewData!);
                  foo=3;
                  healthfilterpagenumber++;

                });
              }
            } else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is FramehealthGridFilterErorrState) {
            //print("Frame grid filter error");
            setState(() {
              _isLoading = false;
            });
          }
          // ota packet filter
          if (state is FrameotaGridFilterLoadingState) {
            //print("Frame grid filter loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FrameotaGridFilterLoadedState) {
            //print("Frame grid filter loaded");
            if(state.framegridFilterresponse.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records founds",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if (state.framegridFilterresponse.data != null) {
              //print("Frame grid  loaded");
              if(applyclicked==true&&otafilterexport==true){
                setState(() {
                  _isLoading=false;
                  otaframefiltergriddata!.clear();
                  otaframefiltergriddata!.addAll(state.framegridFilterresponse.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              else{
                setState(() {
                  _isLoading = false;
                  // otaframefiltergriddata!.clear();
                  value = state.framegridFilterresponse.totalRecords!;
                  // framepacketgriddata!.clear();
                  otaframefiltergriddata!.addAll(state.framegridFilterresponse.data!.first.datewiseFramePacketGridViewData!);
                  foo=4;
                  otafilterpagenumber++;
                });
              }

            } else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is FrameotaGridFilterErorrState) {
            //print("Frame grid filter error");
            setState(() {
              _isLoading = false;
            });
          }
          // emr packet filter
          if (state is FrameemrGridFilterLoadingState) {
            //print("Frame grid filter loading state");
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FrameemrGridFilterLoadedState) {
            //print("Frame grid filter loaded");
            if(state.framegridFilterresponse.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records founs",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if (state.framegridFilterresponse.data != null) {

              if(applyclicked==true&&emrfilterexport==true){
                setState(() {
                  _isLoading=false;
                  emrframefiltergriddata!.clear();
                  emrframefiltergriddata!.addAll(state.framegridFilterresponse.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              else{
                //print("Frame grid  loaded");
                setState(() {
                  _isLoading = false;
                  //  otaframefiltergriddata!.clear();
                  value = state.framegridFilterresponse.totalRecords!;
                  // framepacketgriddata!.clear();
                  emrframefiltergriddata!.addAll(state.framegridFilterresponse.data!.first.datewiseFramePacketGridViewData!);
                  foo=5;
                  emrfilterpagenumber++;
                });
              }

            } else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is FrameemrGridFilterErorrState) {
            //print("Frame grid filter error");
            setState(() {
              _isLoading = false;
            });
          }
          //!
          if (state is FramePacketGridLoadingState) {
            //print("Frame grid loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is FramePacketGridLoadedState) {
            if(state.FramePacketGridResponse.succeeded==false){
              setState(() {
                _isLoading=false;
              });
              Fluttertoast.showToast(msg: "No records found for given period!",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }else
            if (state.FramePacketGridResponse.data != null) {
              //print("Frame grid  loaded");
              if( dataexport==true){
                setState(() {
                  _isLoading=false;
                  framepacketgriddata!.clear();
                  framepacketgriddata!.addAll(state.FramePacketGridResponse.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              else{
                setState(() {

                  _isLoading = false;
                  value = state.FramePacketGridResponse.totalRecords!;
                  // framepacketgriddata!.clear();
                  framepacketgriddata!.addAll(state.FramePacketGridResponse.data!.first.datewiseFramePacketGridViewData!);
                  foo=6;
                  currentdatapagenumber++;
                });
              }

            }else
            {
              _isLoading=false;
            }
          } else if (state is FramePacketGridErrorState) {
            //print("Frame grid error");
            setState(() {
              _isLoading = false;
            });
          }
          //! Search Frame Packet Grid States------------------------
          if (state is SearchFramePacketGridLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is SearchFramePacketGridLoadedState) {
            if(state.searchFramePacketgrid.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: " Record not found for given period ...!  ",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else if (state.searchFramePacketgrid.data != null) {
              if( searchexport==true){
                setState(() {
                  _isLoading=false;
                  searchdatalist!.clear();
                  searchdatalist!.addAll(state.searchFramePacketgrid.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              else{
                setState(() {
                  _isLoading = false;
                  //searchdatalist!.clear();
                  searchdatalist!.addAll(state.searchFramePacketgrid.data!.first.datewiseFramePacketGridViewData!);
                  foo=7;
                  searchcurrentdatapagenumber++;
                });
              }


            } else {
              setState(() {
                _isLoading = false;
              });
            }
          } else if (state is SearchFramePacketGridErrorState) {
            setState(() {
              _isLoading = false;
            });
          }
          //data packet Filter Search
          if (state is FrameGridFilterSearchLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is FrameGridFilterSearchLoadedState) {
            if(state.searchFrameGridPacket.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if (state.searchFrameGridPacket.data != null) {
              if( applyclicked==true&&isSearch==true&&datafiltersearchexport==true){
                setState(() {
                  _isLoading=false;
                  filtersearchdata!.clear();
                  filtersearchdata!.addAll(state.searchFrameGridPacket.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              else{
                setState(() {
                  _isLoading = false;
                  //  filtersearchdata!.clear();
                  filtersearchdata!.addAll(state.searchFrameGridPacket.data!.first.datewiseFramePacketGridViewData!);
                  foo=8;
                  datafilsearchpagenumber++;
                });
              }

            } else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is FrameGridFilterSearchErrorState) {
            setState(() {
              _isLoading = false;
            });
          }
          //login packet Filter Search
          if (state is loginFrameGridFilterSearchLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is loginFrameGridFilterSearchLoadedState) {
            if(state.searchFrameGridPacket.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else

            if (state.searchFrameGridPacket.data != null) {
              if( applyclicked==true&&isSearch==true&&loginfiltersearchexport==true){
                setState(() {
                  _isLoading=false;
                  loginfiltersearchdata!.clear();
                  loginfiltersearchdata!.addAll(state.searchFrameGridPacket.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              else{
                setState(() {
                  _isLoading = false;
                  // pageNumber++;
                  //loginfiltersearchdata!.clear();
                  loginfiltersearchdata!.addAll(state.searchFrameGridPacket.data!.first.datewiseFramePacketGridViewData!);
                  foo=9;
                  loginfilsearchpagenumber++;
                });
              }

            } else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is loginFrameGridFilterSearchErrorState) {
            setState(() {
              _isLoading = false;
            });
          }
          //health packet Filter Search
          if (state is healthFrameGridFilterSearchLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is healthFrameGridFilterSearchLoadedState) {
            if(state.searchFrameGridPacket.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if (state.searchFrameGridPacket.data != null) {
              if( applyclicked==true&&isSearch==true&&healthfiltersearchexport==true){
                setState(() {
                  _isLoading=false;
                  healthfiltersearchdata!.clear();
                  healthfiltersearchdata!.addAll(state.searchFrameGridPacket.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              else{
                setState(() {
                  _isLoading = false;
                  // pageNumber++;
                  // healthfiltersearchdata!.clear();
                  healthfiltersearchdata!.addAll(state.searchFrameGridPacket.data!.first.datewiseFramePacketGridViewData!);
                  foo=10;
                  healthfilsearchpagenumber++;
                });
              }

            } else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is healthFrameGridFilterSearchErrorState) {
            setState(() {
              _isLoading = false;
            });
          }
          //emr packet Filter Search
          if (state is emrFrameGridFilterSearchLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is emrFrameGridFilterSearchLoadedState) {
            if(state.searchFrameGridPacket.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if (state.searchFrameGridPacket.data != null) {
              if( applyclicked==true&&isSearch==true&&emrfiltersearchexport==true){
                setState(() {
                  _isLoading=false;
                  emrfiltersearchdata!.clear();
                  emrfiltersearchdata!.addAll(state.searchFrameGridPacket.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              setState(() {
                _isLoading = false;
                //   emrfiltersearchdata!.clear();
                emrfiltersearchdata!.addAll(state.searchFrameGridPacket.data!.first.datewiseFramePacketGridViewData!);
                foo=11;
                emrfilsearchpagenumber++;
              });
            } else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is emrFrameGridFilterSearchErrorState) {
            setState(() {
              _isLoading = false;
            });
          }
//ota packet Filter Search
          if (state is otaFrameGridFilterSearchLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is otaFrameGridFilterSearchLoadedState) {
            if(state.searchFrameGridPacket.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else
            if (state.searchFrameGridPacket.data != null) {
              if( applyclicked==true&&isSearch==true&&otafiltersearchexport==true){
                setState(() {
                  _isLoading=false;
                  otafiltersearchdata!.clear();
                  otafiltersearchdata!.addAll(state.searchFrameGridPacket.data!.first.datewiseFramePacketGridViewData!);

                });
                shareDeviceData(
                    framepacketgriddata!,
                    dataframefiltergriddata!,
                    applyclicked,
                    searchdatalist!,
                    loginframefiltergriddata!,
                    healthframefiltergriddata!,
                    otaframefiltergriddata!,
                    emrframefiltergriddata!,
                    filtersearchdata!,
                    loginfiltersearchdata!,
                    healthfiltersearchdata!,
                    emrfiltersearchdata!,
                    otafiltersearchdata!,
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
              }
              setState(() {
                _isLoading = false;
                // otafiltersearchdata!.clear();
                otafiltersearchdata!.addAll(state.searchFrameGridPacket.data!.first.datewiseFramePacketGridViewData!);
                foo=12;
                otafilsearchpagenumber++;
              });

            } else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is otaFrameGridFilterSearchErrorState) {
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
                                    fpgdclisttiletext = "";
                                    osvfvendorelist="-Select-";
                                    osvfbranchlist="-Select-";
                                    fpgdclisttiletext="-Select-";
                                    fpgolisttiletext == "-Select-";

                                    getData();
                                    currentdatetime();
                                                                      }else{
                                    toTimrInput.text = "";
                                    todateInput.text = "";
                                    fromTimeInput.text = "";
                                    fromdateInput.text = "";
                                    fpgolisttiletext = "";
                                    fpgdclisttiletext = "";
                                    osvfbranchlist=branchnamee;
                                    osvfvendorelist=vendorName;
                                    fpgdclisttiletext="-Select-";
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
                                    //print("Applyy clicked");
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
                                        fpgdcvehicleno != null &&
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
                            //print("isInsideOneCompany----"+isInsideOneCompany.toString());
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

                              :
                          Container(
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
                                        fpgdclisttiletext="-Select-";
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
                                      fpgdclisttiletext="-Select-";
                                      isfilter
                                          ? _mainBloc.add(FramepacketGridDriverCodeEvent(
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
                                fpgdclisttiletext == ""
                                    ? "-Select-"
                                    : fpgdclisttiletext,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400),
                              ),
                              trailing: isfpgdc
                                  ? IconButton(
                                icon: Icon(
                                  Icons.keyboard_arrow_up,
                                ),
                                onPressed: () {
                                  isfpgdc = false;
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
                                    isfpgdc = false;
                                    Fluttertoast.showToast(msg: "vehicle not found",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1);
                                    osvfbranchlist="-Select-";
                                    osvfvendorelist="-Select-";
                                  }
                                  else{
                                    isfpgdc = true;


                                  }

                                  setState(() {});
                                },
                              ),
                            )),
                        isfpgdc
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
                              //print("Fram grid vsrno entered");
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
                                    isfpgdc = false;
                                    setState(() {
                                      fpgdclisttiletext = article
                                          .vehicleRegNo
                                          .toString();
                                      fpgdcvehicleno =
                                      article.vehicleRegNo ==
                                          "ALL"
                                          ? "ALL"
                                          : article.imeino
                                          .toString();
                                      //print(
                                       //   "This is vehicleregno - " +
                                        //      fpgdcvehicleno);
                                      //print("This is imeino - " +
                                    //      fpgdclisttiletext);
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
                                     //     "This is vehicleregno - " +
                                      //        fpgovehicleno);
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
                                          //      "FormatDate is Set-----------");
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
                                             //   "toDate is Set-----------");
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
                                      _mainBloc.add(FrameGridFilterSearchEvent(
                                        token: token,
                                        vendorId: vendoreSr,
                                        branchId: brancfSr,
                                        araiNonarai: arai,
                                        fromDate: fromDateController,
                                        formTime: fromTimeController,
                                        toDate: toDateController,
                                        toTime: toTimeController,
                                        imeino: fpgdcvehicleno,
                                        searchText: searchClass.searchStr,
                                        framepacketoption: fpgovehicleno,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));

                                    }else
                                    if(applyclicked==true&&isSearch==true&&loginfiltersearchexport==true){
                                      _mainBloc.add(loginFrameGridFilterSearchEvent(
                                        token: token,
                                        vendorId: vendoreSr,
                                        branchId: brancfSr,
                                        araiNonarai: arai,
                                        fromDate: fromDateController,
                                        formTime: fromTimeController,
                                        toDate: toDateController,
                                        toTime: toTimeController,
                                        imeino: fpgdcvehicleno,
                                        searchText: searchClass.searchStr,
                                        framepacketoption: fpgovehicleno,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));
                                    }else
                                    if(applyclicked==true&&isSearch==true&&healthfiltersearchexport==true){
                                      _mainBloc.add(healthFrameGridFilterSearchEvent(
                                        token: token,
                                        vendorId: vendoreSr,
                                        branchId: brancfSr,
                                        araiNonarai: arai,
                                        fromDate: fromDateController,
                                        formTime: fromTimeController,
                                        toDate: toDateController,
                                        toTime: toTimeController,
                                        imeino: fpgdcvehicleno,
                                        searchText: searchClass.searchStr,
                                        framepacketoption: fpgovehicleno,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));
                                    }else
                                    if(applyclicked==true&&isSearch==true&&otafiltersearchexport==true){
                                      _mainBloc.add(otaFrameGridFilterSearchEvent(
                                        token: token,
                                        vendorId: vendoreSr,
                                        branchId: brancfSr,
                                        araiNonarai: arai,
                                        fromDate: fromDateController,
                                        formTime: fromTimeController,
                                        toDate: toDateController,
                                        toTime: toTimeController,
                                        imeino: fpgdcvehicleno,
                                        searchText: searchClass.searchStr,
                                        framepacketoption: fpgovehicleno,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));
                                    }else
                                    if(applyclicked==true&&isSearch==true&&emrfiltersearchexport==true){
                                      _mainBloc.add(emrFrameGridFilterSearchEvent(
                                        token: token,
                                        vendorId: vendoreSr,
                                        branchId: brancfSr,
                                        araiNonarai: arai,
                                        fromDate: fromDateController,
                                        formTime: fromTimeController,
                                        toDate: toDateController,
                                        toTime: toTimeController,
                                        imeino: fpgdcvehicleno,
                                        searchText: searchClass.searchStr,
                                        framepacketoption: fpgovehicleno,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));
                                    }

                                    else if(applyclicked==true&&datafilterexport==true){
                                      _mainBloc.add(FrameGridFilterEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arai,
                                          fromdate: fromDateController,
                                          fromtime: fromTimeController,
                                          todate: toDateController,
                                          totime: toTimeController,
                                          vehiclelist:
                                          fpgdcvehicleno == null
                                              ? "ALL"
                                              : fpgdcvehicleno,
                                          framepacketoption:
                                          fpgovehicleno == null
                                              ? "ALL"
                                              : fpgovehicleno,
                                          pagenumber: 1,
                                          pagesize: 50000));
                                    }
                                    else if(applyclicked==true&&loginfilterexport==true){
                                      _mainBloc.add(loginFrameGridFilterEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arai,
                                          fromdate: fromDateController,
                                          fromtime: fromTimeController,
                                          todate: toDateController,
                                          totime: toTimeController,
                                          vehiclelist:
                                          fpgdcvehicleno == null
                                              ? "ALL"
                                              : fpgdcvehicleno,
                                          framepacketoption:
                                          fpgovehicleno == null
                                              ? "ALL"
                                              : fpgovehicleno,
                                          pagenumber: 1,
                                          pagesize: 50000));
                                    }
                                    else if(applyclicked==true&&otafilterexport==true){
                                      _mainBloc.add(otaFrameGridFilterEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arai,
                                          fromdate: fromDateController,
                                          fromtime: fromTimeController,
                                          todate: toDateController,
                                          totime: toTimeController,
                                          vehiclelist:
                                          fpgdcvehicleno == null
                                              ? "ALL"
                                              : fpgdcvehicleno,
                                          framepacketoption:
                                          fpgovehicleno == null
                                              ? "ALL"
                                              : fpgovehicleno,
                                          pagenumber: 1,
                                          pagesize: 50000));
                                    }
                                    else if(applyclicked==true&&emrfilterexport==true){
                                      _mainBloc.add(emrFrameGridFilterEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arai,
                                          fromdate: fromDateController,
                                          fromtime: fromTimeController,
                                          todate: toDateController,
                                          totime: toTimeController,
                                          vehiclelist:
                                          fpgdcvehicleno == null
                                              ? "ALL"
                                              : fpgdcvehicleno,
                                          framepacketoption:
                                          fpgovehicleno == null
                                              ? "ALL"
                                              : fpgovehicleno,
                                          pagenumber: 1,
                                          pagesize: 50000));

                                    }
                                    else if(applyclicked==true&&healthfilterexport==true){
                                      _mainBloc.add(healthFrameGridFilterEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          arai: arai,
                                          fromdate: fromDateController,
                                          fromtime: fromTimeController,
                                          todate: toDateController,
                                          totime: toTimeController,
                                          vehiclelist:
                                          fpgdcvehicleno == null
                                              ? "ALL"
                                              : fpgdcvehicleno,
                                          framepacketoption:
                                          fpgovehicleno == null
                                              ? "ALL"
                                              : fpgovehicleno,
                                          pagenumber: 1,
                                          pagesize: 50000));
                                    }
                                    else
                                    if(isSearch==true&&searchexport==true){
                                      _mainBloc.add(SearchFramePacktGridEvent(
                                        token: token,
                                        vendorId: vendorid,
                                        branchId: branchid,
                                        araiNonarai: arai,
                                        fromDate: actualDate,
                                        formTime: fromtime,
                                        toDate: actualDate,
                                        toTime: totime,
                                        searchText: searchClass.searchStr,
                                        framepacketoption: "datapacket",
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));
                                    }else
                                    if(dataexport==true)
                                    {
                                      _mainBloc.add(FramePacketGridEvents(
                                          token: token,
                                          vendorId: vendorid,
                                          branchId: branchid,
                                          araiNonarai: arai,
                                          fromDate: actualDate,
                                          formTime: fromtime,
                                          toDate: actualDate,
                                          toTime: totime,
                                          imeino: vehicleList,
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
                                pdfdatalist.addAll(framepacketgriddata!);
                                pdffilterdatalist.clear();
                                pdffilterdatalist.addAll(framefiltergriddata!);
                                pdfsearchdatalist.clear();
                                pdfsearchdatalist.addAll(searchdatalist!);
                                setState(() {});
                                var status = await Permission.storage.status;
                                if (await Permission.storage
                                    .request()
                                    .isGranted) {
                                  final pdfFile = await PdfInvoiceApi.generate(
                                      pdfdatalist,
                                      applyclicked,
                                      pdffilterdatalist,
                                      pdfsearchdatalist,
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
                    BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            (applyclicked && isSearch)
                                ? filtersearchdata!.isEmpty
                                ? ""
                                :
                            " Filter search Records found"
                                :
                            applyclicked
                                ? dataframefiltergriddata!.isEmpty
                                ? ""
                                :
                            " Filter Records found"
                                : !isSearch
                                ? framepacketgriddata!.length != 0
                                ? " RECORDS"
                                : "0 RECORDS"
                                : searchdatalist!.isEmpty
                                ? ""
                                : " Search Records found",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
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
                                          fpgdclisttiletext == null
                                              ? "ALL"
                                              : fpgdclisttiletext,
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
                    //        Padding(
                    //   padding: EdgeInsets.all(8),
                    //   child: Column(
                    //     children: [
                    //       Text(
                    //         "Group By(${fpgdclisttiletext ?? "-"}) Total :- " +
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
                        ? fpgovehicleno=="LOGINPACKET"
                        ?loginfiltersearchdata!.isEmpty?
                    Center(
                        child: Text(
                          ""
                          ,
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
                                  loginfiltersearchdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    loginfiltersearchdata![index];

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

                    fpgovehicleno=="HEALTHPACKET"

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
                    fpgovehicleno=="EMRPACKET"

                        ?emrfiltersearchdata!.isEmpty?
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
                                  emrfiltersearchdata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    emrfiltersearchdata![index];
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
                    fpgovehicleno=="OTAPACKET"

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
                    /* ? framefiltergriddata!.isEmpty
                                  ? Center(
                                      child: Text(
                                      "No data found",
                                      style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w500),
                                    ))
                                  : _isLoading
                                      ? Center(
                                          child: Text("Wait data is Loading.."))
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
                                                    framefiltergriddata!.length,
                                                itemBuilder: (context, index) {
                                                  var article =
                                                      framefiltergriddata![
                                                          index];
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
                                                                          "Header",
                                                                          style: TextStyle(
                                                                              color: MyColors.textprofiledetailColorCode,
                                                                              fontSize: 18),
                                                                        ),
                                                                        Text(
                                                                          article
                                                                              .header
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
                                                                            article.vehicleRegNo.toString(),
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
                                                                          "Longitude",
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
                                                                            "HDOP",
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
                                                                          "Network Op name 1",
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
                                                                            "Ignition 1",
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
                                                                          "Man Power Status 1",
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
                                                                            "Main input Voltage",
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
                                                                          "Internal Battery Volt ",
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
                                                                            "Transaction Date",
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
                                                                          "transaction Time",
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
                                          }))*/
                        ?
                    fpgovehicleno=="OTAPACKET"

                        ?otaframefiltergriddata!.isEmpty?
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
                                  otaframefiltergriddata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    otaframefiltergriddata![index];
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

                        ?emrframefiltergriddata!.isEmpty?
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
                                  emrframefiltergriddata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    emrframefiltergriddata![index];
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

                        ?healthframefiltergriddata!.isEmpty?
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
                                  healthframefiltergriddata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    healthframefiltergriddata![index];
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

                        ?dataframefiltergriddata!.isEmpty?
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
                                  dataframefiltergriddata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    dataframefiltergriddata![index];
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

                    loginframefiltergriddata!.isEmpty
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
                                  loginframefiltergriddata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    loginframefiltergriddata![index];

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
                                  itemCount:
                                  framepacketgriddata!.length,
                                  itemBuilder: (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    framepacketgriddata![index];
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
                                                                article
                                                                    .header
                                                                    .toString(),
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
                                                              "Vendor Id",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vendorID.toString(),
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
                                                                  .vehicleRegNo
                                                                  .toString(),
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
                                                                "GPSFix",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article.gpsFix.toString(),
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
                                                              article.date!,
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
                                                                article.time!,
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
                                                              article.speed!,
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
                                                                article.networkOperatorName!,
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
                                                              article.ignition!,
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
                                                                "Main Ppower Status",
                                                                style: TextStyle(
                                                                    color: MyColors
                                                                        .textprofiledetailColorCode,
                                                                    fontSize:
                                                                    18),
                                                              ),
                                                              Text(
                                                                article.mainPowerStatus!,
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
                                                              "HDOP",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.hdop!,
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.text5ColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                          ],
                                                        ),
                                                      ),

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
                                                              article.gsmSignalStrength!,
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
                                                                article.frameNumber!,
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
                                                              article.distancetravel!,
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
                                                                article.address!,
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
                        : searchdatalist!.isEmpty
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
                        child:
                        BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  searchdatalist!.length,
                                  itemBuilder:

                                      (context, index) {
                                    var sr = index + 1;
                                    var article =
                                    searchdatalist![
                                    index];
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
                                                                "Header",
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.header.toString(),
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
                                                              "Vendor Id",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.vendorID!,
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
                                                              article.vehicleRegNo.toString(),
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
                                                          child:
                                                          Column(
                                                            mainAxisAlignment:
                                                            MainAxisAlignment.start,
                                                            crossAxisAlignment:
                                                            CrossAxisAlignment.start,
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
                                                          child:
                                                          Column(
                                                            mainAxisAlignment:
                                                            MainAxisAlignment.start,
                                                            crossAxisAlignment:
                                                            CrossAxisAlignment.start,
                                                            children: [
                                                              Text(
                                                                "Main Ppower Status",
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
                                                              "HDOP",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.hdop!,
                                                              style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                            ),
                                                          ],
                                                        ),
                                                      ),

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
                                                          child:
                                                          Column(
                                                            mainAxisAlignment:
                                                            MainAxisAlignment.start,
                                                            crossAxisAlignment:
                                                            CrossAxisAlignment.start,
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
    if( fpgdclisttiletext == "-Select-" ){
      Fluttertoast.showToast(
        msg:
        "Please Select the vehicle",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }    else{
      //print("else api call..");
      if(fpgovehicleno=="DATAPACKET"){

        //print("datapacketcalled");
        _mainBloc.add(FrameGridFilterEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            arai: arai,
            fromdate: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist:
            fpgdcvehicleno == null
                ? "ALL"
                : fpgdcvehicleno,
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
        _mainBloc.add(healthFrameGridFilterEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            arai: arai,
            fromdate: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist:
            fpgdcvehicleno == null
                ? "ALL"
                : fpgdcvehicleno,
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
        _mainBloc.add(emrFrameGridFilterEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            arai: arai,
            fromdate: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist:
            fpgdcvehicleno == null
                ? "ALL"
                : fpgdcvehicleno,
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

        _mainBloc.add(otaFrameGridFilterEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            arai: arai,
            fromdate: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist:
            fpgdcvehicleno == null
                ? "ALL"
                : fpgdcvehicleno,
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
        _mainBloc.add(loginFrameGridFilterEvent(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            arai: arai,
            fromdate: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist:
            fpgdcvehicleno == null
                ? "ALL"
                : fpgdcvehicleno,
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
      }else{
        //print("not match");
      }
    }

  }
  String convertDataToCsv(
      List<DatewiseFramePacketGridViewData> deviceData,
      List<datafilterDatewiseFramePacketGridViewData> filterdata,
      bool applyclicked,
      List<searchDatewiseFramePacketGridViewData> searchdata,
      List<loginDatewiseFramePacketGridViewData> loginframefiltergriddata,
      List<healthDatewiseFramePacketGridViewData> healthframefiltergriddata,
      List<otaDatewiseFramePacketGridViewData> otaframefiltergriddata ,
      List<emrDatewiseFramePacketGridViewData> emrframefiltergriddata ,
      List<datapacketDatewiseFramePacketGridViewData> filtersearchdata,
      List<loginfilsearchDatewiseFramePacketGridViewData> loginfiltersearchdata,
      List<healthfilsearchDatewiseFramePacketGridViewData> healthfiltersearchdata,
      List<emrfilsearchDatewiseFramePacketGridViewData> emrfiltersearchdata,
      List<otafilsearchDatewiseFramePacketGridViewData> otafiltersearchdata,
      bool issearch) {
    List<List<dynamic>> rows = [];
    if( applyclicked &&issearch){
      if(fpgovehicleno=="LOGINPACKET")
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
      else if(fpgovehicleno=="DATAPACKET"){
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
      else if(fpgovehicleno=="HEALTHPACKET"){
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
      else if(fpgovehicleno=="EMRPACKET"){
        rows.add(["EMRPACKET  Filter"]);
        rows.add([
          "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
        ]);
        rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude','UpdatedOn','Time','Date','Distance','GpsValidity']);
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
            item.time,
            item.date,
            item.distance,
            item.gpsValidity

          ]);
        }
      }
      else if(fpgovehicleno=="OTAPACKET"){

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
        for (var item in loginframefiltergriddata) {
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
        for (var item in filterdata) {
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
        for (var item in healthframefiltergriddata) {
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
        for (var item in emrframefiltergriddata) {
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
        for (var item in otaframefiltergriddata) {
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
    // Add headers
    /* applyclicked
        ? rows.add(["Frame Packet Grid Filter"])
        : isSearch
            ? rows.add(["Frame Packet Grid Search"])
            : rows.add(["Frame Packet Grid Data"]);
    rows.add([
      "Date :- ${fromDateController != null ? fromDateController : "01-sep-2022"} - ${toDateController != null ? toDateController : "30-sep-2022"}"
    ]);
    rows.add(['Header', 'IMEINo', 'VehicleRegNo', 'Latitude', 'Longitude']);

    // Add data rows
    if (applyclicked) {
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
        // //print("This is filter lenght");
        rows.add([
          item.header,
          item.imei,
          item.vehicleRegNo,
          item.latitude,
          item.longitude,
        ]);
      }
    }*/
   // return ListToCsvConverter().convert(rows);
    return csv.encode(rows);
  }

  Future<File> saveCsvFile(
      String csvFilterData, bool applyclicked, bool issearch) async {
    final directory = await getTemporaryDirectory();
    final filePath =
    applyclicked && issearch
        ? '${directory.path}/filtersearch_framepacketgrid.csv'
        :issearch
        ? '${directory.path}/search_framepacketgrid.csv'
        : applyclicked
        ? '${directory.path}/Filter_framepacketgrid.csv'
        : '${directory.path}/frame_packetgriddata.csv';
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
      List<DatewiseFramePacketGridViewData> deviceData,
      List<datafilterDatewiseFramePacketGridViewData> filterdata,
      bool applyclicked,
      List<searchDatewiseFramePacketGridViewData> searchdata,
      List<loginDatewiseFramePacketGridViewData> loginframefiltergriddata,
      List<healthDatewiseFramePacketGridViewData> healthframefiltergriddata,
      List<otaDatewiseFramePacketGridViewData> otaframefiltergriddata ,
      List<emrDatewiseFramePacketGridViewData> emrframefiltergriddata ,
      List<datapacketDatewiseFramePacketGridViewData> filtersearchdata,
      List<loginfilsearchDatewiseFramePacketGridViewData> loginfiltersearchdata,
      List<healthfilsearchDatewiseFramePacketGridViewData> healthfiltersearchdata,
      List<emrfilsearchDatewiseFramePacketGridViewData> emrfiltersearchdata,
      List<otafilsearchDatewiseFramePacketGridViewData> otafiltersearchdata,
      bool issearch) async {
    String csvData = convertDataToCsv(
        deviceData, filterdata, applyclicked, searchdata,loginframefiltergriddata,
        healthframefiltergriddata,otaframefiltergriddata,emrframefiltergriddata,
        filtersearchdata,loginfiltersearchdata,healthfiltersearchdata,
        emrfiltersearchdata,otafiltersearchdata, issearch);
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
        });
        if(applyclicked&&isSearch){
          if(fpgovehicleno=="LOGINPACKET"){
            //print("loginpacket"+fpgovehicleno.toString());
            _mainBloc.add(loginFrameGridFilterSearchEvent(
              token: token,
              vendorId: vendoreSr,
              branchId: brancfSr,
              araiNonarai: arai,
              fromDate: fromDateController,
              formTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeino: fpgdcvehicleno,
              searchText: searchClass.searchStr,
              framepacketoption: fpgovehicleno,
              pageNumber: 1,
              pageSize: 200,
            ));
          }
          else
          if(fpgovehicleno=="HEALTHPACKET"){
            //print("healthpacket"+fpgovehicleno.toString());
            _mainBloc.add(healthFrameGridFilterSearchEvent(
              token: token,
              vendorId: vendoreSr,
              branchId: brancfSr,
              araiNonarai: arai,
              fromDate: fromDateController,
              formTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeino: fpgdcvehicleno,
              searchText: searchClass.searchStr,
              framepacketoption: fpgovehicleno,
              pageNumber: 1,
              pageSize: 200,
            ));
          }
          else
          if(fpgovehicleno=="OTAPACKET"){
            //print("otapacket"+fpgovehicleno.toString());
            _mainBloc.add(otaFrameGridFilterSearchEvent(
              token: token,
              vendorId: vendoreSr,
              branchId: brancfSr,
              araiNonarai: arai,
              fromDate: fromDateController,
              formTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeino: fpgdcvehicleno,
              searchText: searchClass.searchStr,
              framepacketoption: fpgovehicleno,
              pageNumber: 1,
              pageSize: 200,
            ));
          }
          else if(fpgovehicleno=="DATAPACKET"){
            //print("datapacket"+fpgovehicleno.toString());
            _mainBloc.add(FrameGridFilterSearchEvent(
              token: token,
              vendorId: vendoreSr,
              branchId: brancfSr,
              araiNonarai: arai,
              fromDate: fromDateController,
              formTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeino: fpgdcvehicleno,
              searchText: searchClass.searchStr,
              framepacketoption: fpgovehicleno,
              pageNumber: 1,
              pageSize: 200,
            ));
          }
          else if(fpgovehicleno=="EMRPACKET"){
            //print("datapacket"+fpgovehicleno.toString());
            _mainBloc.add(emrFrameGridFilterSearchEvent(
              token: token,
              vendorId: vendoreSr,
              branchId: brancfSr,
              araiNonarai: arai,
              fromDate: fromDateController,
              formTime: fromTimeController,
              toDate: toDateController,
              toTime: toTimeController,
              imeino: fpgdcvehicleno,
              searchText: searchClass.searchStr,
              framepacketoption: fpgovehicleno,
              pageNumber: 1,
              pageSize: 200,
            ));
          }else{
            //print("not match");
          }
        }else
        if(isSearch){
          _mainBloc.add(SearchFramePacktGridEvent(
            token: token,
            vendorId: vendorid,
            branchId: branchid,
            araiNonarai: arai,
            fromDate: actualDate,
            formTime: fromtime,
            toDate: actualDate,
            toTime: totime,
            searchText: searchClass.searchStr,
            framepacketoption: "datapacket",
            pageNumber: 1,
            pageSize: 200,
          ));
        }
        else{
          //print("...");
        }
        /*
        (applyclicked && isSearch)
            ? _mainBloc.add(FrameGridFilterSearchEvent(
                token: token,
                vendorId: vendorid,
                branchId: branchid,
                araiNonarai: arai,
                fromDate: fromDateController,
                formTime: fromTimeController,
                toDate: toDateController,
                toTime: toTimeController,
                imeino: fpgdcvehicleno,
                searchText: searchClass.searchStr,
                framepacketoption: fpgovehicleno,
                pageNumber: 1,
                pageSize: 200,
              ))
            : isSearch
                ? _mainBloc.add(SearchFramePacktGridEvent(
                    token: token,
                    vendorId: vendorid,
                    branchId: branchid,
                    araiNonarai: arai,
                    fromDate: actualDate,
                    formTime: fromtime,
                    toDate: actualDate,
                    toTime: totime,
                    searchText: searchClass.searchStr,
                    framepacketoption: "datapacket",
                    pageNumber: 1,
                    pageSize: 200,
                  ))
                : Text("Error");*/
      }
    }
  }
}

class PdfInvoiceApi {
  static Future<File> generate(
      List<DatewiseFramePacketGridViewData> pdflist,
      bool applyclicked,
      List<datafilterDatewiseFramePacketGridViewData> pdffilterlist,
      List<searchDatewiseFramePacketGridViewData> pdfsearch,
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
              child: pw.Text("FRAME PACKET GRID REPORT",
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
                                    ? pdffilterlist[index].header.toString()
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
                                    ? pdffilterlist[index].imei.toString()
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
                                    ? pdffilterlist[index]
                                    .vehicleRegNo
                                    .toString()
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
                                    ? "-"
                                    : issearch
                                    ? "-"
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
                                    ? "-"
                                    : issearch
                                    ? "-"
                                    : pdflist[index].header.toString(),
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
                  ? pdffilterlist.length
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
            ? 'FramePacketgridFilterreport.pdf'
            : issearch
            ? 'FramePacketgridSearchreport.pdf'
            : 'FramePacketgridreport.pdf',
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
