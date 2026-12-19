import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/screen/HttpClientManager.dart';
import 'package:flutter_vts/screen/home/home_screen.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:http/http.dart' as http;
import 'package:file_picker/src/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/Driver_Master/driver_master.dart';
import '../../model/Driver_Master/driver_master_drivercode.dart';
import '../../model/Driver_Master/drivermasterfiltersearch.dart';
import '../../model/Driver_Master/search_driver_master_report_response.dart';
import '../../model/alert/all_alert_master_response.dart';
import 'package:flutter_vts/model/report/search_overspeed_response.dart';
import '../../model/Driver_Master/driver_master_filter.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/over_speed_report_response.dart';
import '../../model/searchString.dart';
import '../../util/constant.dart';
import '../../util/search_bar_field.dart';
import 'package:csv/csv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DriverMasterReportScreen extends StatefulWidget {
  const DriverMasterReportScreen({Key? key}) : super(key: key);

  @override
  _DriverMasterReportScreenState createState() =>
      _DriverMasterReportScreenState();
}

class _DriverMasterReportScreenState extends State<DriverMasterReportScreen> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  late bool isSearch = false;
  late bool filtersearch = false;
  int value = 0;
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  int pageNumber = 1;
  int getallpagenumber=1;
  int pageSize = 200;
  int pagesize = 10;
  var foo=0;
  var osvfvendorelist;
  bool isvendoresf=false;
  var vendoreSr;
  bool isInsideOneCompany=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  late String userType1 = "";
  bool isBranchListOneItem=false;
  late String srNo = "";
  late String vehicleRegNo = "";
  late String imeino = "", branchName = "", userType = "";
 // late SharedPreferences sharedPreferences;
  final storage = FlutterSecureStorage();

  late String token = "";
  late int branchid = 1, vendorid = 1;
  List<DriverMasterData>? data = [];
  List<DriverMasterData>? Edata = [];
  List<DriverMasterData>? pdfdatalist = [];
  List<FilterData>? pdffilterlist = [];
  List<FindDriverMasterData>? pdfsearchlist = [];
  List<FindDriverMasterData>? searchData = [];
  List<FindDriverMasterData>? EsearchData = [];
  List<DriverFilSearchData>? filsearchData = [];
  List<DriverFilSearchData>? EfilsearchData = [];
  List<DriverFilSearchData>pdffiltersearch = [];
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  List<FilterData>? filterData = [];
  List<FilterData>? EfilterData = [];
  List<DMDCData>? dmdcData = [];
  bool isbranchsf=false;
  bool isdmdc = false;
  var dmdcvehno;
  late String branchnamee="";
  var dmdcvehnolisttiletext;
  int searchpagenumber = 1;
  int dmrpagenumber=1;
  int searchdmrpagenumber=1;
  int filterdmpagenumber=1;
  int searchfildmpagenumber=1;
  List<String>branchname=[];
  List<int>branchId=[];
  late int totalgeofenceCreateRecords = 0, deleteposition = 0;
  List<Datum>? allVehicleDetaildatalist = [];
  bool isDataAvailable = false;
  List<String> items = List.generate(15, (index) => 'Item ${index + 1}');
  List branchlist=[];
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
  String vendorname="";
  String branchdropdown = "";
  bool isfilter = false;
  bool applyclicked = false;
  bool alldataexport=false;
  bool searchexport=false;
  bool filterexport=false;
  bool filtersearchexport=false;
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

  String dropdownvalue3 = 'All';

  final HttpClient customClient = HttpClientManager().client;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getData();
    getdataDM();
   // getdata();
    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {
        setState(() {
          if(foo==1){
            _mainBloc
                .add(DriverMasterFilterEvent(
              token: token,
              vendorId: vendoreSr,
              branchid: brancfSr,
              drivercode: dmdcvehno,
              pagenumber: filterdmpagenumber,
              pagesize: pageSize,
            ));
          }else
          if(foo==2){
            _mainBloc.add(DriverMasterFilterSearchEvent(
              token: token,
              vendorid: vendoreSr,
              branchid: brancfSr,
              drivercode: dmdcvehno,
              searchText: searchClass.searchStr,
              pagenumber: searchfildmpagenumber,
              pagesize: pageSize,
            ));
          }else
          if(foo==3){
            _mainBloc.add(SearchDriverMasterReportEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              searchText: searchClass.searchStr,
              pagenumber: searchdmrpagenumber,
              pagesize: pageSize,
            ));
          }else
          if(foo==4){
            _mainBloc.add(DriverMasterEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              pageNumber: getallpagenumber,
              pageSize: pageSize,
            ));
          }

          else {

            //getallbranch();
            // getfilter();
          }
        });
      }
    });
    _mainBloc = BlocProvider.of(context);
  }

  getdataDM() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");

    if (token != "" || vendorid != 0 || branchid != 0) {
      //print(token);
      getallbranch();
      // getfilter();
      // getTravelSummaryFilter();
      setState(() {
        osvfbranchlist="Select";
        dmdcvehnolisttiletext = "Select";

      });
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
    vendorName = sharedPreferences.getString("VendorName")!;
    branchnamee = sharedPreferences.getString("BranchName")!;
    superUser = sharedPreferences.getString("superUser")!;*/
    //print("superUser----"+superUser.toString());
    //print("vendore name.."+vendorname);
    vendoritems.clear();
    vendoritems.add(vendorname);
    branchitems.clear();
    branchitems.addAll(branchname);
    vendoreSr=vendorid;
    brancfSr=branchid;
    dmdcvehno="ALL";

    // getallbranch();
    //print("vendoreitems"+vendoritems.length.toString());
    getCompanylist();

    getBranchlist();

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




    var resBody = json.decode(responseBody);

    //print(responseBody);
    if (response.statusCode == 404) {
      setState(() {
        _isLoading = false;
      });
     /* //print("Succeed value : ${resBody["succeeded"].toString()}");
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
  Future<String> getBranchlist() async {
    try {
      setState(() {
        //  _isLoading = true;
      });
      String url1 = "https://vtsgpsapiv2.m-techinnovations.com/api/Branch?VendorId=${vendorid}&PageNumber=${pageNumber}&PageSize=${pagesize}";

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
    _mainBloc.add(DriverMasterEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        pageSize: pageSize,
        pageNumber: pageNumber));
  }

  // getfilter() {
  //   _mainBloc.add(DriverMasterFilterEvent(
  //     token: token,
  //     vendorId: vendorid,
  //     branchid: branchid,
  //     drivercode: "ALL",
  //     pagenumber: pageNumber,
  //     pagesize: pageSize,
  //   ));
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer() /*.getMenuDrawer(context)*/,
      appBar: AppBar(
        title: !isfilter ? Text("DRIVER MASTER REPORT") : Text("Filter "),
        actions: [
          GestureDetector(
            onTap: () {
              setState(() {
                isfilter = true;
                isSearch = false;
                //dmdcvehno = "";
                dmdcvehnolisttiletext = "ALL";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;
                isfilter
                    ? _mainBloc.add(DriverMasterDriverCodeEvent(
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
            // Driver Code -----------------
            if (state is DriverMasterDriverCodeLoadingState) {
              setState(() {
                _isLoading=true;
              });
              //print("Entering in Driver Code FILTER loading state");
            } else if (state is DriverMasterDriverCodeLoadedState) {
              //print("Driver master Driver Code FILTER data loaded");

              if(state.dmfdriverCoderesponse.data!=null){
                setState(() {
                  _isLoading=false;
                });
                dmdcData!.clear();
                dmdcData!.addAll(state.dmfdriverCoderesponse.data!);
              }

              if(state.dmfdriverCoderesponse.succeeded==false){
                setState(() {
                  _isLoading=false;
                });
                //dmdcvehnolisttiletext = "-select-";
                Fluttertoast.showToast(msg: "Driver Not Found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              }
            } else if (state is DriverMasterDriverCodeErorrState) {
              //print("Driver master Driver Code Error");
              setState(() {
                _isLoading=false;
              });
            }
            // Filter--------------
            if (state is DriverMasterFilterLoadingState) {
              //print("Entering in FILTER loading state");
              setState(() {
                _isLoading = true;
              });
            } else if (state is DriverMasterFilterLoadedState) {
              //print("Driver master FILTER data loaded");
              if (state.driverMasterFilter.data != null) {
                if(applyclicked==true&&filterexport==true){
                  setState(() {
                    _isLoading = false;
                    //print("if........");
                    // filtersearchdata!.clear();
                    EfilterData!.clear();
                    EfilterData!.addAll(state.driverMasterFilter.data!);

                    shareDeviceData(
                        data!,
                        EfilterData!,
                        applyclicked,
                        searchData!,
                        filsearchData!,
                        isSearch);
                    Navigator.of(context).popUntil(
                            (route) => route.isCurrent);
                    filterexport=false;
                    searchexport=false;
                    filtersearchexport=false;
                    alldataexport=false;
                    setState(() {
                      _isLoading=false;
                    });

                  });

                }
                else{
                  setState(() {
                    _isLoading = false;
                    // filterData!.clear();
                    value = state.driverMasterFilter.totalRecords!;
                    filterData!.addAll(state.driverMasterFilter.data!);
                    foo=1;
                    filterdmpagenumber++;
                  });
                }




              }
              if(state.driverMasterFilter.message!=null ){
                //print("else if block..");
                Fluttertoast.showToast(
                  msg: state.driverMasterFilter.message.toString(),
                  toastLength: Toast.LENGTH_LONG,
                  timeInSecForIosWeb: 1,
                );
                setState(() {
                  _isLoading = false;

                });

              }

              else {
                _isLoading = false;
              }
            } else if (state is DriverMasterFilterErorrState) {
              setState(() {
                _isLoading = false;
              });
            }
            if (state is DriverMasterLoadingState) {
              setState(() {
                _isLoading = true;
              });
              //print("Entering in loading state");
            } else if (state is DriverMasterLoadedState) {
              //print("Driver master data loaded");
              if (state.drivermasterreportresponse.data != null) {
                if(alldataexport==true){
                  setState(() {
                    _isLoading = false;
                    //print("if........");
                    // filtersearchdata!.clear();
                    Edata!.clear();
                    Edata!.addAll(state.drivermasterreportresponse.data!);

                    shareDeviceData(
                        Edata!,
                        filterData!,
                        applyclicked,
                        searchData!,
                        filsearchData!,
                        isSearch);
                    Navigator.of(context).popUntil(
                            (route) => route.isCurrent);
                    filterexport=false;
                    searchexport=false;
                    filtersearchexport=false;
                    alldataexport=false;
                    setState(() {
                      _isLoading=false;
                    });

                  });

                }else{
                  setState(() {
                    //pageNumber++;
                    _isLoading = false;
                    value = state.drivermasterreportresponse.totalRecords!;
                    data!.addAll(state.drivermasterreportresponse.data!);
                    //print("else if serac block1..");
                    foo=4;
                    getallpagenumber++;
                  });
                }


              }


              if(state.drivermasterreportresponse.message!=null ){
                //print("else if serac block2..");
                Fluttertoast.showToast(
                  msg: state.drivermasterreportresponse.message.toString(),
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,

                );
                //print("filter search message"+state.drivermasterreportresponse.message.toString());
                setState(() {
                  _isLoading = false;

                });

              }


            } else if (state is DriverMasterErrorState) {
              setState(() {
                _isLoading = false;

              });
            }
            if (state is SearchDriverMasterReportLoadingState) {
              //print("Entering in Search loading state");
              setState(() {
                _isLoading = true;
              });
            } else if (state is SearchDriverMasterReportLoadedState) {
              //print("Entering in search Loaded state");
              if (state.searchResponse.data != null ) {
                if(isSearch==true&&searchexport==true){
                  setState(() {
                    _isLoading = false;
                    //print("if........");
                    // filtersearchdata!.clear();
                    EsearchData!.clear();
                    EsearchData!.addAll(state.searchResponse.data!);
                    shareDeviceData(
                        data!,
                        filterData!,
                        applyclicked,
                        EsearchData!,
                        filsearchData!,
                        isSearch);
                    Navigator.of(context).popUntil(
                            (route) => route.isCurrent);
                    filterexport=false;
                    searchexport=false;
                    filtersearchexport=false;
                    alldataexport=false;
                    setState(() {
                      _isLoading=false;
                    });
                  });

                }
                else{
                  setState(() {
                    //  searchData!.clear();
                    _isLoading = false;
                    searchData!.addAll(state.searchResponse.data!);
                    foo=3;
                    searchdmrpagenumber++;
                  });
                }




              }

              if(state.searchResponse.succeeded==false){
                setState(() {
                  _isLoading = false;

                });
                //print("else if serac block2..");
                Fluttertoast.showToast(
                  msg: state.searchResponse.message.toString(),
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );


              }
            } else if (state is SearchDriverMasterReportErrorState) {
              //print("Entering in search error state");
              setState(() {
                _isLoading = false;
              });
            }
            // filter search
            if (state is DriverMasterFilterSearchLoadingState) {
              //print("Entering in Search loading state");
              setState(() {
                _isLoading = true;
              });
            } else if (state is DriverMasterFilterSearchLoadedState) {
              //print("Entering in search Loaded state");
              if(state.searchResponse.data != null) {
                if(applyclicked==true&&isSearch==true&&filtersearchexport==true){
                  setState(() {
                    _isLoading = false;
                    //print("if........");
                    // filtersearchdata!.clear();
                    EfilsearchData!.clear();
                    EfilsearchData!.addAll(state.searchResponse.data!);

                    shareDeviceData(
                        data!,
                        filterData!,
                        applyclicked,
                        searchData!,
                        EfilsearchData!,
                        isSearch);
                    Navigator.of(context).popUntil(
                            (route) => route.isCurrent);
                    filterexport=false;
                    searchexport=false;
                    filtersearchexport=false;
                    alldataexport=false;
                    setState(() {
                      _isLoading=false;
                    });
                  });

                }
                else{
                  setState(() {
                    // filsearchData!.clear();
                    _isLoading = false;
                    filsearchData!.addAll(state.searchResponse.data!);
                    foo = 2;
                    searchfildmpagenumber++;


                  });
                }

              }
              if(state.searchResponse.data == null ||state.searchResponse.data=="Records not found for given input..." ){
                //print("else if block2..");
                Fluttertoast.showToast(
                  msg: state.searchResponse.message.toString(),
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
                // searchfildmpagenumber=1;
                //print("filtermsg.." + state.searchResponse.message.toString());
                setState(() {
                  _isLoading = false;

                });
              }
            }

            else if (state is DriverMasterFilterSearchErrorState) {
              //print("Entering in search error state");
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

                                    if( isInsideOneCompany==false){
                                      osvfbranchlist="-Select-";
                                      osvfvendorelist="-Select-";
                                      dmdcvehnolisttiletext = "-select-";
                                      getData();
                                      getdataDM();

                                    }else{
                                      dmdcvehnolisttiletext = "-select-";
                                      dmdcvehno = "";
                                      osvfbranchlist=branchnamee;
                                      osvfvendorelist=vendorName;
                                    }
                                  /*  osvfbranchlist="Select";
                                    dmdcvehnolisttiletext = "Select";*/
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
                                      if(dmdcvehnolisttiletext == "-select-")
                                      {
                                        Fluttertoast.showToast(
                                          msg: "Please select driver name..!",
                                          toastLength: Toast.LENGTH_SHORT,
                                          timeInSecForIosWeb: 1,
                                        );
                                      }else
                                      if (dmdcvehno != "") {
                                        _mainBloc
                                            .add(DriverMasterFilterEvent(
                                          token: token,
                                          vendorId: vendoreSr,
                                          branchid: brancfSr,
                                          drivercode: dmdcvehno,
                                          pagenumber: 1,
                                          pagesize: 200,
                                        ));
                                        setState(() {
                                          isfilter = false;
                                          applyclicked = true;
                                          searchController.text = "";
                                        });
                                      }
                                      else
                                      {
                                        Fluttertoast.showToast(
                                          msg: "Enter driver name..!",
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
                                          //  vwdvehiclenolisttiletext="-Select-";
                                          // osvfdata!.clear();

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
                          //                     style: TextStyle(
                          //                         fontSize: 18))),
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
                                  osvfbranchlist
                                      ?? "-Select-"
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
                                      ?? "-Select-",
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
                                        dmdcData!.clear();
                                        //print("vendoreSr"+vendoreSr.toString());
                                        //print("brancfSr"+brancfSr.toString());
                                        dmdcvehnolisttiletext="-select-";
                                        isfilter
                                            ? _mainBloc.add(DriverMasterDriverCodeEvent(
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
                                      "Driver Name",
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
                                  dmdcvehnolisttiletext == ""
                                      ? "-select-"
                                      : dmdcvehnolisttiletext,
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400),
                                ),
                                trailing: isdmdc
                                    ? IconButton(
                                  icon: Icon(
                                    Icons.keyboard_arrow_up,
                                  ),
                                  onPressed: () {
                                    isdmdc = false;
                                    setState(() {});
                                  },
                                )
                                    : IconButton(
                                  icon: Icon(
                                      Icons.keyboard_arrow_down),
                                  onPressed: () {
                                    if(osvfbranchlist=="-Select-"){

                                      Fluttertoast.showToast(msg: "Please select Vendore name and Branch name",
                                          toastLength: Toast.LENGTH_SHORT,
                                          timeInSecForIosWeb: 1
                                      );
                                    }else if(dmdcData!.isEmpty){
                                      isdmdc = false;
                                      Fluttertoast.showToast(msg: "Driver not found",
                                          toastLength: Toast.LENGTH_SHORT,
                                          timeInSecForIosWeb: 1);
                                      // osvfbranchlist="-Select-";
                                      // osvfvendorelist="-Select-";
                                    }else{
                                      isdmdc = true;
                                    }

                                    setState(() {});
                                  },
                                ),
                              )),
                          isdmdc
                              ? Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                    blurRadius: 5.0,
                                    spreadRadius: 1),
                              ],
                              color: Colors.white,
                            ),
                            height: 200,
                            width: double.infinity,
                            child: ListView.builder(
                              itemCount: dmdcData!.length,
                              itemBuilder: (BuildContext context,
                                  int index) {
                                var article = dmdcData![index];

                                return Padding(
                                  padding:
                                  const EdgeInsets.all(8.0),
                                  child: GestureDetector(
                                    child: Text(
                                      article.driverName!,
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight:
                                          FontWeight.w400),
                                    ),
                                    onTap: () {
                                      //print(article.driverCode);
                                      setState(() {
                                        isdmdc = false;
                                        dmdcvehno = article
                                            .driverCode
                                            .toString();
                                        //print(
                                            //"This is vehicleregno - " +
                                           //     dmdcvehno);
                                        dmdcvehnolisttiletext =
                                            article.driverName
                                                .toString();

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
                                  // final result = await FilePicker.platform
                                  //     .pickFiles(
                                  //         type: FileType.custom,
                                  //         allowedExtensions: ['pdf']);
                                  // final result = await FilePicker.platform
                                  //     .pickFiles(
                                  //         type: FileType.custom,
                                  //         allowedExtensions: ['pdf']);
                                  // FilePicker.platform.pickFiles(allowMultiple: false,allowedExtensions:FileType.custom(),);



                                  try {
                                    alldataexport=true;
                                    searchexport=true;
                                    filterexport=true;
                                    filtersearchexport=true;
                                    if(applyclicked==true&&filtersearchexport==true&& isSearch==true){

                                      _mainBloc.add(DriverMasterFilterSearchEvent(
                                        token: token,
                                        vendorid: vendoreSr,
                                        branchid: brancfSr,
                                        drivercode: dmdcvehno,
                                        searchText: searchClass.searchStr,
                                        pagenumber: 1,
                                        pagesize: 50000,
                                      ));
                                    }

                                    else
                                    if(applyclicked==true&&filterexport==true){
                                      _mainBloc
                                          .add(DriverMasterFilterEvent(
                                        token: token,
                                        vendorId: vendoreSr,
                                        branchid: brancfSr,
                                        drivercode: dmdcvehno,
                                        pagenumber: 1,
                                        pagesize: 50000,
                                      ));
                                    }else
                                    if(isSearch==true&&searchexport==true){
                                      _mainBloc.add(SearchDriverMasterReportEvent(
                                        token: token,
                                        vendorid: vendorid,
                                        branchid: branchid,
                                        searchText: searchClass.searchStr,
                                        pagenumber: 1,
                                        pagesize: 50000,
                                      ));
                                    }
                                    else{
                                      _mainBloc.add(DriverMasterEvent(
                                        token: token,
                                        vendorid: vendorid,
                                        branchid: branchid,
                                        pageNumber: 1,
                                        pageSize: 50000,
                                      ));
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
                                    /* shareDeviceData(
                                        data!,
                                        filterData!,
                                        applyclicked,
                                        searchData!,
                                        filsearchData!,
                                        isSearch);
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
                            pdfdatalist!.clear();
                            pdfdatalist!.addAll(data!);
                            pdffilterlist!.clear();
                            pdffilterlist!.addAll(filterData!);
                            pdfsearchlist!.clear();
                            pdfsearchlist!.addAll(searchData!);
                            pdffiltersearch.clear();
                            pdffiltersearch.addAll(filsearchData!);
                            setState(() {});
                            var status = await Permission.storage.status;
                            if (await Permission.storage
                                .request()
                                .isGranted) {
                              final pdfFile = await PdfInvoiceApi.generate(
                                  pdfdatalist!,
                                  pdffilterlist!,
                                  applyclicked,
                                  pdfsearchlist!,
                                  pdffiltersearch!,
                                  isSearch,
                              vendorname);
                              PdfApi.openFile(pdfFile);
                              // _downloadCsvFile(
                              //     pdfdatalist, "drivermasterdata.csv");
                              // //print("csv file downloaded");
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
                      BlocBuilder<MainBloc, MainState>(
                          builder: (context, state) {
                            return Text(
                              // "10 RECORDS",
                              applyclicked && isSearch
                                  ? filsearchData!.isEmpty
                                  ? ""
                                  : filsearchData!.length.toString() +
                                  " Records found"
                                  : applyclicked
                                  ? filterData!.isEmpty
                                  ? ""
                                  : filterData!.length.toString() +
                                  " Filter Records found"
                                  : !isSearch
                                  ? data!.length != 0
                                  ? "${data!.length} Records found"
                                  : "0 Records found"
                                  : searchData!.isEmpty
                                  ? ""
                                  : "${searchData!.length} Search Records found",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            );
                          }),
                      applyclicked && isSearch
                          ? filsearchData!.isEmpty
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
                          : BlocBuilder<MainBloc, MainState>(
                          builder: (context, state) {
                            return ListView.builder(
                                shrinkWrap: true,
                                controller:
                                vehicleRecordController,
                                itemCount: filsearchData!.length,
                                itemBuilder: (context, index) {
                                  var article =
                                  filsearchData![index];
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
                                                              "Driver Code",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .driverCode!,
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
                                                            "Driver Name",
                                                            style: TextStyle(
                                                                color: MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .driverName!,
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
                                                              "License No",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .licenceNo!,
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
                                                            "Mobile No",
                                                            style: TextStyle(
                                                                color: MyColors.textprofiledetailColorCode,
                                                                fontSize: 18),
                                                          ),
                                                          Text(
                                                            article
                                                                .mobileNo!,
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
                                                              "Date of join",
                                                              style: TextStyle(
                                                                  color:
                                                                  MyColors.textprofiledetailColorCode,
                                                                  fontSize: 18),
                                                            ),
                                                            Text(
                                                              article
                                                                  .doj!.toString().split("T").first,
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
                          : applyclicked
                          ? filterData!.isEmpty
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
                                itemCount: filterData!.length,
                                itemBuilder:
                                    (context, index) {
                                  var article =
                                  filterData![index];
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
                                                              "Driver Code",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.driverCode!,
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
                                                            "Driver Name",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.driverName!,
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
                                                              "License No",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.licenceNo!,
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
                                                            "Mobile No",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.mobileNo!,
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
                                                              "Date of join",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.doj!.toString().split("T").first,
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
                          })
                          : !isSearch
                          ? Padding(
                          padding:
                          const EdgeInsets.only(top: 20.0),
                          child:
                          BlocBuilder<MainBloc, MainState>(
                              builder: (context, state) {
                                return ListView.builder(
                                    shrinkWrap: true,
                                    controller:
                                    vehicleRecordController,
                                    itemCount: data!.length,
                                    itemBuilder: (context, index) {
                                      var article = data![index];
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
                                                                  "Driver Code",
                                                                  style: TextStyle(
                                                                      color: MyColors.textprofiledetailColorCode,
                                                                      fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article
                                                                      .driverCode!,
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
                                                                "Driver Name",
                                                                style:
                                                                TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.driverName!,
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
                                                                  "License No",
                                                                  style: TextStyle(
                                                                      color: MyColors.textprofiledetailColorCode,
                                                                      fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article
                                                                      .licenceNo!,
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
                                                                "Mobile No",
                                                                style:
                                                                TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.mobileNo!,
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
                                                                  "Date of join",
                                                                  style: TextStyle(
                                                                      color: MyColors.textprofiledetailColorCode,
                                                                      fontSize: 18),
                                                                ),
                                                                Text(
                                                                  article
                                                                      .doj!.toString().split("T").first,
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
                          : searchData!.isEmpty
                          ? Center(
                          child: Text(
                            "",
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w500),
                          ))

                          : Padding(
                          padding: const EdgeInsets.only(top: 20.0),
                          child: BlocBuilder<MainBloc, MainState>(builder: (context, state) {
                            return ListView.builder(
                                shrinkWrap: true,
                                controller:
                                vehicleRecordController,
                                itemCount:
                                searchData!.length,
                                itemBuilder:
                                    (context, index) {
                                  var article =
                                  searchData![
                                  index];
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
                                                              "Driver Code",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.driverCode!,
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
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "Driver Name",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.driverName!,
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
                                                              "License No",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.licenceNo!,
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
                                                      child: Column(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            "Mobile No",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.mobileNo!,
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
                                                              "Date of join",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.doj!.toString().split("00:").first,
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
                      // : applyclicked == true && isSearch == true
                      //     ? searchData!.isEmpty
                      //         ? Center(
                      //             child: Text(
                      //             "No data found",
                      //             style: TextStyle(
                      //                 fontSize: 24,
                      //                 fontWeight:
                      //                     FontWeight.w500),
                      //           ))
                      //         : _isLoading
                      //             ? Center(child: Text("Wait data is Loading.."))
                      //             : Padding(
                      //                 padding: const EdgeInsets.only(top: 20.0),
                      //                 child: BlocBuilder<MainBloc, MainState>(builder: (context, state) {
                      //                   return ListView.builder(
                      //                       shrinkWrap: true,
                      //                       controller:
                      //                           vehicleRecordController,
                      //                       itemCount:
                      //                           searchData!
                      //                               .length,
                      //                       itemBuilder:
                      //                           (context,
                      //                               index) {
                      //                         var article =
                      //                             searchData![
                      //                                 index];
                      //                         return Card(
                      //                           margin: EdgeInsets
                      //                               .only(
                      //                                   bottom:
                      //                                       15),
                      //                           shape:
                      //                               RoundedRectangleBorder(
                      //                             side: BorderSide(
                      //                                 width: 1,
                      //                                 color: MyColors
                      //                                     .textBoxBorderColorCode),
                      //                             borderRadius:
                      //                                 BorderRadius
                      //                                     .circular(
                      //                                         10.0),
                      //                           ),
                      //                           child:
                      //                               Container(
                      //                             padding: EdgeInsets.only(
                      //                                 top: 15,
                      //                                 left: 14,
                      //                                 right: 14,
                      //                                 bottom:
                      //                                     15),
                      //                             width: MediaQuery.of(
                      //                                     context)
                      //                                 .size
                      //                                 .width,
                      //                             decoration:
                      //                                 BoxDecoration(
                      //                               borderRadius:
                      //                                   BorderRadius.all(
                      //                                       Radius.circular(10)),
                      //                             ),
                      //                             child:
                      //                                 SingleChildScrollView(
                      //                               // controller: overSpeedScrollController,
                      //                               child:
                      //                                   Padding(
                      //                                 padding: const EdgeInsets
                      //                                         .only(
                      //                                     top:
                      //                                         20.0,
                      //                                     left:
                      //                                         15,
                      //                                     right:
                      //                                         15,
                      //                                     bottom:
                      //                                         20),
                      //                                 child:
                      //                                     Column(
                      //                                   crossAxisAlignment:
                      //                                       CrossAxisAlignment.start,
                      //                                   children: [
                      //                                     Padding(
                      //                                       padding:
                      //                                           const EdgeInsets.only(top: 15.0, bottom: 15),
                      //                                       child:
                      //                                           Row(
                      //                                         mainAxisAlignment: MainAxisAlignment.spaceAround,
                      //                                         children: [
                      //                                           Expanded(
                      //                                             child: Column(
                      //                                               mainAxisAlignment: MainAxisAlignment.start,
                      //                                               crossAxisAlignment: CrossAxisAlignment.start,
                      //                                               children: [
                      //                                                 Text(
                      //                                                   "Sr.No",
                      //                                                   style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                      //                                                 ),
                      //                                                 Text(
                      //                                                   article.srNo.toString(),
                      //                                                   style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                      //                                                 ),
                      //                                               ],
                      //                                             ),
                      //                                           ),
                      //                                           Expanded(
                      //                                               child: Column(
                      //                                             mainAxisAlignment: MainAxisAlignment.start,
                      //                                             crossAxisAlignment: CrossAxisAlignment.start,
                      //                                             children: [
                      //                                               Text(
                      //                                                 "Driver Code",
                      //                                                 style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                      //                                               ),
                      //                                               Text(
                      //                                                 article.driverCode!,
                      //                                                 textAlign: TextAlign.left,
                      //                                                 style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                      //                                               ),
                      //                                             ],
                      //                                           ))
                      //                                         ],
                      //                                       ),
                      //                                     ),
                      //                                     Padding(
                      //                                       padding:
                      //                                           const EdgeInsets.only(top: 15.0, bottom: 15),
                      //                                       child:
                      //                                           Row(
                      //                                         mainAxisAlignment: MainAxisAlignment.spaceAround,
                      //                                         children: [
                      //                                           Expanded(
                      //                                             child: Column(
                      //                                               mainAxisAlignment: MainAxisAlignment.start,
                      //                                               crossAxisAlignment: CrossAxisAlignment.start,
                      //                                               children: [
                      //                                                 Text(
                      //                                                   "Driver Name",
                      //                                                   style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                      //                                                 ),
                      //                                                 Text(
                      //                                                   article.driverName!,
                      //                                                   style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                      //                                                 ),
                      //                                               ],
                      //                                             ),
                      //                                           ),
                      //                                           Expanded(
                      //                                               child: Column(
                      //                                             mainAxisAlignment: MainAxisAlignment.start,
                      //                                             crossAxisAlignment: CrossAxisAlignment.start,
                      //                                             children: [
                      //                                               Text(
                      //                                                 "License No",
                      //                                                 style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                      //                                               ),
                      //                                               Text(
                      //                                                 article.licenceNo!,
                      //                                                 textAlign: TextAlign.left,
                      //                                                 style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                      //                                               ),
                      //                                             ],
                      //                                           ))
                      //                                         ],
                      //                                       ),
                      //                                     ),
                      //                                     Padding(
                      //                                       padding:
                      //                                           const EdgeInsets.only(top: 15.0, bottom: 15),
                      //                                       child:
                      //                                           Row(
                      //                                         mainAxisAlignment: MainAxisAlignment.spaceAround,
                      //                                         children: [
                      //                                           Expanded(
                      //                                             child: Column(
                      //                                               mainAxisAlignment: MainAxisAlignment.start,
                      //                                               crossAxisAlignment: CrossAxisAlignment.start,
                      //                                               children: [
                      //                                                 Text(
                      //                                                   "Mobile No",
                      //                                                   style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                      //                                                 ),
                      //                                                 Text(
                      //                                                   article.mobileNo!,
                      //                                                   style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                      //                                                 ),
                      //                                               ],
                      //                                             ),
                      //                                           ),
                      //                                           Expanded(
                      //                                               child: Column(
                      //                                             mainAxisAlignment: MainAxisAlignment.start,
                      //                                             crossAxisAlignment: CrossAxisAlignment.start,
                      //                                             children: [
                      //                                               Text(
                      //                                                 "Date of join",
                      //                                                 style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                      //                                               ),
                      //                                               Text(
                      //                                                 article.doj.toString(),
                      //                                                 textAlign: TextAlign.left,
                      //                                                 style: TextStyle(color: MyColors.text5ColorCode, fontSize: 18),
                      //                                               ),
                      //                                             ],
                      //                                           ))
                      //                                         ],
                      //                                       ),
                      //                                     ),
                      //                                   ],
                      //                                 ),
                      //                               ),
                      //                             ),
                      //                           ),
                      //                         );
                      //                       });
                      //                 }))
                      //     : Container()
                    ],
                  ),
                ),
              ]))),
    );
  }

  String convertDataToCsv(
      List<DriverMasterData> data,
      List<FilterData> filterdata,
      bool applyclicked,
      List<FindDriverMasterData> searchdata,
      List<DriverFilSearchData> filtersearchdata,
      bool issearch) {
    List<List<dynamic>> rows = [];
    // Add headers
    applyclicked && isSearch
        ? rows . add(["Driver Master Filter Search "])
        : applyclicked
        ? rows.add(["Driver Master Filter "])
        : isSearch
        ? rows.add(["Driver Master Search"])
        : rows.add(["Driver Master Data"]);
    rows.add([
      'SrNo',
      'DriverCode',
      'DriverName',
      'Licence No',
      'MobileNo',
      'Date-of-Joining'
    ]);

    if(applyclicked && isSearch){
      for (var fitem in filtersearchdata) {
        // //print("This is filter lenght");
        //  //print("Filter data" + filtersearchdata.toString());
        rows.add([
          fitem.srNo,
          fitem.driverCode,
          fitem.driverName,
          fitem.licenceNo,
          fitem.mobileNo,
          fitem.doj
        ]);
      }
    }else
      // Add data rows
    if (applyclicked) {
      for (var fitem in filterdata) {
        // //print("This is filter lenght");
        // //print("Filter data" + filterdata.toString());
        rows.add([
          fitem.srNo,
          fitem.driverCode,
          fitem.driverName,
          fitem.licenceNo,
          fitem.mobileNo,
          fitem.doj
        ]);
      }
    } else if (isSearch) {
      for (var item in searchdata) {
        // //print("This is filter lenght");
        //print("Search data" + searchdata.toString());
        rows.add([
          item.srNo,
          item.driverCode,
          item.driverName,
          item.licenceNo,
          item.mobileNo,
          item.doj
        ]);
      }
    } else {
      for (var item in data) {
        // //print("This is filter lenght");
        // //print("Filter data" + filterdata.toString());
        rows.add([
          item.srNo,
          item.driverCode,
          item.driverName,
          item.licenceNo,
          item.mobileNo,
          item.doj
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
    applyclicked && isSearch
        ? '${directory.path}/filtersearch_Drivermaster.csv'
        :isSearch
        ? '${directory.path}/search_Drivermaster.csv'
        : applyclicked
        ? '${directory.path}/Filter_Drivermaster.csv'
        : '${directory.path}/Driver_master.csv';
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
      List<DriverMasterData> data,
      List<FilterData> filterdata,
      bool applyclicked,
      List<FindDriverMasterData> searchdata,
      List<DriverFilSearchData> filtersearchdata,
      bool issearch) async {
    String csvData =
    convertDataToCsv(data, filterdata, applyclicked, searchdata,filtersearchdata, issearch);
    File csvFile = await saveCsvFile(csvData, applyclicked, issearch);
    //print("This is csv Filter data " + csvData);

    shareCsvFile(csvFile);
  }

  onSearchTextChanged(String text) async {
    if (text.isEmpty ) {
      //print("if block----");
      setState(() {
        isSearch = false;
      });
      return;
    } else {
      setState(() {
        isSearch = true;
        searchData!.clear();
        searchdmrpagenumber=1;
        searchfildmpagenumber=1;
        //print("searchdata"+searchData!.length.toString());
        filsearchData!.clear();
        if (applyclicked == true && isSearch == true) {
          filtersearch == true;
          filtersearch ? filterData!.clear() : null;
        }
        searchClass.searchStr = text;
      });
      (applyclicked && isSearch)
          ? _mainBloc.add(DriverMasterFilterSearchEvent(
        token: token,
        vendorid: vendoreSr,
        branchid: brancfSr,
        drivercode: dmdcvehno,
        searchText: searchClass.searchStr,
        pagenumber: 1,
        pagesize: 200,
      ))
          : isSearch
          ? _mainBloc.add(SearchDriverMasterReportEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        searchText: searchClass.searchStr,
        pagenumber: 1,
        pagesize: 200,
      ))
          : Text("Something went wrong");
    }
  }
}

class PdfInvoiceApi {
  static Future<File> generate(
      List<DriverMasterData> pdflist,
      List<FilterData> pdffilter,
      bool isfilter,
      List<FindDriverMasterData> pdfsearch,
      List<DriverFilSearchData>pdffiltersearch,
      bool issearch,
      vendorename) async {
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
                "Printed by : ${vendorename}",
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
              child: pw.Text("DRIVER MASTER REPORT",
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
                        width: 30,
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
                          "Driver Code",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Driver Name",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Licence No",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Mobile Number",
                          style: pw.TextStyle(
                              fontSize: 12.0, fontWeight: pw.FontWeight.bold),
                        ),
                      )),
                  pw.Padding(
                      padding: pw.EdgeInsets.only(
                          left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                      child: pw.SizedBox(
                        width: 50,
                        child: pw.Text(
                          "Date of join",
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
                var sr = index + 1;
                // var article =  pdffilter[index];
                //print("This is applyclicked---" + isfilter.toString());
                return pw.Table(
                    border:
                    pw.TableBorder.all(color: PdfColors.black, width: 0.8),
                    children: [
                      pw.TableRow(children: [
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 30,
                            child: pw.Text(
                                isfilter
                                    ? sr.toString()
                                    : issearch
                                    ? sr.toString()
                                    : sr.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),

                        // pw.SizedBox(
                        //   width: 3.0,
                        // ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                isfilter && issearch
                                    ?pdffiltersearch[index].driverCode.toString()
                                    : isfilter
                                    ? pdffilter[index].driverCode.toString()
                                    : issearch
                                    ? pdfsearch[index].driverCode.toString()
                                    : pdflist[index].driverCode.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        // pw.SizedBox(
                        //   width: 3.0,
                        // ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                isfilter && issearch
                                    ? pdffiltersearch[index].driverName.toString()
                                    : isfilter
                                    ? pdffilter[index].driverName.toString()
                                    : issearch
                                    ? pdfsearch[index].driverName.toString()
                                    : pdflist[index].driverName.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        // pw.SizedBox(
                        //   width: 3.0,
                        // ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                isfilter && issearch
                                    ? pdffiltersearch[index].licenceNo.toString()
                                    :isfilter
                                    ? pdffilter[index].licenceNo.toString()
                                    : issearch
                                    ? pdfsearch[index].licenceNo.toString()
                                    : pdflist[index].licenceNo.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        // pw.SizedBox(
                        //   width: 3.0,
                        // ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                isfilter && issearch
                                    ? pdffiltersearch[index].mobileNo.toString()
                                    : isfilter
                                    ? pdffilter[index].mobileNo.toString()
                                    : issearch
                                    ? pdfsearch[index].mobileNo.toString()
                                    : pdflist[index].mobileNo.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        // pw.SizedBox(
                        //   width: 3.0,
                        // ),
                        pw.Padding(
                          padding: pw.EdgeInsets.only(
                              left: 5.0, top: 8.0, bottom: 8.0, right: 5.0),
                          child: pw.SizedBox(
                            width: 50,
                            child: pw.Text(
                                isfilter && issearch
                                    ? pdffiltersearch[index].doj.toString()
                                    :isfilter
                                    ? pdffilter[index].doj.toString()
                                    : issearch
                                    ? pdfsearch[index].doj.toString()
                                    : pdflist[index].doj.toString(),
                                style: pw.TextStyle(fontSize: fontsize)),
                          ),
                        ),
                        // pw.SizedBox(
                        //   width: 3.0,
                        // ),
                      ])
                    ]);
              },
              itemCount:
              isfilter && issearch
                  ?pdffiltersearch.length
                  :isfilter
                  ? pdffilter.length
                  : issearch
                  ? pdfsearch.length
                  : pdflist.length)
          // ),
        ];
      },
    ));

    return PdfApi.saveDocument(
        name:
        isfilter && issearch
            ? 'DriverMasterFilterReport.pdf'
            :isfilter
            ? 'DriverMasterFilterReport.pdf'
            : issearch
            ? 'DriverMasterSearchReport.pdf'
            : 'DriverMasterReport.pdf',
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
