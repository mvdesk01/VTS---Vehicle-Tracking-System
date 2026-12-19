import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/alert_notification/fill_alert_notification_vehicle_response.dart';
import 'package:flutter_vts/model/filter/Vendor_response.dart';
import 'package:flutter_vts/model/filter/branch_response.dart';
import 'package:flutter_vts/model/report/vehicle_vsrno.dart';
import 'package:flutter_vts/model/report/vehicle_wise_twise_drivercode.dart';
import 'package:flutter_vts/model/vehicle/vehicle_Status_response.dart';
import 'package:flutter_vts/model/vehicle/vehicle_fill_response.dart';
import 'package:flutter_vts/model/vehicle_history/vehicle_history_filter_response.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VehicleStatusFilterScreen extends StatefulWidget {
  String fromdate;
  String fromTime;
  String todate;
  String toTime;

  VehicleStatusFilterScreen(
      {     Key? key,
        required this.fromdate,
        required this.fromTime,
        required this.todate,

        required this.toTime}) : super(key: key);

  @override
  State<VehicleStatusFilterScreen> createState() =>
      _VehicleStatusFilterScreenState();
}

class _VehicleStatusFilterScreenState extends State<VehicleStatusFilterScreen> {

  late String userName="";
  late bool isSearch = false;
  bool activeStatus = false;

  TextEditingController searchController=new TextEditingController();
  ScrollController vehicleStatusController=new ScrollController();
  ScrollController vehicleController=new ScrollController();

  late String vendorName="",branchName="",userType="";
 // late SharedPreferences sharedPreferences;
  late String token="";
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  late int branchid=0,vendorid=0;
  late int selectedVendorid=0,selectedbranchid=0;
  List<VendorDatum> vendorList=[];
  List<BranchDatum> branchList=[];
  ScrollController vendorController=new ScrollController();
  ScrollController branchController=new ScrollController();
  List<String> selectedvehicleSrNolist=[];
  List<String> selectedVehicleStatusList=[];
//  List<VehicleStatusResponse> vehicleStatuslisst=[];
  List<bool> _isChecked=[];

  List<String> vehicleStatusList=[];
  List<VehicleHistoryFilterDatum>? data=[];
  List<VehicleStatusDatum>? data1 = [];

  List<VehicleDatum>  vehicleSrNolist=[];
  List<bool> _isvehicleChecked=[];


  var vehiclename, vehicleid ,VendorName, BranchName;
  bool isVendorcontainerselected = false;
  //List list = [];
 // List<VehicleVSrNoData>? list = [];

  List<VehicleTwiseData>? osvfdata = [];

  bool isBranchcontainerselected=false;

  bool isInsideOneCompany=false;

  bool isBranchListOneItem=false;

  bool iscontainerselected = false;

  String selectedvehicleno = "";
  String superUser="";

  final storage = FlutterSecureStorage();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _mainBloc = BlocProvider.of(context);

    getdata();
  }
  getdata()async{
  /*  sharedPreferences = await SharedPreferences.getInstance();
    if(sharedPreferences.getString("auth_token")!=null){
      token=sharedPreferences.getString("auth_token")!;
      //print("token ${token}");

    }
    if(sharedPreferences.getInt("VendorId")!=null){
      vendorid=sharedPreferences.getInt("VendorId")!;
    }
    if(sharedPreferences.getInt("BranchId")!=null){
      branchid=sharedPreferences.getInt("BranchId")!;
    }
    if(sharedPreferences.getString("Username")!=null){
      userName=sharedPreferences.getString("Username")!;
    }
    if(sharedPreferences.getString("VendorName")!=null){
      vendorName=sharedPreferences.getString("VendorName")!;

    }
    if(sharedPreferences.getString("BranchName")!=null){
      branchName=sharedPreferences.getString("BranchName")!;
    }
    if(sharedPreferences.getString("UserType")!=null){
      userType=sharedPreferences.getString("UserType")!;
    }

*/


    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");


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






    selectedVendorid=vendorid;
    selectedbranchid=branchid;
    //superUser = sharedPreferences.getString("superUser")!;

    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;

    //print("superUser----"+superUser.toString());
        //print("branchid ${branchid}   Vendor id   ${vendorid}");

    //print(""+vendorid.toString()+" "+branchid.toString()+" "+userName+" "+vendorName+" "+branchName+" "+userType);


    if(token!="" || vendorid!=0 || branchid!=0 ||vendorName!="" || branchName!=""){
      getCompanylist();
     // getVehicleStatus();
      getBranchList(vendorid);
      getVehicleList(vendorid,branchid);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MyColors.textColorCode,
        centerTitle: true,
        title: Text("Filter".toUpperCase()),
        actions: [
          IconButton(
              onPressed: () {
                Navigator.pop(context,{"FilterAlert":false});

                // Navigator.pop(context);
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
      body: WillPopScope(
        onWillPop: () async {
          Navigator.pop(context, {"FilterAlert":false});
          return false;
        },
        child: LoadingOverlay(
          isLoading: _isLoading,
          //opacity: 0.5,
          color: Colors.white,
          progressIndicator: CircularProgressIndicator(
            backgroundColor: MyColors.appDefaultColorCode,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
          ),
          child: BlocListener<MainBloc, MainState>(
              listener: (context,state){
                if (state is VehicleHistoryFilterLoadingState) {
                  setState(() {
                    _isLoading = true;
                  });
                }else if (state is VehicleHistoryFilterLoadedState) {
                  setState(() {
                    _isLoading = false;
                  });
                  if(state.vehicleHistoryFilterResponse.succeeded!){
                    if(state.vehicleHistoryFilterResponse.data!=null){
                      data!.addAll(state.vehicleHistoryFilterResponse.data!);
                      Navigator.pop(context,{"VehicleHistoryFilterList":data,"SearchText":searchController.text,"SelectedVehicleStatusList":selectedVehicleStatusList,"SelectedVehicleList" : selectedvehicleSrNolist,"SearchFilter":false,"FilterPageNumber":2,"SelectedVendorId":selectedVendorid,"SelectedBranchId":selectedbranchid,"TotalFilterRecord":state.vehicleHistoryFilterResponse.totalRecords.toString()});
                    }

                  }else{
                    if(state.vehicleHistoryFilterResponse.message!=null){
                      Fluttertoast.showToast(
                        toastLength: Toast.LENGTH_SHORT,
                        timeInSecForIosWeb: 1,
                        msg: state.vehicleHistoryFilterResponse.message!,
                      );
                    }
                  }
                  }else if (state is VehicleHistoryFilterErrorState) {
                  setState(() {
                    _isLoading = false;
                  });
                }else if (state is VehicleHistorySearchFilterLoadingState) {
                  setState(() {
                    _isLoading = true;
                  });
                }else if (state is VehicleHistorySearchFilterLoadedState) {
                  setState(() {
                    _isLoading = false;
                  });
                  if(state.vehicleHistoryFilterResponse.succeeded!){
                    data!.addAll(state.vehicleHistoryFilterResponse.data!);
                    Navigator.pop(context,{"VehicleHistoryFilterList":data,"SearchText":searchController.text,"SearchFilter":true,"FilterPageNumber":2,"SelectedVehicleStatusList":selectedVehicleStatusList,"SelectedVehicleList" : selectedvehicleSrNolist,"SelectedVendorId":selectedVendorid,"SelectedBranchId":selectedbranchid,"TotalFilterRecord":state.vehicleHistoryFilterResponse.totalRecords.toString()});
                  }else{
                    if(state.vehicleHistoryFilterResponse.message!=null){
                      Fluttertoast.showToast(
                        toastLength: Toast.LENGTH_SHORT,
                        timeInSecForIosWeb: 1,
                        msg: state.vehicleHistoryFilterResponse.message!,
                      );
                    }
                  }
                }else if (state is VehicleHistorySearchFilterErrorState) {
                  setState(() {
                    _isLoading = false;
                  });
                }

          /*      if (state is VehicleVSrNoLoadingState) {
                  //print("Over speed enter in the loading sate");
                  const Center(
                    child: CircularProgressIndicator(),
                  );
                  setState(() {
                    _isLoading=true;

                  });
                }
                else if (state is VehicleVSrNoLoadedState) {

                  setState(() {
                    _isLoading=false;

                  });
                  if (state.vehiclevsrnoresponse.data != null) {
                    if(state.vehiclevsrnoresponse.succeeded ==true)
                    {
                      if (state.vehiclevsrnoresponse.data != null) {
                        //print("VehicleVSrNoLoadingState data is Loaded state");
                        osvfdata!.clear();
                        osvfdata!.addAll(state.vehiclevsrnoresponse.data!);
                        osvfdata!.removeAt(0);
                        // overspeedfilter!.addAll(state.overspeedFilter.data!);
                        osvfdata!.forEach((element) {
                          //print("VehicleVSrNoLoadingState element is Printed");
                        });
                      }
                    }
                    else{
                      iscontainerselected=false;
                    }
                  }
                }
                else if (state is VehicleVSrNoErorrState) {
                  //print("Something went Wrong  data VehicleVSrNoErorrState");
                  Fluttertoast.showToast(
                    msg: state.msg,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1,
                  );
                }*/


                if (state is VehicleWiseTWiseDriverCodeLoadingState) {
                  setState(() {
                    _isLoading=true;

                  });
                /*  const Center(
                    child: CircularProgressIndicator(),
                  );*/
                }
                else if (state is VehicleWiseTWiseDriverCodeLoadedState) {
                  if (state.dmfdriverCoderesponse.data != null) {
                    //print("overspeed vehicle filter data is Loaded state");
                    setState(() {
                      _isLoading=false;
                      osvfdata!.clear();
                      osvfdata!.addAll(state.dmfdriverCoderesponse.data!);
                      osvfdata!.removeAt(0);
                      //print("vehicle list lenght"+osvfdata!.length.toString());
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
                }
                else if (state is VehicleWiseTWiseDriverCodeErorrState) {
                  //print(
                  //    "Something went Wrong  data VehicleWiseTWiseDriverCodeErorrState");
                  Fluttertoast.showToast(
                    msg: state.msg,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1,
                  );
                }


                if (state is VehicleStatusLoadingState) {
                  setState(() {
                    _isLoading = true;
                  });
                }
                else if (state is VehicleStatusLoadedState) {
                  setState(() {
                    // data!.clear();
                    //_isLoading = false;
                    if (state.vehicleStatusResponse.totalRecords != null) {

                    }
                    if (state.vehicleStatusResponse.totalPages != null) {


                    }
                  });
                  if (state.vehicleStatusResponse.data != null) {
                    data1!.addAll(state.vehicleStatusResponse.data!);

                    //print("here is your data class---------->" + data!.length.toString());
                    setState(() {
                      _isLoading=false;

                    });
                    Navigator.pop(context,{"VehicleHistoryFilterList":data1,"FilterPageNumber":1,"SelectedVehicleList" : selectedvehicleno,"SelectedVendorId":selectedVendorid,"SelectedBranchId":selectedbranchid,"TotalFilterRecord":state.vehicleStatusResponse.totalRecords.toString(),"FromDate":widget.fromdate,"FromTime":widget.fromTime,"ToDate":widget.todate
                    ,"ToTime":widget.toTime,
                    });

                  }

                  if (state.vehicleStatusResponse.succeeded != null) {
                    if (!state.vehicleStatusResponse.succeeded) {
                      Fluttertoast.showToast(
                        msg: state.vehicleStatusResponse.message!,
                        toastLength: Toast.LENGTH_SHORT,
                        timeInSecForIosWeb: 1,
                      );
                      _isLoading=false;
                    }
                  }

                  // if (state.vehicleStatusResponse.data != null) {
                  //   if (state.vehicleStatusResponse.data!.length == 0) {
                  //     setState(() {
                  //       pageNumber = 1;
                  //       data!.clear();
                  //       isSearch = false;
                  //       isSearchClick = false;
                  //     });
                  //     Fluttertoast.showToast(
                  //       msg: "Search result not found",
                  //       toastLength: Toast.LENGTH_SHORT,
                  //       timeInSecForIosWeb: 1,
                  //     );
                  //   } else {
                  //     setState(() {

                  //       pageNumber++;
                  //     });
                  //   }
                  // }
                }
                else if (state is VehicleStatusErrorState) {
                  setState(() {
                    _isLoading = false;
                  });
                  Fluttertoast.showToast(
                    msg: state.msg,
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1,
                  );
                }

              },
              child: SingleChildScrollView(
               child: Padding(
                padding: const EdgeInsets.all(0), //left: 8, top: 16.0, right: 8.0),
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
                                    child: const Text("Filter",style: TextStyle(color: MyColors.blackColorCode,fontSize: 18),),
                                    onPressed: () {},
                                  ),
                                  TextButton(
                                    child: const Text("Clear",style: TextStyle(fontSize: 18)),
                                    onPressed: () {
                                      setState(() {
                                        isVendorcontainerselected=false;
                                        isBranchcontainerselected=false;
                                        iscontainerselected=false;

                                        searchController.text="";
                                        selectedVendorid=0;
                                        selectedbranchid=0;
                                        activeStatus=false;
                                        VendorName=vendorName;
                                        BranchName=branchName;
                                        vehiclename="--Select--";
                                        branchList.clear();
                                        vehicleSrNolist.clear();
                                        selectedVehicleStatusList.clear();
                                        //_isChecked = List<bool>.filled(vehicleStatuslisst.length, false);
                                        selectedvehicleSrNolist.clear();
                                        _isvehicleChecked = List<bool>.filled(vehicleSrNolist.length, false);
                                     osvfdata!.clear();
                                     getBranchList(vendorid);
                                     getVehicleList(vendorid, branchid);
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            Container(
                                height: 36,
                                width: 80,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(50.0),
                                    color: Colors.blue),
                                child: TextButton(
                                    child: const Text("Apply",
                                        style: TextStyle(color: Colors.white,fontSize: 18)),
                                    onPressed: () {
                                      // //print(selectedVehicleStatusList.length);
                                      applyFilter();

                                    })),
                          ],
                        ),
                      ),
                      LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints constraints) {
                          final boxWidth = constraints.constrainWidth();
                          const dashWidth = 2.0;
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
                           /* TextFormField(
                              controller:searchController,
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

                                hintText: "Search",
                                fillColor: Color(0xFFF2F2F2),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(4)),
                                  borderSide:
                                      BorderSide(width: 1, color: Colors.grey),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(4)),
                                  borderSide:
                                      BorderSide(width: 1, color: Colors.orange),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(4)),
                                  borderSide:
                                      BorderSide(width: 0.3, color: Colors.grey),
                                ),
                                border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(4)),
                                    borderSide: BorderSide(
                                      width: 0.5,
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
                              onChanged: (value){
                                if(searchController.text.isEmpty){
                                  setState(() {
                                    isSearch=false;
                                  });
                                }else{
                                  setState(() {
                                    isSearch=true;
                                  });
                                }
                              },
                            ),
                            const SizedBox(
                              height: 16,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              // crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Checkbox(
                                    value: activeStatus,
                                    onChanged: (checkvalue) {
                                      setState(() {
                                        activeStatus = checkvalue!;
                                        //print(checkvalue);
                                      });
                                    }),
                                Text(
                                  "Active",
                                  style: TextStyle(
                                      fontSize: 20, color: MyColors.blackColorCode),
                                )
                              ],
                            ),
*/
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
                                }
                                else{
                                  isVendorcontainerselected = true;
                                  iscontainerselected=false;
                                  isBranchcontainerselected=false;
                                }
                                setState(() {});
                              },
                              child:

                              /*  Container(
                      margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                      height: 50.0,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(width: 1.0, color: Colors.grey),

                      ),
                      *//* height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*//*
                      child: ListTile(
                        leading: Text(VendorName==null? "--Select--":VendorName.toString()),
                        trailing: Icon(Icons.keyboard_arrow_down),
                      ),
                    ),*/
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
                                  trailing:
                                  isVendorcontainerselected?
                                  IconButton(
                                    icon: Icon(
                                      Icons.keyboard_arrow_up,
                                    ),
                                    onPressed: () {
                                      isVendorcontainerselected = false;
                                      setState(() {});
                                    },
                                  )
                                      :

                                  IconButton(
                                    icon: Icon(
                                        Icons.keyboard_arrow_down),

                                    onPressed: () {
                                      isVendorcontainerselected = true;


                                      isBranchcontainerselected=false;
                                      setState(() {});
                                    },
                                  ),

                                ),

                              ),
                            ),
                            isVendorcontainerselected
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
                                          onTap: ()

                                          {
                                            isVendorcontainerselected = false;
                                              isBranchcontainerselected=false;
                                              iscontainerselected=false;

                                            selectedVendorid = vendorList![index].vendorId;



                                            VendorName = vendorList![index]
                                                .vendorName
                                                .toString();
                                            setState(() {});
                                            //print("VendorName---"+VendorName.toString());
                                            //print("selectedVendorid---"+selectedVendorid.toString());
                                            branchList.clear();
                                            // vehicleSrNolist.clear();
                                            BranchName="--Select--";
                                            vehiclename="--Select--";
                                          //  osvfdata!.clear();
                                            //selectedvehicleSrNoDetailslist!.clear();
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
                                //print("vendor Name---"+VendorName.toString());
                                if(VendorName==null)
                                {
                                  Fluttertoast.showToast(
                                    msg: "Please Select Vendor Name..!!!",
                                    toastLength: Toast.LENGTH_SHORT,
                                    timeInSecForIosWeb: 1,
                                  );
                                }
                                else
                                {
                                  //isBranchcontainerselected = true;

                                }                  setState(() {});
                              },
                              child:

                              /*  Container(

                      margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                      height: 50.0,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(width: 1.0, color: Colors.grey),

                      ),

                      *//*   height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*//*
                      child: ListTile(
                        leading: Text(BranchName==null? "--select--":BranchName.toString()),
                        trailing: Icon(Icons.keyboard_arrow_down),
                      ),
                    ),*/



                              isBranchListOneItem?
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
                                  leading: Text(BranchName ?? branchName.toString()),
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
                                  leading: Text(BranchName ?? branchName.toString()),
                                  trailing:
                                  isBranchcontainerselected?
                                  IconButton(
                                    icon: Icon(
                                      Icons.keyboard_arrow_up,
                                    ),
                                    onPressed: () {
                                      isBranchcontainerselected = false;
                                      setState(() {});
                                    },
                                  )
                                      :

                                  IconButton(
                                    icon: Icon(
                                        Icons.keyboard_arrow_down),

                                    onPressed: () {
                                      isBranchcontainerselected = true;
                                        iscontainerselected=false;


                                      isVendorcontainerselected=false;
                                      setState(() {});
                                    },
                                  ),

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
                                            iscontainerselected=false;
                                            isVendorcontainerselected=false;
                                            selectedbranchid = branchList![index].branchId;
                                            BranchName = branchList![index]
                                                .branchName
                                                .toString();

                                            _mainBloc.add(AllBranchNamesEvents(token: token,vendorId:  selectedVendorid,branchId: selectedbranchid));
                                            osvfdata!.clear();

                                              getVehicleList(selectedVendorid,selectedbranchid);

                                            //print("selectedbranchid---"+selectedbranchid.toString());
                                            setState(() {});
                                            //    selectedvehicleSrNoDetailslist.clear();

                                            // getusers();
                                            //getvehiclelist();
                                            isVendorcontainerselected=false;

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





                            Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 10, bottom: 8),
                                  child: Row(
                                    children: [
                                      Text(
                                        "Select Vehicle",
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
                                //print("BranchName"+BranchName.toString());
                                if(BranchName==null || BranchName== "-Select--")
                                {
                                  Fluttertoast.showToast(
                                    msg: "Please Select Branch Name..!!!",
                                    toastLength: Toast.LENGTH_SHORT,
                                    timeInSecForIosWeb: 1,
                                  );
                                }
                                /*  else if( iscontainerselected==false)
                  {
                    // iscontainerselected = true;
                    Fluttertoast.showToast(
                      msg: "Vehicle record not found for provided Vendor ",
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1,
                    );
                  }*/
                                else{
                                  iscontainerselected=true;
                                  isBranchcontainerselected=false;
                                  isVendorcontainerselected=false;


                                }                 setState(() {});
                              },

                              child: Container(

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



                                child:

                                ListTile(
                                  leading: Text(vehiclename ?? "--select--"),
                                  trailing:


                                  iscontainerselected?
                                  IconButton(
                                    icon: Icon(
                                      Icons.keyboard_arrow_up,
                                    ),
                                    onPressed: () {
                                      iscontainerselected = false;
                                      setState(() {});
                                    },
                                  )
                                      :

                                  IconButton(
                                    icon: Icon(
                                        Icons.keyboard_arrow_down),

                                    onPressed: () {
                                      iscontainerselected = true;
                                      isBranchcontainerselected=false;
                                      isVendorcontainerselected=false;
                                      setState(() {});
                                    },
                                  ),),
                              ),
                            ),
                            iscontainerselected
                                ?
                            Card(
                              elevation: 3.0,
                              child: Container(
                                height: 150.0,
                                width: double.infinity,
                                margin: EdgeInsets.only(left: 20.0, right: 20.0),
                                child: ListView.builder(
                                  itemCount: osvfdata!.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    return Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: GestureDetector(
                                          onTap: () {
                                            iscontainerselected = false;
                                            isBranchcontainerselected=false;
                                            isVendorcontainerselected=false;

                                            var data= osvfdata![index].imeino;
                                            if(data=="ALL" )
                                            {
                                              for(int i=1;i<osvfdata!.length;i++){

                                               // vvehicleid.add(vehicleid);
                                           //     //print("vehicleid length----------"+vvehicleid.length.toString());

                                                //vehicleid.add("vehicleId",osvfdata!.elementAt(i).vsrNo);
                                              }
                                              //print("vehicleid length----------"+vehicleid.length.toString());
                                            }else{

                                          //    selectedvehicleSrNolist.clear();

                                            //  vvehicleid.add(vehicleid);

                                           //   //print("vehicleid length----------"+vvehicleid.length.toString());
                                           //   selectedvehicleSrNolist.add(osvfdata![index].imeino!);


                                            }

                                            selectedvehicleno =
                                                osvfdata![index].vehicleRegNo!;

                                            //print("selectedvehicleno-------"+selectedvehicleno.toString());

                                            vehiclename = osvfdata![index]
                                                .vehicleRegNo
                                                .toString();
                                            setState(() {});
                                          },
                                          child: SizedBox(
                                            height: 40.0,
                                            width: 50.0,
                                            child: Text(osvfdata![index]
                                                .vehicleRegNo
                                                .toString()),
                                          ),
                                        ));
                                  },
                                ),
                              ),
                            )
                                : SizedBox(),


                           /* const Padding(
                              padding: EdgeInsets.only(left: 8.0),
                              child: Text(
                                "Status",
                                style: TextStyle(
                                    color: Colors.black, fontWeight: FontWeight.bold,fontSize: 18),
                              ),
                            ),
                            ListView.builder(
                                controller: vehicleStatusController,
                                shrinkWrap: true,
                                itemCount: vehicleStatuslisst.length,
                                itemBuilder: (context,position){
                                  return CheckboxListTile(
                                      title: Text(vehicleStatuslisst[position].status!),
                                      value: _isChecked[position],
                                      onChanged: (val){
                                        setState(() {
                                          _isChecked[position]=val!;
                                          if(_isChecked[position]){
                                            selectedVehicleStatusList.add(vehicleStatuslisst[position].status!.toString());
                                          }else{
                                            selectedVehicleStatusList.removeWhere((item) => item == vehicleStatuslisst[position].status!);
                                          }

                                        });
                                      });
                                }
                            ),
                            *//*CheckboxListTile(
                              title: const Text("Running"), //    <-- label
                              value: false,
                              onChanged: (newValue) {},
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.all(0),
                            ),
                            CheckboxListTile(
                              title: const Text("Idle"), //    <-- label
                              value: false,
                              onChanged: (newValue) {},
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.all(0),
                            ),
                            CheckboxListTile(
                              title: const Text("Stop"), //    <-- label
                              value: false,
                              onChanged: (newValue) {},
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.all(0),
                            ),
                            CheckboxListTile(
                              title: const Text("Parking"), //    <-- label
                              value: false,
                              onChanged: (newValue) {},
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.all(0),
                            ),
                            CheckboxListTile(
                              title: const Text("Over Speed"), //    <-- label
                              value: false,
                              onChanged: (newValue) {},
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.all(0),
                            ),
                            CheckboxListTile(
                              title: const Text("In-Active"), //    <-- label
                              value: false,
                              onChanged: (newValue) {},
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.all(0),
                            ),
                            CheckboxListTile(
                              title: const Text("No Data"), //    <-- label
                              value: false,
                              onChanged: (newValue) {},
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: const EdgeInsets.all(0),
                            ),
                            const SizedBox(
                              height: 16,
                            ),*//*
                            vendorList.length==0 ? Container() : const Padding(
                              padding: EdgeInsets.only(left: 8.0,bottom: 10),
                              child: Text(
                                "Company",
                                style: TextStyle(
                                    color: Colors.black, fontWeight: FontWeight.bold,fontSize: 18),
                              ),
                            ),
                            ListView.builder(
                                controller: vendorController,
                                shrinkWrap: true,
                                itemCount: vendorList.length,
                                itemBuilder: (context,index){
                                  return GestureDetector(
                                    onTap: (){
                                      setState(() {
                                        selectedVendorid=vendorList[index].vendorId!;
                                        selectedbranchid=0;
                                        branchList.clear();
                                        getBranchList(vendorList[index].vendorId!);
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 10.0,top: 4,bottom: 4),
                                      child: Text(vendorList[index].vendorName!,style: TextStyle(fontSize: 18),),
                                    ),
                                  );
                                }
                            ),
                            branchList.length==0 ? Container() : const Padding(
                              padding: EdgeInsets.only(top:10,left: 8.0,bottom: 10),
                              child: Text(
                                "Branch",
                                style: TextStyle(
                                    color: Colors.black, fontWeight: FontWeight.bold,fontSize: 18),
                              ),
                            ),
                            ListView.builder(
                                controller: branchController,
                                shrinkWrap: true,
                                itemCount: branchList.length,
                                itemBuilder: (context,index){
                                  return GestureDetector(
                                    onTap: (){
                                      setState(() {
                                        _isLoading=true;
                                      });
                                      //print(branchList[index].branchId!);
                                      //print(selectedVendorid);
                                      setState(() {
                                        vehicleSrNolist.clear();
                                        selectedvehicleSrNolist.clear();
                                        selectedbranchid=branchList[index].branchId!;
                                        if(selectedbranchid!=0){
                                          // _isLoading=false;
                                          _loaderTime();
                                        }
                                        getvehiclelist(branchList[index].branchId!);

                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 10.0,top: 4,bottom: 4),
                                      child: Text(branchList[index].branchName!,style: TextStyle(fontSize: 16),),
                                    ),
                                  );
                                }
                             ),
                            const SizedBox(
                              height: 16,
                            ),
                            if(vehicleSrNolist.length!=0) const Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Text(
                                "Vehicle",
                                style: TextStyle(
                                    color: Colors.black, fontWeight: FontWeight.bold,fontSize: 22),
                              ),
                            ),
                            ListView.builder(
                                controller: vehicleController,
                                shrinkWrap: true,
                                itemCount: vehicleSrNolist.length*//*vehicleSrNoslist.length*//*,
                                itemBuilder: (context,position){
                                  return CheckboxListTile(
                                      title: Text(vehicleSrNolist[position].vehicleRegNo!),
                                      value: _isvehicleChecked[position],
                                      onChanged: (val){
                                        setState(() {
                                          _isvehicleChecked[position]=val!;
                                          if(_isvehicleChecked[position]){
                                            //print(vehicleSrNolist[position].vsrNo!);
                                            selectedvehicleSrNolist.add(vehicleSrNolist[position].vsrNo!);
                                          }else{
                                            selectedvehicleSrNolist.removeWhere((item) => item == vehicleSrNolist[position].vsrNo!);
                                          }

                                        });
                                      });
                                }
                            ),*/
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
      ),

      // TabBarView(
      //     physics: const NeverScrollableScrollPhysics(),
      //     children: listScreens),
    );
  }

  _loaderTime() async{
    await Future.delayed(const Duration(seconds: 1), (){
      setState(() {
        _isLoading=false;
      });
    });
  }

  applyFilter(){
    //print("selectedvehicleno-------apply button--"+selectedvehicleno.toString());
    if(selectedVendorid==0){
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Please Select Company Name...!",
      );
    }else if(selectedbranchid==0){
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Please Select Branch Name...!",
      );
    }else if(selectedvehicleno==""){
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Please Select Vehicle Numbers...!",
      );
    }else{
      // Fluttertoast.showToast(
      //   toastLength: Toast.LENGTH_SHORT,
      //   timeInSecForIosWeb: 1,
      //   msg: "success",
      // );
      if(isSearch){
        //print(" search");
       // _mainBloc.add(VehicleHistorySearchFilterEvents(token:token,vendorId:selectedVendorid, branchId: selectedbranchid, araiNoarai: activeStatus ? 'arai' : "nonarai",fromDate:widget.fromdate,formTime:widget.fromTime,toDate:widget.todate,toTime:widget.toTime ,vehicleStatusList:selectedVehicleStatusList,vehicleList:selectedvehicleSrNolist,searchText:searchController.text,pageNumber:1 ,pageSize:10, ));
      }else{
        //print("not search");
      //  _mainBloc.add(VehicleHistoryFilterEvents(token:token,vendorId:selectedVendorid, branchId: selectedbranchid, araiNoarai: activeStatus ? "arai" :'nonarai',fromDate:widget.fromdate,formTime:widget.fromTime,toDate:widget.todate,toTime:widget.toTime ,vehicleStatusList:selectedVehicleStatusList,vehicleList: selectedvehicleSrNolist,pageNumber:1 ,pageSize:10, ));
       // _mainBloc.add(VehicleHistoryFilterEvents(token:token,vendorId:selectedVendorid, branchId: selectedbranchid, araiNoarai: "arai" ,fromDate:widget.fromdate,
        // formTime:widget.fromTime,toDate:widget.todate,toTime:widget.toTime ,
        // vehicleStatusList:selectedVehicleStatusList,vehicleList: selectedvehicleSrNolist,pageNumber:1 ,pageSize:10, ));
        _mainBloc.add(VehicleSatusEvents(
            token: token,
            vendorId: selectedVendorid,
            branchId: selectedbranchid,
            araiNoarai: "arai",
            fromDate: widget.fromdate,
            toDate: widget.todate,
            formTime: widget.fromTime,
            toTime: widget.toTime ,
            vehicleRegno: selectedvehicleno,
            pageNumber: 1,
            pageSize: 200));
      }
    }

  }


  Future<String> getCompanylist() async {
    setState(() {
      _isLoading = true;
    });
    String url = Constant.getLiveTrackingCompanyUrl;

    //print(url);
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );
    //print(response.body);



    // vendorList=vendorResponseFromJson(response.body);
    if(superUser=="Y") {
      vendorList = vendorResponseFromJson(response.body).data!;
      isInsideOneCompany=false;
    }
    else{
      //print("vendorList.vendorid ---"+vendorid.toString());
      //print("vendorList.vendorName ---"+vendorName.toString());

      VendorDatum v=new VendorDatum(vendorId: vendorid,vendorName: vendorName);
      vendorList.add(v);
      isInsideOneCompany=true;
      //print("vendorList.length---"+vendorList.length.toString());
      //print("vendorList.length---"+vendorList.first.vendorName.toString());

      //print("Else---");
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
      if(superUser=="Y")
      {
        //print("ifffff");
        isBranchListOneItem=false;

      }
      else{
        //print("ELSE_______________");

        isBranchListOneItem=true;

      }
    }

    return "Success";
  }



  getVehicleList(vendorid,branchid)
  {
    _mainBloc.add(VehiclewiseTimewiseDrivercode(
        token: token, vendorId: vendorid, branchId: branchid));

    _mainBloc.add(VehicleVSrNoEvent(token: token, vendorId: vendorid, branchId: branchid));

  }
}
