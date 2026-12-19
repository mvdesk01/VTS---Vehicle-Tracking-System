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
import '../../model/Driver_Master/drivermasterfiltersearch.dart';
import '../../model/alert/all_alert_master_response.dart';
import 'package:flutter_vts/model/report/search_overspeed_response.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import '../../model/driver_wise_vehicle_assign/driver_wise_drivercode.dart';
import '../../model/driver_wise_vehicle_assign/driver_wise_vehicle_assign.dart';
import '../../model/driver_wise_vehicle_assign/driver_wise_vehicle_filter.dart';
import '../../model/driver_wise_vehicle_assign/driverwisevafiltersearch.dart';
import '../../model/driver_wise_vehicle_assign/search_driver_vehicle_assign.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/search_driverwise_veh_rpt.dart';
import '../../model/report/vehicle_vsrno.dart';
import 'package:file_picker/src/file_picker.dart';
import 'package:csv/csv.dart';
import 'package:flutter_vts/util/search_bar_field.dart';
import '../../model/searchString.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../util/constant.dart';
import '../HttpClientManager.dart';
class DriverWiseVehicleAssignScreen extends StatefulWidget {
  const DriverWiseVehicleAssignScreen({Key? key}) : super(key: key);

  @override
  _DriverWiseVehicleAssignScreenState createState() =>
      _DriverWiseVehicleAssignScreenState();
}

class _DriverWiseVehicleAssignScreenState
    extends State<DriverWiseVehicleAssignScreen> {
  final controller = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vehicleRecordController = new ScrollController();
  ScrollController notificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  late bool isSearch = false;
  late bool isValue = false;
  late bool _isLoading = false;
  bool isfilter = false;
  late MainBloc _mainBloc;
  int pageNumber = 1;
  int pagesize=10;
  int pageSize = 200;
  int value = 0;
  late String srNo = "";
  late String vehicleRegNo = "";
  late String imeino = "", branchName = "", userType = "";
  //late SharedPreferences sharedPreferences;

  final storage = FlutterSecureStorage();

  late String token = "";
  late int branchid = 1, vendorid = 1;
  // List<OverSpeeddDetail>? data = [];
  // List<OverSpeeddDetail>? searchData = [];
  String branchdropdown = "";
  List branchlist=[];
  int totalVehicleRecords = 0;
  bool alldataexport=false;
  bool searchexport=false;
  bool filterexport=false;
  bool filtersearchexport=false;
  List<DriverWiseVehicle> pdfdatalist = [];
  List<DriverFilterData> pdffilterlist = [];
  List<Searchdetaildriverwise> pdfsearchlist = [];
  List<DriverWiseVehicle>? driverwisevehicledata = [];
  List<DriverWiseVehicle>? Edriverwisevehicledata = [];
  List<Searchdetaildriverwise>? searchdatalist = [];
  List<Searchdetaildriverwise>? Esearchdatalist = [];
  List<DriverwiseVAData>? filtersearchdata = [];
  List<DriverwiseVAData>? Efiltersearchdata = [];
  List<DriverFilterData>? filterdata = [];
  List<DriverFilterData>? Efilterdata = [];
  List<DriverWiseDriverCodeData>? driverwisedrivercode = [];
  bool isdwdc = false;
  var dwdcvehicleno;
  var dwdcvsrnolisttiletext;
  var vendoreSr;
  var osvfvendorelist;
  bool isvendoresf=false;
  bool isInsideOneCompany=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  late String userType1 = "";
  bool isBranchListOneItem=false;
  String vendorname="";
  List<String>branchname=[];
  List<int>branchId=[];
  var osvfbranchlist;
  bool isbranchsf=false;
  var brancfSr;
  var foo=0;
  late String branchnamee="";
  int datapagenumber=1;
  int searchpagenumber=1;
  int filterpagenumber=1;
  int filtersearchpagenumber=1;
  // late bool isSearch = false;
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  late int totalgeofenceCreateRecords = 0, deleteposition = 0;
  List<Datum>? allVehicleDetaildatalist = [];
  bool isDataAvailable = false;
  List<String> items = List.generate(15, (index) => 'Item ${index + 1}');
  bool applyclicked = false;
  late String userName = "";
  String superUser="";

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

  final HttpClient customClient = HttpClientManager().client;

  @override
  void initState() {
    super.initState();
    getdataDV();
    getdata();
    getData();
    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {
        setState(() {
          if(foo==1){
            _mainBloc.add(DriverWiseVehicleAssignEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              pagenumber: datapagenumber,
              pagesize: 200,
            ));
          }else
          if(foo==2){
            _mainBloc.add(SearchDriverwiseVehAssignDetailsEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              searchText: searchController.text,
              pageNumber: searchpagenumber,
              pageSize: 200,


            ));
          }else
          if(foo==3){
            _mainBloc.add(
                DriverVehicleFilterEvent(
                    token: token,
                    vendorId: vendoreSr,
                    branchid: brancfSr,
                    vsrno: dwdcvehicleno
                        .toString() ==
                        null
                        ? "ALL"
                        : dwdcvehicleno
                        .toString(),
                    pagenumber: filterpagenumber,
                    pagesize: 200));
          }else
          if(foo==4){
            _mainBloc.add(DriverwiseVAFilterSearchEvent(
              token: token,
              vendorid: vendoreSr,
              branchid: brancfSr,
              vsrno: dwdcvehicleno.toString() == null
                  ? "ALL"
                  : dwdcvehicleno.toString(),
              searchText: searchController.text,
              pageNumber: filtersearchpagenumber,
              pageSize: 200,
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

  getdataDV() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");
    if (token != "" || vendorid != 0 || branchid != 0) {
      //print(token);
      //  getallbranch();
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
    String? vendorNamee = await storage.read(key: 'VendorName');
    vendorname=vendorNamee!;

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
    }*/


    //print("vendore name.."+vendorname);
    vendoritems.clear();
    vendoritems.add(vendorname);
    branchitems.clear();
    branchitems.addAll(branchname);
    //getVehiclelist();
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
    _mainBloc.add(DriverWiseVehicleAssignEvent(
      token: token,
      vendorid: vendorid,
      branchid: branchid,
      pagenumber: pageNumber,
      pagesize: pageSize,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer(),
      appBar: AppBar(
        title: !isfilter
            ? Text("Driver Wise Vehicle Assign Master",
         // style: TextStyle(fontSize: 15),
        )
            : Text("Filter"),
        actions: [
          GestureDetector(
            onTap: () {
              setState(() {
                isfilter = true;
                isSearch = false;
                searchController.text = "";
                dwdcvehicleno = "ALL";
                dwdcvsrnolisttiletext = "ALL";
                osvfbranchlist="-Select-";
                osvfvendorelist="-Select-";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;

                isfilter
                    ? _mainBloc.add(DriverWiseDriverCodeEvent(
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

  getData() async {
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
*/


    String? vendorNamee = await storage.read(key: 'VendorName');
    vendorName=vendorNamee!;


    String? branchNamee = await storage.read(key: 'BranchName');
    branchName=branchNamee!;

    String? userTypee = await storage.read(key: 'UserType');
    userType1=userTypee!;

   /* if (sharedPreferences.getString("longitude") != null) {
      vendorName = sharedPreferences.getString("longitude")!;
    }
    if (sharedPreferences.getString("address") != null) {
      branchName = sharedPreferences.getString("address")!;
    }
    if (sharedPreferences.getString("transDate") != null) {
      userType = sharedPreferences.getString("transDate")!;
    }*/

   /* if (sharedPreferences.getString("UserType") != null) {
      userType1 = sharedPreferences.getString("UserType")!;
    }*/


    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;

    String? vendorNamee1 = await storage.read(key: 'VendorName');
    vendorName=vendorNamee1!;


    String? branchNamee1 = await storage.read(key: 'BranchName');
    branchnamee=branchNamee1!;
  //  superUser = sharedPreferences.getString("superUser")!;
    //print("superUser----"+superUser.toString());
  //  vendorName = sharedPreferences.getString("VendorName")!;
  //  branchnamee = sharedPreferences.getString("BranchName")!;
    vendoreSr=vendorid;
    brancfSr=branchid;
    dwdcvehicleno="ALL";
    //print("branchid ${branchid}   Vendor id   ${vendorid}");

    ////print(""+vendorid.toString()+" "+branchid.toString()+" "+userName+" "+vendorName+" "+branchName+" "+userType);

    if (token != "" ||
        vehicleRegNo != 0 ||
        imeino != 0 ||
        transDate != "" ||
        overSpeed != "") {
      // _getOverSpeedCreatedetail();
    }
    getCompanylist();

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
        searchdatalist!.clear();
        filtersearchdata!.clear();
        searchpagenumber=1;
        filtersearchpagenumber=1;
      });
      (applyclicked && isSearch)
          ? _mainBloc.add(DriverwiseVAFilterSearchEvent(
        token: token,
        vendorid: vendoreSr,
        branchid: brancfSr,
        vsrno: dwdcvehicleno.toString() == null
            ? "ALL"
            : dwdcvehicleno.toString(),
        searchText: searchController.text,
        pageNumber: pageNumber,
        pageSize: pageSize,
      ))
          : isSearch
          ? _mainBloc.add(SearchDriverwiseVehAssignDetailsEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        searchText: searchController.text,
        pageNumber: pageNumber,
        pageSize: pageSize,


      ))
          : Text("Something went wrong");
    }
    // traveldata!.forEach((userDetail) {
    //   if (userDetail.vehicleregNo!.contains(text)) searchdata!.add(userDetail);
    // });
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
  /*  final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );
    var resBody = json.decode(response.body);*/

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
    if (response.statusCode == 404) {
      setState(() {
        _isLoading = false;
      });
   /*   //print("Succeed value : ${resBody["succeeded"].toString()}");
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
     // opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: MyColors.appDefaultColorCode,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context, state) {
          // Driver wise driver code
          if (state is DriverWiseDriverCodeLoadingState) {
            _isLoading=true;
            const Center(child: CircularProgressIndicator());
          }
          else if (state is DriverWiseDriverCodeLoadedState) {
            if (state.dmfdriverCoderesponse.data != null) {
              //print("Driver wise vehicle driver code data loaded");
              setState(() {
                _isLoading=false;
                driverwisedrivercode!.clear();
                driverwisedrivercode!.addAll(state.dmfdriverCoderesponse.data!);
              });

            }
            if(state.dmfdriverCoderesponse.succeeded==false){
              setState(() {
                _isLoading=false;

              });
              Fluttertoast.showToast(msg: "Vehicle Not found",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1);
            }
          }
          else if (state is DriverWiseDriverCodeErorrState) {
            //print("Driver wise vehicle assign driver code went wrong");
            setState(() {
              _isLoading=false;
            });
          }

          if (state is DriverWiseVehicleAssignLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is DriverWiseVehicleAssignLoadedState) {
            if (state.DriverWiseVehicleAssignResponse.data != null) {
              //print("Driver wise vehicle data loaded");
              if(alldataexport==true){
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();
                  Edriverwisevehicledata!
                      .clear();

                  Edriverwisevehicledata!
                      .addAll(state.DriverWiseVehicleAssignResponse.data!);
                  shareDeviceData(
                      Edriverwisevehicledata!,
                      filterdata!,
                      applyclicked,
                      searchdatalist!,
                      Efiltersearchdata!,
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
                  value = state.DriverWiseVehicleAssignResponse.totalRecords!;
                  driverwisevehicledata!
                      .addAll(state.DriverWiseVehicleAssignResponse.data!);
                  foo=1;
                  datapagenumber++;
                });

              }


            }



            if(state.DriverWiseVehicleAssignResponse.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: state.DriverWiseVehicleAssignResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });

            }
          } else if (state is DriverWiseVehicleAssignErrorState) {
            //print("Driver wise vehicle assign went wrong");
            setState(() {
              _isLoading = false;
            });
          }
          if (state is DriverWiseVehicleFilterLoadingState) {
            _isLoading=true;
            //print("Driver wise vehicle filter");
          } else if (state is DriverWiseVehicleFilterLoadedState) {
            // if (state.DriverWiseVehicleFilterResponse.data != null) {
            //   //print("Driver wise vehicle filter data loaded");
            //   filterdata!.clear();
            //   filterdata!.addAll(state.DriverWiseVehicleFilterResponse.data!);
            // }
            if (state.DriverWiseVehicleFilterResponse.data != null) {
              //print("Driver wise vehicle data loaded");
              if(applyclicked==true&&filterexport==true){
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();
                  Efilterdata!.clear();
                  Efilterdata!.addAll(state.DriverWiseVehicleFilterResponse.data!);

                  shareDeviceData(
                      driverwisevehicledata!,
                      Efilterdata!,
                      applyclicked,
                      searchdatalist!,
                      Efiltersearchdata!,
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
                  //filterdata!.clear();
                  value = state.DriverWiseVehicleFilterResponse.totalRecords!;
                  filterdata!.addAll(state.DriverWiseVehicleFilterResponse.data!);
                  foo=3;
                  filterpagenumber++;
                });
              }


            }


            if(state.DriverWiseVehicleFilterResponse.succeeded==false) {
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: state.DriverWiseVehicleFilterResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1
                );
              });
            }
          } else if (state is DriverWiseVehicleFilterErrorState) {
            //print("Driver wise vehicle filter went wrong");
          }
          // filter search
          if (state is DriverWiseVAFilterSearchLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is DriverWiseVAFilterSearchLoadedState) {
            if (state.searchvehassignResponse.data != null) {
              setState(() {
                _isLoading = false;
                // filtersearchdata!.clear();
                //filtersearchdata!.clear();
                filtersearchdata!.addAll(state.searchvehassignResponse.data!);
                foo=4;
                filtersearchpagenumber++;
              });

            }
            if(applyclicked==true&&isSearch==true&&filtersearchexport==true){
              setState(() {
                _isLoading = false;
                //print("if........");
                // filtersearchdata!.clear();
                Efiltersearchdata!.clear();

                Efiltersearchdata!.addAll(state.searchvehassignResponse.data!);

                shareDeviceData(
                    driverwisevehicledata!,
                    filterdata!,
                    applyclicked,
                    searchdatalist!,
                    Efiltersearchdata!,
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
            if(state.searchvehassignResponse.succeeded==false) {
              setState(() {
                _isLoading = false;
                Fluttertoast.showToast(msg: state.searchvehassignResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }
          } else if (state is DriverWiseVAFilterSearchErrorState) {
            setState(() {
              _isLoading = false;
            });
          }
          //! Search DriverWise Vehicle----------------------------------------------------
          if (state is SearchDriverVehAssignReportLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is SearchDriverVehAssignReportLoadedState) {

            //print("isSearch"+isSearch.toString());
            //print("searchexport"+searchexport.toString());
            if(state.searchvehassignResponse.data !=null) {
              if(isSearch==true&&searchexport==true){
                setState(() {
                  _isLoading = false;
                  //print("if........");
                  // filtersearchdata!.clear();
                  Esearchdatalist!.clear();

                  Esearchdatalist!.addAll(state.searchvehassignResponse.data!);
                  shareDeviceData(
                      driverwisevehicledata!,
                      filterdata!,
                      applyclicked,
                      Esearchdatalist!,
                      Efiltersearchdata!,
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
                  // searchdatalist!.clear();
                  searchdatalist!.addAll(state.searchvehassignResponse.data!);
                  foo=2;
                  searchpagenumber++;
                });
              }

            }


            if(state.searchvehassignResponse.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: state.searchvehassignResponse.message!,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1
                );
              });

            }


          } else if (state is SearchDriverVehAssignReportErrorState) {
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
                                    dwdcvsrnolisttiletext = "-Select-";
                                    osvfbranchlist="-Select-";
                                    osvfvendorelist="-Select-";
                                    getdataDV();
                                    getdata();
                                    getData();
                                  }else
                                  {
                                    dwdcvsrnolisttiletext = "-Select-";
                                    osvfbranchlist=branchnamee;
                                    osvfvendorelist=vendorName;
                                  }

                                 /* dwdcvsrnolisttiletext = "-Select-";
                                  osvfbranchlist="-Select-";*/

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
                                    searchController.text = "";
                                    if(dwdcvsrnolisttiletext == "-Select-"){
                                      Fluttertoast.showToast(msg: "Please select vehicle number",
                                          toastLength: Toast.LENGTH_SHORT,
                                          timeInSecForIosWeb: 1);
                                    }else
                                    if (dwdcvehicleno != "") {
                                      _mainBloc.add(
                                          DriverVehicleFilterEvent(
                                              token: token,
                                              vendorId: vendoreSr,
                                              branchid: brancfSr,
                                              vsrno: dwdcvehicleno
                                                  .toString() ==
                                                  null
                                                  ? "ALL"
                                                  : dwdcvehicleno
                                                  .toString(),
                                              pagenumber: 1,
                                              pagesize: 200));
                                      setState(() {
                                        isfilter = false;
                                        applyclicked = true;
                                      });
                                    } else {
                                      Fluttertoast.showToast(
                                        msg: "Enter vehicle number..!",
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
                                        dwdcvsrnolisttiletext="-Select-";
                                        driverwisedrivercode!.clear();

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
                                      driverwisedrivercode!.clear();
                                      //print("vendoreSr"+vendoreSr.toString());
                                      //print("brancfSr"+brancfSr.toString());
                                      dwdcvsrnolisttiletext="-Select-";
                                      isfilter
                                          ? _mainBloc.add(DriverWiseDriverCodeEvent(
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
                                dwdcvsrnolisttiletext == ""
                                    ? "-select-"
                                    : dwdcvsrnolisttiletext,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400),
                              ),
                              trailing: isdwdc
                                  ? IconButton(
                                icon: Icon(
                                  Icons.keyboard_arrow_up,
                                ),
                                onPressed: () {
                                  isdwdc = false;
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
                                  }else if(driverwisedrivercode!.isEmpty){
                                    isdwdc = false;
                                    Fluttertoast.showToast(msg: "vehicle not found",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1);
                                    osvfbranchlist="-Select-";
                                    osvfvendorelist="-Select-";
                                  }else{
                                    isdwdc = true;
                                  }

                                  setState(() {});
                                },
                              ),
                            )),
                        isdwdc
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
                            itemCount: driverwisedrivercode!.length,
                            itemBuilder:
                                (BuildContext context, int index) {
                              var article =
                              driverwisedrivercode![index];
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
                                    //print(article.vehicleRegNo);
                                    isdwdc = false;
                                    setState(() {
                                      dwdcvehicleno = article.vsrNo;
                                      dwdcvsrnolisttiletext =
                                          article.vehicleRegNo;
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
                                // final result = await FilePicker.platform
                                //     .pickFiles(
                                //         type: FileType.custom,
                                //         allowedExtensions: ['pdf']);
                                // FilePicker.platform.pickFiles(allowMultiple: false,allowedExtensions:FileType.custom(), );
                                try {
                                  alldataexport=true;
                                  searchexport=true;
                                  filterexport=true;
                                  filtersearchexport=true;
                                  if(applyclicked==true&&filtersearchexport==true&& isSearch==true){
                                    _mainBloc.add(DriverwiseVAFilterSearchEvent(
                                      token: token,
                                      vendorid: vendoreSr,
                                      branchid: brancfSr,
                                      vsrno: dwdcvehicleno.toString() == null
                                          ? "ALL"
                                          : dwdcvehicleno.toString(),
                                      searchText: searchController.text,
                                      pageNumber: 1,
                                      pageSize: 50000,
                                    ));

                                  }

                                  else
                                  if(applyclicked==true&&filterexport==true){
                                    _mainBloc.add(
                                        DriverVehicleFilterEvent(
                                            token: token,
                                            vendorId: vendoreSr,
                                            branchid: brancfSr,
                                            vsrno: dwdcvehicleno
                                                .toString() ==
                                                null
                                                ? "ALL"
                                                : dwdcvehicleno
                                                .toString(),
                                            pagenumber: 1,
                                            pagesize: 50000));
                                  }
                                  else
                                  if(isSearch==true&&searchexport==true){
                                    _mainBloc.add(SearchDriverwiseVehAssignDetailsEvent(
                                      token: token,
                                      vendorid: vendorid,
                                      branchid: branchid,
                                      searchText: searchController.text,
                                      pageNumber: 1,
                                      pageSize: 50000,

                                    ));
                                  }
                                  else{
                                    _mainBloc.add(DriverWiseVehicleAssignEvent(
                                      token: token,
                                      vendorid: vendorid,
                                      branchid: branchid,
                                      pagenumber: 1,
                                      pagesize: 50000,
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
                                  /*shareDeviceData(
                                            driverwisevehicledata!,
                                            filterdata!,
                                            applyclicked,
                                            searchdatalist!,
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
                      /* GestureDetector(
                              onTap: () async {
                                pdfdatalist.clear();
                                pdfdatalist.addAll(driverwisevehicledata!);
                                pdffilterlist.clear();
                                pdffilterlist.addAll(filterdata!);
                                pdfsearchlist.clear();
                                pdfsearchlist.addAll(searchdatalist!);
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
                      controller: searchController,
                      onChanged: onSearchTextChanged,
                      //  enabled: true, // to trigger disabledBorder
                      /* decoration: InputDecoration(
                              filled: true,
                              fillColor: MyColors.whiteColorCode,
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1, color: MyColors.buttonColorCode),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
                                borderSide:
                                    BorderSide(width: 1, color: Colors.orange),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1, color: MyColors.textColorCode),
                              ),
                              border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                    width: 1,
                                  )),
                              errorBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors.textBoxBorderColorCode)),
                              focusedErrorBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 2,
                                      color: MyColors.buttonColorCode)),
                              hintText: "Search By...",
                              prefixIcon: Icon(
                                Icons.search,
                                size: 24,
                                color: MyColors.text3greyColorCode,
                              ),
                              hintStyle: TextStyle(
                                  fontSize: 18,
                                  color: MyColors.searchTextColorCode),
                              errorText: "",
                            ),*/
                    ),
                    applyclicked && isSearch
                        ? BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            filtersearchdata!.isEmpty
                                ? ""
                                : filtersearchdata!.length.toString() +
                                "  Records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        })
                        : applyclicked
                        ? BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            filterdata!.isEmpty
                                ? ""
                                : filterdata!.length.toString() +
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
                            searchdatalist!.isEmpty
                                ? ""
                                : searchdatalist!.length
                                .toString() +
                                " Records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        })
                        : BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return Text(
                            driverwisevehicledata!.length
                                .toString() +
                                " Records found",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          );
                        }),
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
                        child: BlocBuilder<MainBloc, MainState>(
                            builder: (context, state) {
                              return ListView.builder(
                                  shrinkWrap: true,
                                  controller:
                                  vehicleRecordController,
                                  itemCount:
                                  filtersearchdata!.length,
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
                                                                "Vehicle RegNo",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                filtersearchdata!.first.vehicleRegNo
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
                                                              "Driver Name",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.driverName.toString(),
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
                                                                "Driver Phone No",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .mobileNo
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
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  });
                            }))
                        : applyclicked
                        ? filterdata!.isEmpty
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
                                  filterdata!.length,
                                  itemBuilder:
                                      (context, index) {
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
                                                                "Vehicle RegNo",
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
                                                              "Driver Name",
                                                              style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.driverName.toString(),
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
                                                                "Driver Phone No",
                                                                style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                              ),
                                                              Text(
                                                                article.mobileNo.toString(),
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
                                  itemCount:
                                  driverwisevehicledata!
                                      .length,
                                  itemBuilder: (context, index) {
                                    //print("The data is loaded " +
                                      //  pageNumber.toString());
                                    var article =
                                    driverwisevehicledata![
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
                                                                "Vehicle RegNo",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .vehicleRegNo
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
                                                              "Driver Name",
                                                              style:
                                                              TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                            ),
                                                            Text(
                                                              article.driverName.toString(),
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
                                                                "Driver Phone No",
                                                                style: TextStyle(
                                                                    color: MyColors.textprofiledetailColorCode,
                                                                    fontSize: 18),
                                                              ),
                                                              Text(
                                                                article
                                                                    .mobileNo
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
                        padding: const EdgeInsets.only(top: 20.0),
                        child: BlocBuilder<MainBloc, MainState>(builder: (context, state) {
                          return ListView.builder(
                              shrinkWrap: true,
                              controller:
                              vehicleRecordController,
                              itemCount:
                              searchdatalist!
                                  .length,
                              itemBuilder:
                                  (context, index) {
                                var article =
                                searchdatalist![
                                index];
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
                                                          article.vsrNo.toString(),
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
                                                            "Vehicle RegNo",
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
                                                          article.driverName.toString(),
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
                                                            "Driver Phone No",
                                                            style: TextStyle(color: MyColors.textprofiledetailColorCode, fontSize: 18),
                                                          ),
                                                          Text(
                                                            article.mobileNo.toString(),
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
                    // ListView.builder(
                    //     controller: vehicleRecordController,
                    //     shrinkWrap: true,
                    //     physics: ScrollPhysics(),
                    //     itemCount: 5,
                    //     itemBuilder: (context, index) {
                    //       return Card(
                    //         margin: EdgeInsets.only(bottom: 15),
                    //         shape: RoundedRectangleBorder(
                    //           side: BorderSide(
                    //               width: 1,
                    //               color: MyColors.textBoxBorderColorCode),
                    //           borderRadius: BorderRadius.circular(10.0),
                    //         ),
                    //         child: Container(
                    //           padding: EdgeInsets.only(
                    //               top: 15, left: 14, right: 14, bottom: 15),
                    //           width: MediaQuery.of(context).size.width,
                    //           decoration: BoxDecoration(
                    //             borderRadius:
                    //                 BorderRadius.all(Radius.circular(10)),
                    //           ),
                    //           child: Column(
                    //             mainAxisAlignment: MainAxisAlignment.start,
                    //             crossAxisAlignment:
                    //                 CrossAxisAlignment.start,
                    //             children: [
                    //               Row(
                    //                 mainAxisAlignment:
                    //                     MainAxisAlignment.spaceBetween,
                    //                 children: [
                    //                   Container(
                    //                     child: Icon(
                    //                       Icons.circle,
                    //                       size: 10,
                    //                       color:
                    //                           // searchData![index].acStatus=='Active' ? MyColors.greenColorCode:
                    //                           MyColors.redColorCode,
                    //                     ),
                    //                   ),
                    //                   Expanded(
                    //                       child: Padding(
                    //                     padding: const EdgeInsets.only(
                    //                         left: 8.0),
                    //                     child: Text(
                    //                       // searchData![index].acStatus=='Active' ? "Active" :
                    //                       "Inactive",
                    //                       style: TextStyle(
                    //                           color:
                    //                               // searchData![index].acStatus=='Active' ? MyColors.greenColorCode:
                    //                               MyColors.redColorCode,
                    //                           fontSize: 20),
                    //                     ),
                    //                   )),
                    //                 ],
                    //               ),
                    //               Padding(
                    //                 padding: const EdgeInsets.only(
                    //                     top: 15.0, bottom: 15),
                    //                 child: Row(
                    //                   mainAxisAlignment:
                    //                       MainAxisAlignment.spaceAround,
                    //                   children: [
                    //                     Expanded(
                    //                       child: Column(
                    //                         mainAxisAlignment:
                    //                             MainAxisAlignment.start,
                    //                         crossAxisAlignment:
                    //                             CrossAxisAlignment.start,
                    //                         children: [
                    //                           Text(
                    //                             "Vehicle ID",
                    //                             style: TextStyle(
                    //                                 color: MyColors
                    //                                     .textprofiledetailColorCode,
                    //                                 fontSize: 18),
                    //                           ),
                    //                           Text(
                    //                             // searchData![index].vsrNo!=null ? searchData![index].vsrNo!.toString() :
                    //                             "",
                    //                             style: TextStyle(
                    //                                 color: MyColors
                    //                                     .text5ColorCode,
                    //                                 fontSize: 18),
                    //                           ),
                    //                         ],
                    //                       ),
                    //                     ),
                    //                     Expanded(
                    //                         child: Column(
                    //                       mainAxisAlignment:
                    //                           MainAxisAlignment.start,
                    //                       crossAxisAlignment:
                    //                           CrossAxisAlignment.start,
                    //                       children: [
                    //                         Text(
                    //                           "Vehicle Number",
                    //                           style: TextStyle(
                    //                               color: MyColors
                    //                                   .textprofiledetailColorCode,
                    //                               fontSize: 18),
                    //                         ),
                    //                         Text(
                    //                           // searchData![index].vehicleRegNo!=null ? searchData![index].vehicleRegNo! :
                    //                           "",
                    //                           textAlign: TextAlign.left,
                    //                           style: TextStyle(
                    //                               color: MyColors
                    //                                   .text5ColorCode,
                    //                               fontSize: 18),
                    //                         ),
                    //                       ],
                    //                     ))
                    //                   ],
                    //                 ),
                    //               ),
                    //               Row(
                    //                 mainAxisAlignment:
                    //                     MainAxisAlignment.spaceAround,
                    //                 children: [
                    //                   Expanded(
                    //                     child: Column(
                    //                       mainAxisAlignment:
                    //                           MainAxisAlignment.start,
                    //                       crossAxisAlignment:
                    //                           CrossAxisAlignment.start,
                    //                       children: [
                    //                         Text(
                    //                           "Vehicle Name",
                    //                           style: TextStyle(
                    //                               color: MyColors
                    //                                   .textprofiledetailColorCode,
                    //                               fontSize: 18),
                    //                         ),
                    //                         Text(
                    //                           // searchData![index].vehicleName!=null ? searchData![index].vehicleName! :
                    //                           "",
                    //                           style: TextStyle(
                    //                               color: MyColors
                    //                                   .text5ColorCode,
                    //                               fontSize: 18),
                    //                         ),
                    //                       ],
                    //                     ),
                    //                   ),
                    //                   Expanded(
                    //                       child: Column(
                    //                     mainAxisAlignment:
                    //                         MainAxisAlignment.start,
                    //                     crossAxisAlignment:
                    //                         CrossAxisAlignment.start,
                    //                     children: [
                    //                       Text(
                    //                         "Fuel Type",
                    //                         style: TextStyle(
                    //                             color: MyColors
                    //                                 .textprofiledetailColorCode,
                    //                             fontSize: 18),
                    //                       ),
                    //                       Text(
                    //                         // searchData![index].fuelType!=null ? searchData![index].fuelType! :
                    //                         "",
                    //                         textAlign: TextAlign.left,
                    //                         style: TextStyle(
                    //                             color:
                    //                                 MyColors.text5ColorCode,
                    //                             fontSize: 18),
                    //                       ),
                    //                     ],
                    //                   ))
                    //                 ],
                    //               ),
                    //               Padding(
                    //                 padding:
                    //                     const EdgeInsets.only(top: 15.0),
                    //                 child: Row(
                    //                   mainAxisAlignment:
                    //                       MainAxisAlignment.spaceAround,
                    //                   children: [
                    //                     Expanded(
                    //                       child: Column(
                    //                         mainAxisAlignment:
                    //                             MainAxisAlignment.start,
                    //                         crossAxisAlignment:
                    //                             CrossAxisAlignment.start,
                    //                         children: [
                    //                           Text(
                    //                             "Vehicle Type",
                    //                             style: TextStyle(
                    //                                 color: MyColors
                    //                                     .textprofiledetailColorCode,
                    //                                 fontSize: 18),
                    //                           ),
                    //                           Text(
                    //                             // searchData![index].vehicleType!=null ? searchData![index].vehicleType! :
                    //                             "",
                    //                             style: TextStyle(
                    //                                 color: MyColors
                    //                                     .text5ColorCode,
                    //                                 fontSize: 18),
                    //                           ),
                    //                         ],
                    //                       ),
                    //                     ),
                    //                     Expanded(
                    //                         child: Column(
                    //                       mainAxisAlignment:
                    //                           MainAxisAlignment.start,
                    //                       crossAxisAlignment:
                    //                           CrossAxisAlignment.start,
                    //                       children: [
                    //                         Text(
                    //                           "Speed Limit",
                    //                           style: TextStyle(
                    //                               color: MyColors
                    //                                   .textprofiledetailColorCode,
                    //                               fontSize: 18),
                    //                         ),
                    //                         Text(
                    //                           // searchData![index].speedLimit!=null ? searchData![index].speedLimit!.toString() :
                    //                           "",
                    //                           textAlign: TextAlign.left,
                    //                           style: TextStyle(
                    //                               color: MyColors
                    //                                   .text5ColorCode,
                    //                               fontSize: 18),
                    //                         ),
                    //                       ],
                    //                     ))
                    //                   ],
                    //                 ),
                    //               ),
                    //             ],
                    //           ),
                    //         ),
                    //       );
                    //     }),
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
      List<DriverWiseVehicle> data,
      List<DriverFilterData> filterdata,
      bool applyclicked,
      List<Searchdetaildriverwise> searchdata,
      List<DriverwiseVAData>filtersearchdata,
      bool issearch) {
    List<List<dynamic>> rows = [];
    // Add headers
    applyclicked && issearch
        ? rows.add(["Device Master FIlter search "])
        :applyclicked
        ? rows.add(["Device Master FIlter "])
        : issearch
        ? rows.add(["Device Master Search"])
        : rows.add(["Device Master Data"]);

    // DataTable(
    //   headingRowColor: MaterialStateColor.resolveWith((states) => Colors.amber),
    //   columns: List.generate(data.length, (index) => DataColumn(label: Text(data[index].toString()))),
    //   rows: List.generate(data.length, (index) => DataRow(cells:[DataCell(Text(data[index].toString()))]  )));

    rows.add(['SrNo', 'VehicleRegNo', 'DriverName', 'DriverPhoneNo']);

    // Add data rows
    if (applyclicked && issearch) {
      for (var item in filtersearchdata) {
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.toString());
        rows.add([
          item.vsrNo,
          item.vehicleRegNo,
          item.driverName,
          item.mobileNo,
        ]);
      }
    }
    if (applyclicked) {
      for (var item in filterdata) {
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.toString());
        rows.add([
          item.vsrNo,
          item.vehicleRegNo,
          item.driverName,
          item.mobileNo,
        ]);
      }
    } else if (isSearch) {
      for (var item in searchdata) {
        // //print("This is filter lenght");
        //print("Search data" + searchdata.toString());
        rows.add([
          item.vsrNo,
          item.vehicleRegNo,
          item.driverName,
          item.mobileNo,
        ]);
      }
    } else {
      for (var item in data) {
        // //print("This is filter lenght");
        //print("Filter data" + filterdata.toString());
        rows.add([
          item.vsrNo,
          item.vehicleRegNo,
          item.driverName,
          item.mobileNo,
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
    applyclicked && issearch
        ? '${directory.path}/Filtersearch_driverwisevehicle.csv'
        :issearch
        ? '${directory.path}/search_driverwisevehicle.csv'
        : applyclicked
        ? '${directory.path}/Filter_driverwisevehicle.csv'
        : '${directory.path}/driverwisevehicle.csv';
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
      List<DriverWiseVehicle> data,
      List<DriverFilterData> filterdata,
      bool applyclicked,
      List<Searchdetaildriverwise> searchdata,
      List<DriverwiseVAData>filtersearchdata,
      bool issearch) async {
    String csvData =
    convertDataToCsv(data, filterdata, applyclicked, searchdata,filtersearchdata, issearch);
    File csvFile = await saveCsvFile(csvData, applyclicked, issearch);
    //print("This is csv Filter data " + csvData);

    shareCsvFile(csvFile);
  }
}

class PdfInvoiceApi {
  static Future<File> generate(
      List<DriverWiseVehicle> pdflist,
      List<DriverFilterData> pdffilterlist,
      bool applyclicked,
      List<Searchdetaildriverwise> pdfsearchlist,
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
      pageFormat: PdfPageFormat.a5,
      build: (pw.Context context) {
        return <pw.Widget>[
          pw.Center(
              child: pw.Text("DRIVER WISE VEHICLE REPORT",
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
                          "Driver Name",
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
                          "Driver Phone No",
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
                                    ? pdffilterlist[index].driverName.toString()
                                    : issearch
                                    ? pdfsearchlist[index]
                                    .driverName
                                    .toString()
                                    : pdflist[index].driverName.toString(),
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
                                    ? pdffilterlist[index].mobileNo.toString()
                                    : issearch
                                    ? pdfsearchlist[index]
                                    .mobileNo
                                    .toString()
                                    : pdflist[index].mobileNo.toString(),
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
                  : pdflist.length),
        ];
      },
    ));

    return PdfApi.saveDocument(
        name: applyclicked
            ? 'DriverWiseVehicleFilterReport.pdf'
            : issearch
            ? ''
            : 'DriverWiseVehicleSearchReport.pdf',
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
