import 'dart:convert';

import 'package:flutter/material.dart' hide Key;
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/travel_summary/travel_summary.dart';
import 'package:flutter_vts/model/travel_summary/travel_summary_search.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../bloc/main_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../model/VehicleExpiry/Getallvehicleexpiry.dart';
import '../../model/VehicleExpiry/Searchvehicleexpiry.dart';
import '../../model/VehicleExpiry/filtersearchvehicleexpiry.dart';
import '../../model/VehicleExpiry/filtervehicleExpiry.dart';
import '../../model/driver_wise_vehicle_assign/driver_wise_drivercode.dart';
import '../../model/filter/Vendor_response.dart';
import '../../model/filter/branch_response.dart';
import '../../model/report/dateandtimewisedrivercode.dart';
import '../../model/searchString.dart';
import '../../model/travel_summary/Travelsummaryfiltersearch.dart';
import '../../model/travel_summary/travel_summary_filter.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:http/http.dart' as http;
import '../../util/constant.dart';
import '../../util/search_bar_field.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VehicleExpiryScreen2 extends StatefulWidget {
  @override
  _VehicleExpiryScreen2State createState() => _VehicleExpiryScreen2State();
}

class _VehicleExpiryScreen2State extends State<VehicleExpiryScreen2> {
  ScrollController notificationController = new ScrollController();
  ScrollController vendorRecordController = new ScrollController();
  ScrollController vehicleRecordController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  bool isSelected = false;
  bool applyclicked = false;
  bool isvalue = false;
  bool isData = false;
  bool isvendoresf=false;
  var vendoreSr;
  late String vendorName = "";
  bool isInsideOneCompany=false;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  late String userType1 = "";
  bool isBranchListOneItem=false;
  var osvfvendorelist;
  var brancfSr;
  late String branchnamee="";
  late bool _isLoading = false;
  final controller = ScrollController();
  late String token = "";
  late MainBloc _mainBloc;
  //late SharedPreferences sharedPreferences;
  TextEditingController searhcontroller = new TextEditingController();
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  late int value = 0;
  late int searchvalue = 0;
  var fromDateController,
      toDateController,
      fromTimeController,
      toTimeController,
      vehiclenumber;
  int vendorid = 1;
  int branchid = 1;
  int pagenumber = 1;
  int pagesize = 10;
  var foo=0;
  int datapagenumber=1;
  int searchpagenumber=1;
  int filterpagenumber=1;
  int filtersearchpagenumber=1;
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
  String searchfromtime = "10:30";
  String imeiNo="ALL";
  var dwdcvsrnolisttiletext='';
  bool isdwdc = false;
  var osvfbranchlist;
  bool isbranchsf=false;
  bool isfilter = false;
  late bool isSearch = false;
  var dwdcvehicleno;
  List<DriverWiseDriverCodeData>? driverwisedrivercode = [];
  List<vehicleData>? traveldata = [];
  List<searchData>? searchdata = [];
  List<filterData>? filterdata = [];
  List<filtersearchData>? filtersearchdata = [];
  final storage = FlutterSecureStorage();


  @override
  void initState() {
    super.initState();
    _mainBloc = BlocProvider.of(context);
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    await getData();
    await getdata();
    await loadInitialApi();
  }

  Future<void> loadInitialApi()async {

    setState(() {
      isvalue = false;
    });
    notificationController.addListener(() {
      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {
        if(foo==1){
          _mainBloc.add(VehicleExpiryEvent(
            token: token,
            branchid: branchid,
            vendorid: vendorid,
            pagenumber: datapagenumber,
            pagesize: 200,
          ));
        }else
        if(foo==2){
          _mainBloc.add(searchVehicleExpiryEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              searchtext: searhcontroller.text,
              pagesize: 200,
              pagenumber:searchpagenumber));
        }else
        if(foo==3){
          _mainBloc.add(filterVehicleExpiryEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              vsrno: dwdcvehicleno.toString(),
              pagesize: 200,
              pagenumber: filterpagenumber));
        }else
        if(foo==4){
          _mainBloc.add(filtersearchVehicleExpiryEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              vsrno: dwdcvehicleno.toString(),
              searchtext: searhcontroller.text,
              pagesize: 200,
              pagenumber:filtersearchpagenumber));
        }else
        {
          //print("..");
        }
      }
    });
  }

  getdata() async {
/*    sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
    }*/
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
  getData() async {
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
    if (sharedPreferences.getString("UserType") != null) {
      userType1 = sharedPreferences.getString("UserType")!;
    }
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
    vendorName=vendorNamee!;


    String? branchNamee = await storage.read(key: 'BranchName');
    branchnamee=branchNamee!;


    String? userTypee = await storage.read(key: 'UserType');
    userType1=userTypee!;


    vendoreSr=vendorid;
    brancfSr=branchid;
    dwdcvehicleno="ALL";
    // getvehiclelist();
    getCompanylist();

    //print("...."+vendorid.toString());
  }
  getallbranch() {
    _mainBloc.add(VehicleExpiryEvent(
        token: token,
        branchid: branchid,
        pagenumber: pagenumber,
        pagesize: 200,
        vendorid: vendorid));
  }
  getsearch() {
    _mainBloc.add(TravelSummarySearchEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        arainonarai: arainonari,
        searchtext: searhcontroller.text,
        fromdata: fromDateController ?? fromdate,
        fromtime: fromTimeController ?? fromtime,
        todate: toDateController ?? todate,
        totime: toTimeController ?? searchtotime,
        pagesize: pagesize,
        pagenumber: pagenumber));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer(),
      appBar: AppBar(
        title: !isfilter
            ? Text("Vehicle Expiry")
            : Text("Filter"),
        actions: [
          GestureDetector(
            onTap: () {
              setState(() {
                isfilter = true;
                isSelected = false;
                searhcontroller.text = "";
                dwdcvehicleno = "";
                dwdcvsrnolisttiletext = "-Select-";
                osvfbranchlist="-Select-";
                osvfvendorelist="-Select-";
                osvfbranchlist=branchnamee;
                osvfvendorelist=vendorName;
                getBranchList(
                    vendoreSr);
                isfilter
                    ? _mainBloc.add(DriverWiseDriverCodeEvent(
                    token: token, vendorId: vendorid, branchId: branchid))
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
                        searhcontroller.text = "";

                      });
                    },
                    icon: Icon(Icons.close))),
          )
        ],
      ),

      body: _vehicleStatus(),
    );
  }
  getvehiclelist(){
    //print ("getvehiclelixt");
    _mainBloc.add(DriverWiseDriverCodeEvent(
        token: token, vendorId: vendorid, branchId: branchid));
  }
  Future<String> getCompanylist() async {

    // String url = Constant.getLiveTrackingCompanyUrl;
    String url  ="https://vtsapitesting.m-techinnovations.com:444/api/VehicleWiseTravelHistoryReport/FillVendor";
    //print(url);

    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );
    //print("--------------"+response.body.length.toString());

    // vendorList=vendorResponseFromJson(response.body);
    if(vendorid==1) {
      vendorList = vendorResponseFromJson(response.body).data!;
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
      if(userType1=="1")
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
  _vehicleStatus() {
    return LoadingOverlay(
      isLoading: _isLoading,
      opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: Color(0xFFCE4A6F),
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context, state) {
          //! FilterEvent TravelSummarydata fetching Start from here----------------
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
                Fluttertoast.showToast(msg: "Vehicle not found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }
          }
          else if (state is DriverWiseDriverCodeErorrState) {
            //print("Driver wise vehicle assign driver code went wrong");
          }
          else
          if (state is filterVehicleExpiryLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is filterVehicleExpiryLoadedState) {
            if (state.filtervehicleexpiryResponse.data != null) {
              //print("Filter data is //printed!!");
              setState(() {
                _isLoading=false;
                // pagenumber++;

                filterdata!.addAll(state.filtervehicleexpiryResponse.data!);
                //print("filterdata"+filterdata!.length.toString());
                foo=3;
                filterpagenumber++;
              });
            }else
            if(state.filtervehicleexpiryResponse.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "Records not found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }
          }
          else if (state is filterVehicleExpiryErrorState) {
            setState(() {
              _isLoading = false;
            });
            //print("Something went Wrong Filter data");
          }

          // vehicle filter search expiry
          else
          if (state is filtersearchVehicleExpiryLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is filtersearchVehicleExpiryLoadedState) {
            if (state.filtersearchvehicleexpiryResponse.data != null) {
              //print("Filter data is //printed!!");
              setState(() {
                _isLoading=false;
                // pagenumber++;

                filtersearchdata!.addAll(state.filtersearchvehicleexpiryResponse.data!);
                foo=4;
                filtersearchpagenumber++;
              });
            }else
            if(state.filtersearchvehicleexpiryResponse.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "Records not found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }
          }
          else if (state is filtersearchVehicleExpiryErrorState) {
            setState(() {
              _isLoading = false;
            });
            //print("Something went Wrong Filter data");
          }
          //! SearchEvent TravelSummarydata fetching Start from here----------------
          if (state is searchVehicleExpiryLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is searchVehicleExpiryLoadedState) {
            if (state.searchvehicleexpiryResponse.data != null) {
              //print("Search data is //printed!!");
              setState(() {
                _isLoading = false;
                searchvalue = state.searchvehicleexpiryResponse.totalRecords!;
                searchdata!.addAll(state.searchvehicleexpiryResponse.data!);
                foo=2;
                searchpagenumber++;
              });
            }else
            if(state.searchvehicleexpiryResponse.succeeded==false){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "Records not found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }

          } else if (state is searchVehicleExpiryErrorState) {
            //print("Something went Wrong search data");
            setState(() {
              _isLoading = false;
            });
          }
          //! All TravelSummarydata fetching Start from here----------------
          if (state is VehicleExpiryLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is VehicleExpiryLoadedState) {
            setState(() {
              if(state.getvehicleexpiryResponse.succeeded==false) {
                setState(() {
                  _isLoading=false;
                  Fluttertoast.showToast(msg: "Records not found",
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1);
                });
              }

              else
              if (state.getvehicleexpiryResponse.data!= null) {
                //print("All travel Summary data is //printed!!");
                setState(() {
                  _isLoading = false;
                  value = state.getvehicleexpiryResponse.totalRecords!;
                  traveldata!.addAll(state.getvehicleexpiryResponse.data!);
                  foo=1;
                  datapagenumber++;
                });

              }
            });
          } else if (state is VehicleExpiryErrorState) {
            //print("Something went Wrong");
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
                                  if(isInsideOneCompany==false) {
                                    dwdcvsrnolisttiletext = "-select-";
                                    osvfbranchlist="-Select-";
                                    osvfvendorelist="-Select-";
                                  }else{
                                    osvfbranchlist=branchnamee;
                                    osvfvendorelist=vendorName;
                                    dwdcvsrnolisttiletext = "-select-";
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
                                    setState(() {
                                      searhcontroller.text = "";
                                    });
                                    if( dwdcvsrnolisttiletext == "-Select-" ){
                                      Fluttertoast.showToast(
                                        msg:
                                        "Please Select the vehicle",
                                        toastLength: Toast.LENGTH_SHORT,
                                        timeInSecForIosWeb: 1,
                                      );
                                    }else
                                    if (dwdcvehicleno != "") {
                                      _mainBloc.add(filterVehicleExpiryEvent(
                                          token: token,
                                          vendorid: vendorid,
                                          branchid: branchid,
                                          vsrno: dwdcvehicleno.toString(),
                                          pagesize: 200,
                                          pagenumber: 1));

                                      setState(() {
                                        isfilter = false;
                                        applyclicked = true;
                                      });
                                    } else {
                                      Fluttertoast.showToast(msg: "Enter the required feilds",
                                          toastLength: Toast.LENGTH_SHORT,
                                          timeInSecForIosWeb: 1);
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
                  /* Padding(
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

                                    isdwdc = true;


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
                  )*/
                ],
              ),
            ),
          ),
        )

            : SingleChildScrollView(
          controller: notificationController,
          child: Column(
            children: [
              /* Container(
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

                          isdwdc = true;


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
              )*/

              //   : SizedBox(),
              /*  Container(
                padding: const EdgeInsets.only(
                    left: 10, right: 10, top: 10, bottom: 10),
                decoration: const BoxDecoration(
                    color: MyColors.lightgreyColorCode,
                    boxShadow: [
                      BoxShadow(
                          blurRadius: 2, color: MyColors.shadowGreyColorCode)
                    ]),
                // width: MediaQuery.of(context).size.width,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Text(
                            isvalue ? fromDateController.toString() : fromdate),
                        Text(
                            isvalue ? fromTimeController.toString() : fromtime),
                      ],
                    ),
                    const Text("-"),
                    Column(
                      children: [
                        Text(isvalue ? toDateController.toString() : todate),
                        Text(isvalue ? toTimeController.toString() : totime),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        changeDatepopUp(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.only(
                            left: 20, right: 20, top: 10, bottom: 10),
                        decoration: const BoxDecoration(
                            color: MyColors.greyColorCode,
                            borderRadius:
                                BorderRadius.all(Radius.circular(20))),
                        child: const Text(
                          "Change",
                          style: TextStyle(
                              color: MyColors.text4ColorCode, fontSize: 18),
                        ),
                      ),
                    )
                  ],
                ),
              ),*/
              Padding(
                padding: const EdgeInsets.only(
                    top: 10.0, left: 15, right: 15, bottom: 10),
                child: Column(children: [
                  SearchBarScreen(
                      searchStrClass: searchClass,
                      controller: searhcontroller,
                      onChanged: onSearchTextChanged),
                  /* TextField(
                    controller: searhcontroller,
                    onChanged: onSearchTextChanged,
                    enabled: true, // to trigger disabledBorder
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: MyColors.whiteColorCode,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.buttonColorCode),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1, color: Colors.orange),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide:
                            BorderSide(width: 1, color: MyColors.textColorCode),
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          borderSide: BorderSide(
                            width: 1,
                          )),
                      errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          borderSide: BorderSide(
                              width: 1,
                              color: MyColors.textBoxBorderColorCode)),
                      focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          borderSide: BorderSide(
                              width: 2, color: MyColors.buttonColorCode)),
                      hintText: "Enter Vehicle Number",
                      prefixIcon: Icon(
                        Icons.search,
                        size: 24,
                        color: Colors.black,
                      ),
                      hintStyle: TextStyle(
                          fontSize: 18, color: MyColors.searchTextColorCode),
                      errorText: "",
                    ),
                    // controller: _passwordController,
                    // onChanged: _authenticationFormBloc.onPasswordChanged,
                    obscureText: false,
                  ),*/
                  applyclicked && isSelected
                      ? filtersearchdata!.isEmpty
                      ? Center(
                    child: Text(" "),
                  )

                      : BlocBuilder<MainBloc, MainState>(
                      builder: (context, state) {
                        return ListView.builder(
                            controller: vendorRecordController,
                            shrinkWrap: true,
                            itemCount:  filtersearchdata!.length,
                            itemBuilder: (context, index) {
                              return Card(
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      width: 1,
                                      color: MyColors
                                          .textBoxBorderColorCode),
                                  borderRadius:
                                  BorderRadius.circular(10.0),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.only(
                                      top: 10,
                                      left: 14,
                                      right: 14,
                                      bottom: 10),
                                  width: MediaQuery.of(context)
                                      .size
                                      .width,
                                  decoration: const BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(10)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.start,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.start,
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding:
                                            const EdgeInsets
                                                .all(10),
                                            decoration:
                                            BoxDecoration(
                                              color: MyColors
                                                  .whiteColorCode,
                                              border: Border.all(
                                                  color: MyColors
                                                      .boxBackgroundColorCode),
                                              borderRadius:
                                              const BorderRadius
                                                  .all(
                                                  Radius
                                                      .circular(
                                                      10)),
                                            ),
                                            child: filtersearchdata![index]
                                                .acStatus ==
                                                "Idle"
                                                ? Image.asset(
                                              "assets/idle_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : filtersearchdata![index]
                                                .acStatus ==
                                                "Inactive"
                                                ? Image.asset(
                                              "assets/inactive_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : filtersearchdata![index]
                                                .acStatus ==
                                                "Stop"
                                                ? Image.asset(
                                              "assets/stopped_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : filtersearchdata![index]
                                                .acStatus ==
                                                "Overspeed"
                                                ? Image.asset(
                                              "assets/overspeed_truck.png",
                                              height:
                                              45.0,
                                              width: 45.0,
                                            )
                                                : Image.asset(
                                              "assets/running_truck.png",
                                              height:
                                              45.0,
                                              width: 45.0,
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  left: 10.0),
                                              child: Column(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .start,
                                                crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,
                                                children: [
                                                  Text(
                                                    filtersearchdata![
                                                    index]
                                                        .vehicleRegNo
                                                        .toString(),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                        FontWeight
                                                            .bold,
                                                        fontSize:
                                                        20),
                                                  ),
                                                  Row(
                                                    children: [
                                                      // const Icon(
                                                      //   Icons
                                                      //       .circle,
                                                      //   color: Colors.black,
                                                      //   size: 7,
                                                      // ),
                                                      Padding(
                                                          padding: const EdgeInsets
                                                              .only(
                                                              left:
                                                              4.0,
                                                              top:
                                                              6,
                                                              bottom:
                                                               6),
                                                          child:  Text(
                                                            filtersearchdata![index].acStatus.toString(),
                                                            style: TextStyle(
                                                                color: filtersearchdata![index].acStatus.toString() == "Running"
                                                                    ? Color.fromARGB(255, 74, 172, 79)
                                                                    : filtersearchdata![index].acStatus.toString() == "Idle"
                                                                    ? Color.fromARGB(255, 233, 215, 60)
                                                                    : filtersearchdata![index].acStatus.toString() == "Inactive"
                                                                    ? Colors.blue
                                                                    : filtersearchdata![index].acStatus.toString() == "Stop"
                                                                    ? Colors.red
                                                                    : filtersearchdata![index].acStatus.toString() == "Overspeed"
                                                                    ? Colors.orange
                                                                    : Colors.green,
                                                                fontSize: 16),
                                                          )
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .lightblueColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(5)),
                                                        ),
                                                        child: Text(
                                                          filtersearchdata![index]
                                                              .deviceName
                                                              .toString(),
                                                        ),
                                                      ),
                                                      /*    Container(
                                                      margin: EdgeInsets.only(left: 5),
                                                      padding: const EdgeInsets
                                                          .only(
                                                          left:
                                                          6.0,
                                                          right:
                                                          6,
                                                          top: 6,
                                                          bottom:
                                                          6),
                                                      decoration:
                                                      const BoxDecoration(
                                                        color: MyColors
                                                            .lightblueColorCode,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(5)),
                                                      ),
                                                      child: Text(
                                                        traveldata![index].speedLimit.toString()
                                                      ),
                                                    ),*/

                                                    ],
                                                  ),
                                                  /*Container(
                                                  margin:
                                                  const EdgeInsets
                                                      .only(
                                                      top: 6),
                                                  padding:
                                                  const EdgeInsets
                                                      .only(
                                                      left:
                                                      4.0,
                                                      right:
                                                      4,
                                                      top: 4,
                                                      bottom:
                                                      4),
                                                  decoration:
                                                  const BoxDecoration(

                                                    borderRadius:
                                                    BorderRadius.all(
                                                        Radius.circular(
                                                            4)),
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                         "Ram mohan",
                                                        ),
                                                      ),
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                            "state bank"
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),*/
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        left:
                                                        6.0,
                                                        right:
                                                        6,
                                                        top: 6,
                                                        bottom:
                                                        6),
                                                    decoration:
                                                    const BoxDecoration(
                                                      color: MyColors
                                                          .lightblueColorCode,
                                                      borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(10)),
                                                    ),
                                                    child: Text(
                                                      filtersearchdata![index].driverName.toString(),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        left:
                                                        6.0,
                                                        right:
                                                        6,
                                                        top: 6,
                                                        bottom:
                                                        6),
                                                    decoration:
                                                    const BoxDecoration(
                                                      color: MyColors
                                                          .lightblueColorCode,
                                                      borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(10)),
                                                    ),
                                                    child: Text(
                                                        filtersearchdata![index].vehicleName.toString()
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.only(
                                            top: 8.0),
                                        child: Divider(
                                          height: 5,
                                          color: MyColors
                                              .greyColorCode,
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                        const EdgeInsets.only(
                                            top: 10.0,
                                            right: 10),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          bottom:
                                                          6),
                                                      child: Text(
                                                          "Licence Expire Date"),
                                                    ),
                                                    Text(
                                                        filtersearchdata![index]
                                                            .vehicleExpireDate!.split("T").first.toString(),
                                                        //   .split("T").last.split(".").first.toString(),
                                                        style: const TextStyle(
                                                            color: MyColors
                                                                .analyticGreenColorCode))
                                                  ]),
                                            ),
                                            /* Expanded(
                                            child: Column(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                        6),
                                                    child: const Text(
                                                        "Avg Speed",
                                                        style: TextStyle(
                                                            color:
                                                            MyColors.analyticActiveColorCode)),
                                                  ),
                                                  Text(
                                                      traveldata![index]
                                                          .acStatus
                                                          .toString(),
                                                      style: const TextStyle(
                                                          color: MyColors
                                                              .analyticActiveColorCode))
                                                ]),
                                          ),
                                          Expanded(
                                            child: Column(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                        6),
                                                    child: const Text(
                                                        "Max Speed",
                                                        style: TextStyle(
                                                            color:
                                                            MyColors.maxspeedcolorCode)),
                                                  ),
                                                  Text(
                                                      traveldata![index]
                                                          .acStatus
                                                          .toString(),
                                                      style: const TextStyle(
                                                          color: MyColors
                                                              .analyticGreenColorCode))
                                                ]),
                                          ),*/
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            });
                      })
                      : applyclicked ? filterdata!.isEmpty
                      ? Center(
                    child: Text(""),
                  )

                      : BlocBuilder<MainBloc, MainState>(
                    builder: (context, state) {
                      return ListView.builder(
                          controller: vendorRecordController,
                          shrinkWrap: true,
                          itemCount:  filterdata!.length,
                          itemBuilder: (context, index) {
                            //print("filterdata list virew"+filterdata!.length.toString());
                            return Card(
                              shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1,
                                    color: MyColors
                                        .textBoxBorderColorCode),
                                borderRadius:
                                BorderRadius.circular(10.0),
                              ),
                              child: Container(
                                padding: const EdgeInsets.only(
                                    top: 10,
                                    left: 14,
                                    right: 14,
                                    bottom: 10),
                                width: MediaQuery.of(context)
                                    .size
                                    .width,
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(10)),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                  MainAxisAlignment.start,
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.start,
                                      crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding:
                                          const EdgeInsets
                                              .all(10),
                                          decoration:
                                          BoxDecoration(
                                            color: MyColors
                                                .whiteColorCode,
                                            border: Border.all(
                                                color: MyColors
                                                    .boxBackgroundColorCode),
                                            borderRadius:
                                            const BorderRadius
                                                .all(
                                                Radius
                                                    .circular(
                                                    10)),
                                          ),
                                          child: filterdata![index]
                                              .acStatus ==
                                              "Idle"
                                              ? Image.asset(
                                            "assets/idle_truck.png",
                                            height: 45.0,
                                            width: 45.0,
                                          )
                                              : filterdata![index]
                                              .acStatus ==
                                              "Inactive"
                                              ? Image.asset(
                                            "assets/inactive_truck.png",
                                            height: 45.0,
                                            width: 45.0,
                                          )
                                              : filterdata![index]
                                              .acStatus ==
                                              "Stop"
                                              ? Image.asset(
                                            "assets/stopped_truck.png",
                                            height: 45.0,
                                            width: 45.0,
                                          )
                                              : filterdata![index]
                                              .acStatus ==
                                              "Overspeed"
                                              ? Image.asset(
                                            "assets/overspeed_truck.png",
                                            height:
                                            45.0,
                                            width: 45.0,
                                          )
                                              : Image.asset(
                                            "assets/running_truck.png",
                                            height:
                                            45.0,
                                            width: 45.0,
                                          ),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding:
                                            const EdgeInsets
                                                .only(
                                                left: 10.0),
                                            child: Column(
                                              mainAxisAlignment:
                                              MainAxisAlignment
                                                  .start,
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                Text(
                                                  filterdata![
                                                  index]
                                                      .vehicleRegNo
                                                      .toString(),
                                                  style: const TextStyle(
                                                      fontWeight:
                                                      FontWeight
                                                          .bold,
                                                      fontSize:
                                                      20),
                                                ),
                                                Row(
                                                  children: [
                                                    // const Icon(
                                                    //   Icons
                                                    //       .circle,
                                                    //   color: Colors.black,
                                                    //   size: 7,
                                                    // ),
                                                    Padding(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            4.0,
                                                            top:
                                                            6,
                                                            bottom:
                                                            6),
                                                        child:  Text(
                                                          filterdata![index].acStatus.toString(),
                                                          style: TextStyle(
                                                              color: filterdata![index].acStatus.toString() == "Running"
                                                                  ? Color.fromARGB(255, 74, 172, 79)
                                                                  : filterdata![index].acStatus.toString() == "Idle"
                                                                  ? Color.fromARGB(255, 233, 215, 60)
                                                                  : filterdata![index].acStatus.toString() == "Inactive"
                                                                  ? Colors.blue
                                                                  : filterdata![index].acStatus.toString() == "Stop"
                                                                  ? Colors.red
                                                                  : filterdata![index].acStatus.toString() == "Overspeed"
                                                                  ? Colors.orange
                                                                  : Colors.green,
                                                              fontSize: 16),
                                                        )
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          left:
                                                          6.0,
                                                          right:
                                                          6,
                                                          top: 6,
                                                          bottom:
                                                          6),
                                                      decoration:
                                                      const BoxDecoration(
                                                        color: MyColors
                                                            .lightblueColorCode,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(5)),
                                                      ),
                                                      child: Text(
                                                        filterdata![index]
                                                            .deviceName
                                                            .toString(),
                                                      ),
                                                    ),
                                                    /*    Container(
                                                      margin: EdgeInsets.only(left: 5),
                                                      padding: const EdgeInsets
                                                          .only(
                                                          left:
                                                          6.0,
                                                          right:
                                                          6,
                                                          top: 6,
                                                          bottom:
                                                          6),
                                                      decoration:
                                                      const BoxDecoration(
                                                        color: MyColors
                                                            .lightblueColorCode,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(5)),
                                                      ),
                                                      child: Text(
                                                        traveldata![index].speedLimit.toString()
                                                      ),
                                                    ),*/

                                                  ],
                                                ),
                                                /*Container(
                                                  margin:
                                                  const EdgeInsets
                                                      .only(
                                                      top: 6),
                                                  padding:
                                                  const EdgeInsets
                                                      .only(
                                                      left:
                                                      4.0,
                                                      right:
                                                      4,
                                                      top: 4,
                                                      bottom:
                                                      4),
                                                  decoration:
                                                  const BoxDecoration(

                                                    borderRadius:
                                                    BorderRadius.all(
                                                        Radius.circular(
                                                            4)),
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                         "Ram mohan",
                                                        ),
                                                      ),
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                            "state bank"
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),*/
                                                Container(
                                                  padding: const EdgeInsets
                                                      .only(
                                                      left:
                                                      6.0,
                                                      right:
                                                      6,
                                                      top: 6,
                                                      bottom:
                                                      6),
                                                  decoration:
                                                  const BoxDecoration(
                                                    color: MyColors
                                                        .lightblueColorCode,
                                                    borderRadius:
                                                    BorderRadius.all(
                                                        Radius.circular(10)),
                                                  ),
                                                  child: Text(
                                                    filterdata![index].driverName.toString(),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .only(
                                                      left:
                                                      6.0,
                                                      right:
                                                      6,
                                                      top: 6,
                                                      bottom:
                                                      6),
                                                  decoration:
                                                  const BoxDecoration(
                                                    color: MyColors
                                                        .lightblueColorCode,
                                                    borderRadius:
                                                    BorderRadius.all(
                                                        Radius.circular(10)),
                                                  ),
                                                  child: Text(
                                                      filterdata![index].vehicleName.toString()
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.only(
                                          top: 8.0),
                                      child: Divider(
                                        height: 5,
                                        color: MyColors
                                            .greyColorCode,
                                      ),
                                    ),
                                    Padding(
                                      padding:
                                      const EdgeInsets.only(
                                          top: 10.0,
                                          right: 10),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                        6),
                                                    child: Text(
                                                        "Licence Expire Date"),
                                                  ),
                                                  Text(
                                                      filterdata![index]
                                                          .vehicleExpireDate!.split("T").first.toString(),
                                                      //   .split("T").last.split(".").first.toString(),
                                                      style: const TextStyle(
                                                          color: MyColors
                                                              .analyticGreenColorCode))
                                                ]),
                                          ),
                                          /* Expanded(
                                            child: Column(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                        6),
                                                    child: const Text(
                                                        "Avg Speed",
                                                        style: TextStyle(
                                                            color:
                                                            MyColors.analyticActiveColorCode)),
                                                  ),
                                                  Text(
                                                      traveldata![index]
                                                          .acStatus
                                                          .toString(),
                                                      style: const TextStyle(
                                                          color: MyColors
                                                              .analyticActiveColorCode))
                                                ]),
                                          ),
                                          Expanded(
                                            child: Column(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                        6),
                                                    child: const Text(
                                                        "Max Speed",
                                                        style: TextStyle(
                                                            color:
                                                            MyColors.maxspeedcolorCode)),
                                                  ),
                                                  Text(
                                                      traveldata![index]
                                                          .acStatus
                                                          .toString(),
                                                      style: const TextStyle(
                                                          color: MyColors
                                                              .analyticGreenColorCode))
                                                ]),
                                          ),*/
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                          });
                    },
                  )

                      :isSelected
                      ? searchdata!.isEmpty
                      ? Center(
                    child: Text(""),
                  )

                      : BlocBuilder<MainBloc, MainState>(
                      builder: (context, state) {
                        return ListView.builder(
                            controller: vendorRecordController,
                            shrinkWrap: true,
                            itemCount:  searchdata!.length,
                            itemBuilder: (context, index) {
                              return Card(
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      width: 1,
                                      color: MyColors
                                          .textBoxBorderColorCode),
                                  borderRadius:
                                  BorderRadius.circular(10.0),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.only(
                                      top: 10,
                                      left: 14,
                                      right: 14,
                                      bottom: 10),
                                  width: MediaQuery.of(context)
                                      .size
                                      .width,
                                  decoration: const BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(10)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.start,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.start,
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding:
                                            const EdgeInsets
                                                .all(10),
                                            decoration:
                                            BoxDecoration(
                                              color: MyColors
                                                  .whiteColorCode,
                                              border: Border.all(
                                                  color: MyColors
                                                      .boxBackgroundColorCode),
                                              borderRadius:
                                              const BorderRadius
                                                  .all(
                                                  Radius
                                                      .circular(
                                                      10)),
                                            ),
                                            child: searchdata![index]
                                                .acStatus ==
                                                "Idle"
                                                ? Image.asset(
                                              "assets/idle_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : searchdata![index]
                                                .acStatus ==
                                                "Inactive"
                                                ? Image.asset(
                                              "assets/inactive_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : searchdata![index]
                                                .acStatus ==
                                                "Stop"
                                                ? Image.asset(
                                              "assets/stopped_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : searchdata![index]
                                                .acStatus ==
                                                "Overspeed"
                                                ? Image.asset(
                                              "assets/overspeed_truck.png",
                                              height:
                                              45.0,
                                              width: 45.0,
                                            )
                                                : Image.asset(
                                              "assets/running_truck.png",
                                              height:
                                              45.0,
                                              width: 45.0,
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  left: 10.0),
                                              child: Column(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .start,
                                                crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,
                                                children: [
                                                  Text(
                                                    searchdata![
                                                    index]
                                                        .vehicleRegNo
                                                        .toString(),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                        FontWeight
                                                            .bold,
                                                        fontSize:
                                                        20),
                                                  ),
                                                  Row(
                                                    children: [
                                                      // const Icon(
                                                      //   Icons
                                                      //       .circle,
                                                      //   color: Colors.black,
                                                      //   size: 7,
                                                      // ),
                                                      Padding(
                                                          padding: const EdgeInsets
                                                              .only(
                                                              left:
                                                              4.0,
                                                              top:
                                                              6,
                                                              bottom:
                                                              6),
                                                          child:  Text(
                                                            searchdata![index].acStatus.toString(),
                                                            style: TextStyle(
                                                                color: searchdata![index].acStatus.toString() == "Running"
                                                                    ? Color.fromARGB(255, 74, 172, 79)
                                                                    : searchdata![index].acStatus.toString() == "Idle"
                                                                    ? Color.fromARGB(255, 233, 215, 60)
                                                                    : searchdata![index].acStatus.toString() == "Inactive"
                                                                    ? Colors.blue
                                                                    : searchdata![index].acStatus.toString() == "Stop"
                                                                    ? Colors.red
                                                                    : searchdata![index].acStatus.toString() == "Overspeed"
                                                                    ? Colors.orange
                                                                    : Colors.green,
                                                                fontSize: 16),
                                                          )
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .lightblueColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(5)),
                                                        ),
                                                        child: Text(
                                                          searchdata![index]
                                                              .deviceName
                                                              .toString(),
                                                        ),
                                                      ),
                                                      /*    Container(
                                                      margin: EdgeInsets.only(left: 5),
                                                      padding: const EdgeInsets
                                                          .only(
                                                          left:
                                                          6.0,
                                                          right:
                                                          6,
                                                          top: 6,
                                                          bottom:
                                                          6),
                                                      decoration:
                                                      const BoxDecoration(
                                                        color: MyColors
                                                            .lightblueColorCode,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(5)),
                                                      ),
                                                      child: Text(
                                                        traveldata![index].speedLimit.toString()
                                                      ),
                                                    ),*/

                                                    ],
                                                  ),
                                                  /*Container(
                                                  margin:
                                                  const EdgeInsets
                                                      .only(
                                                      top: 6),
                                                  padding:
                                                  const EdgeInsets
                                                      .only(
                                                      left:
                                                      4.0,
                                                      right:
                                                      4,
                                                      top: 4,
                                                      bottom:
                                                      4),
                                                  decoration:
                                                  const BoxDecoration(

                                                    borderRadius:
                                                    BorderRadius.all(
                                                        Radius.circular(
                                                            4)),
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                         "Ram mohan",
                                                        ),
                                                      ),
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                            "state bank"
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),*/
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        left:
                                                        6.0,
                                                        right:
                                                        6,
                                                        top: 6,
                                                        bottom:
                                                        6),
                                                    decoration:
                                                    const BoxDecoration(
                                                      color: MyColors
                                                          .lightblueColorCode,
                                                      borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(10)),
                                                    ),
                                                    child: Text(
                                                      searchdata![index].driverName.toString(),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        left:
                                                        6.0,
                                                        right:
                                                        6,
                                                        top: 6,
                                                        bottom:
                                                        6),
                                                    decoration:
                                                    const BoxDecoration(
                                                      color: MyColors
                                                          .lightblueColorCode,
                                                      borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(10)),
                                                    ),
                                                    child: Text(
                                                        searchdata![index].vehicleName.toString()
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.only(
                                            top: 8.0),
                                        child: Divider(
                                          height: 5,
                                          color: MyColors
                                              .greyColorCode,
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                        const EdgeInsets.only(
                                            top: 10.0,
                                            right: 10),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          bottom:
                                                          6),
                                                      child: Text(
                                                          "Licence Expire Date"),
                                                    ),
                                                    Text(
                                                        searchdata![index]
                                                            .vehicleExpireDate!.split("T").first.toString(),
                                                        //   .split("T").last.split(".").first.toString(),
                                                        style: const TextStyle(
                                                            color: MyColors
                                                                .analyticGreenColorCode))
                                                  ]),
                                            ),
                                            /* Expanded(
                                            child: Column(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                        6),
                                                    child: const Text(
                                                        "Avg Speed",
                                                        style: TextStyle(
                                                            color:
                                                            MyColors.analyticActiveColorCode)),
                                                  ),
                                                  Text(
                                                      traveldata![index]
                                                          .acStatus
                                                          .toString(),
                                                      style: const TextStyle(
                                                          color: MyColors
                                                              .analyticActiveColorCode))
                                                ]),
                                          ),
                                          Expanded(
                                            child: Column(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                        6),
                                                    child: const Text(
                                                        "Max Speed",
                                                        style: TextStyle(
                                                            color:
                                                            MyColors.maxspeedcolorCode)),
                                                  ),
                                                  Text(
                                                      traveldata![index]
                                                          .acStatus
                                                          .toString(),
                                                      style: const TextStyle(
                                                          color: MyColors
                                                              .analyticGreenColorCode))
                                                ]),
                                          ),*/
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            });
                      })

                      :traveldata!.length == 0
                      ? Center(
                    child: Text(""),
                  )

                      : BlocBuilder<MainBloc, MainState>(
                    builder: (context, state) {
                      return ListView.builder(
                          controller: vendorRecordController,
                          shrinkWrap: true,
                          itemCount:  traveldata!.length,
                          itemBuilder: (context, index) {
                            return Card(
                              shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1,
                                    color: MyColors
                                        .textBoxBorderColorCode),
                                borderRadius:
                                BorderRadius.circular(10.0),
                              ),
                              child: Container(
                                padding: const EdgeInsets.only(
                                    top: 10,
                                    left: 14,
                                    right: 14,
                                    bottom: 10),
                                width: MediaQuery.of(context)
                                    .size
                                    .width,
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(10)),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                  MainAxisAlignment.start,
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.start,
                                      crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding:
                                          const EdgeInsets
                                              .all(10),
                                          decoration:
                                          BoxDecoration(
                                            color: MyColors
                                                .whiteColorCode,
                                            border: Border.all(
                                                color: MyColors
                                                    .boxBackgroundColorCode),
                                            borderRadius:
                                            const BorderRadius
                                                .all(
                                                Radius
                                                    .circular(
                                                    10)),
                                          ),
                                          child: traveldata![index]
                                              .acStatus ==
                                              "Idle"
                                              ? Image.asset(
                                            "assets/idle_truck.png",
                                            height: 45.0,
                                            width: 45.0,
                                          )
                                              : traveldata![index]
                                              .acStatus ==
                                              "Inactive"
                                              ? Image.asset(
                                            "assets/inactive_truck.png",
                                            height: 45.0,
                                            width: 45.0,
                                          )
                                              : traveldata![index]
                                              .acStatus ==
                                              "Stop"
                                              ? Image.asset(
                                            "assets/stopped_truck.png",
                                            height: 45.0,
                                            width: 45.0,
                                          )
                                              : traveldata![index]
                                              .acStatus ==
                                              "Overspeed"
                                              ? Image.asset(
                                            "assets/overspeed_truck.png",
                                            height:
                                            45.0,
                                            width: 45.0,
                                          )
                                              : Image.asset(
                                            "assets/running_truck.png",
                                            height:
                                            45.0,
                                            width: 45.0,
                                          ),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding:
                                            const EdgeInsets
                                                .only(
                                                left: 10.0),
                                            child: Column(
                                              mainAxisAlignment:
                                              MainAxisAlignment
                                                  .start,
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                Text(
                                                  traveldata![
                                                  index]
                                                      .vehicleRegNo
                                                      .toString(),
                                                  style: const TextStyle(
                                                      fontWeight:
                                                      FontWeight
                                                          .bold,
                                                      fontSize:
                                                      20),
                                                ),
                                                Row(
                                                  children: [
                                                    // const Icon(
                                                    //   Icons
                                                    //       .circle,
                                                    //   color: Colors.black,
                                                    //   size: 7,
                                                    // ),
                                                    Padding(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            4.0,
                                                            top:
                                                            6,
                                                            bottom:
                                                            6),
                                                        child:  Text(
                                                          traveldata![index].acStatus.toString(),
                                                          style: TextStyle(
                                                              color: traveldata![index].acStatus.toString() == "Running"
                                                                  ? Color.fromARGB(255, 74, 172, 79)
                                                                  : traveldata![index].acStatus.toString() == "Idle"
                                                                  ? Color.fromARGB(255, 233, 215, 60)
                                                                  : traveldata![index].acStatus.toString() == "Inactive"
                                                                  ? Colors.blue
                                                                  : traveldata![index].acStatus.toString() == "Stop"
                                                                  ? Colors.red
                                                                  : traveldata![index].acStatus.toString() == "Overspeed"
                                                                  ? Colors.orange
                                                                  : Colors.green,
                                                              fontSize: 16),
                                                        )
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          left:
                                                          6.0,
                                                          right:
                                                          6,
                                                          top: 6,
                                                          bottom:
                                                          6),
                                                      decoration:
                                                      const BoxDecoration(
                                                        color: MyColors
                                                            .lightblueColorCode,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(5)),
                                                      ),
                                                      child: Text(
                                                        traveldata![index]
                                                            .deviceName
                                                            .toString(),
                                                      ),
                                                    ),
                                                    /*    Container(
                                                      margin: EdgeInsets.only(left: 5),
                                                      padding: const EdgeInsets
                                                          .only(
                                                          left:
                                                          6.0,
                                                          right:
                                                          6,
                                                          top: 6,
                                                          bottom:
                                                          6),
                                                      decoration:
                                                      const BoxDecoration(
                                                        color: MyColors
                                                            .lightblueColorCode,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(5)),
                                                      ),
                                                      child: Text(
                                                        traveldata![index].speedLimit.toString()
                                                      ),
                                                    ),*/

                                                  ],
                                                ),
                                                /*Container(
                                                  margin:
                                                  const EdgeInsets
                                                      .only(
                                                      top: 6),
                                                  padding:
                                                  const EdgeInsets
                                                      .only(
                                                      left:
                                                      4.0,
                                                      right:
                                                      4,
                                                      top: 4,
                                                      bottom:
                                                      4),
                                                  decoration:
                                                  const BoxDecoration(

                                                    borderRadius:
                                                    BorderRadius.all(
                                                        Radius.circular(
                                                            4)),
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                         "Ram mohan",
                                                        ),
                                                      ),
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                            "state bank"
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),*/
                                                Container(
                                                  padding: const EdgeInsets
                                                      .only(
                                                      left:
                                                      6.0,
                                                      right:
                                                      6,
                                                      top: 6,
                                                      bottom:
                                                      6),
                                                  decoration:
                                                  const BoxDecoration(
                                                    color: MyColors
                                                        .lightblueColorCode,
                                                    borderRadius:
                                                    BorderRadius.all(
                                                        Radius.circular(10)),
                                                  ),
                                                  child: Text(
                                                    traveldata![index].driverName.toString(),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .only(
                                                      left:
                                                      6.0,
                                                      right:
                                                      6,
                                                      top: 6,
                                                      bottom:
                                                      6),
                                                  decoration:
                                                  const BoxDecoration(
                                                    color: MyColors
                                                        .lightblueColorCode,
                                                    borderRadius:
                                                    BorderRadius.all(
                                                        Radius.circular(10)),
                                                  ),
                                                  child: Text(
                                                      traveldata![index].vehicleName.toString()
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.only(
                                          top: 8.0),
                                      child: Divider(
                                        height: 5,
                                        color: MyColors
                                            .greyColorCode,
                                      ),
                                    ),
                                    Padding(
                                      padding:
                                      const EdgeInsets.only(
                                          top: 10.0,
                                          right: 10),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                        6),
                                                    child: Text(
                                                        "Licence Expire Date"),
                                                  ),
                                                  Text(
                                                      traveldata![index]
                                                          .vehicleExpireDate!.split("T").first.toString(),
                                                      //   .split("T").last.split(".").first.toString(),
                                                      style: const TextStyle(
                                                          color: MyColors
                                                              .analyticGreenColorCode))
                                                ]),
                                          ),
                                          /* Expanded(
                                            child: Column(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                        6),
                                                    child: const Text(
                                                        "Avg Speed",
                                                        style: TextStyle(
                                                            color:
                                                            MyColors.analyticActiveColorCode)),
                                                  ),
                                                  Text(
                                                      traveldata![index]
                                                          .acStatus
                                                          .toString(),
                                                      style: const TextStyle(
                                                          color: MyColors
                                                              .analyticActiveColorCode))
                                                ]),
                                          ),
                                          Expanded(
                                            child: Column(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                        6),
                                                    child: const Text(
                                                        "Max Speed",
                                                        style: TextStyle(
                                                            color:
                                                            MyColors.maxspeedcolorCode)),
                                                  ),
                                                  Text(
                                                      traveldata![index]
                                                          .acStatus
                                                          .toString(),
                                                      style: const TextStyle(
                                                          color: MyColors
                                                              .analyticGreenColorCode))
                                                ]),
                                          ),*/
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                          });
                    },
                  )
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  onSearchTextChanged(value) async {
    if (searhcontroller.text.isEmpty) {
      setState(() {
        isSelected = false;
      });
    } else {
      setState(() {
        isSelected = true;
      });
      if(applyclicked&&isSelected){
        _mainBloc.add(filtersearchVehicleExpiryEvent(
            token: token,
            vendorid: vendorid,
            branchid: branchid,
            vsrno: dwdcvehicleno.toString(),
            searchtext: searhcontroller.text,
            pagesize: 200,
            pagenumber:1));
      }else
      if(isSelected){
        _mainBloc.add(searchVehicleExpiryEvent(
            token: token,
            vendorid: vendorid,
            branchid: branchid,
            searchtext: searhcontroller.text,
            pagesize: 200,
            pagenumber:1));
      }else
      {
        //print("...");
      }

    }
    // traveldata!.forEach((userDetail) {
    //   if (userDetail.vehicleregNo!.contains(text)) searchdata!.add(userDetail);
    // });
  }

  changeDatepopUp(BuildContext context) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0)), //this right here
            child: Container(
              height: 310,
              width: MediaQuery.of(context).size.width - 20,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: const EdgeInsets.only(top: 2.0, bottom: 10),
                      child: Text(
                        "From Date/Time",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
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
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1950),
                                  lastDate: DateTime(2100));

                              if (pickedDate != null) {
                                //print(pickedDate);
                                String formattedDate =
                                DateFormat('dd-MMM-yyyy', 'en_US')
                                    .format(pickedDate);
                                formattedDate = formattedDate.replaceRange(
                                    3,
                                    6,
                                    formattedDate
                                        .substring(3, 6)
                                        .toLowerCase());
                                //print("FormatDate is Set-----------");
                                //print(formattedDate);
                                fromDateController = formattedDate;
                                setState(() {
                                  fromdateInput.text = fromDateController;
                                });
                              } else {}
                            },
                            controller: fromdateInput,
                            enabled: true,
                            readOnly: true,
                            decoration: const InputDecoration(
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
                              hintText: "DD/MM/YY",
                              suffixIcon: Icon(
                                Icons.calendar_today_outlined,
                                size: 24,
                                color: MyColors.dateIconColorCode,
                              ),
                              hintStyle: TextStyle(
                                  fontSize: 18,
                                  color: MyColors.searchTextColorCode),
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
                              // onChanged: (value) {
                              //   fromTimeController = value;
                              // },
                              onTap: () async {
                                final DateFormat formatter = DateFormat(
                                    'H:mm',
                                    Localizations.localeOf(context)
                                        .toLanguageTag());
                                final TimeOfDay? picked = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now());
                                builder:
                                    (BuildContext context, Widget? child) {
                                  return MediaQuery(
                                      data: MediaQuery.of(context).copyWith(
                                          alwaysUse24HourFormat: true),
                                      child: child!);
                                };
                                if (picked != null) {
                                  final String fromTime = formatter.format(
                                      DateTime(
                                          0, 1, 1, picked.hour, picked.minute));
                                  fromTimeController = fromTime;
                                  setState(() {
                                    fromTimeInput.text = fromTimeController;
                                  });
                                }
                              },
                              readOnly: true,
                              enabled: true, // to trigger disabledBorder
                              decoration: const InputDecoration(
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
                                        color:
                                        MyColors.textBoxBorderColorCode)),
                                focusedErrorBorder: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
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
                      padding: EdgeInsets.only(top: 2.0, bottom: 10),
                      child: Text(
                        "To Date/Time",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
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
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1950),
                                  lastDate: DateTime(2100));

                              if (pickedDate != null) {
                                //print(pickedDate);
                                String toDate =
                                DateFormat('dd-MMM-yyyy', 'en_US')
                                    .format(pickedDate);
                                toDate = toDate.replaceRange(
                                    3, 6, toDate.substring(3, 6).toLowerCase());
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
                            decoration: const InputDecoration(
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
                              hintText: "DD/MM/YY",
                              suffixIcon: Icon(
                                Icons.calendar_today_outlined,
                                size: 24,
                                color: MyColors.dateIconColorCode,
                              ),
                              hintStyle: TextStyle(
                                  fontSize: 18,
                                  color: MyColors.searchTextColorCode),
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
                                final TimeOfDay? picked = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now());
                                builder:
                                    (BuildContext context, Widget? child) {
                                  return MediaQuery(
                                      data: MediaQuery.of(context).copyWith(
                                          alwaysUse24HourFormat: true),
                                      child: child!);
                                };
                                if (picked != null) {
                                  final String toTime = formatter.format(
                                      DateTime(
                                          0, 1, 1, picked.hour, picked.minute));
                                  toTimeController = toTime;
                                  setState(() {
                                    toTimrInput.text = toTimeController;
                                  });
                                }
                              },
                              readOnly: true,
                              enabled: true, // to trigger disabledBorder
                              decoration: const InputDecoration(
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
                                        color:
                                        MyColors.textBoxBorderColorCode)),
                                focusedErrorBorder: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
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
                              controller: toTimrInput,
                              obscureText: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            onTap: () {
                              toTimrInput.text = "";
                              todateInput.text = "";
                              fromTimeInput.text = "";
                              fromdateInput.text = "";
                              setState(() {});
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.phonelink_erase_rounded,
                                  color: MyColors.text4ColorCode,
                                ),
                                Text("Clear",
                                    style: TextStyle(
                                        color: MyColors.text4ColorCode,
                                        decoration: TextDecoration.underline,
                                        fontSize: 20)),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: Icon(
                                  Icons.close,
                                  color: MyColors.text4ColorCode,
                                ),
                              ),
                              Text("Close",
                                  style: TextStyle(
                                      color: MyColors.text4ColorCode,
                                      decoration: TextDecoration.underline,
                                      fontSize: 20)),
                            ],
                          ),
                        ),
                        // IconButton(
                        //     onPressed: (){
                        //
                        //     },
                        //     icon: Icon(Icons.)),
                        Expanded(
                          flex: 2,
                          child: MaterialButton(
                            onPressed: () {
                              filterdata!.clear();
                              //print(
                               //   "Here is your fromdatecontroller-------------" +
                                  //    fromDateController);
                              _mainBloc.add(filterVehicleExpiryEvent(
                                  token: token,
                                  vendorid: vendorid,
                                  branchid: branchid,
                                  vsrno: dwdcvehicleno,
                                  pagesize: pagesize,
                                  pagenumber: pagenumber));
                              setState(() {
                                isvalue = true;
                                isData = true;
                                applyclicked = true;
                              });
                              Navigator.of(context).pop();
                            },
                            shape: const RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                            child: const Padding(
                              padding: EdgeInsets.only(
                                  left: 8.0, right: 8, top: 8, bottom: 8),
                              child: Text(
                                "Apply",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.whiteColorCode),
                              ),
                            ),
                            color: MyColors.buttonColorCode,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }
}
