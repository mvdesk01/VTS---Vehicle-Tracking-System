import 'dart:convert';
//import 'dart:js_util';

import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/alert_notification/fill_alert_notification_vehicle_response.dart';
import 'package:flutter_vts/model/alert_notification/filter_notification_alert_type_response.dart';
import 'package:flutter_vts/model/filter/Vendor_response.dart';
import 'package:flutter_vts/model/filter/branch_response.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_vts/model/live/livetrackingvehiclelist.dart';
import 'package:flutter_vts/screen/transctions/vts_get_geofence/geofence_map.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LiveTrackingFilterScreen extends StatefulWidget {
  // List<AlertNotificationDatum>? data=[];

  @override
  State<LiveTrackingFilterScreen> createState() =>
      _LiveTrackingFilterScreenState();
}

class _LiveTrackingFilterScreenState extends State<LiveTrackingFilterScreen> {
  ScrollController vendorController = new ScrollController();
  ScrollController branchController = new ScrollController();
  ScrollController alertTypeController = new ScrollController();
  ScrollController vehicleController = new ScrollController();

  TextEditingController searchController = new TextEditingController();
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  late String userName = "";
  late bool isSearch = false;
  late bool isapplybtnvisible = false;
  bool activeStatus = false;
  String superUser="";

  late String vendorName = "", branchName = "", userType = "";
 // late SharedPreferences sharedPreferences;
  late String token = "";
  late int branchid = 0, vendorid = 0;
  late int selectedVendorid = 0, selectedbranchid = 0;
  List<VehicleDatumm> vehicleSrNolist = [];
  // List<VehicleFillSrNoResponse>  selectedvehicleSrNolist=[];
  List<bool> _isvehicleChecked = [];

  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  // List<Datum>? filterAlertdataList=[];

  List<AlertTypeDatum> alerttypeList = [];
  // List<FillAlertResponse> selectedalerttypeList=[];

  List<String> alerttypesList = [];
  List<String> vehicleSrNoslist = [];

  List<String> selectedvehicleSrNolist = [];
  List<String> selectedalerttypeList = [];

  int pageNumber = 1;
  int pagesize = 10;
  List<bool> _isChecked = [];

  var vehiclename, vehicleid ,VendorName, BranchName;
  bool isVendorcontainerselected = false;


  bool isBranchcontainerselected=false;

  bool isInsideOneCompany=false;

  bool isBranchListOneItem=false;
  final storage = FlutterSecureStorage();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _mainBloc = BlocProvider.of(context);

    getdata();
  }

  /*getalertNotification(){
    _mainBloc.add(AlertNotificationEvents(token: token,vendorId: vendorid,branchId:branchid,arai:"nonarai",username:userName,displayStatus:"Y",pagenumber: pageNumber,pagesize: 10));
  }*/

  getdata() async {
   /* sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
      print("token ${token}");
    }
    if (sharedPreferences.getInt("VendorId") != null) {
      vendorid = sharedPreferences.getInt("VendorId")!;
    }
    if (sharedPreferences.getInt("BranchId") != null) {
      branchid = sharedPreferences.getInt("BranchId")!;
    }
    if (sharedPreferences.getString("Username") != null) {
      userName = sharedPreferences.getString("Username")!;
    }
    if (sharedPreferences.getString("VendorName") != null) {
      vendorName = sharedPreferences.getString("VendorName")!;
    }
    if (sharedPreferences.getString("BranchName") != null) {
      branchName = sharedPreferences.getString("BranchName")!;
    }
    if (sharedPreferences.getString("UserType") != null) {
      userType = sharedPreferences.getString("UserType")!;
    }
    superUser = sharedPreferences.getString("superUser")!;
*/




    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    print("token--**********---- ${token}");


    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);



    String? userNamee = await storage.read(key: 'Username');
    userName=userNamee!;

    String? vendorNamee = await storage.read(key: 'VendorName');
    vendorName=vendorNamee!;


    String? branchNamee = await storage.read(key: 'BranchName');
    branchName=branchNamee!;


    String? userTypee = await storage.read(key: 'UserType');
    userType=userTypee!;


    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;

    print("superUser----"+superUser.toString());
    print("UserType-----------"+userType.toString());
    selectedVendorid=vendorid;
    selectedbranchid=branchid;
    VendorName=vendorName;
    BranchName=branchName;
    print("branchid ${branchid}   Vendor id   ${vendorid}");

    print("" +
        vendorid.toString() +
        " " +
        branchid.toString() +
        " " +
        userName +
        " " +
        vendorName +
        " " +
        branchName +
        " " +
        userType);

    if (token != "" ||
        vendorid != 0 ||
        branchid != 0 ||
        vendorName != "" ||
        branchName != "") {
      getCompanylist();


      getBranchList(vendorid);

      getvehiclelist(branchid);
    }
  }

  applyFilter() {
    if (selectedVendorid == 0) {
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Please Select Vendor Name...!",
      );
    } else if (selectedbranchid == 0) {
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Please Select Branch Name...!",
      );
    } else if (selectedvehicleSrNolist.length == 0) {
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Please Select Vehicles...!",
      );
    } else {
      // Fluttertoast.showToast(
      //   toastLength: Toast.LENGTH_SHORT,
      //   timeInSecForIosWeb: 1,
      //   msg: "Success!",
      // );
      print("lengthhhhhhhhhh----"+selectedvehicleSrNolist.length.toString());
      for(int i=0;i<selectedvehicleSrNolist.length;i++)
        {
          String imeino=selectedvehicleSrNolist.elementAt(i);

          if(imeino=="ALL")
            {
              selectedvehicleSrNolist.removeAt(i);
            }

        }
      print("lengthhhhhhhhhh22222----"+selectedvehicleSrNolist.length.toString());

      print(selectedvehicleSrNolist[0]);
      if (isSearch) {
        print(" search");
        _mainBloc.add(SearchLiveTrackingFilterEvents(
            token: token,
            vendorId: selectedVendorid,
            branchId: selectedbranchid,
            araiNonarai: activeStatus ? "arai" : 'nonarai',
            vehicleSrNolist: selectedvehicleSrNolist,
            searchText: searchController.text));
      } else {
        print("not search");
        _mainBloc.add(LiveTrackingFilterEvents(
            token: token,
            vendorId: selectedVendorid,
            branchId: selectedbranchid,
            araiNonarai: activeStatus ? "arai" : 'nonarai',
            vehicleSrNolist: selectedvehicleSrNolist));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: MyColors.textColorCode,
          title: Text(
            "Filter".toUpperCase(),
          ),
          actions: [
            IconButton(
                onPressed: () {
                  /*for(int i=0;i<selectedalerttypeList.length;i++){
                  print(selectedalerttypeList[i].alertIndication);

                }
                for(int i=0;i<selectedvehicleSrNolist.length;i++){
                  print(selectedvehicleSrNolist[i].vehicleRegNo);

                }*/
                  Navigator.pop(context);
                },
                icon: const Icon(
                  // controller.page == 2
                  //?
                  Icons.close,
                  //  : Icons.help_outline,
                  size: 24,
                  color: MyColors.whiteColorCode,
                )),
            const SizedBox(
              width: 8.0,
            )
          ],
        ),
        backgroundColor: Colors.white,
        body: _alertNotification()

        // TabBarView(
        //     physics: const NeverScrollableScrollPhysics(),
        //     children: listScreens),
        );
  }

  _alertNotification() {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, {"FilterAlert": false});
        return false;
      },
      child: LoadingOverlay(
        isLoading: _isLoading,
        opacity: 0.5,
        color: Colors.white,
        progressIndicator: CircularProgressIndicator(
          backgroundColor: MyColors.appDefaultColorCode,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
        ),
        child: BlocListener<MainBloc, MainState>(
          listener: (context, state) {
            if (state is LiveTrackingFilterLoadingState) {
              setState(() {
                _isLoading = true;
              });
            } else if (state is LiveTrackingFilterLoadedState) {
              setState(() {
                _isLoading = false;
              });

              if (state.liveTrackingFilterResponse.succeeded!) {
                Navigator.pop(context, {
                  "LiveTrackingData": state.liveTrackingFilterResponse,
                  "SearchFilter": false,
                  "SelectedVehicleList": selectedvehicleSrNolist,
                  "araiNonarai": activeStatus ? "arai" : 'nonarai'
                });
              } else if (state.liveTrackingFilterResponse.succeeded == false) {
                print("Record Not Found for given input");
                Fluttertoast.showToast(
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                  msg: state.liveTrackingFilterResponse.message!,
                );
              }
            } else if (state is LiveTrackingFilterErrorState) {
              setState(() {
                _isLoading = false;
              });
              Fluttertoast.showToast(
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
                msg: "Something Went Wrong,Please try again",
              );
            } else if (state is SearchLiveTrackingFilterLoadingState) {
              setState(() {
                _isLoading = true;
              });
            } else if (state is SearchLiveTrackingFilterLoadedState) {
              print("entered in loaded state");
              setState(() {
                _isLoading = false;
              });
              if (state.liveTrackingFilterResponse.succeeded != null) {
                print("1");
                if (state.liveTrackingFilterResponse.succeeded!) {
                  print("2");

                  Navigator.pop(context, {
                    "LiveTrackingData": state.liveTrackingFilterResponse,
                    "SearchFilter": false,
                    "SelectedVehicleList": selectedvehicleSrNolist,
                  });
                } else {
                  print("3");

                  if (state.liveTrackingFilterResponse.message != null) {

                      print("4");
                    Fluttertoast.showToast(
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1,
                      msg: state.liveTrackingFilterResponse.message!,
                    );
                  }
                  else if(state.liveTrackingFilterResponse.errors != null)
                  {
                    print("5");

                    Fluttertoast.showToast(
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1,
                      msg: "Error",
                    );

                  }

                }
              }

              if (state.liveTrackingFilterResponse.errors != null){
                print("----"+ state.liveTrackingFilterResponse.errors.toString());
                Fluttertoast.showToast(
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                  msg: "VehicleRegNo field must be 10 digit in MH12AB0015 format",
                );

              }
            } else if (state is SearchLiveTrackingFilterErrorState) {
              print("entered in Error state");

              setState(() {
                _isLoading = false;
              });

                Fluttertoast.showToast(
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                  msg: "Error",
                );

            }
          },
          child: SingleChildScrollView(
            child: Padding(
              padding:
                  const EdgeInsets.all(0), //left: 8, top: 16.0, right: 8.0),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                        decoration: TextDecoration.underline,
                                        fontSize: 18),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      isapplybtnvisible = false;
                                      searchController.text = "";
                                      selectedVendorid = vendorid;
                                      selectedbranchid = branchid;
                                      selectedvehicleSrNolist.clear();
                                      activeStatus = false;
                                      selectedalerttypeList.clear();
                                      branchList.clear();
                                     // vehicleSrNolist.clear();
                                      _isChecked = List<bool>.filled(
                                          alerttypeList.length, false);
                                      _isvehicleChecked = List<bool>.filled(
                                          vehicleSrNolist.length, false);
                                      VendorName=vendorName;
                                      BranchName=branchName;
                                      getBranchList(vendorid);
                                      getvehiclelist(branchid);
                                    });
                                    // Navigator.pop(context,{"FilterAlert":false});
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
                              applyFilter();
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
                                        style: TextStyle(color: Colors.white)),
                                    onPressed: () {
                                      // print(selectedalerttypeList.length);
                                      // print(selectedvehicleSrNolist.length);
                                      applyFilter();
                                    })),
                          ),
                        ],
                      ),
                    ),
                    LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                        final boxWidth = constraints.constrainWidth();
                        const
                        dashWidth = 2.0;
                        final dashCount = (boxWidth / (2 * dashWidth)).floor();
                        return Flex(
                          children: List.generate(dashCount, (_) {
                            return const SizedBox(
                              width: dashWidth,
                              height: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: Colors.black),
                              ),
                            );
                          }),
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          direction: Axis.horizontal,
                        );
                      },
                    ),
                    const SizedBox(
                      height: 16.0,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                       /*   TextFormField(
                            controller: searchController,
                            validator: (value) {
                              if (value == "") {
                                return "Please Enter Username";
                              }
                            },
                            enabled: true, // to trigger disabledBorder
                            decoration: const InputDecoration(
                              isDense: true,
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey,
                              ),

                              hintText: "Search VehicleRegNo",

                              fillColor: Color(0xFFF2F2F2),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
                                borderSide:
                                    BorderSide(width: 1, color: Colors.grey),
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
                                borderSide:
                                    BorderSide(width: 0.3, color: Colors.grey),
                              ),
                              border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                    width: 0.5,
                                  )),
                              // errorBorder: OutlineInputBorder(
                              //     borderRadius:
                              //     BorderRadius.all(Radius.circular(4)),
                              //     borderSide: BorderSide(
                              //         width: 1,
                              //         color: MyColors.textBoxBorderColorCode)),
                              focusedErrorBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(4)),
                                  borderSide:
                                      BorderSide(width: 1, color: Colors.grey)),
                              // hintText: "HintText",
                              alignLabelWithHint: true,
                              hintStyle: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            // onChanged: _authenticationFormBloc.onPasswordChanged,
                            obscureText: false,
                            onChanged: (value) {
                              if (searchController.text.isEmpty) {
                                setState(() {
                                  isSearch = false;
                                });
                              } else {
                                setState(() {
                                  isSearch = true;
                                });
                              }
                            },
                          ),*/
                          /*  Align(
                            alignment: Alignment.topRight,
                            child: */
                         /* Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                      value: activeStatus,
                                      onChanged: (checkvalue) {
                                        setState(() {
                                          activeStatus = checkvalue!;
                                          print(checkvalue);
                                        });
                                      }),
                                  Text(
                                    "Active",
                                    // activeStatus ? "Read" : "Unread",
                                    style: TextStyle(
                                        fontSize: 20,
                                        color: MyColors.blackColorCode),
                                  )
                                ],
                              ),
                            ],
                          ),*/
                          // ),
                        /*  const SizedBox(
                            height: 16,
                          ),
                          const Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Text(
                              "Company",
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 22),
                            ),
                          ),
                          ListView.builder(
                              controller: vendorController,
                              shrinkWrap: true,
                              itemCount: vendorList.length,
                              itemBuilder: (context, index) {
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedVendorid =
                                          vendorList[index].vendorId!;
                                      selectedbranchid = 0;
                                      branchList.clear();
                                      getBranchList(
                                          vendorList[index].vendorId!);
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 10.0, top: 4, bottom: 4),
                                    child:
                                    Text(
                                      vendorList[index].vendorName!,
                                      style: TextStyle(fontSize: 18),
                                    ),
                                  ),
                                );
                              }),

                          const SizedBox(
                            height: 16,
                          ),
                          if (branchList.length != 0)
                            const Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Text(
                                "Branch",
                                style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22),
                              ),
                            ),
                          ListView.builder(
                              controller: branchController,
                              shrinkWrap: true,
                              itemCount: branchList.length,
                              itemBuilder: (context, index) {
                                return GestureDetector(
                                  onTap: () {
                                    print(branchList[index].branchId!);
                                    print(selectedVendorid);
                                    setState(() {
                                      vehicleSrNolist.clear();
                                      selectedbranchid =
                                          branchList[index].branchId!;
                                    });
                                    getvehiclelist(branchList[index].branchId!);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 10.0, top: 4, bottom: 4),
                                    child: Text(
                                      branchList[index].branchName!,
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ),
                                );
                              }),
                          // CheckboxListTile(
                          //   title: Text("All"), //    <-- label
                          //   value: false,
                          //   onChanged: (newValue) {},
                          //   dense: true,
                          //   controlAffinity: ListTileControlAffinity.leading,
                          //   contentPadding: EdgeInsets.all(0),
                          // ),
                          // CheckboxListTile(
                          //   title: Text("M-Tech LTD"), //    <-- label
                          //   value: false,
                          //   onChanged: (newValue) {},
                          //   dense: true,
                          //   controlAffinity: ListTileControlAffinity.leading,
                          //   contentPadding: EdgeInsets.all(0),
                          // ),
                          const SizedBox(
                            height: 16,
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          if (vehicleSrNolist.length != 0)
                            const Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Text(
                                "Vehicle",
                                style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22),
                              ),
                            ),
                          ListView.builder(
                              controller: vehicleController,
                              shrinkWrap: true,
                              itemCount: vehicleSrNolist
                                  .length *//*vehicleSrNoslist.length*//*,
                              itemBuilder: (context, position) {
                                return CheckboxListTile(
                                    title: Text(vehicleSrNolist[position]
                                        .vehicleRegNo!),
                                    value: _isvehicleChecked[position],
                                    onChanged: (val) {
                                      setState(() {
                                        _isvehicleChecked[position] = val!;
                                        print("---"+
                                            _isvehicleChecked[position].toString());

                                        if (_isvehicleChecked[position]) {
                                          print(
                                              vehicleSrNolist[position].imeino!);

                                          selectedvehicleSrNolist.add(
                                              vehicleSrNolist[position].imeino!);
                                          // selectedvehicleSrNolist.add(vehicleSrNolist[position]);
                                        } else {

                                          // selectedvehicleSrNolist.removeAt(position);
                                          selectedvehicleSrNolist.removeWhere(
                                              (item) =>
                                                  item ==
                                                  vehicleSrNolist[position]
                                                      .imeino!);

                                          // selectedvehicleSrNolist.removeWhere((item) => item.vehicleRegNo == vehicleSrNolist[position].vehicleRegNo);
                                        }
                                      });
                                    });
                              }),*/
                          // CheckboxListTile(
                          //   title: Text("Type"), //    <-- label
                          //   value: false,
                          //   onChanged: (newValue) {},
                          //   dense: true,
                          //   controlAffinity: ListTileControlAffinity.leading,
                          //   contentPadding: EdgeInsets.all(0),
                          // ),
                          // CheckboxListTile(
                          //   title: Text("Type"), //    <-- label
                          //   value: false,
                          //   onChanged: (newValue) {},
                          //   dense: true,
                          //   controlAffinity: ListTileControlAffinity.leading,
                          //   contentPadding: EdgeInsets.all(0),
                          // ),
                          // CheckboxListTile(
                          //   title: Text("Type"), //    <-- label
                          //   value: false,
                          //   onChanged: (newValue) {},
                          //   dense: true,
                          //   controlAffinity: ListTileControlAffinity.leading,
                          //   contentPadding: EdgeInsets.all(0),
                          // ),
                          // CheckboxListTile(
                          //   title: Text("Type"), //    <-- label
                          //   value: false,
                          //   onChanged: (newValue) {},
                          //   dense: true,
                          //   controlAffinity: ListTileControlAffinity.leading,
                          //   contentPadding: EdgeInsets.all(0),
                          // ),



                          Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Text(
                                      "Vendor Name",
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 22),
                                    ),
                                  ],
                                ),
                              )),
                          GestureDetector(
                            onTap: () {
                              if(isInsideOneCompany){
                                isVendorcontainerselected = false;

                              }else{
                                isVendorcontainerselected = true;

                              }
                              setState(() {});
                            },
                            child:
                            isInsideOneCompany?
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
                                  tileColor: MyColors.textFieldBackgroundColorCode,
                                leading: Text(VendorName ?? vendorName.toString()),
                               // enabled: false,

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
                                leading: Text(VendorName ?? vendorName.toString()),
                                trailing: Icon(Icons.keyboard_arrow_down),
                              ),
                            ),
                          ),
                          isVendorcontainerselected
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
                                        onTap: ()
                                        {
                                          isVendorcontainerselected = false;


                                          selectedVendorid = vendorList![index].vendorId;



                                          VendorName = vendorList![index]
                                              .vendorName
                                              .toString();
                                          setState(() {});
                                          print("VendorName---"+VendorName.toString());
                                          print("selectedVendorid---"+selectedVendorid.toString());
                                          branchList.clear();
                                          vehicleSrNolist.clear();
                                          BranchName="--Select--";
                                          vehiclename="--Select--";
                                          selectedvehicleSrNolist.clear();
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
                          Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10, bottom: 8),
                                child: Row(
                                  children: [
                                    Text(
                                      "Branch Name",
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 22),
                                    ),
                                  ],
                                ),
                              )),
                          GestureDetector(
                            onTap: () {
                              print("vendor Name---"+VendorName.toString());
                              if(VendorName==null || VendorName=="--Select--")
                              {
                                Fluttertoast.showToast(
                                  msg: "Please Select Vendor Name..!!!",
                                  toastLength: Toast.LENGTH_SHORT,
                                  timeInSecForIosWeb: 1,
                                );
                              }
                              else
                              {
                                if(isBranchListOneItem){
                                  isBranchcontainerselected = false;

                                }
                                else{
                                  isBranchcontainerselected = true;

                                }

                              }                  setState(() {});
                            },
                            child:
                            isBranchListOneItem
                                  ?
                            Container(

                              margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                              height: 50.0,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                border: Border.all(width: 1.0, color: Colors.grey),

                              ),

                              /*   height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*/
                              child: ListTile(
                                tileColor: MyColors.textFieldBackgroundColorCode,

                                leading: Text(BranchName??branchName.toString()),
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

                              /*   height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*/
                              child: ListTile(

                                leading: Text(BranchName??branchName.toString()),
                                trailing: Icon(Icons.keyboard_arrow_down),
                              ),
                            ),
                          ),
                          isBranchcontainerselected
                              ? Card(
                            elevation: 3.0,
                            child: Container(
                              height: 150.0,
                              width: double.infinity,
                              margin: EdgeInsets.only(left: 20.0, right: 20.0),
                              child: ListView.builder(
                                itemCount: branchList!.length,
                                itemBuilder: (BuildContext context, int index) {
                                  return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: GestureDetector(
                                        onTap: () {
                                          isBranchcontainerselected = false;

                                          selectedbranchid = branchList![index].branchId;

                                          BranchName = branchList![index]
                                              .branchName
                                              .toString();


                                          print("selectedbranchid---"+selectedbranchid.toString());
                                          //  osvfdata!.clear();
                                          setState(() {});

                                          getvehiclelist(branchList[index].branchId!);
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
                                          child: Text(branchList![index]
                                              .branchName
                                              .toString()),
                                        ),
                                      ));
                                },
                              ),
                            ),
                          )
                              : SizedBox(),

                          const SizedBox(
                            height: 16,
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          if (vehicleSrNolist.length != 0)
                            const Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Text(
                                "Vehicle",
                                style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22),
                              ),
                            ),
                          ListView.builder(
                              controller: vehicleController,
                              shrinkWrap: true,
                              itemCount: vehicleSrNolist
                                  .length /*vehicleSrNoslist.length*/,
                              itemBuilder: (context, position) {
                                return CheckboxListTile(
                                    title: Text(vehicleSrNolist[position]
                                        .vehicleRegNo!),
                                    value: _isvehicleChecked[position],
                                    onChanged: (val) {
                                setState(() {
                                if (vehicleSrNolist[position].vehicleRegNo.toString() == "ALL"){
                                // _selectAll= true;
                                //   _selectAll = val!;

                                if (val!) {
                                // _isvehicleChecked.clear();
                                selectedvehicleSrNolist.clear();
                                selectedalerttypeList.clear();
                                vehicleSrNolist.forEach((element) {
                                selectedvehicleSrNolist.add(element.imeino!);
                                // _isvehicleChecked[element.vsrNo!] = val!;
                                });
                                } else {
                                selectedvehicleSrNolist.clear();
                                selectedalerttypeList.clear();
                                /*vehicleSrNolist.forEach((element) {
                                          selectedvehicleSrNolist.add(element.vsrNo!);
                                          _isvehicleChecked[position] = val;*/
                                }

                                for (int i = 0; i < _isvehicleChecked.length; i++) {
                                _isvehicleChecked[i] = val;
                                }

                                }else{
                                  selectedvehicleSrNolist.add(vehicleSrNolist[position].imeino!);
                                  _isvehicleChecked[position] = val!;

                                  selectedvehicleSrNolist.removeWhere((item) => item == vehicleSrNolist[0].imeino!);
                                  _isvehicleChecked[0] = false;

                                 /* vehicleSrNolist.length==selectedvehicleSrNolist.length?
                                selectedvehicleSrNolist.removeWhere((item) => item == vehicleSrNolist[0].imeino!);
                                  _isvehicleChecked[0] = val!
                                      :"";*/


                                /*  if ( _isvehicleChecked[0] && _isvehicleChecked[position] && vehicleSrNolist[position].vehicleRegNo.toString() != "ALL"){
                                    selectedvehicleSrNolist.removeWhere(
                                            (item) =>
                                        item ==
                                            vehicleSrNolist[0]
                                                .imeino!);
                                    _isvehicleChecked[0] = val!;
                                  }*/
                                }

                                 });
                                },
                                );
                              }),

                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<String> getCompanylist() async {
    setState(() {
      _isLoading = true;
    });
    String url = Constant.getLiveTrackingCompanyUrl;

    print(url);
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );
    print(response.body);



    // vendorList=vendorResponseFromJson(response.body);
if(superUser=="Y") {
  vendorList = vendorResponseFromJson(response.body).data!;
  isInsideOneCompany=false;
}
else{
  print("vendorList.vendorid ---"+vendorid.toString());
  print("vendorList.vendorName ---"+vendorName.toString());

  VendorDatum v=new VendorDatum(vendorId: vendorid,vendorName: vendorName);
  vendorList.add(v);
  isInsideOneCompany=true;
  print("vendorList.length---"+vendorList.length.toString());
  print("vendorList.length---"+vendorList.first.vendorName.toString());

  print("Else---");
}
    setState(() {
      _isLoading = false;
    });

    return "Success";
  }

  Future<String> getBranchList(int selectedvendoid) async {
    setState(() {
      _isLoading = true;
    });
    String url =
        Constant.getLiveTrackingBranchUrl + "" + selectedvendoid.toString();

    print(url);
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );

    var resBody = json.decode(response.body);

    print(response.body);
    if (response.statusCode == 404) {
      setState(() {
        _isLoading = false;
      });
      print("Succeed value : ${resBody["succeeded"].toString()}");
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
      if(superUser=="Y")
        {
          print("ifffff");
          isBranchListOneItem=false;

        }
      else{
        print("ELSE_______________");

        isBranchListOneItem=true;

      }
    }

    return "Success";
  }

  Future<String> getvehiclelist(int selectedbranchid) async {
    try {
      setState(() {
        _isLoading = true;
      });
    //  https://vtsgpsapi.m-techinnovations.com/api/VTSLive/FillVehicleListIMEINo/14/130
     /* String url = Constant.alertFilterVehiclesrnoUrl +
          "" +
          selectedVendorid.toString() +
          "/" +
          selectedbranchid.toString();*/

      String url = "https://vtsgpsapi.m-techinnovations.com/api/VTSLive/FillVehicleListIMEINo/" +
          selectedVendorid.toString() +
          "/" +
          selectedbranchid.toString();
      print("get vehicle list----"+url);
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{
          'Authorization': "Bearer ${token}",
        },
      );
      print("get vehicle list---- response---"+response.body);
      var resBody = json.decode(response.body);

      if (response.statusCode == 404) {
        setState(() {
          _isLoading = false;
        });
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: resBody['message'],
        );
        vehicleSrNolist.clear();

      } else {
        setState(() {
          _isLoading = false;
          vehicleSrNolist.clear();
          vehicleSrNolist =
          VehicleResponseFromJson(response.body).data!;
          vehicleSrNolist.add(VehicleDatumm(vehicleRegNo: "ALL", imeino: "ALL"));
          // vehicleSrNolist=vehicleSrNolist.reversed.toList();       // not able to add ALL in starting so I have add this in last then reverse it
          vehicleSrNolist.sort((a, b) => a.vehicleRegNo!.compareTo(b.vehicleRegNo.toString()));    // sort list of vehicles
          _isvehicleChecked = List<bool>.filled(vehicleSrNolist.length, false);
        });

        // vehicleSrNoslist=resBody['data'];

        /* for(int i=0;i<resBody['data'].length;i++){
          vehicleSrNoslist.add(resBody['data']['vehicleRegNo']!);
        }
        print(vehicleSrNoslist.length);*/

        // vehicleSrNolist=vehicleFillSrNoResponseFromJson(response.body);

        /*for(int i=0;i<vehicleSrNoslist.length;i++){
          vehicleSrNoslist.add(vehicleSrNoslist[i]!);
        }
        if(vehicleSrNoslist.length!=0){
          _isvehicleChecked = List<bool>.filled(vehicleSrNoslist.length, false);
        }*/
      }
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
    }
    return "Success";
  }
}
