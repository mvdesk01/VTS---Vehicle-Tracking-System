import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/filter/Vendor_response.dart';
import 'package:flutter_vts/model/filter/branch_response.dart';
import 'package:flutter_vts/model/vehicle/DriverData.dart';
import 'package:flutter_vts/model/vehicle/search_vehicle_response.dart';
import 'package:flutter_vts/model/vehicle/edit_vehicle_request.dart';
import 'package:flutter_vts/model/vehicle/add_vehicle_request.dart';
import 'package:flutter_vts/model/vehicle_master/DeviceDataResponse.dart';
import 'package:flutter_vts/screen/HttpClientManager.dart';
import 'package:flutter_vts/screen/master/device_master/add_device_master/DialogForUpdate.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custome_dialog.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import '../../../../model/device/Errors.dart';
import '../../../../model/vehicle/all_vehicle_detail_response.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../util/constant.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snippet_coder_utils/FormHelper.dart';
import 'package:jiffy/jiffy.dart';
import 'package:intl/intl.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';


class AddVehicleMasterScreen extends StatefulWidget {
  int flag;
  VechileDetailsbyID datum;
  Data searchData;
  bool searchText;

  AddVehicleMasterScreen({Key? key,required this.flag,required this.searchText,required this.datum,required this.searchData}) : super(key: key);

  @override
  _AddVehicleMasterScreenState createState() => _AddVehicleMasterScreenState();
}

class _AddVehicleMasterScreenState extends State<AddVehicleMasterScreen> {
  String dropdownvalue = 'Item 1';
  TextEditingController _vehicleidcontroller=new TextEditingController();
  TextEditingController _vendorNamecontroller=new TextEditingController();
  TextEditingController _vehicleBranchNamecontroller=new TextEditingController();
  TextEditingController _vehicleNumbercontroller=new TextEditingController();
  TextEditingController _vehicleNamecontroller=new TextEditingController();
  TextEditingController _vehicleTypecontroller=new TextEditingController();
  TextEditingController _fuelTypecontroller=new TextEditingController();
  TextEditingController _speedLimitcontroller=new TextEditingController();
  TextEditingController _branchNamecontroller=new TextEditingController();
  TextEditingController _deviceNamecontroller=new TextEditingController();
  TextEditingController _statuscontroller=new TextEditingController();
  TextEditingController _currentOdometercontroller=new TextEditingController();
  // static String vehicle = r'^[A-Z]{2}\s[0-9]{1,2}\s[A-Z]{1,2}\s[0-9]{1,4}$';
  static String vehicle = r'^[A-Z]{2}[0-9]{1,2}[A-Z]{1,2}[0-9]{1,4}$';
  late String token="";
  bool activeStatus = false;
  bool isClickVehicleType = false;

  static String character = r'^[A-Z]$';
  static final  validCharacters = RegExp(r'^[a-zA-Z0-9]+$');

  RegExp regexvehicle = new RegExp(vehicle);
  RegExp regexcharacter = new RegExp(character);

  // List of items in our dropdown menu
  String vehicletypedropdownvalue = 'Select';

  var items = [
    'Item 1',
    'Item 2',
    'Item 3',
    'Item 4',
    'Item 5',
  ];

  var vehicletypeitems = [
    'Select',
    '2Wheeler',
    '3Wheeler',
    'BUS',
    'TRUCK'
  ];
  late bool _isLoading = false;
  List data =[];
  List driverData =[];
  List deviceData =[];

  late int vehicleid=0,driverid=0,deviceid=0;
  late MainBloc _mainBloc;

  String vehicletypedropdown = '';
  String driverNamedropdown = '';
  String deviceNamedropdown = '';

  String selectedVehicleType = '';
  String selectedDriverName = '';
  String selectedDeviceName = '';
  String superUser="";


 // late SharedPreferences sharedPreferences;
  late String userName="";
  late String vendorName="",branchName="",userType="";
  late int branchid=0,vendorid=0;
  var rcDocumentEncoded,insuranceDocumentEncoded,pucDocumentEncoded,otherDocumentEncoded;
  late String _rcDocumentfileName="",_insuranceDocumentfileName="",_pucDocumentfileName="",_otherDocumentfileName="";
  String rcselecteddocument="";
  Random random = new Random();
  int randomNumber=0;
  final storage = FlutterSecureStorage();

  //-----------------------------------
  bool isVendorcontainerselected = false;
  late int selectedVendorid = 0, selectedbranchid = 0;
  List<VendorDatum> vendorList = [];

  // List<VehicleDatum>  vehicleSrNolist=[];

  List<bool> _isvehicleChecked=[];

  List<BranchDatum> branchList = [];

  bool isBranchcontainerselected=false;

  String acUsername="",selectedDriver="";
  var vehiclename, VendorName, BranchName,DriverName,DeviceName;
  bool isDrivercontainerselected=false;

List<Data1> DriverNameCompleteList=[];
  List<Data2> DeviceNameCompleteList=[];
  bool isDevicecontainerselected=false;

  TextEditingController _fromdatecontroller = new TextEditingController();

  DateTime selectedDate = DateTime.now();
  var fromDateController;
  late String date = '';

  String fromDate="";

  String driverIdd="";

  bool isInsideOneCompany=false;

  bool isBranchListOneItem=false;

  bool driverNotAvailable=false;

  bool deviceNotAvailable=false;

  final HttpClient customClient = HttpClientManager().client;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _mainBloc = BlocProvider.of(context);


    //print((widget.datum.vehicleType);
    getdata();
    if(widget.flag==2){

      if(widget.searchText){
        //print((widget.datum.vsrNo.toString());
        _vehicleidcontroller.text=widget.searchData.vsrNo!.toString();
        _vehicleNamecontroller.text=widget.searchData.vehicleName!;
        // _vendorNamecontroller.text=widget.datum;
        // _vehicleBranchNamecontroller.text=widget.datum.vsrNo;
        _vehicleNumbercontroller.text=widget.searchData.vehicleRegNo!;
        _fuelTypecontroller.text=widget.searchData.fuelType!;
        _speedLimitcontroller.text=widget.searchData.speedLimit!.toString();
        _currentOdometercontroller.text=widget.searchData.currentOdometer!.toString();
        _fromdatecontroller.text=widget.searchData.vehicleExpireDate.toString();

        VendorName=widget.searchData.vendorName!;

        BranchName=widget.searchData.branchName!;

        DriverName=widget.searchData.driverName;

        DeviceName=widget.searchData.deviceName;

        vendorid=widget.searchData.vendorSrNo!;
        branchid=widget.searchData.branchSrNo!;
        selectedVendorid=vendorid;
        selectedbranchid=branchid;
        fromDate=widget.searchData.vehicleExpireDate.toString().split("T").first.toString();
        //print(("fromDate--->>>>>"+fromDate.toString());

        _fromdatecontroller.text=widget.searchData.vehicleExpireDate.toString().split("T").first.toString();
        //getDriverId(DriverName);
        // _vehicleTypecontroller.text=widget.searchData.vehicleType.toString();
        /*_getdocuments(widget.searchData.vehicleRc==null ? "" :widget.searchData.vehicleRc!,widget.searchData.vehicleInsurance==null ? "" :widget.searchData.vehicleInsurance!,widget.searchData.vehiclePuc==null ? "" :widget.datum.vehiclePuc!,widget.searchData.vehicleOther==null ? "" :widget.searchData.vehicleOther!);

        setState(() {
          rcDocumentEncoded=widget.searchData.vehicleRc;
          insuranceDocumentEncoded=widget.searchData.vehicleInsurance;
          pucDocumentEncoded=widget.searchData.vehiclePuc;
          otherDocumentEncoded=widget.searchData.vehicleOther;
        });*/

        selectedDriverName=widget.searchData.driverName!;
        selectedDeviceName=widget.searchData.deviceName!;
        if(widget.searchData.vehicleType!=null){
          selectedVehicleType=widget.searchData.vehicleTypeName!;
        }



        setState(() {
          deviceid=widget.searchData.deviceSrNo!;
          driverid=widget.searchData.driverSrNo!;
          if(widget.searchData.vehicleType!=null){
            vehicleid=int.parse(widget.searchData.vehicleType!);
          }

          if(widget.searchData.acStatus=='Active'){
            activeStatus=true;
          }else{
            activeStatus=false;
          }
        });
      }else{
        int vName,bName;
        //print((widget.datum.vsrNo.toString());
        _vehicleidcontroller.text=widget.datum.vsrNo!.toString();
        _vehicleNamecontroller.text=widget.datum.vehicleName!;
        // _vendorNamecontroller.text=widget.datum;
        // _vehicleBranchNamecontroller.text=widget.datum.vsrNo;
        _vehicleNumbercontroller.text=widget.datum.vehicleRegNo!;
        _fuelTypecontroller.text=widget.datum.fuelType!;
        _speedLimitcontroller.text=widget.datum.speedLimit!.toString();
        _currentOdometercontroller.text=widget.datum.currentOdometer!.toString();

        _fromdatecontroller.text=widget.datum.vehicleExpireDate.toString().split("T").first.toString();

        VendorName=widget.datum.vendorName!;

        BranchName=widget.datum.branchName!;

        DriverName=widget.datum.driverName;


        DeviceName=widget.datum.deviceName;

        vendorid=widget.datum.vendorSrNo!;
        branchid=widget.datum.branchSrNo!;
        selectedVendorid=vendorid;
        selectedbranchid=branchid;
        fromDate=widget.datum.vehicleExpireDate.toString().split("T").first.toString();
        //print(("fromDate--->>>>>"+fromDate.toString());
        //getDriverId(DriverName);
        // _vehicleTypecontroller.text=widget.datum.vehicleType.toString();
      /*  _getdocuments(widget.datum.vehicleRc==null ? "" :widget.datum.vehicleRc!,widget.datum.vehicleInsurance==null ? "" :widget.datum.vehicleInsurance!,widget.datum.vehiclePuc==null ? "" :widget.datum.vehiclePuc!,widget.datum.vehicleOther==null ? "" :widget.datum.vehicleOther!);

        setState(() {
          rcDocumentEncoded=widget.datum.vehicleRc;
          insuranceDocumentEncoded=widget.datum.vehicleInsurance;
          pucDocumentEncoded=widget.datum.vehiclePuc;
          otherDocumentEncoded=widget.datum.vehicleOther;
        });*/

        selectedDriverName=widget.datum.driverName!;
        selectedDeviceName=widget.datum.deviceName!;
        if(widget.datum.vehicleType!=null){
          selectedVehicleType=widget.datum.vehicleTypeName!;
        }

        setState(() {
          deviceid=widget.datum.deviceSrNo!;
          driverid=widget.datum.driverSrNo!;
          if(widget.datum.vehicleType!=null){
            vehicleid=int.parse(widget.datum.vehicleType!);
          }


          if(widget.datum.acStatus=='Active'){
            activeStatus=true;
          }else{
            activeStatus=false;
          }
        });
      }

    }else{

    }


   /* _rcDocumentfileName=widget.datum.vehicleRc!;
    var decoded = base64.decode(widget.datum.vehicleRc!);
    //print(('Decoded: $decoded');
    //print((utf8.decode(decoded));
    // Converting the decoded result to string

    String credentials = "Techno@5421&";
    Codec<String, String> stringToBase64 = utf8.fuse(base64);
    String encoded = stringToBase64.encode(credentials);      // dXNlcm5hbWU6cGFzc3dvcmQ=
    //print(('Password: $encoded');

    String decodedd = stringToBase64.decode(encoded);
    //print(('Decoded2: $decodedd');*/
  }

  _getdocuments(String rcdocument,String insurrancedocument,String pucdocument,String otherdocument){
    var decodeByte=base64.decode(rcdocument);
    var decodeString=utf8.decode(decodeByte);
    //print(("document url : ${decodeString}");
    setState(() {

      _rcDocumentfileName=decodeString.split('/').last;
      // rcselecteddocument=decodeString.split('/').last;
      if(_rcDocumentfileName.length!=0){
        //print(("*******************************Length ${_rcDocumentfileName.length}");
      }else{
        //print(("*******************************Length 0");
      }
      //print((_rcDocumentfileName);
      if(_rcDocumentfileName==""){
          _rcDocumentfileName="No file Chosen";
      }
      if(decodeString.split('/').last==""){
        //print((_rcDocumentfileName);
      }
    });

    //print((decodeString.split('/').last);

    var insurancedecodeByte=base64.decode(insurrancedocument);
    var insurancedecodeString=utf8.decode(insurancedecodeByte);
    //print(("document url : ${insurancedecodeString}");
    _insuranceDocumentfileName=insurancedecodeString.split('/').last;
    //print((insurancedecodeString.split('/').last);

    var pucdecodeByte=base64.decode(pucdocument);
    var pucdecodeString=utf8.decode(pucdecodeByte);
    //print(("document url : ${pucdecodeString}");
   _pucDocumentfileName=pucdecodeString.split('/').last;
    //print((pucdecodeString.split('/').last);

    var otherdecodeByte=base64.decode(otherdocument);
    var otherdecodeString=utf8.decode(otherdecodeByte);
    //print(("document url : ${otherdecodeString}");
    _otherDocumentfileName=otherdecodeString.split('/').last;
    //print((otherdecodeString.split('/').last);
  }


  getdata()async{
 /*   sharedPreferences = await SharedPreferences.getInstance();
    if(sharedPreferences.getString("auth_token")!=null){
      token=sharedPreferences.getString("auth_token")!;
    }
    if(sharedPreferences.getString("Username")!=null){
      userName=sharedPreferences.getString("Username")!;
    }
    vendorName=sharedPreferences.getString("VendorName")!;
    branchName=sharedPreferences.getString("BranchName")!;
    userType=sharedPreferences.getString("UserType")!;
    vendorid=sharedPreferences.getInt("VendorId")!;
    branchid=sharedPreferences.getInt("BranchId")!;
    superUser = sharedPreferences.getString("superUser")!;
*/



    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print(("token--**********---- ${token}");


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










    //print(("superUser----"+superUser.toString());
    VendorName=vendorName;
    BranchName=branchName;
    selectedVendorid=vendorid;
    selectedbranchid=branchid;
    if(userType!=""){
      _vendorNamecontroller.text=vendorName;
      _branchNamecontroller.text=branchName;
    }
    if(token!=""){
      if(widget.flag==1){
        _mainBloc.add(SerialNumberEvents(token: token,apiName:"Vehicles/GetMaxId" ));
      }else{
        getvehicleType();
        getCompanylist();
        getBranchList(vendorid);
        getDriverlist();
        getDevicelist();
        getDriverId(DriverName);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MyColors.appBarColorCode,
        title: Text(widget.flag==1 ? "ADD NEW VEHICLE MASTER": "VEHICLE MASTER"),
      ),
      body: _addvehiclemaster(),
      bottomNavigationBar: BottomAppBar(
        child: SizedBox(
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: (){
                  // _vehicleidcontroller.clear();
                  _vehicleNumbercontroller.clear();
                  _fuelTypecontroller.clear();
                  _speedLimitcontroller.clear();
                  _currentOdometercontroller.clear();
                  _vehicleNamecontroller.clear();
                  setState(() {
                    _rcDocumentfileName='';
                    _insuranceDocumentfileName='';
                    _pucDocumentfileName='';
                    _otherDocumentfileName='';
                    activeStatus=false;

                    driverNamedropdown='';
                    selectedDriverName = '';
                    driverid=0;

                    vehicletypedropdown='';
                    selectedVehicleType = '';
                    vehicleid=0;

                    deviceNamedropdown='';
                    selectedDeviceName = '';
                    deviceid=0;
                    VendorName=vendorName;
                    BranchName=branchName;
                    DeviceName="--Select--";
                    DriverName="--Select--";
                    selectedVendorid=1;
                    selectedbranchid=1;
                    getBranchList(vendorid);
                    getDriverlist();
                    getDevicelist();
                  });

                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.phonelink_erase_rounded,color: MyColors.text4ColorCode,),
                    Text("Clear",style: TextStyle(color: MyColors.text4ColorCode,decoration: TextDecoration.underline,fontSize: 20)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: (){
                  Navigator.pop(context);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.close,size: 25,color: MyColors.text4ColorCode),
                    Text("Cancel",style: TextStyle(color: MyColors.text4ColorCode,decoration: TextDecoration.underline,fontSize: 20),),
                  ],
                ),
              ),
              GestureDetector(
                onTap: (){
                  //print(("Values : $vehicleid , $driverid , $deviceid  ");
                  _validation();

                  // CustomDialog().popUp(context,"Record successfully updated.");
                },
                child: Container(
                  alignment: Alignment.center,
                  width: 148,
                  height: 56,
                  margin:  EdgeInsets.only(left: 15),
                  padding:  EdgeInsets.only(top:6.0,bottom: 6,left: 20,right: 20),
                  decoration: BoxDecoration(
                      color: MyColors.blueColorCode,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      border: Border.all(color: MyColors.textBoxBorderColorCode)
                  ),
                  child: Text(widget.flag==1 ? "Save" : "Update",style: TextStyle(color: MyColors.whiteColorCode,fontSize: 20),),
                ),
              )

            ],
          ),
        ),

      ),
    );

  }

  _addvehiclemaster(){
    return LoadingOverlay(
      isLoading: _isLoading,
      //opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: Color(0xFFCE4A6F),
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener : (context,state){
          if (state is AddVehicleLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }else  if (state is AddVehicleLoadedState) {
            setState(() {
              _isLoading = false;
            });
            if(state.addVehicleResponse.succeeded!=null){
              if(state.addVehicleResponse.succeeded!){
                CustomDialog().popUp(context,"New record has been successfully saved.");
              }else{
                Fluttertoast.showToast(
                  msg:state.addVehicleResponse.message!,
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
              }
            }

          }else  if (state is AddVehicleErrorState) {
            setState(() {
              _isLoading = false;
            });
          } if (state is EditVehicleLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }else  if (state is EditVehicleLoadedState) {
            setState(() {
              _isLoading = false;
            });
            if(state.editDeviceResponse.succeeded!=null){
              if(state.editDeviceResponse.succeeded!){
                DialogForUpdate().popUp(context,"Record successfully updated.","5");
              }else{
                Fluttertoast.showToast(
                  msg:state.editDeviceResponse.message!,
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
              }
            }

          }else  if (state is EditVehicleErrorState) {
            setState(() {
              _isLoading = false;
            });

          }else  if (state is SerialNumberLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }else  if (state is SerialNumberLoadedState) {
            setState(() {
              _isLoading = false;
              //print((state.serialNumberResponse.value!);
              _vehicleidcontroller.text=state.serialNumberResponse.value!;
              getvehicleType();
              getCompanylist();
              getBranchList(vendorid);
              getDriverlist();
              getDevicelist();

            });
          }else  if (state is SerialNumberErrorState) {
            setState(() {
              _isLoading = false;
            });
          }
        },
        child:
        SingleChildScrollView(
          child: Padding(
            padding:  EdgeInsets.only(top:20.0,left: 15,right: 15,bottom: 20),
            child: Column(
              children: [
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(top:4.0,bottom: 8),
                      child: Row(
                        children: [
                          Text("Vehicle ID",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding:  EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _vehicleidcontroller,
                  enabled:/*widget.flag==1 ?  true :*/false, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.textFieldBackgroundColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Vendor Name",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding:  EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
      /*          TextField(
                  controller: _vendorNamecontroller,
                  enabled: false, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.textFieldBackgroundColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
               *//* Container(
                  decoration: BoxDecoration(
                      color: Color(0xFFF2F2F2),
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: DropdownButton(
                    value: dropdownvalue,
                    underline: SizedBox(),
                    icon:  Icon(Icons.keyboard_arrow_down),
                    items: items.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Container(
                          *//**//* decoration: BoxDecoration(
                            border: Border.all(color:MyColors.text3greyColorCode )
                          ),*//**//*
                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery.of(context).size.width-58,
                            child: Text(items,style: TextStyle(fontSize: 18))
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                      });
                    },
                  ),
                ),*//*
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Branch Name",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding:  EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
               *//* Container(
                  decoration: BoxDecoration(
                      color: Color(0xFFF2F2F2),
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: DropdownButton(
                    value: dropdownvalue,
                    underline: SizedBox(),
                    icon:  Icon(Icons.keyboard_arrow_down),
                    items: items.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Container(
                          *//**//* decoration: BoxDecoration(
                            border: Border.all(color:MyColors.text3greyColorCode )
                          ),*//**//*
                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery.of(context).size.width-58,
                            child: Text(items,style: TextStyle(fontSize: 18))
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                      });
                    },
                  ),
                ),*//*
                TextField(
                  controller: _branchNamecontroller,
                  enabled: false, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.textFieldBackgroundColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),*/

               /* GestureDetector(
                  onTap: () {
                    isVendorcontainerselected = true;
                    setState(() {});
                  },
                  child: Container(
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
                  ),
                ),*/

                GestureDetector(
                  onTap: () {
                    if(isInsideOneCompany){
                      isVendorcontainerselected = false;
                    }
                    else{
                      isVendorcontainerselected = true;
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

                          isDrivercontainerselected = false;
                          isDevicecontainerselected=false;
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


                                selectedVendorid = vendorList![index].vendorId;



                                VendorName = vendorList![index]
                                    .vendorName
                                    .toString();
                                setState(() {});
                                print("VendorName---"+VendorName.toString());
                                print("selectedVendorid---"+selectedVendorid.toString());
                                branchList.clear();
                               // vehicleSrNolist.clear();
                                BranchName="--Select--";
                                vehiclename="--Select--";
                                DriverName="--Select--";
                                DeviceName="--Select--";
                                getBranchList(
                                    vendorList[index].vendorId!);
                                DriverNameCompleteList.clear();
                                DeviceNameCompleteList.clear();
                                  driverNotAvailable=false;
                                    deviceNotAvailable=false;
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
                            style: TextStyle(fontSize: 18),
                          ),
                        ],
                      ),
                    )),
               /* GestureDetector(
                  onTap: () {
                    print("vendor Name---"+VendorName.toString());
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
                      isBranchcontainerselected = true;

                    }                  setState(() {});
                  },
                  child: Container(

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
                  ),
                ),*/
                GestureDetector(
                  onTap: () {
                    print("vendor Name---"+VendorName.toString());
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


                          isDrivercontainerselected = false;
                          isDevicecontainerselected=false;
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
                                selectedbranchid = branchList![index].branchId;
                                BranchName = branchList![index]
                                    .branchName
                                    .toString();

                                _mainBloc.add(AllBranchNamesEvents(token: token,vendorId:  selectedVendorid,branchId: selectedbranchid));
                                //  getvehiclelist();

                                print("selectedbranchid---"+selectedbranchid.toString());
                                //  osvfdata!.clear();
                                setState(() {});

                               // getusers();
                                getDriverlist();
                                getDevicelist();
                                isDrivercontainerselected = false;
                                isDevicecontainerselected=false;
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
                      padding:  EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Vehicle Number",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding:  EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _vehicleNumbercontroller,
                  textCapitalization: TextCapitalization.characters,
                  enabled: true, // to trigger disabledBorder
                  maxLength: 10,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.whiteColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Text("Vehicle Name",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding:  EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _vehicleNamecontroller,
                  enabled: true, // to trigger disabledBorder
                  // inputFormatters: <TextInputFormatter>[
                  //   FilteringTextInputFormatter.allow(RegExp('^[a-zA-Z][a-zA-Z ]*')),
                  // ],
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.whiteColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color:MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Vehicle Type",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding:  EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
               /* !isClickVehicleType ?  TextField(
                  controller: _vehicleTypecontroller,
                  enabled: true, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.whiteColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    hintText: "Select",
                    suffixIcon: Icon(Icons.keyboard_arrow_down_rounded),
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.text3greyColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                  onTap: (){
                    setState(() {
                      isClickVehicleType=true;
                    });
                  },
                ):*/
              /*   Container(
                  decoration: BoxDecoration(
                      color: Color(0xFFF2F2F2),
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: DropdownButton(
                    value: vehicletypedropdownvalue,
                    underline: SizedBox(),
                    icon:  Icon(Icons.keyboard_arrow_down),
                    items: vehicletypeitems.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Container(
                          //  decoration: BoxDecoration(
                          //   border: Border.all(color:MyColors.text3greyColorCode )
                          // ),
                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery.of(context).size.width-58,
                            child: Text(items,style: TextStyle(fontSize: 18))
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        vehicletypedropdownvalue = newValue!;
                      });
                    },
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
                     selectedVehicleType=='' ?  "Select" :selectedVehicleType,
                      this.vehicletypedropdown,
                      this.data,
                          (onChangeVal){
                       setState(() {
                         this.vehicletypedropdown=onChangeVal;
                         vehicleid=int.parse(onChangeVal);
                         print("Selected Product : $onChangeVal");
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
                      optionLabel: "vehicleType",
                      // paddingLeft:20

                  ),
                ),
                /*token=="" ? Container() :
                Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: DropdownButton(
                    underline: SizedBox(),
                    items: data.map((item) {
                      setState(() {
                        vehicleid=item['srNo'];
                      });
                      return DropdownMenuItem(
                        child:  Container(
                          *//* decoration: BoxDecoration(
                              border: Border.all(color:MyColors.text3greyColorCode )
                            ),*//*
                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery.of(context).size.width-58,
                            child: Text(item['vehicleType'],style: TextStyle(fontSize: 18))
                        ),
                        value: item['vehicleType'],
                      );
                    }).toList(),

                    onChanged: (newVal) {
                      setState(() {
                        vehicletypedropdown = newVal.toString();
                        print(newVal.toString());
                        for(int i=0;i<data.length;i++){
                          if(data[i]['vehicleType']==newVal){
                            // userid=data[i]['userId'];
                            vehicleid=data[i]['srNo'];

                            print(data[i]['srNo']);
                          }
                        }
                        // print();
                      });
                    },
                    value: vehicletypedropdown,
                  ),
                ),*/
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(top:15,bottom: 8),
                      child: Row(
                        children: [
                          Text("Fuel Type ",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding:  EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _fuelTypecontroller,
                  enabled: true, // to trigger disabledBorder
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp("[a-zA-Z]")),
                  ], //
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.whiteColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Speed Limit",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding:  EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _speedLimitcontroller,
                  enabled: true, // to trigger disabledBorder
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly
                  ],
                  decoration: InputDecoration(
                    filled: true,
                    fillColor:MyColors.whiteColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("Driver Name",style: TextStyle(fontSize: 18),),
                        ],
                      ),
                    )
                ),
                GestureDetector(
                  onTap: () {
                    print("BranchName Name---"+BranchName.toString());
                    if(BranchName==null)
                    {
                      Fluttertoast.showToast(
                        msg: "Please Select Branch Name..!!!",
                        toastLength: Toast.LENGTH_SHORT,
                        timeInSecForIosWeb: 1,
                      );
                    }
                    else
                    {
                      isDrivercontainerselected = true;

                    }                  setState(() {});
                  },
                  child: Container(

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
                      leading: Text(DriverName==null? "--select--":DriverName.toString()),
                      trailing:
                      isDrivercontainerselected?
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_up,
                        ),
                        onPressed: () {
                          isDrivercontainerselected = false;
                          setState(() {});
                        },
                      )
                          :

                      IconButton(
                        icon: Icon(
                            Icons.keyboard_arrow_down),

                        onPressed: () {
                          if(DriverNameCompleteList!.length==0 && driverNotAvailable==true)
                                {
                                      Fluttertoast.showToast(
                                      toastLength: Toast.LENGTH_SHORT,
                                      timeInSecForIosWeb: 1,
                                      msg: "Driver record not found for provided Vendor And Branch",
                                      );
                                      isDrivercontainerselected = false;

                                }else if (DriverNameCompleteList!.length==0 && driverNotAvailable==false){
                              Fluttertoast.showToast(
                                toastLength: Toast.LENGTH_SHORT,
                                timeInSecForIosWeb: 1,
                                msg: "Please Select Branch...!",
                              );
                              isDrivercontainerselected = false;

                            }
                          else
                            {
                              isDrivercontainerselected = true;



                              isDevicecontainerselected=false;
                              isVendorcontainerselected=false;
                              isBranchcontainerselected=false;
                            }
                          setState(() {});
                        },
                      ),
                    ),
                  ),
                ),
                isDrivercontainerselected
                    ? Card(
                  elevation: 3.0,
                  child: Container(
                    height: 150.0,
                    width: double.infinity,
                    margin: EdgeInsets.only(left: 20.0, right: 20.0),
                    child: ListView.builder(
                      itemCount: DriverNameCompleteList!.length,
                      itemBuilder: (BuildContext context, int index) {
                        return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GestureDetector(
                              onTap: () {
                                isDrivercontainerselected = false;
                                selectedDriver = DriverNameCompleteList![index].driverName;
                                DriverName = DriverNameCompleteList![index].driverName;
                                print("selectedDriver---"+selectedDriver.toString());
                                /*driverid=int.parse(DriverNameCompleteList![index].driverCode.toString());
                                print("driverid---"+driverid.toString());*/
                                getDriverId(DriverName);

                                isDevicecontainerselected=false;
                                isVendorcontainerselected=false;
                                isBranchcontainerselected=false;
                                //  osvfdata!.clear();
                                setState(() {});

                              },
                              child: SizedBox(
                                height: 40.0,
                                width: 50.0,
                                child: Text(
                                   DriverNameCompleteList![index].driverName.toString()
                                  //"hii"
                                  ),
                              ),
                            ));
                      },
                    ),
                  ),
                )
                    : SizedBox(),
               /* token=="" ? Container() :
                Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: DropdownButton(
                    underline: SizedBox(),
                    items: deviceData.map((item) {
                      setState(() {
                        // userid=item['deviceId'];
                      });
                      return DropdownMenuItem(
                        child:  Container(
                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery.of(context).size.width-58,
                            child: Text(item['deviceName'],style: TextStyle(fontSize: 18))
                        ),
                        value: item['deviceName'],
                      );
                    }).toList(),

                    onChanged: (newVal) {
                      setState(() {
                        deviceNamedropdown = newVal.toString();
                        print(newVal.toString());
                        for(int i=0;i<deviceData.length;i++){
                          if(deviceData[i]['deviceName']==newVal){
                            // userid=data[i]['userId'];
                            deviceid=deviceData[i]['deviceId'];

                            print(deviceData[i]['deviceId']);
                          }
                        }
                      });

                    },
                    value: deviceNamedropdown,
                  ),
                ),*/
                /*Container(
                  decoration: BoxDecoration(
                      color: Color(0xFFF2F2F2),
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: DropdownButton(
                    value: dropdownvalue,
                    underline: SizedBox(),
                    icon:  Icon(Icons.keyboard_arrow_down),
                    items: items.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Container(
                          *//* decoration: BoxDecoration(
                            border: Border.all(color:MyColors.text3greyColorCode )
                          ),*//*
                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery.of(context).size.width-58,
                            child: Text(items,style: TextStyle(fontSize: 18))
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

                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(top:17,bottom: 8),
                      child: Row(
                        children: [
                          Text("Device Name",style: TextStyle(fontSize: 18),),
                        ],
                      ),
                    )
                ),

                GestureDetector(
                  onTap: () {
                    print("BranchName Name---"+BranchName.toString());
                    if(BranchName==null)
                    {
                      Fluttertoast.showToast(
                        msg: "Please Select Branch Name..!!!",
                        toastLength: Toast.LENGTH_SHORT,
                        timeInSecForIosWeb: 1,
                      );
                    }
                    else
                    {
                      isDevicecontainerselected = true;

                      isVendorcontainerselected=false;
                      isBranchcontainerselected=false;
                      isDrivercontainerselected=false;
                    }                  setState(() {});
                  },
                  child: Container(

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
                      leading: Text(DeviceName==null? "--select--":DeviceName.toString()),
                      trailing:



                      isDevicecontainerselected?
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_up,
                        ),
                        onPressed: () {
                          isDevicecontainerselected = false;
                          setState(() {});
                        },
                      )
                          :

                      IconButton(
                        icon: Icon(
                            Icons.keyboard_arrow_down),

                        onPressed: () {

                          if(DeviceNameCompleteList!.length==0 && deviceNotAvailable==true)
                          {
                            Fluttertoast.showToast(
                              toastLength: Toast.LENGTH_SHORT,
                              timeInSecForIosWeb: 1,
                              msg: "Device record not found for provided Vendor And Branch",
                            );
                            isDevicecontainerselected = false;

                          }else if (DeviceNameCompleteList!.length==0 && deviceNotAvailable==false){
                            Fluttertoast.showToast(
                              toastLength: Toast.LENGTH_SHORT,
                              timeInSecForIosWeb: 1,
                              msg: "Please Select Branch...!",
                            );
                            isDevicecontainerselected = false;

                          }
                          else
                          {
                            isDevicecontainerselected = true;
                            isDrivercontainerselected=false;
                            isVendorcontainerselected=false;
                            isBranchcontainerselected=false;

                          }
                          setState(() {});


                        },
                      ),
                    ),
                  ),
                ),
                isDevicecontainerselected
                    ? Card(
                  elevation: 3.0,
                  child: Container(
                    height: 150.0,
                    width: double.infinity,
                    margin: EdgeInsets.only(left: 20.0, right: 20.0),
                    child: ListView.builder(
                      itemCount: DeviceNameCompleteList!.length,
                      itemBuilder: (BuildContext context, int index) {
                        return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GestureDetector(
                              onTap: () {
                                isDevicecontainerselected = false;
                                selectedDriver = DeviceNameCompleteList![index].deviceName;
                                DeviceName = DeviceNameCompleteList![index].deviceName;
                                deviceid=DeviceNameCompleteList![index].deviceId;
                                print("selectedDriver---"+selectedDriver.toString());
                                print("deviceid---"+deviceid.toString());
                                isDrivercontainerselected=false;
                                isVendorcontainerselected=false;
                                isBranchcontainerselected=false;
                                //  osvfdata!.clear();
                                setState(() {});

                              },
                              child: SizedBox(
                                height: 40.0,
                                width: 50.0,
                                child: Text(
                                    DeviceNameCompleteList![index].deviceName.toString()
                                  //"hii"
                                ),
                              ),
                            ));
                      },
                    ),
                  ),
                )
                    : SizedBox(),

            /*    Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    color:MyColors.whiteColorCode,

                  ),
                  width: MediaQuery.of(context).size.width,
                  child: FormHelper.dropDownWidget(
                    context,
                    // "Select product",
                    */
                /* "Select Vehicle Type"*//**//*widget.datum!=null ? widget.datum.vehicleType.toString() :*//* selectedDeviceName=='' ?  "Select" :selectedDeviceName,
                    this.deviceNamedropdown,
                    this.deviceData,
                        (onChangeVal){
                      setState(() {
                        this.deviceNamedropdown=onChangeVal;
                        deviceid=int.parse(onChangeVal);
                        print("Selected Product : $onChangeVal");
                      });

                    },
                        (onValidateval){
                      if(onValidateval==null){
                        return "Please Select Device";
                      }
                      return null;
                    },
                    borderColor:MyColors.whiteColorCode,
                    borderFocusColor: MyColors.whiteColorCode,
                    borderRadius: 10,
                    optionValue: "deviceId",
                    optionLabel: "deviceName",
                    // paddingLeft:20
                  ),
                ),*/
               /* token=="" ? Container() :
                Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: DropdownButton(
                    underline: SizedBox(),
                    items: driverData.map((item) {
                      setState(() {
                        // userid=item['driverId'];
                      });
                      return DropdownMenuItem(
                        child:  Container(

                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery.of(context).size.width-58,
                            child: Text(item['driverName'],style: TextStyle(fontSize: 18))
                        ),
                        value: item['driverName'],
                      );
                    }).toList(),

                    onChanged: (newVal) {
                      setState(() {
                        driverNamedropdown = newVal.toString();
                        print(newVal.toString());
                        for(int i=0;i<driverData.length;i++){
                          if(driverData[i]['driverName']==newVal){
                            driverid=driverData[i]['driverId'];

                            print(driverData[i]['driverId']);
                          }
                        }
                      });
                    },
                    value: driverNamedropdown,
                  ),
                ),*/
               /* Container(
                  decoration: BoxDecoration(
                      color: Color(0xFFF2F2F2),
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: DropdownButton(
                    value: dropdownvalue,
                    underline: SizedBox(),
                    icon:  Icon(Icons.keyboard_arrow_down),
                    items: items.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Container(
                          *//* decoration: BoxDecoration(
                            border: Border.all(color:MyColors.text3greyColorCode )
                          ),*//*
                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery.of(context).size.width-58,
                            child: Text(items,style: TextStyle(fontSize: 18))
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


                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(top:17,bottom: 8),
                      child: Row(
                        children: [
                          Text("Status",style: TextStyle(fontSize: 18),),
                        ],
                      ),
                    )
                ),
                Padding(
                  padding:  EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      Checkbox(
                          value: activeStatus,
                          onChanged: (checkvalue) {
                            setState(() {
                              activeStatus = checkvalue!;
                              print(checkvalue);
                            });
                          }
                      ),
                      Text("Active", style: TextStyle(
                          fontSize: 18, color: MyColors.blackColorCode),)
                    ],
                  ),
                ),
               /* Container(
                  decoration: BoxDecoration(
                      color: Color(0xFFF2F2F2),
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: DropdownButton(
                    value: dropdownvalue,
                    underline: SizedBox(),
                    icon:  Icon(Icons.keyboard_arrow_down),
                    items: items.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Container(
                          *//* decoration: BoxDecoration(
                            border: Border.all(color:MyColors.text3greyColorCode )
                          ),*//*
                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery.of(context).size.width-58,
                            child: Text(items,style: TextStyle(fontSize: 18))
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

                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(top:17,bottom: 8),
                      child: Row(
                        children: [
                          Text("Current Odometer",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding:  EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: _currentOdometercontroller,
                  enabled: true,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly
                  ],
                  decoration: InputDecoration(
                    filled: true,
                    fillColor:MyColors.whiteColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "10",
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxBorderColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(top:17,bottom: 8),
                      child: Row(
                        children: [
                          Text("Vehicle Validity",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding:  EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
 /*TextField(
                    controller: _fromdatecontroller,
                    enabled: true, // to trigger disabledBorder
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
                    onTap: () {
                      FocusScope.of(context)
                          .requestFocus(new FocusNode());
                      _selectDate(context);
                    },
                  ),*/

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
                              initialDate: DateTime.now(),
                              firstDate: DateTime(1950),
                              lastDate: DateTime(2100));

                          if (pickedDate != null) {
                            print("Selected Date-----------"+pickedDate.toString());
                            selectedDate=pickedDate;
                             fromDate =
                             //'dd-MMM-yyyy'
                            DateFormat('yyyy-MM-dd', 'en_US')
                                .format(pickedDate);
                            fromDate = fromDate.replaceRange(
                                3,
                                6,
                                fromDate
                                    .substring(3, 6)
                                    .toLowerCase());
                            fromDateController = fromDate;


                            print("fromDate Date-----------"+fromDate.toString());
                            setState(() {
                              _fromdatecontroller.text =
                                  fromDateController;
                            });
                          } else {}
                        },

                        enabled: true,
                        readOnly: true,
                        controller:
                        _fromdatecontroller, // to trigger disabledBorder
                        decoration: InputDecoration(
                            filled: true,
                            fillColor: MyColors.whiteColorCode,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                  Radius.circular(4)),
                              borderSide: BorderSide(
                                  width: 1,
                                  color:
                                  MyColors.buttonColorCode),
                            ),
                            disabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                  Radius.circular(4)),
                              borderSide: BorderSide(
                                  width: 1, color: Colors.orange),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                  Radius.circular(4)),
                              borderSide: BorderSide(
                                  width: 1,
                                  color: MyColors.textColorCode),
                            ),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(4)),
                                borderSide: BorderSide(
                                  width: 1,
                                )),
                            errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                    Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1,
                                    color: MyColors
                                        .textBoxBorderColorCode)),
                            focusedErrorBorder:
                            OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(
                                    Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 2,
                                    color: MyColors
                                        .buttonColorCode)),
                            hintText: "DD/MM/YY",
                            suffixIcon: Icon(
                              Icons.calendar_today_outlined,
                              size: 24,
                              color: MyColors.dateIconColorCode,
                            ),
                            hintStyle: TextStyle(
                                fontSize: 18,
                                color:
                                MyColors.searchTextColorCode),
                            errorText: ""),
                      ),
                    ),
                  ],
                ),

                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text("RC Document",style: TextStyle(fontSize: 18),),
                        ],
                      ),
                    )
                ),

                Container(
                  height: 65,
                  decoration: BoxDecoration(
                      color:  MyColors.textFieldBackgroundColorCode,
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(

                        onTap: () async {
                          try {
                            List<PlatformFile> result = await FilePicker.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['pdf', 'doc'],
                              allowMultiple: false,
                            );

                            if (result.isNotEmpty) {
                              PlatformFile selectedFile = result.first;

                              // Read actual file content
                              Uint8List fileBytes = await selectedFile.readAsBytes();

                              // Convert file content to Base64
                              String encodedFile = base64Encode(fileBytes);

                              setState(() {
                                _rcDocumentfileName = selectedFile.name;
                                rcDocumentEncoded = encodedFile;
                              });

                              print("RC Document: ${selectedFile.name}");
                              print("File size: ${fileBytes.length}");
                              print("Base64: $rcDocumentEncoded");
                            }
                          } catch (e) {
                            print("RC document selection error: $e");

                            Fluttertoast.showToast(
                              msg: "Unable to select RC document",
                              toastLength: Toast.LENGTH_SHORT,
                            );
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 10,left: 10),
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
                          child: Text("Choose File",style: TextStyle(fontSize: 18),),
                        ),
                      ),
                      Expanded(
                          // child: Text(rcselecteddocument=="" ? "No file" :rcselecteddocument,style: TextStyle(fontSize: 18),)

                        child: Text(_rcDocumentfileName!=""
                            ?  _rcDocumentfileName
                            :"No file Chosen" ,style: TextStyle(fontSize: 18),)
                        // child: Text(_rcDocumentfileName!="" && _rcDocumentfileName!=null ? _rcDocumentfileName :  "No file Chosen" ,style: TextStyle(fontSize: 18),)
                      )
                    ],
                  ),
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(top:17,bottom: 8),
                      child: Row(
                        children: [
                          Text("Insurance Document",style: TextStyle(fontSize: 18),),

                        ],
                      ),
                    )
                ),
                Container(
                  height: 65,
                  decoration: BoxDecoration(
                      color: MyColors.textFieldBackgroundColorCode,
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          try {
                            List<PlatformFile> result = await FilePicker.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['pdf', 'doc'],
                              allowMultiple: false,
                            );

                            if (result.isNotEmpty) {
                              PlatformFile selectedFile = result.first;

                              // Read actual file content
                              Uint8List fileBytes = await selectedFile.readAsBytes();

                              // Convert file content to Base64
                              String encodedFile = base64Encode(fileBytes);

                              setState(() {
                                _insuranceDocumentfileName = selectedFile.name;
                                insuranceDocumentEncoded = encodedFile;
                              });

                              print("Insurance Document: ${selectedFile.name}");
                              print("File size: ${fileBytes.length}");
                              print("Base64: $insuranceDocumentEncoded");
                            }
                          } catch (e) {
                            print("Insurance document selection error: $e");

                            Fluttertoast.showToast(
                              msg: "Unable to select Insurance document",
                              toastLength: Toast.LENGTH_SHORT,
                            );
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 10,left: 10),
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            gradient: LinearGradient(
                              colors: [
                                MyColors.linearGradientGreyColorCode,
                                MyColors.linearGradientGrey2ColorCode,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Text("Choose File",style: TextStyle(fontSize: 18),),
                        ),
                      ),
                      Expanded(child: Text(_insuranceDocumentfileName!='' ? _insuranceDocumentfileName :"No file Chosen",style: TextStyle(fontSize: 18),))

                    ],
                  ),
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(top:17,bottom: 8),
                      child: Row(
                        children: [
                          Text("PUC Document",style: TextStyle(fontSize: 18),),
                        ],
                      ),
                    )
                ),
                Container(
                  height: 65,
                  decoration: BoxDecoration(
                      color: MyColors.textFieldBackgroundColorCode,
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          try {
                            List<PlatformFile> result = await FilePicker.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['pdf', 'doc'],
                              allowMultiple: false,
                            );

                            if (result.isNotEmpty) {
                              PlatformFile selectedFile = result.first;

                              // Read actual file content
                              Uint8List fileBytes = await selectedFile.readAsBytes();

                              // Convert file content to Base64
                              String encodedFile = base64Encode(fileBytes);

                              setState(() {
                                _pucDocumentfileName = selectedFile.name;
                                pucDocumentEncoded = encodedFile;
                              });

                              print("PUC Document: ${selectedFile.name}");
                              print("File size: ${fileBytes.length}");
                              print("Base64: $pucDocumentEncoded");
                            }
                          } catch (e) {
                            print("PUC document selection error: $e");

                            Fluttertoast.showToast(
                              msg: "Unable to select PUC document",
                              toastLength: Toast.LENGTH_SHORT,
                            );
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 10,left: 10),
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            gradient: LinearGradient(
                              colors: [
                                MyColors.linearGradientGreyColorCode,
                                MyColors.linearGradientGrey2ColorCode,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Text("Choose File",style: TextStyle(fontSize: 18),),
                        ),
                      ),
                      Expanded(child: Text(_pucDocumentfileName!='' ? _pucDocumentfileName :"No file Chosen",style: TextStyle(fontSize: 18),))
                    ],
                  ),
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding:  EdgeInsets.only(top:17,bottom: 8),
                      child: Row(
                        children: [
                          Text("Other Document",style: TextStyle(fontSize: 18),),
                        ],
                      ),
                    )
                ),
                Container(
                  height: 65,
                  decoration: BoxDecoration(
                      color: MyColors.textFieldBackgroundColorCode,
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          try {
                            List<PlatformFile> result = await FilePicker.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['pdf', 'doc'],
                              allowMultiple: false,
                            );

                            if (result.isNotEmpty) {
                              PlatformFile selectedFile = result.first;

                              // Read actual file content
                              Uint8List fileBytes = await selectedFile.readAsBytes();

                              // Convert file content to Base64
                              String encodedFile = base64Encode(fileBytes);

                              setState(() {
                                _otherDocumentfileName = selectedFile.name;
                                otherDocumentEncoded = encodedFile;
                              });

                              print("Other Document: ${selectedFile.name}");
                              print("File size: ${fileBytes.length}");
                              print("Base64: $otherDocumentEncoded");
                            }
                          } catch (e) {
                            print("Other document selection error: $e");

                            Fluttertoast.showToast(
                              msg: "Unable to select Other document",
                              toastLength: Toast.LENGTH_SHORT,
                            );
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.only(right: 10,left: 10),
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            gradient: LinearGradient(
                              colors: [
                                MyColors.linearGradientGreyColorCode,
                                MyColors.linearGradientGrey2ColorCode,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Text("Choose File",style: TextStyle(fontSize: 18),),
                        ),
                      ),
                      Expanded(child: Text(_otherDocumentfileName!='' ? _otherDocumentfileName :"No file Chosen",style: TextStyle(fontSize: 18),))

                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        // firstDate: DateTime.now(),
        firstDate: DateTime(2015, 8),
        // firstDate: DateTime.now().subtract(Duration(days: 1)),
        lastDate: DateTime.now());
    if (picked != null /*&& picked != selectedDate*/) {
      setState(() {
        selectedDate = picked;
        _fromdatecontroller.text = selectedDate.day.toString() +
            "/" +
            selectedDate.month.toString() +
            "/" +
            selectedDate.year.toString();
        // date=selectedDate.year.toString()+"-"+selectedDate.month.toString()+"-"+selectedDate.day.toString();
        date = DateFormat('d-MMMM-yyyy').format(DateTime.now());
        print("Selected Date------------"+date);
      });
    }
  }
  _validation(){

    print("VendorName--"+VendorName.toString());
    print("BranchName--"+BranchName.toString());
    print("DriverName--"+DriverName.toString());
    print("DeviceName--"+DeviceName.toString());

    print("fromDate--"+fromDate.toString());

    if(VendorName==null){
      Fluttertoast.showToast(
        msg: "Please Enter Vendor Name___!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(BranchName=="--Select--"){
      Fluttertoast.showToast(
        msg: "Please Enter Branch Name___!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else if(BranchName==null){
      Fluttertoast.showToast(
        msg: "Please Enter Branch Name___!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else
    if(_vehicleidcontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg: "Please Enter Vehicle Id",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else if(_vehicleNumbercontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg: "Please Enter Vehicle Number",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_vehicleNumbercontroller.text.length!=10){
      Fluttertoast.showToast(
        msg: "Vehicle Number field 10 character allow...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else if(!regexvehicle.hasMatch(_vehicleNumbercontroller.text)){
      Fluttertoast.showToast(
        msg: "Vehicle number should contain digits & alphabets only...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else if(_vehicleNamecontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg: "Please Enter Vehicle Name",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }  else if (!validCharacters.hasMatch(_vehicleNamecontroller.text)) {
      Fluttertoast.showToast(
        msg: "Only Alphanumeric value allow in Vehicle Name Field...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );

    }else if(vehicleid==0){
        Fluttertoast.showToast(
          msg: "Please Select Vehicle Type",
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
        );
    }
    /*else if(!regexcharacter.hasMatch(_fuelTypecontroller.text)){
      Fluttertoast.showToast(
        msg: "Fuel Field allow only Alphabets and space...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }*/
  /*  else if(_vehicleTypecontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg: "Please Enter Vehicle Type",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }*/else if(_fuelTypecontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg: "Please Enter Fuel Type",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }/*else
     if(vehicletypedropdownvalue=='Select'){
        Fluttertoast.showToast(
        msg: "Please Select the vehicle type from DropDown List...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        );
    }*/else if(_speedLimitcontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg: "Please enter Speed Limit field...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(DriverName==null){
      Fluttertoast.showToast(
        msg: "Please Select Driver Name",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(DeviceName==null){
      Fluttertoast.showToast(
        msg: "Please Select Device Name",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else if(_currentOdometercontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg: "Please Enter Current Odometer Number",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else if(fromDate==null){
      Fluttertoast.showToast(
        msg: "Please Enter Vehicle Validity..!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else if(fromDate=="null"){
      Fluttertoast.showToast(
        msg: "Please Enter Vehicle Validity..!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );}
    else if(fromDate==""){
      Fluttertoast.showToast(
        msg: "Please Enter Vehicle Validity..!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    else {
      print("driverid----->>>>>>>>>>>"+driverid.toString());
      print("deviceid----->>>>>>>>>>>"+deviceid.toString());

      print("deviceid----->>>>>>>>>>>"+fromDate.toString());

      if(widget.flag==1){
        // print("add" + rcDocumentEncoded+","+insuranceDocumentEncoded+","+pucDocumentEncoded+","+otherDocumentEncoded,);

        _mainBloc.add(AddVehicleEvents(
            addVehicleRequest: AddVehicleRequest(
              // vsrNo:int.parse(_vehicleidcontroller.text),
              vendorSrNo:vendorid!=selectedVendorid?selectedVendorid:vendorid,
              branchSrNo:branchid!=selectedbranchid?selectedbranchid:branchid,
              vehicleRegNo:_vehicleNumbercontroller.text,
              vehicleName:_vehicleNamecontroller.text,
              fuelType:_fuelTypecontroller.text,
              speedLimit:int.parse(_speedLimitcontroller.text),
              vehicleType:vehicleid.toString(),
              driverSrNo:int.parse(driverIdd),
              deviceSrNo:deviceid,
              currentOdometer:double.parse(_currentOdometercontroller.text),
              vehicleRc:rcDocumentEncoded,
              vehicleInsurance:insuranceDocumentEncoded,
              vehiclePuc:pucDocumentEncoded,
              vehicleOther:otherDocumentEncoded,
              acUser:userName,
              acStatus:activeStatus ? 'Y' : 'N',
            vehicleExpireDate: fromDate,
            ),
            token: token)
        );
      }else{
        if(widget.searchText){
          print("edit " +widget.searchData.vsrNo.toString());

        }else{
          print("edit " +widget.datum.vsrNo.toString());

        }
        print(_rcDocumentfileName+","+_insuranceDocumentfileName+","+_pucDocumentfileName+","+_otherDocumentfileName);
        _mainBloc.add(EditVehicleEvents(
            editVehicleRequest: EditVehicleRequest(
              vsrNo:widget.searchText ? widget.searchData.vsrNo : widget.datum.vsrNo,
              vendorSrNo:vendorid!=selectedVendorid?selectedVendorid:vendorid,
              branchSrNo:branchid!=selectedbranchid?selectedbranchid:branchid,
              vehicleRegNo:_vehicleNumbercontroller.text,
              vehicleName:_vehicleNamecontroller.text,
              fuelType:_fuelTypecontroller.text,
              speedLimit:int.parse(_speedLimitcontroller.text),
              vehicleType:vehicleid.toString(),
              driverSrNo:int.parse(driverIdd),
              deviceSrNo:deviceid,
              currentOdometer:double.parse(_currentOdometercontroller.text),
              vehicleRc:rcDocumentEncoded,
              vehicleInsurance:insuranceDocumentEncoded,
              vehiclePuc:pucDocumentEncoded,
              vehicleOther:otherDocumentEncoded,
              acUser:userName,
              acStatus:activeStatus ? 'Y' : 'N',
              vehicleExpireDate: fromDate,

            ),
            token: token, vehicleid: widget.searchText ? widget.searchData.vsrNo! :widget.datum.vsrNo!)
        );
      }

    }
  }


  Future<String> getvehicleType() async {
    setState(() {
      _isLoading=true;
    });
    print(Constant.vehicleTypeUrl);
    var response = await http.get(Uri.parse(Constant.vehicleTypeUrl),  headers: <String, String>{
      'Authorization': "Bearer $token",
    },);
    if (response.statusCode == 200) {
      var resBody = json.decode(response.body);
      setState(() {
        _isLoading=false;
        vehicletypedropdown=resBody['data'][0]["vehicleType"];
        // vehicleid=resBody[0]["srNo"];
        if(userName!=''){
          data = resBody['data'];
        }
      });
      print(resBody);
      //getDriverlist();
      return "Success";
    }else{
      setState(() {
        _isLoading=false;
      });
      throw Exception('Failed to load data.');
    }
  }
  Future<String> getDriverlist() async {
    setState(() {
      _isLoading=true;
    });
    print("Driver List URl---"+Constant.driverNamesUrl+""+selectedVendorid.toString()+"/"+selectedbranchid.toString()+token);
    /*var response = await http.get(Uri.parse(Constant.driverNamesUrl+"/"+selectedVendorid.toString()+"/"+selectedbranchid.toString()),  headers: <String, String>{
      'Authorization': "Bearer $token",
    },);*/

    final url = Uri.parse(Constant.driverNamesUrl+"/"+selectedVendorid.toString()+"/"+selectedbranchid.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("Driver List ---"+response.statusCode.toString());


    print("Driver List ---"+responseBody.toString());
    if (response.statusCode == 200) {
      var resBody = json.decode(responseBody);
      setState(() {
        _isLoading=false;
        driverNamedropdown=resBody['data'][0]["driverName"];
        // driverid=resBody[1]["driverId"];
        // if(userName!=''){
          driverData = resBody['data'];
        // }
      });
      DriverNameCompleteList.clear();
    DriverData driverDataList= DriverData.fromJson(jsonDecode(responseBody));
      print("driverName====================="+driverDataList!.data.first.driverName);
      DriverNameCompleteList.addAll(driverDataList!.data);
      driverNotAvailable=false;
      print(resBody);
      //getDevicelist();
      return "Success";
    }else{
      setState(() {
        _isLoading=false;
        DriverNameCompleteList.clear();
          driverNotAvailable=true;
      });


      throw Exception('Failed to load data.');
    }
  }
  Future<String> getDriverId(String driverName) async {
    setState(() {
      _isLoading=true;
    });


    print("getDriverId Called------------------>>>>>>>>>>"+token.toString()+"////");
int id;
if(selectedVendorid==0){
  id=vendorid;
}
else{
  id=selectedVendorid;
}
print("id-->>>>>>>>"+id.toString());
    int bId;
    if(selectedbranchid==0){
      bId=branchid;
    }
    else{
      bId=selectedbranchid;
    }
    print("bId-->>>>>>>>"+bId.toString());
    //  {VendorId}/{BranchId}/{DriverName}

    print("Driver Id URl---"+Constant.driverIdUrl+""+id.toString()+"/"+

        bId.toString()+"/"+driverName.toString());
    var response = await http.get(Uri.parse(
        Constant.driverIdUrl+"/"+id.toString()+"/"+
           bId.toString()+"/"+driverName.toString()),
      headers: <String, String>{
      'Authorization': "Bearer $token",
    },);
   // "value": "25"
    print("response.statusCode ---->>>>>>>"+response.statusCode.toString() );
    if (response.statusCode == 200) {
      var resBody = json.decode(response.body);
      setState(() {
        _isLoading=false;
        driverIdd=resBody['value'];
        // driverid=resBody[1]["driverId"];
        // if(userName!=''){
        //driverData = resBody['data'];
        // }
        print("driverIdd---->>>>>>>>>>>>>>>>>>"+driverIdd.toString());
      });


      print(resBody);
      //getDevicelist();
      return "Success";
    }
   else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      throw Exception('Failed to load data.');

    }
    else{
      setState(() {
        _isLoading=false;
      });

      throw Exception('Failed to load data.');
    }
  }
  Future<String> getDevicelist() async {
    setState(() {
      _isLoading=true;
    });
    print("Device List URL--------"+Constant.deviceNamesUrl+""+selectedVendorid.toString()+"/"+selectedbranchid.toString());

   /* var response = await http.get(Uri.parse(Constant.deviceNamesUrl+"/"+selectedVendorid.toString()+
        "/"+selectedbranchid.toString()),
      headers: <String, String>{
      'Authorization': "Bearer $token",
    },);*/


    final url = Uri.parse(Constant.deviceNamesUrl+"/"+selectedVendorid.toString()+
        "/"+selectedbranchid.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("Device Response------"+responseBody.toString());
    if (response.statusCode == 200) {
      var resBody = json.decode(responseBody);
      setState(() {
        _isLoading=false;
        deviceNamedropdown=resBody['data'][0]["deviceName"];
      deviceNamedropdown.length.toString();

        // deviceid=resBody[1]["deviceId"];
        // if(userName!=''){
        deviceData = resBody['data'];
        // }
      });
      https://vtsgpsapi.m-techinnovations.com/api/Device/FillDeviceNoList/14/130
      DeviceNameCompleteList.clear();
      DeviceDataResponse deviceDataList= DeviceDataResponse.fromJson(jsonDecode(responseBody));
      DeviceNameCompleteList.addAll(deviceDataList!.data);
      print("device Name list length====================="+DeviceNameCompleteList!.length.toString());

      deviceNotAvailable=false;

      //     print("device list----"+resBody);
      return "Success";
    }else{
      setState(() {
        _isLoading=false;
      });
      DeviceNameCompleteList.clear();
        deviceNotAvailable=true;
      print(response.statusCode.toString());
      throw Exception('Failed to load data.');
    }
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
      print("vendorList.length======================="+vendorList.length.toString());
      isInsideOneCompany=false;

    }
    else{
      print("vendorList.vendorid ---"+vendorid.toString());
      print("vendorList.vendorName ---"+vendorName.toString());
      VendorDatum v=new VendorDatum(vendorId: vendorid,vendorName: vendorName);
      vendorList.add(v);
      print("vendorList.length---"+vendorList.length.toString());
      print("vendorList.length---"+vendorList.first.vendorName.toString());
      print("Else---");
      isInsideOneCompany=true;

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
        isBranchListOneItem=false;
      }
      else{
        isBranchListOneItem=true;

      }
    }

    return "Success";
  }
}
