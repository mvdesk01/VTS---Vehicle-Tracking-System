import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/alert/vehicle_fill_srno_response.dart';
import 'package:flutter_vts/model/user/create_user/add_user_request.dart';
import 'package:flutter_vts/model/user/create_user/assign_menu_list_response.dart';
import 'package:flutter_vts/screen/profile/profile_detail/profile_detail_screen.dart';
import 'package:flutter_vts/screen/utility/adduser/multi_select_assign_menu_list.dart';
import 'package:flutter_vts/screen/utility/adduser/multi_select_user_vehicle.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:flutter_vts/util/custome_dialog.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:email_validator/email_validator.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_vts/model/user/create_user/get_all_create_user_response.dart';
import 'package:flutter_vts/model/user/create_user/search_created_user_response.dart';
import 'package:snippet_coder_utils/FormHelper.dart';
import 'package:file_picker/file_picker.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

import '../../../model/filter/Vendor_response.dart';
import '../../../model/filter/branch_response.dart';
import 'package:crypto/crypto.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../HttpClientManager.dart';

class AddUserScreen extends StatefulWidget {
  int flag;
  Datum datum;
  Data searchData;
  bool searchText;
  AddUserScreen({Key? key,required this.flag,required this.searchText,required this.datum,required this.searchData}) : super(key: key);

  @override
  _AddUserScreenState createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  String dropdownvalue = 'Item 1';
  ScrollController selectedVehicleItemsController=new ScrollController();
  ScrollController selectedassignItemsController=new ScrollController();

  TextEditingController _useridcontroller = new TextEditingController();
  TextEditingController _vendorNamecontroller = new TextEditingController();
  TextEditingController _branchNamecontroller = new TextEditingController();
  TextEditingController _vehicleNumbercontroller = new TextEditingController();
  TextEditingController _userNamecontroller = new TextEditingController();
  TextEditingController _emailidcontroller = new TextEditingController();
  TextEditingController _fromdatecontroller = new TextEditingController();
  TextEditingController _todatecontroller = new TextEditingController();
  TextEditingController _passwordcontroller = new TextEditingController();
  TextEditingController _confirmpasswordcontroller = new TextEditingController();
  TextEditingController _currentOdometercontroller = new TextEditingController();

  // static String vehicle = r'^[A-Z]{2}\s[0-9]{1,2}\s[A-Z]{1,2}\s[0-9]{1,4}$';
  static String vehicle = r'^[A-Z]{2}[0-9]{1,2}[A-Z]{1,2}[0-9]{1,4}$';
  static final  validCharacters = RegExp(r'^[a-zA-Z0-9]+$');
  late String encryptedPassword = "";
  late String token = "";
  bool activeStatus = false;
  bool isvendoresf=false;
  var vendoreSr;
  String decrypted='';
  var osvfvendorelist;
  var osvfbranchlist="";
  bool isbranchsf=false;
  int brancfSr=0;
 // int branchId=0;
  List<VendorDatum> vendorList = [];
  List<BranchDatum> branchList = [];
  late String profileImageIUrl = "";
  late String filename = "";
  late String pickfile = "";
  File? uploadFile;
  PlatformFile? file;
  late bool _isUpload = false;

  FilePickerResult? result;
  static String character = r'^[A-Z]$';

  RegExp regexvehicle = new RegExp(vehicle);
  RegExp regexcharacter = new RegExp(character);

  // List of items in our dropdown menu
  String vehicletypedropdownvalue = 'Select';
  String tilldate='',fromDate='';
  var items = [
    'Item 1',
    'Item 2',
    'Item 3',
    'Item 4',
    'Item 5',
  ];
  late String path="";

  var vehicletypeitems = [
    'Select',
    '2Wheeler',
    '3Wheeler',
    'BUS',
    'TRUCK'
  ];
  late bool _isLoading = false;
  List<profileDatum>? profiledata=[];
  List data = [];
  List driverData = [];
  List deviceData = [];
  List<VehicleList> vehicleList=[];
  List<MenuList> menuList=[];
  List<MenuList> selectedmenuList=[];

  // List<VehicleFillSrNoResponse> vehicleSrNolist=[];
  List<VehicleDatums> vehicleSrNolist=[];

  List<VehicleList> selectedvehicleIDlist=[];
  // List<VehicleFillResponse> vehiclelist = [];
  List<String> list = [];
  String vehicledropdown = "";
  List<String> vehicleno=[];
  List<String> Imeino=[];
  List<AssignMenuDatum> assignmenulist=[];
  List<String> assignallmenulist = [];

  final storage = FlutterSecureStorage();

  late var vehicleresult;
  late var assignMenuresult;

  // List<VehicleFillResponse> selectedvehiclelist = [];
  DateTime now = new DateTime.now();

  late int vehicleid = 0,
      userTypeid = 0,
      deviceid = 0;
  late MainBloc _mainBloc;
  String superUser="";

  String vehicletypedropdown = '';
  String userTypedropdown = '';
  String deviceNamedropdown = '';
  String selectedUserType="";
  String profileimage='';
 // late SharedPreferences sharedPreferences;
  late String userName = "";
  late String vendorName = "",
      branchName = "",
      userType = "";
  late int branchid = 0,
      vendorid = 0;
  var profileDocumentEncoded;
  late String _rcDocumentfileName = "",
      _insuranceDocumentfileName = "",
      _pucDocumentfileName = "",
      _otherDocumentfileName = "";
  DateTime toselectedDate = DateTime.now();
  DateTime fromselectedDate = DateTime.now();
  Random random = new Random();
  int randomNumber=0;

  bool isInsideOneCompany=false;

  bool isBranchListOneItem=false;

  bool isVisiblePassword=false;

  bool checkpasswordsearch=false;

  bool checkpasswordedit=false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _mainBloc = BlocProvider.of(context);
 //   firsstdata();

    getdata();

    /*String credentials = "Techno@5421&";
      Codec<String, String> stringToBase64 = utf8.fuse(base64);
      String encoded = stringToBase64.encode(credentials);      // dXNlcm5hbWU6cGFzc3dvcmQ=
      //print('Password: $encoded');

      String decodedd = stringToBase64.decode(encoded);
      //print('Decoded2: $decodedd');*/

    if(widget.flag==2){
      if(widget.searchText){

        _passwordcontroller.text=widget.searchData.userPwd.toString();
        _confirmpasswordcontroller.text=widget.searchData.userPwd.toString();
        _useridcontroller.text=widget.searchData.userId.toString();
        _userNamecontroller.text=widget.searchData.userName.toString();
        _emailidcontroller.text=widget.searchData.emailId.toString();
        _fromdatecontroller.text=widget.searchData.validFrom!.day.toString()+"-"+widget.searchData.validFrom!.month.toString()+"-"+widget.searchData.validFrom!.year.toString();
        _todatecontroller.text=widget.searchData.validTill!.day.toString()+"-"+widget.searchData.validTill!.month.toString()+"-"+widget.searchData.validTill!.year.toString();
        fromDate=widget.searchData.validFrom!.year.toString()+"-"+widget.searchData.validFrom!.month.toString()+"-"+widget.searchData.validFrom!.day.toString();
        tilldate=widget.searchData.validTill!.year.toString()+"-"+widget.searchData.validTill!.month.toString()+"-"+widget.searchData.validTill!.day.toString();
        vendoreSr=widget.searchData.vendorSrNo!;
        brancfSr=widget.searchData.branchSrNo!;
        vendorid=vendoreSr;
        branchid=brancfSr;
        vendorName=widget.searchData.vendorName!;

        osvfvendorelist=widget.searchData.vendorName;
        osvfbranchlist=widget.searchData.branchName!;
        setState(() {
          checkpasswordedit=true;

          selectedUserType=widget.searchData.userType!;
          // userTypeid=widget.searchData.userId!;
          fromselectedDate=widget.searchData.validFrom!;
          toselectedDate=widget.searchData.validTill!;
          userTypeid=widget.searchData.userTypeId!;

        });

        for(int i=0;i<widget.searchData.vehicleList!.length;i++){
          selectedvehicleIDlist.add(VehicleList(vehicleId: widget.searchData.vehicleList![i].vehicleId!,vehicleRegNo: widget.searchData.vehicleList![i].vehicleRegNo!));
        }
        for(int i=0;i<widget.searchData.menuList!.length;i++){
          selectedmenuList.add(MenuList(menuId: widget.searchData.menuList![i].menuId!,menuCaption: widget.searchData.menuList![i].menuCaption!));
        }
        if(widget.searchData.acFlag=='Active'){
          setState(() {
            activeStatus=true;
          });
        }else{
          setState(() {
            activeStatus=false;
          });
        }
      }else{

        //print( "password  " +widget.datum.userPwd.toString());
        //print( "decrypted  " +decrypted.toString());
        //print("vendorname..."+widget.datum.vendorName!.toString());
        //  //print("profileDocumentEncoded."+profileDocumentEncoded);
        // //print("profileDocumentEncoded.."+widget.datum.image!);
        _passwordcontroller.text=widget.datum.userPwd.toString();
        _confirmpasswordcontroller.text=widget.datum.userPwd.toString();
        //print(widget.datum.userPwd);
        _useridcontroller.text=widget.datum.userId.toString();
        _userNamecontroller.text=widget.datum.userName.toString();
        _emailidcontroller.text=widget.datum.emailId.toString();
        _fromdatecontroller.text=widget.datum.validFrom!.day.toString()+"-"+widget.datum.validFrom!.month.toString()+"-"+widget.datum.validFrom!.year.toString();
        _todatecontroller.text=widget.datum.validTill!.day.toString()+"-"+widget.datum.validTill!.month.toString()+"-"+widget.datum.validTill!.year.toString();
        fromDate=widget.datum.validFrom!.year.toString()+"-"+widget.datum.validFrom!.month.toString()+"-"+widget.datum.validFrom!.day.toString();
        tilldate=widget.datum.validTill!.year.toString()+"-"+widget.datum.validTill!.month.toString()+"-"+widget.datum.validTill!.day.toString();
        selectedUserType=widget.datum.userType!;
        osvfvendorelist=widget.datum.vendorName!;
        osvfbranchlist =widget.datum.branchName!;
        vendoreSr=widget.datum.vendorSrNo!;
        brancfSr=widget.datum.branchSrNo!;
        vendorName=widget.datum.vendorName!;
        osvfvendorelist=widget.datum.vendorName;
        osvfbranchlist=widget.datum.branchName!;
        // userTypeid=widget.datum.userId!;
        setState(() {
          checkpasswordedit=true;

          fromselectedDate=widget.datum.validFrom!;
          toselectedDate=widget.datum.validTill!;
          userTypeid=widget.datum.userTypeId!;
        });

        for(int i=0;i<widget.datum.vehicleList!.length;i++){
          selectedvehicleIDlist.add(VehicleList(vehicleId: widget.datum.vehicleList![i].vehicleId!,vehicleRegNo: widget.datum.vehicleList![i].vehicleRegNo!));
        }
        for(int i=0;i<widget.datum.menuList!.length;i++){
          selectedmenuList.add(MenuList(menuId: widget.datum.menuList![i].menuId!,menuCaption: widget.datum.menuList![i].menuCaption!));
        }

        if(widget.datum.acFlag=='Active'){
          setState(() {
            activeStatus=true;
          });
        }else{
          setState(() {
            activeStatus=false;
          });
        }
        // _passwordcontroller.text=widget.datum.userPwd.toString();
      }
    }else{
      /* randomNumber = random.nextInt(100); // from 0 upto 99 included
      //print('Random number ${randomNumber}');
      if(randomNumber!=0){
        _useridcontroller.text=randomNumber.toString();
      }*/
    }
  }


  getdata() async {
    /*sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
    }
    if (sharedPreferences.getString("Username") != null) {
      userName = sharedPreferences.getString("Username")!;
    }
    superUser = sharedPreferences.getString("superUser")!;
    //print("superUser----"+superUser.toString());
    vendorName = sharedPreferences.getString("VendorName")!;
    branchName = sharedPreferences.getString("BranchName")!;
    userType = sharedPreferences.getString("UserType")!;
    vendorid = sharedPreferences.getInt("VendorId")!;
    branchid = sharedPreferences.getInt("BranchId")!;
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


    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;


    osvfvendorelist=vendorName;
    osvfbranchlist=branchName;
    vendoreSr=vendorid;
    brancfSr=branchid;
    if (userType != "") {
      _vendorNamecontroller.text = vendorName;
      _branchNamecontroller.text = branchName;
    }
    getCompanylist();
    getvehiclelist();
    getBranchList(vendorid);
    // getprofiledetails();

    // getUserlist();

    if (token != "") {
      if(widget.flag==1){
        _mainBloc.add(SerialNumberEvents(token: token,apiName:"Users/GetMaxId" ));
      }else{
        getUserlist();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("ADD USER"),
      ),
      body: _adduser(),
      bottomNavigationBar: BottomAppBar(
        child: SizedBox(
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  _vehicleNumbercontroller.clear();
                  _userNamecontroller.clear();
                  _emailidcontroller.clear();
                  _currentOdometercontroller.clear();
                  _fromdatecontroller.clear();
                  _todatecontroller.clear();
                  _passwordcontroller.clear();
                  _confirmpasswordcontroller.clear();
                  list.clear();
                  osvfvendorelist=vendorName;
                  osvfbranchlist=branchName;
                  vendorid=vendorid;
                  branchid=branchid;
                  getBranchList(vendorid);
                  getvehiclelist();
                  setState(() {
                    profileImageIUrl='';
                    selectedvehicleIDlist.clear();
                    selectedmenuList.clear();
                    selectedUserType="";
                    userTypedropdown="";
                    userTypeid=0;

                    activeStatus=false;
                  });

                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.phonelink_erase_rounded,
                      color: MyColors.text4ColorCode,),
                    Text("Clear", style: TextStyle(
                        color: MyColors.text4ColorCode,
                        decoration: TextDecoration.underline,
                        fontSize: 20)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.close, size: 25, color: MyColors.text4ColorCode),
                    Text("Cancel", style: TextStyle(
                        color: MyColors.text4ColorCode,
                        decoration: TextDecoration.underline,
                        fontSize: 20),),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  // //print(fromDate);
                  // //print(tilldate);
                  //   //print(fromselectedDate);
                  // //print(profileDocumentEncoded);

                  _validation();
                  //  firstdata();

                  /*for(int i=0;i<selectedvehicleIDlist.length;i++) {
                    //print(selectedvehicleIDlist[i].vehicleId);
                  }*/
                  // //print(selectedmenuList);

                  // CustomDialog().popUp(context,"Record successfully updated.");
                },
                child: Container(
                  alignment: Alignment.center,
                  width: 148,
                  height: 56,
                  margin: const EdgeInsets.only(left: 15),
                  padding: const EdgeInsets.only(
                      top: 6.0, bottom: 6, left: 20, right: 20),
                  decoration: BoxDecoration(
                      color: MyColors.blueColorCode,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      border: Border.all(color: MyColors.textBoxBorderColorCode)
                  ),
                  child: Text(widget.flag == 1 ? "Save" : "Update",
                    style: TextStyle(
                        color: MyColors.whiteColorCode, fontSize: 20),),
                ),
              )

            ],
          ),
        ),

      ),
    );
  }

  Future<String> getVehiclelist() async {
    try {
      setState(() {
        //_isLoading = true;
      });
      //print(" get Vehicle list Called-----------------");
      String url = Constant.vehiclelistUrl + "" + vendorid.toString() + "/" +
          branchid.toString();

      //print(url);
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{

          'Authorization': "Bearer ${token}",
        },
      );
      //print("Vehicle List------------"+response.body);
      var resBody = json.decode(response.body);
      if(response.statusCode==404){
        //print("IF________________");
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
        https://vtsapitesting.m-techinnovations.com:444/api/Vehicles/FillVehiclevsrno/1/1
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
  Future<String> getCompanylist() async {

    // String url = Constant.getLiveTrackingCompanyUrl;
    String url  ="https://vtsapitesting.m-techinnovations.com:444/api/VehicleWiseTravelHistoryReport/FillVendor";

    final HttpClient customClient = HttpClientManager().client;

    // Create a POST request
    final request = await customClient.getUrl(Uri.parse(url));

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if(superUser=="Y") {
      vendorList = vendorResponseFromJson(responseBody).data!;
      //print("vendorelist"+vendorList.first.vendorName.toString());
      isInsideOneCompany=false;

    }
    else{
      VendorDatum v=new VendorDatum(vendorId: vendorid,vendorName: vendorName);
      vendorList.add(v);
      isInsideOneCompany=true;
    }

    return "Success";
  }
  Future<String> getBranchList(int vendoreSr) async {
    setState(() {
      _isLoading = true;
    });
    String url = Constant.getLiveTrackingBranchUrl + "" + vendoreSr.toString();

    final HttpClient customClient = HttpClientManager().client;

    // Create a POST request
    final request = await customClient.getUrl(Uri.parse(url));

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    var resBody = json.decode(responseBody);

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
      branchList = branchResponseFromJson(responseBody).data!;
      //print("branch list lenght"+branchList.length.toString());
      if(superUser=="Y")
      {
        isBranchListOneItem=false;
      }
      else{
        isBranchListOneItem=true;

      }
    }
    getVehiclelist();

    return "Success";

  }
  _adduser() {
    return LoadingOverlay(
      isLoading: _isLoading,
      //opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: Color(0xFFCE4A6F),
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context, state) {
          if (state is AddUserLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }else if (state is AddUserLoadedState) {
            setState(() {
              _isLoading = false;
            });

            if(state.addCreatedUserResponse.succeeded!=null){
              if(state.addCreatedUserResponse.succeeded!){
                CustomDialog().popUp(context,"New record has been successfully saved.");

              }else{
                Fluttertoast.showToast(
                  msg:state.addCreatedUserResponse.message!,
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
              }
            }
          }else if (state is AddUserErrorState) {
            setState(() {
              _isLoading = false;
            });
            Fluttertoast.showToast(
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
              msg: state.msg,
            );
          }
          if(state is GetProfileDetailsLoadingState){
            setState(() {
              _isLoading=true;
            });
          }else
          if(state is GetProfileDetailsLoadedState){
            setState(() {
              _isLoading = false;
              profiledata?.addAll(state.getProfileResponse.data!);
              //print("profiledata"+profiledata!.length.toString());

              profileimage=profiledata!.first.profilePhoto.toString();
              //print("profileimage..."+profileimage);
            });
          }else
          if(state is GetProfileDetailsErrorState){
            _isLoading=false;
          }

          if (state is EditUserLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }else if (state is EditUserLoadedState) {
            setState(() {
              _isLoading = false;
            });

            if(state.editDeviceResponse.succeeded!=null){
              if(state.editDeviceResponse.succeeded!){
                CustomDialog().popUp(context,"User Record successfully updated.");
              }else{
                Fluttertoast.showToast(
                  msg:state.editDeviceResponse.message!,
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
              }
            }


          }else if (state is EditUserErrorState) {
            setState(() {
              _isLoading = false;
            });
            Fluttertoast.showToast(
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
              msg: state.msg,
            );
          }  else  if (state is SerialNumberLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }else  if (state is SerialNumberLoadedState) {
            setState(() {
              _isLoading = false;
              //print(state.serialNumberResponse.value!);
              _useridcontroller.text=state.serialNumberResponse.value!;
              getUserlist();
            });
          }else  if (state is SerialNumberErrorState) {
            setState(() {
              _isLoading = false;
            });
          }

        },
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
                top: 20.0, left: 15, right: 15, bottom: 20),
            child: Column(
              children: [
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4.0, bottom: 8),
                      child: Row(
                        children: [
                          Text("User ID", style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _useridcontroller,
                  enabled: /*widget.flag==1 ?  true :*/false,
                  // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.textFieldBackgroundColorCode,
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Vendor Name", style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                GestureDetector(
                  onTap: () {
                    isvendoresf = true;
                    setState(() {});

                    if(isInsideOneCompany){
                      isvendoresf = false;
                    }
                    else{
                      isvendoresf = true;
                    }
                    setState(() {});
                  },
                  child:
                 /*
                  Container(
                    margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                    height: 50.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                        border: Border.all(width: 1.0,color: MyColors.textBoxBorderColorCode),
                        borderRadius: BorderRadius.all(Radius.circular(4))
                    ),
                    child: ListTile(
                      leading: Text(osvfvendorelist ?? "-Select-"),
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
                      leading: Text(osvfvendorelist ?? vendorName.toString()),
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
                      leading: Text(osvfvendorelist ?? vendorName.toString()),
                      trailing:
                      isvendoresf?
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_up,
                        ),
                        onPressed: () {
                          isvendoresf = false;
                          setState(() {});
                        },
                      )
                          :

                      IconButton(
                        icon: Icon(
                            Icons.keyboard_arrow_down),

                        onPressed: () {
                          isvendoresf = true;


                          isbranchsf=false;
                          setState(() {});
                        },
                      ),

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
                                  osvfbranchlist="--Select--";
                                  list.clear();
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


                /*  TextField(
                  controller: _vendorNamecontroller,
                  enabled: false, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.textFieldBackgroundColorCode,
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),*/
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Branch Name", style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
              /*  Container(
                    height: 50,
                    decoration: BoxDecoration(
                        color: MyColors.whiteColorCode,
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        border: Border.all(
                            color:
                            MyColors.textBoxBorderColorCode,
                            width: 1)),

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
                            //print("else bloc..");
                            isbranchsf = true;

                          }
                          setState(() {});
                        },
                      ),
                    )),*/

                GestureDetector(
                  onTap: () {
                    //print("vendor Name---"+osvfvendorelist.toString());
                    if(osvfvendorelist==null)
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
                      leading: Text(osvfbranchlist ?? branchName.toString()),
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
                      leading: Text(osvfbranchlist ?? branchName.toString()),
                      trailing:
                      isbranchsf?
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_up,
                        ),
                        onPressed: () {
                          isbranchsf = false;
                          setState(() {});
                        },
                      )
                          :

                      IconButton(
                        icon: Icon(
                            Icons.keyboard_arrow_down),

                        onPressed: () {
                          isbranchsf = true;



                          isvendoresf=false;
                          setState(() {});
                        },
                      ),

                    ),

                  ),
                ),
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
                            //  list.clear();
                              getvehiclelist();

                            });


                          },
                        ),
                      );
                    },
                  ),
                )
                    : SizedBox(),
                /*TextField(
                  controller: _branchNamecontroller,
                  enabled: false, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.textFieldBackgroundColorCode,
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),*/
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("User Name", style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _userNamecontroller,
                  // textCapitalization: TextCapitalization.characters,
                  enabled: true,
                  /* inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp("[a-zA-Z]")),
                  ],*/
                  // to trigger disabledBorder
                  // maxLength: 10,
                  decoration: InputDecoration(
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("User Type", style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                token == "" ? Container() :
                /* Container(
                  width: MediaQuery
                      .of(context)
                      .size
                      .width,
                  decoration: BoxDecoration(
                      border: Border.all(
                          color: MyColors.textBoxBorderColorCode, width: 2)
                  ),
                  child: DropdownButton(
                    underline: SizedBox(),
                    items: data.map((item) {
                      setState(() {
                        vehicleid = item['srNo'];
                      });
                      return DropdownMenuItem(
                        child: Container(
                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery
                                .of(context)
                                .size
                                .width - 58,
                            child: Text(item['userType'],
                                style: TextStyle(fontSize: 18))
                        ),
                        value: item['userType'],
                      );
                    }).toList(),

                    onChanged: (newVal) {
                      setState(() {
                        userTypedropdown = newVal.toString();
                        print(newVal.toString());
                        for (int i = 0; i < data.length; i++) {
                          if (data[i]['userType'] == newVal) {
                            // userid=data[i]['userId'];
                            userTypeid = data[i]['srNo'];

                            print(data[i]['srNo']);
                          }
                        }
                        // print();
                      });
                    },
                    value: userTypedropdown,
                  ),
                ),*/
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    color:MyColors.whiteColorCode,

                  ),
                  width: MediaQuery.of(context).size.width,
                  child: FormHelper.dropDownWidget(
                    context,
                    // "Select product",
                    selectedUserType=='' ?  "Select" :selectedUserType,
                    this.userTypedropdown,
                    this.data,
                        (onChangeVal){
                      setState(() {
                        this.userTypedropdown=onChangeVal;
                        userTypeid=int.parse(onChangeVal);
                        //print("Selected Product : $onChangeVal");
                      });

                    },
                        (onValidateval){
                      if(onValidateval==null){
                        return "Please select country";
                      }
                      return null;
                    },
                    borderColor:MyColors.whiteColorCode,
                    borderFocusColor: MyColors.whiteColorCode,
                    borderRadius: 10,
                    optionValue: "srNo",
                    optionLabel: "userType",
                    // paddingLeft:20

                  ),
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 15, bottom: 8.0),
                      child: Row(
                        children: [
                          Text("Email ID", style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _emailidcontroller,
                  enabled: true, // to trigger disabledBorder
                  decoration: InputDecoration(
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Status", style: TextStyle(fontSize: 18),),
                        ],
                      ),
                    )
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      Checkbox(
                          value: activeStatus,
                          onChanged: (checkvalue) {
                            setState(() {
                              activeStatus = checkvalue!;
                              //print(checkvalue);
                            });
                          }
                      ),
                      Text("Active", style: TextStyle(
                          fontSize: 18, color: MyColors.blackColorCode),)
                    ],
                  ),
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Subscription Valid Form", style: TextStyle(
                              fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _fromdatecontroller,
                  enabled: true,
                  onTap: () {
                    FocusScope.of(context).requestFocus(new FocusNode());
                    _fromDate(context);
                  },
                  // to trigger disabledBorder
                  decoration: InputDecoration(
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    hintText: "DD/MM/YYYY",
                    suffixIcon: Icon(Icons.calendar_today_outlined),
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.datePlacehoderColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Subscription Valid Till", style: TextStyle(
                              fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _todatecontroller,
                  enabled: true,
                  onTap: () {
                    FocusScope.of(context).requestFocus(new FocusNode());
                    _toDate(context);
                  },
                  // to trigger disabledBorder
                  decoration: InputDecoration(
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintText: "DD/MM/YYYY",
                    suffixIcon: Icon(Icons.calendar_today_outlined),
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.datePlacehoderColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Select Vehicle", style: TextStyle(
                              fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  // controller: alertGroupController,
                  enabled: true,
                  onTap: (){
                    FocusScope.of(context).requestFocus(new FocusNode());
                    _showMultiSelect();
                  },// to trigger disabledBorder
                  decoration: InputDecoration(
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    hintText: "Select",
                    suffixIcon: Icon(Icons.keyboard_arrow_down,size: 30,color: MyColors.dateIconColorCode,),
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.datePlacehoderColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                selectedvehicleIDlist.length==0 ? Container() : GridView.builder(
                  // physics: NeverScrollableScrollPhysics(),
                    controller: selectedVehicleItemsController,
                    shrinkWrap: true,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 10 /4,
                      mainAxisSpacing: 6.0,
                      crossAxisSpacing: 6.0,
                    ),
                    itemCount: selectedvehicleIDlist.length,
                    itemBuilder: (context,index){
                      return Container(
                          padding: EdgeInsets.all(10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: MyColors.dateIconColorCode,
                              borderRadius: BorderRadius.all(Radius.circular(22))
                          ),
                          child: Row(
                            children: [
                              Expanded(child: Text(selectedvehicleIDlist[index].vehicleRegNo!,overflow:TextOverflow.ellipsis,maxLines:1,style: TextStyle(color: MyColors.whiteColorCode,fontSize: 16),)),
                              GestureDetector(
                                  onTap:(){
                                    setState(() {
                                      selectedvehicleIDlist.removeAt(index);
                                    });
                                  },
                                  child: Icon(Icons.close,color: MyColors.whiteColorCode,)
                              )
                            ],
                          )
                      );
                    }
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 15, bottom: 8),
                      child: Row(
                        children: [
                          Text("Menu To Assign", style: TextStyle(
                              fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  // controller: alertGroupController,
                  enabled: true,
                  onTap: (){
                    FocusScope.of(context).requestFocus(new FocusNode());
                    _showMultiAssignMenuSelect();
                  },// to trigger disabledBorder
                  decoration: InputDecoration(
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    hintText: "Select",
                    suffixIcon: Icon(Icons.keyboard_arrow_down,size: 30,color: MyColors.dateIconColorCode,),
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.datePlacehoderColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                selectedmenuList.length==0 ? Container() : GridView.builder(
                  // physics: NeverScrollableScrollPhysics(),
                    controller: selectedassignItemsController,
                    shrinkWrap: true,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 10 /5,
                      mainAxisSpacing: 6.0,
                      crossAxisSpacing: 6.0,
                    ),
                    itemCount: selectedmenuList.length,
                    itemBuilder: (context,index){
                      return Container(
                          padding: EdgeInsets.all(10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: MyColors.dateIconColorCode,
                              borderRadius: BorderRadius.all(Radius.circular(22))
                          ),
                          child: Row(
                            children: [
                              Expanded(child: Text(selectedmenuList[index].menuCaption!,textAlign:TextAlign.center,maxLines:2,overflow:TextOverflow.ellipsis,style: TextStyle(color: MyColors.whiteColorCode,fontSize: 16),)),
                              GestureDetector(
                                  onTap:(){
                                    setState(() {
                                      selectedmenuList.removeAt(index);
                                    });
                                  },
                                  child: Icon(Icons.close,color: MyColors.whiteColorCode,)
                              )
                            ],
                          )
                      );
                    }
                ),
                /*Container(
                  decoration: BoxDecoration(
                      color: Color(0xFFF2F2F2),
                      border: Border.all(
                          color: MyColors.textBoxBorderColorCode, width: 2)
                  ),
                  child: DropdownButton(
                    value: dropdownvalue,
                    underline: SizedBox(),
                    icon: const Icon(Icons.keyboard_arrow_down),
                    items: items.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Container(

                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery
                                .of(context)
                                .size
                                .width - 58,
                            child: Text(items, style: TextStyle(fontSize: 18))
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                      });
                    },
                  ),
                ),*/
                checkpasswordedit ?
                    Visibility(child:    Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 15, bottom: 8.0),
                          child: Row(
                            children: [
                              Text("Password", style: TextStyle(fontSize: 18),),
                              Padding(
                                padding: const EdgeInsets.only(left: 3.0),
                                child: Text("*", style: TextStyle(
                                    fontSize: 18, color: MyColors.redColorCode)),
                              )
                            ],
                          ),
                        )
                    ),visible:false ,)

                    :
                Visibility(child:   Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 15, bottom: 8.0),
                      child: Row(
                        children: [
                          Text("Password", style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                )
                ,visible: true,
                )
                ,
                checkpasswordedit ?
                  Visibility(child: TextField(
                    controller: _passwordcontroller,
                    enabled: true, // to trigger disabledBorder
                    decoration: InputDecoration(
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
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode),
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          borderSide: BorderSide(width: 1,)
                      ),
                      errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          borderSide: BorderSide(
                              width: 1, color: MyColors.textBoxBorderColorCode)
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          borderSide: BorderSide(
                              width: 2, color: MyColors.buttonColorCode)
                      ),
                      suffixIcon:
                      IconButton(
                        icon: isVisiblePassword
                            ? Icon(Icons.visibility)
                            : Icon(Icons.visibility_off_outlined),
                        onPressed: () {
                          setState(() {
                            isVisiblePassword = !isVisiblePassword;
                          });
                        },
                      ),

                      // hintText: "HintText",
                      hintStyle: TextStyle(
                          fontSize: 16, color: MyColors.textBoxColorCode),
                      errorText: "",
                    ),
                    // controller: _passwordController,
                    // onChanged: _authenticationFormBloc.onPasswordChanged,


                    obscureText: isVisiblePassword ? false : true,
                  ),visible: false,):
                Visibility(child: TextField(
                  controller: _passwordcontroller,
                  enabled: true, // to trigger disabledBorder
                  decoration: InputDecoration(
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    suffixIcon:
                    IconButton(
                      icon: isVisiblePassword
                          ? Icon(Icons.visibility)
                          : Icon(Icons.visibility_off_outlined),
                      onPressed: () {
                        setState(() {
                          isVisiblePassword = !isVisiblePassword;
                        });
                      },
                    ),

                    // hintText: "HintText",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,


                  obscureText: isVisiblePassword ? false : true,
                ),visible: true,),
                checkpasswordedit ?
                    Visibility(child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            children: [
                              Text("Confirm Password", style: TextStyle(
                                  fontSize: 18),),
                              Padding(
                                padding: const EdgeInsets.only(left: 3.0),
                                child: Text("*", style: TextStyle(
                                    fontSize: 18, color: MyColors.redColorCode)),
                              )
                            ],
                          ),
                        )
                    ),visible:false ,):
                Visibility(child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Text("Confirm Password", style: TextStyle(
                              fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),visible:true ,),
                checkpasswordedit ?
                    Visibility(child:  TextField(
                      controller: _confirmpasswordcontroller,
                      enabled: true, // to trigger disabledBorder

                      decoration: InputDecoration(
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
                          borderSide: BorderSide(
                              width: 1, color: MyColors.textBoxBorderColorCode),
                        ),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(4)),
                            borderSide: BorderSide(width: 1,)
                        ),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(4)),
                            borderSide: BorderSide(
                                width: 1, color: MyColors.textBoxBorderColorCode)
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(4)),
                            borderSide: BorderSide(
                                width: 2, color: MyColors.buttonColorCode)
                        ),
                        suffixIcon:
                        IconButton(
                          icon: isVisiblePassword
                              ? Icon(Icons.visibility)
                              : Icon(Icons.visibility_off_outlined),
                          onPressed: () {
                            setState(() {
                              isVisiblePassword = !isVisiblePassword;
                            });
                          },
                        ),
                        // hintText: "HintText",
                        hintStyle: TextStyle(
                            fontSize: 16, color: MyColors.textBoxColorCode),
                        errorText: "",
                      ),
                      // controller: _passwordController,
                      // onChanged: _authenticationFormBloc.onPasswordChanged,
                      obscureText:  isVisiblePassword ? false : true,
                    ),visible: false,):
                Visibility(child:  TextField(
                  controller: _confirmpasswordcontroller,
                  enabled: true, // to trigger disabledBorder

                  decoration: InputDecoration(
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
                      borderSide: BorderSide(
                          width: 1, color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 1, color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)
                    ),
                    suffixIcon:
                    IconButton(
                      icon: isVisiblePassword
                          ? Icon(Icons.visibility)
                          : Icon(Icons.visibility_off_outlined),
                      onPressed: () {
                        setState(() {
                          isVisiblePassword = !isVisiblePassword;
                        });
                      },
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText:  isVisiblePassword ? false : true,
                ),visible: true,),



                //
                // /* token=="" ? Container() :
                //  Container(
                //    width: MediaQuery.of(context).size.width,
                //    decoration: BoxDecoration(
                //        border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                //    ),
                //    child: DropdownButton(
                //      underline: SizedBox(),
                //      items: deviceData.map((item) {
                //        setState(() {
                //          // userid=item['deviceId'];
                //        });
                //        return DropdownMenuItem(
                //          child:  Container(
                //              decoration: BoxDecoration(
                //                  border: Border.all(color:MyColors.text3greyColorCode )
                //              ),
                //              padding: EdgeInsets.only(left: 10),
                //              width: MediaQuery.of(context).size.width-58,
                //              child: Text(item['deviceName'],style: TextStyle(fontSize: 18))
                //          ),
                //          value: item['deviceName'],
                //        );
                //      }).toList(),
                //
                //      onChanged: (newVal) {
                //        setState(() {
                //          deviceNamedropdown = newVal.toString();
                //          //print(newVal.toString());
                //          for(int i=0;i<deviceData.length;i++){
                //            if(deviceData[i]['deviceName']==newVal){
                //              // userid=data[i]['userId'];
                //              deviceid=deviceData[i]['deviceId'];
                //
                //              //print(deviceData[i]['deviceId']);
                //            }
                //          }
                //        });
                //
                //      },
                //      value: deviceNamedropdown,
                //    ),
                //  ),*/
                //
                //  /*Container(
                //    decoration: BoxDecoration(
                //        color: Color(0xFFF2F2F2),
                //        border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                //    ),
                //    child: DropdownButton(
                //      value: dropdownvalue,
                //      underline: SizedBox(),
                //      icon: const Icon(Icons.keyboard_arrow_down),
                //      items: items.map((String items) {
                //        return DropdownMenuItem(
                //          value: items,
                //          child: Container(
                //            *//* decoration: BoxDecoration(
                //              border: Border.all(color:MyColors.text3greyColorCode )
                //            ),*//*
                //              padding: EdgeInsets.only(left: 10),
                //              width: MediaQuery.of(context).size.width-58,
                //              child: Text(items,style: TextStyle(fontSize: 18))
                //          ),
                //        );
                //      }).toList(),
                //      onChanged: (String? newValue) {
                //        setState(() {
                //          dropdownvalue = newValue!;
                //        });
                //      },
                //    ),
                //  ),*/
                //
                // /* Align(
                //      alignment: Alignment.centerLeft,
                //      child: Padding(
                //        padding: const EdgeInsets.only(top:17,bottom: 8),
                //        child: Row(
                //          children: [
                //            Text("Device Name",style: TextStyle(fontSize: 18),),
                //          ],
                //        ),
                //      )
                //  ),
                //  token=="" ? Container() :
                //  Container(
                //    width: MediaQuery.of(context).size.width,
                //    decoration: BoxDecoration(
                //        border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                //    ),
                //    child: DropdownButton(
                //      underline: SizedBox(),
                //      items: driverData.map((item) {
                //        setState(() {
                //          // userid=item['driverId'];
                //        });
                //        return DropdownMenuItem(
                //          child:  Container(
                //              decoration: BoxDecoration(
                //                  border: Border.all(color:MyColors.text3greyColorCode )
                //              ),
                //              padding: EdgeInsets.only(left: 10),
                //              width: MediaQuery.of(context).size.width-58,
                //              child: Text(item['driverName'],style: TextStyle(fontSize: 18))
                //          ),
                //          value: item['driverName'],
                //        );
                //      }).toList(),
                //
                //      onChanged: (newVal) {
                //        setState(() {
                //          driverNamedropdown = newVal.toString();
                //          print(newVal.toString());
                //          for(int i=0;i<driverData.length;i++){
                //            if(driverData[i]['driverName']==newVal){
                //              driverid=driverData[i]['driverId'];
                //
                //              print(driverData[i]['driverId']);
                //            }
                //          }
                //        });
                //      },
                //      value: driverNamedropdown,
                //    ),
                //  ),*/
                //
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Profile Image", style: TextStyle(
                              fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*", style: TextStyle(
                                fontSize: 18, color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),

                Container(
                  margin: EdgeInsets.only(bottom: 10),
                  height: 65,
                  decoration: BoxDecoration(
                    color: MyColors.textFieldBackgroundColorCode,
                    border: Border.all(
                        color: MyColors.textBoxBorderColorCode, width: 2),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(

                        onTap: () async {
                          try{
                            result = await FilePicker.platform.pickFiles(
                                type: FileType.any,
                                allowMultiple: false
                            );

                            if (result != null) {
                              setState(() {
                                filename=result!.files.first.name;
                                file = result!.files.first;
                                File file1 = File(result!.files.single.path!);

                                profileImageIUrl= file!.name;
                                uploadFile=File(file!.path.toString());
                                // profileDocumentEncoded = base64.encode(utf8.encode(file1.uri.toString()));
                                // print(profileDocumentEncoded);

                                // var base64string = Base64String.encode( "somestring" );
                                // print("Base 64");
                                convertImageBase64();
                              });
                            }
                          }catch(e){
                            //print(e.toString());
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 10, left: 10),
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            gradient: LinearGradient(
                              colors: [
                                MyColors.linearGradientGreyColorCode,
                                MyColors.linearGradientGrey2ColorCode,
                                // MyColors.linearGradientGreyColorCode,
                                // Colors.grey[300]!,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Text("Choose File",
                            style: TextStyle(fontSize: 18),),
                        ),
                      ),
                      Expanded(child: Text(profileImageIUrl != ''
                          ? profileImageIUrl
                          : "No file Chosen", style: TextStyle(fontSize: 18),)),
                      GestureDetector(
                        onTap: (){
                          // firstdata();

                          setState(() {
                            _isUpload=true;
                          });
                          // firstdata();

                        },
                        child: Padding(
                          padding: const EdgeInsets.only(right:6.0),
                          child: Text("Upload",style: TextStyle(fontSize: 18,decoration: TextDecoration.underline,color: MyColors.blueColorCode),),
                        ),
                      ),

                    ],
                  ),
                ),
                _isUpload ? uploadFile==null ? Container() : Image.file(
                  uploadFile!,height: 200,):Container()
              ],
            ),
          ),
        ),
      ),
    );
  }
  firstdata() {
   /* String keySTR = "abcdefghijklmno9"; //16 byte
    String ivSTR = "abcdefghijklmnop"; //16 byte
    final key = encrypt.Key.fromUtf8(keySTR);
    final iv = encrypt.IV.fromUtf8(ivSTR);
    final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.cbc, padding: 'PKCS7'));
    final encrypted = encrypter.encrypt(_passwordcontroller.text, iv: iv);
    //print(
        "here is your ecrypyted data:  " + encrypted.base64.toString());
    String aaa=widget.datum.userPwd.toString();
    //encryptedPassword= encrypted.base64.toString();
    decrypted = encrypter.decrypt64(aaa, iv: iv);

    //print("Decrypted=--==="+decrypted.toString());
    setState(() {
    //  _passwordcontroller.text = encryptedPassword;
    });

    print(
        "_passwordcontroller text  "+_passwordcontroller.text);*/


/*


    final input = _passwordcontroller.text;
    final bytes = utf8.encode(input); // Convert string to bytes

    final password = sha256.convert(bytes); // Perform SHA-256 hashing

    encryptedPassword=password.toString();
    //print('SHA-256 Hash encryptedPassword : ${encryptedPassword.toString()}');
    //print('SHA-256 Hash encryptedPassword:  ${encryptedPassword.toString()}');*/
 /*   final input = _passwordcontroller.text;
    final String passwordHashed = BCrypt.hashpw(
      input,
      BCrypt.gensalt(),
    );
    //print('passwordHashed user Addd : $passwordHashed');
    encryptedPassword=passwordHashed;*/
  }



  getprofiledetails(){
    //print("vendorid..."+vendorid.toString());
    //print("branchid..."+branchid.toString());
    //print("userTypeid..."+_useridcontroller.text.toString());
    _mainBloc.add(ProfileDetailsEvents(token:token,vendorId:vendorid, branchId: branchid,profileid:int.parse(_useridcontroller.text )));

  }

  convertImageBase64() async{
    File imagefile = File(result!.files.single.path!); //convert Path to File
    Uint8List imagebytes = await imagefile.readAsBytes(); //convert to bytes
    String base64string = base64.encode(imagebytes); //convert bytes to base64 string
    //print("Base 64"+imagefile.path);
    setState(() {
      profileDocumentEncoded= base64.encode(imagebytes);
    });
    //print("profileDocumentEncoded"+profileDocumentEncoded);


    // List<int> test = imagefile.readAsBytesSync();
    // String test2 = base64Encode(test);
    // setState(() {
    //     profileDocumentEncoded=test2;
    //   });
    // //print(test2);
  }

  Future<String> getUserlist() async {
    setState(() {
      _isLoading = true;
    });
    //print(Constant.userTypeUrl);

    final HttpClient customClient = HttpClientManager().client;

    // Create a POST request
    final request = await customClient.getUrl(Uri.parse(Constant.userTypeUrl));

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      var resBody = json.decode(responseBody);
      setState(() {
        _isLoading = false;
        // userTypedropdown = resBody[0]["userType"];
        // userTypeid = resBody[0]["srNo"];
        data = resBody['data'];
      });
      //print(resBody);
      //getvehiclelist();
      return "Success";
    } else {
      setState(() {
        _isLoading = false;
      });
      throw Exception('Failed to load data.');
    }
  }

  Future<String> getvehiclelist() async {
    // String url = Constant.vehicleFillUrl + "" + vendorid.toString() + "/" +
    //     branchid.toString();
    String url=Constant.vehicleFillSrnoUrl+""+vendoreSr.toString()+"/"+brancfSr.toString();

    final HttpClient customClient = HttpClientManager().client;

    // Create a POST request
    final request = await customClient.getUrl(Uri.parse(url));

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    var resBody = json.decode(responseBody);
    vehicleSrNolist=vehicleFillSrNoResponseFromJson(responseBody).data!;
    setState(() {
      _isLoading=false;
    });
    list.add('ALL');
    for(int i=0;i<vehicleSrNolist.length;i++){
      list.add(vehicleSrNolist[i].vehicleRegNo!);
      vehicleList.add(VehicleList(vehicleId: vehicleSrNolist[i].vsrNo,vehicleRegNo: vehicleSrNolist[i].vehicleRegNo!));
    }

    getAssignMenuList();
    /*//print(response.body);
    var resBody = json.decode(response.body);
    vehiclelist = vehicleFillResponseFromJson(response.body);
    for (int i = 0; i < vehiclelist.length; i++) {
      list.add(vehiclelist[i].vehicleRegNo!);
    }*/
    //print("list legth ${resBody['data'][0]['vehicleRegNo']}");
    //print("list legth 1 ${list.length}");

    return "Success";
  }

  Future<String> getAssignMenuList() async {
    String url=Constant.assignMenuListUrl;

    final HttpClient customClient = HttpClientManager().client;

    // Create a POST request
    final request = await customClient.getUrl(Uri.parse(Constant.assignMenuListUrl));

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    var resBody = json.decode(responseBody);
    assignmenulist=assignMenuListResponseFromJson(responseBody).data!;
    setState(() {
      _isLoading=false;
    });
    assignallmenulist.add("ALL");
    for(int i=0;i<assignmenulist.length;i++){
      assignallmenulist.add(assignmenulist[i].menuCaption!);
      menuList.add(MenuList(menuId: assignmenulist[i].menuId,menuCaption: assignmenulist[i].menuCaption!));
    }

    //print("list menu length ${resBody['data'][0]['menuCaption']}");
    //print("list length 1 ${list.length}");

    return "Success";
  }


  void _showMultiSelect() async {
    selectedvehicleIDlist.length == list.length-1 ?
    selectedvehicleIDlist.add(VehicleList(vehicleId: 0,vehicleRegNo: "ALL")) :
    "" ;
    //print("selectedvehicleIDlist length----"+selectedvehicleIDlist.length.toString());

//print("list length----"+list.length.toString());
    vehicleresult=await showDialog(
      context: context,
      builder: (BuildContext context) {
        return MultiSelectUserVehicle(items: list,vehicleList: vehicleList,selectedvehicleIDlist: selectedvehicleIDlist,);

      },

    );

    if (vehicleresult != null && vehicleresult.containsKey('SelectedUserItemsList')) {
      setState(() {
        //print("vehicle list : ${vehicleresult["SelectedUserItemsList"]}");
      });
    }
    if (vehicleresult != null && vehicleresult.containsKey('SelectedUserVehicleList')) {
      setState(() {
        selectedvehicleIDlist=vehicleresult["SelectedUserVehicleList"];
        if(selectedvehicleIDlist.length!=0){
          //print("Name ${selectedvehicleIDlist[0].vehicleRegNo}");
        }
      });
    }


  }


  void _showMultiAssignMenuSelect() async {
    selectedmenuList.length == assignallmenulist.length-1 ? selectedmenuList.add(MenuList(menuId: 0, menuCaption: "ALL")) : "";

    assignMenuresult=await showDialog(
      context: context,
      builder: (BuildContext context) {
        return MultiSelectAssignMenuList(assignallmenulist : assignallmenulist,menuList: menuList,selectedmenuList:selectedmenuList);
      },
    );

    if (assignMenuresult != null && assignMenuresult.containsKey('SelectedAssignMenuItemsList')) {
      setState(() {
        //print("Assign Menu list : ${assignMenuresult["SelectedAssignMenuItemsList"]}");
      });
    }
    if (assignMenuresult != null && assignMenuresult.containsKey('SelectedAssignMenuList')) {
      setState(() {
        selectedmenuList=assignMenuresult["SelectedAssignMenuList"];
        if(selectedmenuList.length!=0){
          //print("Assign Menu ${selectedmenuList[0].menuCaption}");
        }
      });
    }


  }

  Future<void> _fromDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: toselectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(now.year, now.month+1, now.day),
      // lastDate: DateTime(2102)
    );
    if (picked != null && picked != toselectedDate) {
      setState(() {
        fromselectedDate = picked;
        _fromdatecontroller.text=fromselectedDate.day.toString()+"-"+fromselectedDate.month.toString()+"-"+fromselectedDate.year.toString();
        fromDate=fromselectedDate.year.toString()+"-"+fromselectedDate.month.toString()+"-"+fromselectedDate.day.toString();

      });
    }
  }

  Future<void> _toDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: toselectedDate,
        firstDate: DateTime.now(),
        lastDate: DateTime(2102)
    );
    if (picked != null && picked != toselectedDate) {
      setState(() {
        toselectedDate = picked;
        _todatecontroller.text=toselectedDate.day.toString()+"-"+toselectedDate.month.toString()+"-"+toselectedDate.year.toString();
        tilldate=toselectedDate.year.toString()+"-"+toselectedDate.month.toString()+"-"+toselectedDate.day.toString();

      });
    }
  }

  _validation(){
    if(_useridcontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg:"Please Enter The User ID...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_userNamecontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg:"Please Enter The User Name...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else
    if(_userNamecontroller.text.length<4){
      Fluttertoast.showToast(
        msg: "username should contain more than four characters !",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else if (!validCharacters.hasMatch(_userNamecontroller.text)) {
      Fluttertoast.showToast(
        msg: "Only Alphanumeric value allow in Username Field...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );

    }else  if(userTypeid==0){
      Fluttertoast.showToast(
        msg:"Please Select the User Type from Dropdown List...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_emailidcontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg:"Please Enter The Email ID...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(!EmailValidator.validate(_emailidcontroller.text)){
      Fluttertoast.showToast(
        msg: "Please Enter Valid Email-Id",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_fromdatecontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg:"Please Enter The Subscription Valid From Date...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_todatecontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg:"Please Enter The Subscription Valid Till Date...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(fromselectedDate.compareTo(toselectedDate)==1)/*if(_fromdatecontroller.text.compareTo(_todatecontroller.text)==1)*/{
      Fluttertoast.showToast(
        msg: "Please check Start & End date! Start date should be less than to End date...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else if(fromDate==tilldate)/*if(_fromdatecontroller.text.compareTo(_todatecontroller.text)==1)*/{
      Fluttertoast.showToast(
        msg: "Please check Start & End date! Start date should be less than to End date...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_passwordcontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg:"Please Enter Password...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_passwordcontroller.text.length<=7){
      Fluttertoast.showToast(
        msg:"User Password field minimum 8 character allow...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else if(_confirmpasswordcontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg:"Please Enter Confirm Password...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_confirmpasswordcontroller.text.length<=7){
      Fluttertoast.showToast(
        msg:"User Confirm Password field minimum 8 character allow...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_passwordcontroller.text!=_confirmpasswordcontroller.text){
      Fluttertoast.showToast(
        msg:"New Password and Confirm Password should same...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(selectedvehicleIDlist.length==0){
      Fluttertoast.showToast(
        msg:"Please Select The Vehicle From List...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(selectedmenuList.length==0){
      Fluttertoast.showToast(
        msg:"Please Select The Menu From List...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else if(profileImageIUrl==""){
      Fluttertoast.showToast(
        msg:"Please Choose Profile Image...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else{
      /* Fluttertoast.showToast(
        msg:"Success",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );*/

      if(!checkpasswordedit){
    if(!PasswordValidator.isValid(_passwordcontroller.text)){

    Fluttertoast.showToast(
    msg:"Password must be at least 8 characters long, include uppercase and lowercase letters, digits, and special characters...!",
    toastLength: Toast.LENGTH_LONG,
    timeInSecForIosWeb: 1,
    );
    }else{
      //print("vendorId----"+vendorid.toString()+"vendoreSr"+vendoreSr.toString());
      //print("branchId----"+branchid.toString()+"brancfSr"+brancfSr.toString());

      //print(selectedvehicleIDlist);
      if(widget.flag==1)
      {
      //  firstdata();

        _mainBloc.add(AddUserEvents(
            addUserRequest: AddUserRequest(
              userId:int.parse(_useridcontroller.text),
              userName:_userNamecontroller.text,
              vendorSrNo:vendorid!=vendoreSr?vendoreSr:vendorid,
              branchSrNo:branchid!=brancfSr?brancfSr:branchid,
              userPwd:_passwordcontroller.text,
              userType:userTypeid.toString(),
              emailId:_emailidcontroller.text,
              acUser:userName,
              acFlag:activeStatus ? 'Y' :'N',
              validFrom:fromDate,
              validTill:tilldate,
              profilePhoto: profileDocumentEncoded,
              vehicleList:selectedvehicleIDlist,
              menuList:selectedmenuList,
            ),
            token: token));
      }
      else{
        //print("branch id..."+brancfSr.toString());
        //print(tilldate);
        //print("vendor id...."+vendorid.toString());
        _mainBloc.add(EditUserEvents(

            addUserRequest: AddUserRequest(
              userId:widget.searchText ? widget.searchData.userId : widget.datum.userId,
              userName:_userNamecontroller.text,
              vendorSrNo:vendorid!=vendoreSr?vendoreSr:vendorid,
              branchSrNo:branchid!=brancfSr?brancfSr:branchid,
              userPwd:_passwordcontroller.text,
              userType:userTypeid.toString(),
              emailId:_emailidcontroller.text,
              acUser:userName,
              acFlag:activeStatus ? 'Y' :'N',
              validFrom:fromDate,
              validTill:tilldate,
              profilePhoto: profileDocumentEncoded,
              vehicleList:selectedvehicleIDlist,
              menuList:selectedmenuList,
            ),
            token: token,
            userId:_useridcontroller.text));
      }
    }


    }else{


      //print("vendorId----"+vendorid.toString()+"vendoreSr"+vendoreSr.toString());
      //print("branchId----"+branchid.toString()+"brancfSr"+brancfSr.toString());

      //print(selectedvehicleIDlist);
      if(widget.flag==1)
      {
       // firstdata();

        _mainBloc.add(AddUserEvents(
            addUserRequest: AddUserRequest(
              userId:int.parse(_useridcontroller.text),
              userName:_userNamecontroller.text,
              vendorSrNo:vendorid!=vendoreSr?vendoreSr:vendorid,
              branchSrNo:branchid!=brancfSr?brancfSr:branchid,
              userPwd:_passwordcontroller.text,
              userType:userTypeid.toString(),
              emailId:_emailidcontroller.text,
              acUser:userName,
              acFlag:activeStatus ? 'Y' :'N',
              validFrom:fromDate,
              validTill:tilldate,
              profilePhoto: profileDocumentEncoded,
              vehicleList:selectedvehicleIDlist,
              menuList:selectedmenuList,
            ),
            token: token));
      }
      else{
        //print("branch id..."+brancfSr.toString());
        //print(tilldate);
        //print("vendor id...."+vendorid.toString());
        _mainBloc.add(EditUserEvents(

            addUserRequest: AddUserRequest(
              userId:widget.searchText ? widget.searchData.userId : widget.datum.userId,
              userName:_userNamecontroller.text,
              vendorSrNo:vendorid!=vendoreSr?vendoreSr:vendorid,
              branchSrNo:branchid!=brancfSr?brancfSr:branchid,
              userPwd:_passwordcontroller.text,
              userType:userTypeid.toString(),
              emailId:_emailidcontroller.text,
              acUser:userName,
              acFlag:activeStatus ? 'Y' :'N',
              validFrom:fromDate,
              validTill:tilldate,
              profilePhoto: profileDocumentEncoded,
              vehicleList:selectedvehicleIDlist,
              menuList:selectedmenuList,
            ),
            token: token,
            userId:_useridcontroller.text));
      }}

    }
  }
}
class PasswordValidator {
  static bool isValid(String password) {
    final RegExp uppercase = RegExp(r'[A-Z]');
    final RegExp lowercase = RegExp(r'[a-z]');
    final RegExp digits = RegExp(r'\d');
    final RegExp specialChars = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

    if (password.length < 8) return false;
    if (!uppercase.hasMatch(password)) return false;
    if (!lowercase.hasMatch(password)) return false;
    if (!digits.hasMatch(password)) return false;
    if (!specialChars.hasMatch(password)) return false;

    return true;
  }
}