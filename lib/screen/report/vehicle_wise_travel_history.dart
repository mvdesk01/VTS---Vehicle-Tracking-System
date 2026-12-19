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
//import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/frame_filter.dart';
import '../../model/report/frame_packet_drivercode.dart';
import '../../model/report/frame_packet_report_response.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:file_picker/src/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../../model/report/search_frame_pckt_report.dart';
import '../../model/report/vehicle_vsrno.dart';
import '../../model/report/vehicle_wise_drivercode.dart';
import '../../model/report/vehicle_wise_search.dart';
import '../../model/report/vehicle_wise_travel.dart';
import '../../model/report/vehicle_wise_travel_filter.dart';
import '../../model/report/vehiclewise_filtersearch.dart';
import '../../model/searchString.dart';
import '../../util/constant.dart';
import '../../util/search_bar_field.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:csv/csv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VehicleWiseTravel extends StatefulWidget {
  const VehicleWiseTravel({Key? key}) : super(key: key);

  @override
  _VehicleWiseTravelState createState() => _VehicleWiseTravelState();
}

class _VehicleWiseTravelState extends State<VehicleWiseTravel> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  late bool isSearch = false;
  bool isincrement = false;
  bool count = false;
  late String srNo = "";
  late String vehicleRegNo = "";
  late String branchName = "", userType = "";
  final storage = FlutterSecureStorage();
  late String token = "";
  String imeno ="ALL";
  var foo=0;
  int datapagenumber=1;
  int searchpagenumber=1;
  int filterpagenumber=1;
  int filtersearchpagenumber = 1;
  String vendoredropdown = "";
  List vendorelist=[];
  List vendorename=[];
  List vendoreId=[];
  var vendoreSr;
  bool isbranchsf=false;
  var osvfvendorelist;
  bool isvendoresf=false;
  DateTime selectedDate = DateTime.now();
  DateTime selectedToDate = DateTime.now();
  // List<Data> pdfdatalist = [];
  // List<VehihcleWiseFilterData> pdffilterlist = [];
  List<SData> pdfsearchlist = [];
  List<DatewiseTravelHistoryData>? vehicledata = [];
  List<DatewiseTravelHistoryData>? Evehicledata = [];
  List<FDatewiseTravelHistoryData>? filterdata = [];
  List<FDatewiseTravelHistoryData>? Efilterdata = [];
  List<SDatewiseTravelHistoryData>? searchdata = [];
  List<SDatewiseTravelHistoryData>? Esearchdata = [];
  List<FSDatewiseTravelHistoryData>? filtersearchdata = [];
  List<FSDatewiseTravelHistoryData>? Efiltersearchdata = [];
  List<FramePktDriverData>? fpdcdata = [];
  List<VehicleDistanceVsr>? osvfdata = [];
  bool isvwd = false;
  late String branchnamee="";
  var vwdvehicleno;
  var vwdvehiclenolisttiletext;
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
  var brancfSr;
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
  String frampacketoption = "loginpacket";
  String todate = "30-sep-2022";
  String searchtext = "MH12";
  String fromtime = "06:30";
  String totime = "18:00";
  String searchtotime = "15:30";
  String vehiclelist = "86,76";
  List<VendorDatum> vendorList = [];
  bool isInsideOneCompany=false;
  late String userType1 = "";
  bool isBranchListOneItem=false;
  List<BranchDatum> branchList = [];
  bool dataexport=false;
  bool searchexport=false;
  bool filterexport=false;
  bool filtersearchexport=false;
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  int pageNumber = 1;
  int filpageNumber = 1;
  int pageSize = 10;
  int value = 0;
  int datavalue=0;
  int searchvalue=0;
  int filtervalue=0;
  int filtersearchvalue=0;
  String actualDate="";
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  String superUser="";

  String SfromTime = "12%3A30";
  String StoTime = "18%3A30";
  String Sframpacketoption = "datapacket";
  // late SharedPreferences sharedPreferences;
  // late String token="";
  // late int branchid=0,vendorid=0;
  DateTime current_date = DateTime.now();

  final HttpClient customClient = HttpClientManager().client;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getframedata();
    currentdatetime();
    getdata();
    //getCompanylist();
    //getVendorelist();

    //getallbranch();
    setState(() {
      // isvalue = false;
    });
    notificationController.addListener(() {
      //print("notificationController");
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {

        //print("notificationController====================");

        if(foo==1){
          _mainBloc.add(VehicleWiseTravelEvents(
              token: token,
              vendorId: vendorid,
              branchid: branchid,
              araino: arainonari,
              fromdate: actualDate,
              toDate: actualDate,
              imeno: imeno,
              pagenumber: datapagenumber,
              pagesize: 200));
        }else
        if(foo==2){
          _mainBloc.add(VehicleWiseSearchEvents(
            token: token,
            vendorId: vendorid,
            branchid: branchid,
            araino: arainonari,
            fromdate: actualDate,
            toDate: actualDate,
            searchtxt: searchClass.searchStr,
            pagenumber: searchpagenumber,
            pagesize: 200,
          ));
        }else
        if(foo==3){
          _mainBloc.add(
              VehicleWiseFilterEvents(
                  token: token,
                  vendorId: vendoreSr,
                  branchid: brancfSr,
                  araino: arainonari,
                  fromdate:
                  fromDateController,
                  toDate: toDateController,
                  vehiclelist:
                  vwdvehicleno == null
                      ? "ALL"
                      : vwdvehicleno,
                  pagenumber: filterpagenumber,
                  pagesize: 200));
        }else
        if(foo==4){
          _mainBloc.add(VehicleWiseFilterSearchEvents(
            token: token,
            vendorId: vendoreSr,
            branchid: brancfSr,
            araino: arainonari,
            fromdate: fromDateController,
            toDate: toDateController,
            searchtext: searchClass.searchStr,
            vehiclelist: vwdvehicleno,
            pagenumber: filtersearchpagenumber,
            pagesize: 200,
          ));
        }else{
          setState(() {

          });
        }



      }
    });
    _mainBloc = BlocProvider.of(context);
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
  getframedata() async {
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
    if (token != "" || vendorid != 0 || branchid != 0 || searchText != "") {
      // getSearchData();
    }
  }

  getallbranch() {
    _mainBloc.add(VehicleWiseTravelEvents(
        token: token,
        vendorId: vendorid,
        branchid: branchid,
        araino: arainonari,
        fromdate: actualDate,
        toDate: actualDate,
        imeno: imeno,
        pagenumber: 1,
        pagesize: 200));
  }

  getSearchData() {
    _mainBloc.add(SearchFramePacktReportEvent(
        token: token,
        vendorId: vendorid,
        branchId: branchid,
        araiNonarai: arainonari,
        fromDate: fromdate,
        formTime: SfromTime,
        toDate: todate,
        toTime: StoTime,
        searchText: searchClass.searchStr,
        framepacketoption: Sframpacketoption,
        pageNumber: pageNumber,
        pageSize: pageSize));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer() /*.getMenuDrawer(context)*/,
      appBar: AppBar(
        title: !isfilter ? Text("Vehicle Distance Travel") : Text("Filter"),
        actions: [
          GestureDetector(
            onTap: () {
              setState(() {
                isfilter = true;
                isSearch = false;
                searchController.text = "";
                osvfvendorelist="-Select-";
                osvfbranchlist="-Select-";
                toTimrInput.text = "";
                todateInput.text = "";
                fromTimeInput.text = "";
                fromdateInput.text = "";
                vwdvehiclenolisttiletext = "ALL";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;
                vwdvehicleno= "ALL";
                isfilter
                    ? _mainBloc.add(VehiclewiseDrivercode(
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

  Future<String> getCompanylist() async {

    // String url = Constant.getLiveTrackingCompanyUrl;
    String url1  ="https://vtsgpsapiv2.m-techinnovations.com/api/VehicleWiseTravelHistoryReport/FillVendor";
    //print(url1);

    /*final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );
    //print("--------------"+response.body.length.toString());*/


    final url = Uri.parse(url1);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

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
  getdata() async {

    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

    String? vendorNamee1 = await storage.read(key: 'VendorName');
    vendorName=vendorNamee1!;

    String? userTypee = await storage.read(key: 'UserType');
    userType1=userTypee!;

    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;




    String? branchNamee1 = await storage.read(key: 'BranchName');
    branchnamee=branchNamee1!;


    /*sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
      //print("token ${token}");
    }

    vendorName = sharedPreferences.getString("VendorName")!;
    if (sharedPreferences.getString("UserType") != null) {
      userType1 = sharedPreferences.getString("UserType")!;
    }
    superUser = sharedPreferences.getString("superUser")!;*/
    //print("superUser----"+superUser.toString());
  //  branchnamee = sharedPreferences.getString("BranchName")!;
    //print("branchid ${branchid}   Vendor id   ${vendorid}");
    vendoreSr=vendorid;
    brancfSr=branchid;
    vwdvehicleno="ALL";
    fromDateController=actualDate;
    toDateController=actualDate;

    ////print(""+vendorid.toString()+" "+branchid.toString()+" "+userName+" "+vendorName+" "+branchName+" "+userType);
   /* //print("" +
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
        updatedOn.toString() +
        " " +
        distancetravel.toString() +
        " " +
        speedLimit.toString() +
        " " +
        searchText);
*/
    if (token != "" || vehicleRegNo != 0 || imeno != 0 || transDate != "") {}

    getCompanylist();

  }

  /* Future<String> getVendorelist() async {
    try {
      setState(() {
        //  _isLoading = true;
      });
      String url = "https://vtsgpsapiv2.m-techinnovations.com/api/VehicleWiseTravelHistoryReport/FillVendor";

      //print(url);
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{

          'Authorization': "Bearer ${token}",
        },
      );
      //print("vendore response body"+response.body.toString());
      var resBody = json.decode(response.body);


          vendoredropdown = resBody['data'][0]['vendorName'];
          vendorelist = resBody['data'];
          //  _isLoading = false;


        //print("vendorelist legth 1 ${vendorelist.length}");

        for (int i = 0; i <= vendorelist.length; i++) {
          //print("vendorelist legth ${resBody['data'][i]['vendorName']}");
          //print("vendoreId legth ${resBody['data'][i]['vendorId']}");
          vendorename.add(resBody['data'][i]['vendorName']);
          vendoreId.add(resBody['data'][i]['vendorId']);
          //print("vendorename list" + vendorename.toString());
          //print("vendoreId sr no*****"+vendoreId.toString());
        }
        //print("branch sr no----------"+vendoreId.length.toString());



    }catch(error){
      //print("catch vlock");
      setState(() {
        // _isLoading=false;
      });
    }
    return "Success";
  }*/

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
          if (state is VehicleWiseDriverCodeLoadingState) {
            _isLoading=true;
            const Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is VehicleWiseDriverCodeLoadedState) {
            if (state.dmfdriverCoderesponse.data != null) {
              //print("overspeed vehicle filter data is Loaded state");
              setState(() {
                _isLoading=false;
                osvfdata!.clear();
                osvfdata!.addAll(state.dmfdriverCoderesponse.data!);
              });


            }
            if(state.dmfdriverCoderesponse.succeeded==false){
              setState(() {
                //isvwd = false;
                _isLoading=false;
                Fluttertoast.showToast(msg: "Vehicle not found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });

            }

          } else if (state is VehicleWiseDriverCodeErorrState) {
            //print("Something went Wrong  data VehicleVSrNoErorrState");
            setState(() {
              _isLoading=false;
            });
            Fluttertoast.showToast(
              msg: state.msg,
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
            );
          }
          // Frame packet driver code
          // if (state is FramePacketDriverCodeLoadingState) {
          //   //print("Entering in frame packet Filter loading state");

          // } else if (state is FramePacketDriverCodeLoadedState) {
          //   if (state.dmfdriverCoderesponse.data != null) {
          //     //print("Frame packet Filter driver code loaded");
          //     fpdcdata!.clear();
          //     fpdcdata!.addAll(state.dmfdriverCoderesponse.data!);
          //     //print("Frame packet Filter driver code loaded total = " +
          //         fpdcdata!.length.toString());
          //   }
          // } else if (state is FramePacketDriverCodeErorrState) {
          //   //print("Frame packet Filter driver code error state");
          // }
          if (state is VehicleWiseFilterLoadingState) {
            //print("Entering in Vehicle Wise Filter loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is VehicleWiseFilterLoadedState) {
            if (state.vehiclewisefilterResponse.data != null) {
              if(applyclicked==true&&filterexport==true){
                setState(() {
                  _isLoading=false;
                  Efilterdata!.clear();
                  Efilterdata!.addAll(state.vehiclewisefilterResponse.data!.first.datewiseTravelHistoryData!);
                  shareDeviceData(
                      Evehicledata!,
                      Efilterdata!,
                      applyclicked,
                      Esearchdata!,
                      Efiltersearchdata!,
                      isSearch);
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
                  _isLoading = false;
                  filtervalue = state.vehiclewisefilterResponse.totalRecords!;
                  filterdata!.addAll(state.vehiclewisefilterResponse.data!.first.datewiseTravelHistoryData!);
                  foo=3;
                  filterpagenumber++;

                });
              }


            } else {
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: "No records found");
              });
            }
          } else if (state is VehicleWiseFilterErrorState) {
            //print("Vehicle Wise Filter data error state");
            setState(() {
              _isLoading = false;
            });
          }
          if (state is VehicleWiseTravelLoadingState) {
            //print("Entering in Vehicle Wise loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is VehicleWiseTravelLoadedState) {

            if (state.vehiclewisetravelResponse.data != null) {
              if(dataexport==true){
                setState(() {
                  _isLoading=false;
                  Evehicledata!.clear();
                  Evehicledata!.addAll(state.vehiclewisetravelResponse.data!.first.datewiseTravelHistoryData!);
                });
                shareDeviceData(
                    Evehicledata!,
                    filterdata!,
                    applyclicked,
                    searchdata!,
                    Efiltersearchdata!,
                    isSearch);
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
                  datavalue = state.vehiclewisetravelResponse.totalRecords!;
                  vehicledata!.addAll(state.vehiclewisetravelResponse.data!.first.datewiseTravelHistoryData!);
                  foo=1;
                  datapagenumber++;
                });
                //print("vehicledata"+vehicledata!.length.toString());
              }


            }else{
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }

          } else if (state is VehicleWiseTravelErrorState) {
            //print("Vehicle Wise data error state");
            setState(() {
              _isLoading = false;
            });
            Fluttertoast.showToast(
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
              msg: "Something went wrong,Please try again",
            );
          }
          if (state is VehicleWiseSearchLoadingState) {
            //print("Entering in Vehicle Wise search loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is VehicleWiseSearchLoadedState) {
            //print("Entering in Vehicle Wise search loaded state");
            // setState(() {
            //   _isLoading = false;
            // });
            // if (state.vehiclewisesearchResponse.data != null) {
            //   setState(() {
            //     _isLoading = false;
            //     searchdata!.clear();
            //   });
            //   searchdata!.addAll(state.vehiclewisesearchResponse.data!);
            // }
            if(state.vehiclewisesearchResponse.data!.first.datewiseTravelHistoryData==null)
            {
              //print("data is not getting");
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: "No Records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }
            if (state.vehiclewisesearchResponse.data != null) {
              if(isSearch==true&&searchexport==true){
                setState(() {
                  _isLoading=false;
                  Esearchdata!.clear();
                  Esearchdata!.addAll(state.vehiclewisesearchResponse.data!.first.datewiseTravelHistoryData!);
                });
                shareDeviceData(
                    Evehicledata!,
                    filterdata!,
                    applyclicked,
                    Esearchdata!,
                    Efiltersearchdata!,
                    isSearch);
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
                  searchvalue = state.vehiclewisesearchResponse.totalRecords!;
                  searchdata!.addAll(state.vehiclewisesearchResponse.data!.first.datewiseTravelHistoryData!);
                  foo=2;
                  searchpagenumber++;

                });
              }


            }

          } else if (state is VehicleWiseSearchErrorState) {
            //print("Vehicle Wise search error state");
            setState(() {
              _isLoading = false;
            });
          }
          // filter search
          if (state is VehicleWiseFilterSearchLoadingState) {
            //print("Entering in Vehicle Wise  Filter Search loading state");
            setState(() {
              _isLoading = true;
            });
          } else if (state is VehicleWiseFilterSearchLoadedState) {
            if(state.vehiclewisefilterResponse.data==null){
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }
            //print("VehicleWiseFilterSearchLoadedState");
            if (state.vehiclewisefilterResponse.data!.first.datewiseTravelHistoryData != null) {
              if(applyclicked==true&&isSearch==true&&filtersearchexport==true){
                setState(() {
                  _isLoading=false;
                  Efiltersearchdata!.clear();
                  Efiltersearchdata!.addAll(state.vehiclewisefilterResponse.data!.first.datewiseTravelHistoryData!);
                  shareDeviceData(
                      Evehicledata!,
                      Efilterdata!,
                      applyclicked,
                      Esearchdata!,
                      Efiltersearchdata!,
                      isSearch);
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
                  filtersearchvalue = state.vehiclewisefilterResponse.totalRecords!;
                  filtersearchdata!.addAll(state.vehiclewisefilterResponse.data!.first.datewiseTravelHistoryData!);
                  foo=4;
                  filtersearchpagenumber++;
                });
              }


            }
          } else if (state is VehicleWiseFilterSearchErrorState) {
            //print("Vehicle Wise Filter Search data error state");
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
                                    vwdvehiclenolisttiletext = "-Select-";
                                    osvfbranchlist="-Select-";
                                    osvfvendorelist="-Select-";
                                    getframedata();
                                    currentdatetime();
                                    getdata();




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
                                borderRadius: BorderRadius.circular(50.0),
                                color: /*isapplybtnvisible ?*/ Colors
                                    .blue, /*: MyColors.blueColorCode.withOpacity(0.5)*/
                              ),
                              child: TextButton(
                                  child: const Text("Apply",
                                      style:
                                      TextStyle(color: Colors.white)),
                                  onPressed: () {
                                    filterdata!.clear();
                                    //print("Applyy clicked");
                                    searchController.text = "";
                                    if (fromDateController != null &&
                                        toDateController != null &&
                                        vwdvehicleno != null
                                    ) {
                                      //print(" if block clicked");
                                      Validation();

                                      /* _mainBloc.add(
                                          VehicleWiseFilterEvents(
                                              token: token,
                                              vendorId: vendoreSr,
                                              branchid: brancfSr,
                                              araino: arainonari,
                                              fromdate:
                                              fromDateController,
                                              toDate: toDateController,
                                              vehiclelist:
                                              vwdvehicleno == null
                                                  ? "ALL"
                                                  : vwdvehicleno,
                                              pagenumber: filpageNumber,
                                              pagesize: 200));
                                      setState(() {
                                        isfilter = false;
                                        applyclicked = true;
                                      });*/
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
                        /* Container(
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
                              value: dropdownvalue1,
                              menuMaxHeight: 300,
                              onChanged: (value) {},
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

                        /* Container(
                            margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                            height: 60,
                            width: double.infinity,
                            decoration: BoxDecoration(
                                color: MyColors.whiteColorCode,
                                border: Border.all(
                                    color:
                                    MyColors.textBoxBorderColorCode,
                                    width: 2)),
                            child: ListTile(
                              leading: Text(

                                osvfvendorelist == ""
                                    ? "-Select-"
                                    : osvfvendorelist,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400),
                              ),
                              trailing:

                              isvendoresf
                                  ? IconButton(
                                icon: Icon(

                                  Icons.keyboard_arrow_up,
                                ),
                                onPressed: () {
                                  isvendoresf = false;
                                  setState(() {});
                                },
                              )
                                  : IconButton(
                                icon:
                                Icon(Icons.keyboard_arrow_down),
                                onPressed: () {
                                  isvendoresf = true;
                                  setState(() {});
                                },
                              ),
                            )),
                        isvendoresf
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
                            itemCount: vendorList!.length,
                            itemBuilder:
                                (BuildContext context, int index) {
                                  vendorList![index];
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: GestureDetector(
                                  child: Text(
                                    vendorList![index].vendorName.toString(),
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight:
                                        FontWeight.w400),
                                  ),
                                  onTap: () {
                                    // //print(article.vehicleRegNo);
                                    setState(() {
                                      isvendoresf = false;
                                      osvfvendorelist =
                                          vendorList![index].vendorName
                                              .toString();
                                      vendoreSr=
                                      vendorList[index].vendorId;
                                      // brancfSr = branchId[index].toString();
                                      //print(" vendoreSr "+vendoreSr.toString());
                                      //print("branchosvfvehnolisttiletext"+osvfvendorelist);
                                      getBranchList(vendorList[index].vendorId);
                                    });
                                  },
                                ),
                              );
                            },
                          ),
                        )
                            : SizedBox(),*/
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
                        /*Container(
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
                                onChanged: (value) {},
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
                                      osvfdata!.clear();
                                      //print("vendoreSr"+vendoreSr.toString());
                                      //print("brancfSr"+brancfSr.toString());
                                      vwdvehiclenolisttiletext="-Select-";
                                      isfilter
                                          ? _mainBloc.add(VehiclewiseDrivercode(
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
                                         // vwdvehicleno);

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
                                    "From Date",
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
                                            //print("pickedDate----"+pickedDate.toString());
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
                                    // ignore: prefer_const_constructors
                                    /* Expanded(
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
                                    ),*/
                                  ],
                                ),
                                const Padding(
                                  padding: EdgeInsets.only(
                                      top: 2.0, bottom: 10),
                                  child: Text(
                                    "To Date",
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
                                           //     "toDate is Set-----------");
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
                                    /* Expanded(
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
                                    ),*/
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
                                  // List<String>? files = result?.files
                                  //     .map((file) => file.path)
                                  //     .cast<String>()
                                  //     .toList();
                                  // //print("File path------${files}");
                                  //    List<String>? files = [
                                  //   "/data/user/0/com.vts.gps/cache/file_picker/DTwisereport.pdf"
                                  // ];
                                  // //print("File path------${files}");
                                  if(fromDateController==toDateController){
                                    //print(" same date====");
                                    filtersearchexport=true;
                                    filterexport=true;
                                    searchexport=true;
                                    dataexport=true;

                                    if(applyclicked==true&&isSearch==true&&filtersearchexport==true){
                                      _mainBloc.add(VehicleWiseFilterSearchEvents(
                                        token: token,
                                        vendorId: vendoreSr,
                                        branchid: brancfSr,
                                        araino: arainonari,
                                        fromdate: fromDateController,
                                        toDate: toDateController,
                                        searchtext: searchClass.searchStr,
                                        vehiclelist: vwdvehicleno,
                                        pagenumber: 1,
                                        pagesize: 50000,
                                      ));

                                    }else if(applyclicked==true&&filterexport==true){
                                      _mainBloc.add(
                                          VehicleWiseFilterEvents(
                                              token: token,
                                              vendorId: vendoreSr,
                                              branchid: brancfSr,
                                              araino: arainonari,
                                              fromdate:
                                              fromDateController,
                                              toDate: toDateController,
                                              vehiclelist:
                                              vwdvehicleno == null
                                                  ? "ALL"
                                                  : vwdvehicleno,
                                              pagenumber: 1,
                                              pagesize: 50000));
                                    }else
                                    if(isSearch==true&&searchexport==true){
                                      _mainBloc.add(VehicleWiseSearchEvents(
                                        token: token,
                                        vendorId: vendorid,
                                        branchid: branchid,
                                        araino: arainonari,
                                        fromdate: actualDate,
                                        toDate: actualDate,
                                        searchtxt: searchClass.searchStr,
                                        pagenumber: 1,
                                        pagesize: 50000,));
                                    }else{
                                      _mainBloc.add(VehicleWiseTravelEvents(
                                          token: token,
                                          vendorId: vendorid,
                                          branchid: branchid,
                                          araino: arainonari,
                                          fromdate: actualDate,
                                          toDate: actualDate,
                                          imeno: imeno,
                                          pagenumber: 1,
                                          pagesize: 50000));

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
                          pdfdatalist.addAll(vehicledata!);
                          pdffilterlist.clear();
                          pdffilterlist.addAll(filterdata!);
                          pdfsearchlist.clear();
                          pdfsearchlist.addAll(searchdata!);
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
                    (applyclicked && isSearch )
                        ? BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            filtersearchdata!.isEmpty
                                ? ""
                                : filtersearchvalue.toString() +
                                " Filter search Records found",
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
                            filterdata!.isEmpty
                                ? ""
                                : filtervalue.toString() +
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
                            searchdata!.isEmpty
                                ? ""
                                : searchvalue.toString() +
                                " Search Records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        })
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
                        ? filtersearchdata!.isEmpty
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
                                  itemCount: filtersearchdata!.length,
                                  itemBuilder: (context, index) {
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
                                                                    article.speed!,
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
                                                                      "DistanceTravel",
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
                                                    ]),
                                              ),
                                            )));
                                  });
                            }))
                        :
                    applyclicked
                        ? filterdata!.isEmpty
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
                                  itemCount: filterdata!.length,
                                  itemBuilder: (context, index) {
                                    var article =
                                    filterdata![index];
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
                                                                    article.speed!,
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
                                                            /*  Expanded(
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
                                                    ]),
                                              ),
                                            )));
                                  });
                            }))
                        : isSearch
                        ? searchdata!.isEmpty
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
                                  searchdata!.length,
                                  itemBuilder:
                                      (context, index) {
                                    var article =
                                    searchdata![index];
                                    var sr = index + 1;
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
                                            padding: EdgeInsets
                                                .only(
                                                top: 15,
                                                left: 14,
                                                right: 14,
                                                bottom:
                                                15),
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
                                                    bottom:
                                                    20),
                                                child: Column(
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
                                                                    article.transDate!,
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
                                                        padding: const EdgeInsets.only(
                                                            top: 15.0,
                                                            bottom: 15),
                                                        child:
                                                        Row(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment.spaceAround,
                                                          children: [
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
                                                                    article.longitude!,
                                                                    style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),*/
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
                                                    ]),
                                              ),
                                            )));
                                  });
                            }))
                        : Padding(
                        padding: const EdgeInsets.only(top: 20.0),
                        child: BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller: vehicleRecordController,
                                  itemCount: vehicledata!.length,
                                  itemBuilder: (context, index) {
                                    var article = vehicledata![index];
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
                                                                      "Distance Travel",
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
                                                    ]),
                                              ),
                                            )));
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
          VehicleWiseFilterEvents(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              araino: arainonari,
              fromdate:
              fromDateController,
              toDate: toDateController,
              vehiclelist:
              vwdvehicleno == null
                  ? "ALL"
                  : vwdvehicleno,
              pagenumber: filpageNumber,
              pagesize: 200));
      setState(() {
        isfilter = false;
        applyclicked = true;
      });
    }

  }
  String convertDataToCsv(
      List<DatewiseTravelHistoryData> data,
      List<FDatewiseTravelHistoryData> filterdata,
      bool applyclicked,
      List<SDatewiseTravelHistoryData> searchdata,
      List<FSDatewiseTravelHistoryData>filtersearchdata,
      bool issearch) {
    List<List<dynamic>> rows = [];
    // Add headers
    applyclicked&&issearch
        ? rows.add(["Vehicle wise Distance Filter Search "])
        :applyclicked
        ? rows.add(["Vehicle wise Distance Filter "])
        : issearch
        ? rows.add(["Vehicle  wise Distance Search"])
        : rows.add(["Vehicle wise Distance Data"]);
    rows.add([
      "Date :- ${fromDateController != null ? fromDateController : actualDate} - ${toDateController != null ? toDateController : actualDate}"
    ]);
    rows.add([
      'VehicleRegNo',
      'IMEINo',
      'Trans date',
      'Trans Time',
      'Speed',
      'Distance Travel',
      'Latitude',
      'Longitude',
      'Adress'
    ]);

    // Add data rows
    if (applyclicked && issearch) {
      for (var item in filtersearchdata) {
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.toString());
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime,
          item.speed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address
        ]);
      }
    }
    else
    if (applyclicked) {
      for (var item in filterdata) {
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.toString());
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime,
          item.speed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address
        ]);
      }
    } else if (issearch) {
      for (var item in searchdata) {
        // //print("This is filter lenght");
        //print("Search data" + searchdata.toString());
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime,
          item.speed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address
        ]);
      }
    } else {
      for (var item in data) {
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.toString());
        rows.add([
          item.vehicleRegNo,
          item.imeino,
          item.transDate,
          item.transTime,
          item.speed,
          item.distancetravel,
          item.latitude,
          item.longitude,
          item.address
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
        ? '${directory.path}/filtersearch_vehicledistance.csv'
        :issearch
        ? '${directory.path}/search_vehicledistance.csv'
        : applyclicked
        ? '${directory.path}/Filter_vehicledistance.csv'
        : '${directory.path}/vehicledistance.csv';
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
      List<DatewiseTravelHistoryData> data,
      List<FDatewiseTravelHistoryData> filterdata,
      bool applyclicked,
      List<SDatewiseTravelHistoryData> searchdata,
      List<FSDatewiseTravelHistoryData>filtersearchdata,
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
        isSearch = false;
      });
      return;
    } else {
      if (text.isNotEmpty || text.length > 0) {
        setState(() {
          isSearch = true;
          searchClass.searchStr = text;
          searchdata!.clear();
          filtersearchdata!.clear();
          searchpagenumber=1;
          filtersearchpagenumber=1;
        });
        (applyclicked && isSearch)
            ? _mainBloc.add(VehicleWiseFilterSearchEvents(
          token: token,
          vendorId: vendorid,
          branchid: branchid,
          araino: arainonari,
          fromdate: fromDateController,
          toDate: toDateController,
          searchtext: searchClass.searchStr,
          vehiclelist: vwdvehicleno,
          pagenumber: 1,
          pagesize: 200,
        ))
            : isSearch
            ? _mainBloc.add(VehicleWiseSearchEvents(
          token: token,
          vendorId: vendorid,
          branchid: branchid,
          araino: arainonari,
          fromdate: actualDate,
          toDate: actualDate,
          searchtxt: searchClass.searchStr,
          pagenumber: 1,
          pagesize: 200,
        ))
            : Text("Error");
      }
    }
  }
}

class PdfInvoiceApi {
  static Future<File> generate(
      List<DatewiseTravelHistoryData> pdflist,
      List<FDatewiseTravelHistoryData> pdffilter,
      bool applyclicked,
      List<SDatewiseTravelHistoryData> pdfsearch,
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
              child: pw.Text("VEHICLE DISTANCE TRAVEL",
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
                var article = pdflist[index];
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
                            width: 50,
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
                            width: 50,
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
                            width: 50,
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
            ? 'vehicledistFilterReport.pdf'
            : issearch
            ? 'vehicledistSearchReport.pdf'
            : 'vehicledistreport.pdf',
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
