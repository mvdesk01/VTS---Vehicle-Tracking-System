

import 'dart:convert';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart' hide Key;
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/Forgotpassword/Updatepassword_request.dart';
import 'package:flutter_vts/model/alert/vehicle_fill_srno_response.dart';
import 'package:flutter_vts/model/changePassword/changepassword_request.dart';
import 'package:flutter_vts/model/dashbord/dashboard_response.dart';
import 'package:flutter_vts/model/login/forget_password_request.dart';
import 'package:flutter_vts/model/user/create_user/assign_menu_list_response.dart';
import 'package:flutter_vts/model/vehicle/vehicle_fill_response.dart';
import 'package:flutter_vts/screen/comman_screen/multi_select_vehicle_screen.dart';
import 'package:flutter_vts/screen/home/home_screen.dart';
import 'package:flutter_vts/screen/login/login_screen.dart';
import 'package:flutter_vts/screen/master/alert/add_alert_master_screen.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/custome_dialog.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:email_validator/email_validator.dart';
import 'package:encrypt/encrypt.dart';
import 'package:snippet_coder_utils/FormHelper.dart';
import 'package:jiffy/jiffy.dart';
import 'package:crypto/crypto.dart';



import 'package:flutter/material.dart';
import 'package:flutter_vts/model/alert_notification/fill_alert_notification_vehicle_response.dart';
import 'package:flutter_vts/model/alert_notification/filter_notification_alert_type_response.dart';
import 'package:flutter_vts/model/filter/Vendor_response.dart';
import 'package:flutter_vts/model/filter/branch_response.dart';
import '../../model/alert_notification/filter_alert_notification_response.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class UpdatePasswordScreen extends StatefulWidget {
  int userid;


  UpdatePasswordScreen({required this.userid});
  @override
  _UpdatePasswordScreenState createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
 // late SharedPreferences sharedPreferences;
  late String token="";
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  TextEditingController emailidcontroller=new TextEditingController();
  late int branchid = 0, vendorid = 0,userId=0,branchSrNo=0,branchSrNoValue=0;
  int pageNumber=1;
  late String userName = "";
  late String vendorName = "", branchName = "", userType = "";
  late String encryptedPassword = "";
  late String   encryptedconfirmPassword = "";
  late String   encryptedoldPassword = "";

  TextEditingController _oldmpasswordcontroller = new TextEditingController();
  TextEditingController _confirmpasswordcontroller = new TextEditingController();
  TextEditingController _newpasswordcontroller = new TextEditingController();

  ForgetPasswordRequest forgetPasswordRequest = ForgetPasswordRequest();
  Updatepassword_request  updatePasswordRequest = Updatepassword_request();

  TextEditingController otpwordcontroller = new TextEditingController();

  bool isVisiblePassword=false;

  final storage = FlutterSecureStorage();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _mainBloc = BlocProvider.of(context);
    getdata();
  }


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

    if (sharedPreferences.getInt("UserID") != null) {
      userId = sharedPreferences.getInt("UserID")!;

    }


    if (sharedPreferences.getInt("branchSrNo") != null) {
      branchSrNo = sharedPreferences.getInt("branchSrNo")!;
      setState(() {
        branchSrNoValue=branchSrNo;
      });
      print("branchSrNoValue ${branchSrNoValue}");

    }
*/

    String? branchSrNoo = await storage.read(key: 'branchSrNo');
    branchSrNo=int.parse(branchSrNoo!);
    setState(() {
      branchSrNoValue=branchSrNo;
    });


    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    print("token--**********---- ${token}");


    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);

    String? userIdd = await storage.read(key: 'UserID');
    userId=int.parse(userIdd!);

    String? userNamee = await storage.read(key: 'Username');
    userName=userNamee!;

    String? vendorNamee = await storage.read(key: 'VendorName');
    vendorName=vendorNamee!;


    String? branchNamee = await storage.read(key: 'BranchName');
    branchName=branchNamee!;


    String? userTypee = await storage.read(key: 'UserType');
    userType=userTypee!;

  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("UPDATE PASSWORD"),
      ),
      body:
      _changePassword(),
    );
  }



/*  _changePassword(){
    return LoadingOverlay(
      isLoading: _isLoading,
      opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: Color(0xFFCE4A6F),
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context,state){
          if (state is ChangeOldPasswordUserLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }else   if (state is ChangeOldPasswordUserLoadedState) {
            setState(() {
              _isLoading = false;
            });
            if (state.changepassword_Response.succeeded != null) {
              if (state.changepassword_Response.succeeded!) {
                Fluttertoast.showToast(
                  msg: state.changepassword_Response.message!,
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          BlocProvider(
                              create: (context){
                                return MainBloc(webService: WebService());
                              },
                              child:HomeScreen()
                          ),

                    ),
                        (Route<dynamic> route) => false);
                // CustomDialog()
                //     .popUp(context, state.checkForgetPasswordUserResponse.message!);
              } else {
                Fluttertoast.showToast(
                  msg:state.changepassword_Response.message!,
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
              }
            }
          }else   if (state is ChangeOldPasswordUserErrorState) {
            setState(() {
              _isLoading = false;
            });
            Fluttertoast.showToast(
              msg:"Something Went Wrong,Please try again",
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
            );
          }
        },
        child: SingleChildScrollView(
          child:Padding(
            padding: const EdgeInsets.only(top:20.0,left: 15,right: 15,bottom: 20),
            child: Column(
              children: [

                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top:6.0,bottom: 8),
                      child: Row(
                        children: [
                          Text("Old Password",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),

                TextField(
                  controller: _oldmpasswordcontroller,
                  enabled: true, // to trigger disabledBorder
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
                  obscureText: true,
                ),

                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top:6.0,bottom: 8),
                      child: Row(
                        children: [
                          Text("New Password",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  enabled: true, // to trigger disabledBorder
                  controller: _newpasswordcontroller,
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
                  obscureText: true,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top:6.0,bottom: 8),
                      child: Row(
                        children: [
                          Text("Confirm Password",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),

                TextField(
                  controller: _confirmpasswordcontroller,
                  enabled: true, // to trigger disabledBorder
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
                  obscureText: true,
                ),

               *//* Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child:*//*
                    Expanded(
                      flex: 2,
                      child:
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap:(){
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => BlocProvider(
                                        create: (context) {
                                          return MainBloc(webService: WebService());
                                        },
                                        child: HomeScreen()))
                            );
                          },
                          child:Container(
                            alignment: Alignment.center,
                            width: 128,
                            height: 48,
                            padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 2,right: 2),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(Radius.circular(10)),
                                border: Border.all(color: MyColors.dateIconColorCode)
                            ),
                            child: Text("Close",style: TextStyle(color: MyColors.text4ColorCode,fontSize: 20)),
                          ),
                        ),


                        GestureDetector(
                          onTap:(){
                            _validation();
                          },
                          child: Container(
                            alignment: Alignment.center,
                            width: 128,
                            height: 48,
                            margin: const EdgeInsets.only(left: 15),
                            padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 2,right: 2),
                            decoration: BoxDecoration(
                                color: MyColors.blueColorCode,
                                borderRadius: BorderRadius.all(Radius.circular(10)),
                                border: Border.all(color: MyColors.textBoxBorderColorCode)
                            ),
                            child: Text("Save",style: TextStyle(color: MyColors.whiteColorCode,fontSize: 20),),
                          ),
                        )

                      ],
                    ),
                  )

              //  ),
              ],
            ),
          ) ,
        ),
      ),
    );
  }*/


  _changePassword(){
    return LoadingOverlay(
      isLoading: _isLoading,
      opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: Color(0xFFCE4A6F),
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context,state){

          if(state is UpdatePasswordUserLoadingState){
            setState(() {
              _isLoading = true;
            });
          }
          else
          if(state is UpdatePasswordUserLoadedState){
            setState(() {
              _isLoading = false;
            });
            print("OtpVerificationLoadedState"+state.changepassword_Response.succeeded!.toString());
                Fluttertoast.showToast(
                    msg: state.changepassword_Response.message.toString(),
                  timeInSecForIosWeb: 1,
                  toastLength: Toast.LENGTH_SHORT
                );

            if(state.changepassword_Response.succeeded==true) {

              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BlocProvider(
                          create: (context) {
                            return MainBloc(webService: WebService());
                          },
                          child: LoginScreen()
                      )));


            } else{
              Fluttertoast.showToast(
                  msg: state.changepassword_Response.message.toString(),
                  timeInSecForIosWeb: 1,
                  toastLength: Toast.LENGTH_SHORT
              );

            }
          }
          else
          if(state is UpdatePasswordUserErrorState){
            setState(() {
              _isLoading = false;
            });
          }
        },
        child: SingleChildScrollView(
          child:Padding(
            padding: const EdgeInsets.only(top:100.0,left: 15,right: 15,bottom: 20),
            child:
            Column(
              children: [


                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top:6.0,bottom: 8),
                      child: Row(
                        children: [
                          Text("New Password",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  enabled: true, // to trigger disabledBorder
                  controller: _newpasswordcontroller,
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

                    suffixIcon: IconButton(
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
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: isVisiblePassword ? false : true,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top:6.0,bottom: 8),
                      child: Row(
                        children: [
                          Text("Confirm Password",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),

                TextField(
                  controller: _confirmpasswordcontroller,
                  enabled: true, // to trigger disabledBorder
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
                    suffixIcon: IconButton(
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
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText:  isVisiblePassword ? false : true,
                ),

                Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child:
                    Expanded(flex: 2,child:
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap:(){
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => BlocProvider(
                                        create: (context) {
                                          return MainBloc(webService: WebService());
                                        },
                                        child: LoginScreen()))
                            );
                          },
                          child:Container(
                            alignment: Alignment.center,
                            width: 128,
                            height: 48,
                            padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 2,right: 2),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(Radius.circular(10)),
                                border: Border.all(color: MyColors.dateIconColorCode)
                            ),
                            child: Text("Close",style: TextStyle(color: MyColors.text4ColorCode,fontSize: 20)),
                          ),
                        ),


                        GestureDetector(
                          onTap:(){
                            _validation();
                          },
                          child: Container(
                            alignment: Alignment.center,
                            width: 128,
                            height: 48,
                            margin: const EdgeInsets.only(left: 15),
                            padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 2,right: 2),
                            decoration: BoxDecoration(
                                color: MyColors.blueColorCode,
                                borderRadius: BorderRadius.all(Radius.circular(10)),
                                border: Border.all(color: MyColors.textBoxBorderColorCode)
                            ),
                            child: Text("Update",style: TextStyle(color: MyColors.whiteColorCode,fontSize: 20),),
                          ),
                        )

                      ],
                    ),
                    )

                ),

              /*  Text("FORGOT PASSWORD",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 22),),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top:30.0,bottom: 8),
                      child:
                      Row(
                        children: [
                          Text("Register Email Id",style: TextStyle(fontSize: 18,color: MyColors.blackColorCode),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: emailidcontroller,
                  enabled: true, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Color(0xFFF2F2F2),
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
                    labelText: "example@gmail.com",
                    labelStyle: TextStyle(fontSize: 16,color: MyColors.textfieldlableColorCode),
                    // hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),

                Column(
                  children: [
                    TextField(
                      controller: otpwordcontroller,
                      enabled: true, // to trigger disabledBorder
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Color(0xFFF2F2F2),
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
                        labelText: "Enter OTP",
                        labelStyle: TextStyle(fontSize: 16,color: MyColors.textfieldlableColorCode),
                        // hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                        errorText: "",
                      ),
                      // controller: _passwordController,
                      // onChanged: _authenticationFormBloc.onPasswordChanged,
                      obscureText: true,
                    ),
                    GestureDetector(
                      onTap:(){
                        // CustomDialog().popUp(context,"Link successfully sent on your register email.");

                        if(!EmailValidator.validate(emailidcontroller.text)){
                          Fluttertoast.showToast(
                            msg: "Please Enter Valid Email-Id",
                            toastLength: Toast.LENGTH_SHORT,
                            timeInSecForIosWeb: 1,);
                        }

                        else{
                          print("success");
                          _mainBloc.add(Forgotpasswords(token: token, email: emailidcontroller.text));
                          // sendVerificationCode(emailidcontroller.text,otp);
                          //sendVerificationEmail(emailidcontroller.text, otp);
                          */
                /* if(otpwordcontroller.text==otp){
                         Navigator.push(
                             context,
                             MaterialPageRoute(
                                 builder: (_) => BlocProvider(
                                     create: (context) {
                                       return MainBloc(webService: WebService());
                                     },
                                     child: ChangePasswordScreen()
                                 )));

                       }else
                       {
                         Fluttertoast.showToast(msg: "enter correct code");
                       }*/
                /*
                        }

                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: 148,
                        height: 48,
                        margin: const EdgeInsets.only(left: 15),
                        padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 20,right: 20),
                        decoration: BoxDecoration(
                            color: MyColors.blueColorCode,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            border: Border.all(color: MyColors.textBoxBorderColorCode)
                        ),
                        child: Text("Get OTP",style: TextStyle(color: MyColors.whiteColorCode,fontSize: 20),),
                      ),
                    )
                  ],
                )
                ,



                Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      */
                /* Container(
                        alignment: Alignment.center,
                        width: 148,
                        height: 48,
                        padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 20,right: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          border: Border.all(color: MyColors.textBoxBorderColorCode)
                        ),
                        child: Text("Close",style: TextStyle(color: MyColors.textColorCode,fontSize: 20)),
                      ),*/
                /*

                      GestureDetector(
                        onTap:(){

                          String otp=otpwordcontroller.text.toString();
                          print("OTP---"+otp);
                          if(otp == ""){
                            Fluttertoast.showToast(
                              msg: "Please Enter OTP",
                              toastLength: Toast.LENGTH_SHORT,
                              timeInSecForIosWeb: 1,);
                          } else {
                            */
                /*  _mainBloc.add(OtpVerificationEvents(token: token,
                                otp: otp,
                                userId: int.parse(otpp)));*//*

                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => BlocProvider(
                                        create: (context) {
                                          return MainBloc(webService: WebService());
                                        },
                                        child: UpdatePasswordScreen()
                                    )));
                          }

                        },
                        child: Container(
                          alignment: Alignment.center,
                          width: 148,
                          height: 48,
                          margin: const EdgeInsets.only(left: 15),
                          padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 20,right: 20),
                          decoration: BoxDecoration(
                              color: MyColors.blueColorCode,
                              borderRadius: BorderRadius.all(Radius.circular(10)),
                              border: Border.all(color: MyColors.textBoxBorderColorCode)
                          ),
                          child: Text("Verify",style: TextStyle(color: MyColors.whiteColorCode,fontSize: 20),),
                        ),
                      )

                    ],
                  ),
                ),
                */
              ],
            ),
          ) ,
        ),
      ),
    );
  }

  _validation(){
 if(_newpasswordcontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg:"Please Enter new password...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_confirmpasswordcontroller.text.isEmpty){
      Fluttertoast.showToast(
        msg:"Please Enter Confirm Password...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else if(_newpasswordcontroller.text!=_confirmpasswordcontroller.text){
      Fluttertoast.showToast(
        msg:"New Password and Confirm Password should same...!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }else{
      // Fluttertoast.showToast(
      //   msg:"success",
      //   toastLength: Toast.LENGTH_SHORT,
      //   timeInSecForIosWeb: 1,
      // );
      firstdata();
    }
  }

  firstdata() {
    String keySTR = "abcdefghijklmno9"; //16 byte
    String ivSTR = "abcdefghijklmnop"; //16 byte
    final key = encrypt.Key.fromUtf8(keySTR);
    final iv = encrypt.IV.fromUtf8(ivSTR);
    final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.cbc, padding: 'PKCS7'));
  /*  final encrypted = encrypter.encrypt(_newpasswordcontroller.text, iv: iv);
    print("here is your ecrypyted data:  " + encrypted.base64.toString());
    encryptedPassword= encrypted.base64.toString();
    setState(() {
     // _newpasswordcontroller.text = encryptedPassword;
    });

    print("_passwordcontroller text  "+_newpasswordcontroller.text);

    final encrypted1 = encrypter.encrypt(_confirmpasswordcontroller.text, iv: iv);
    print("here is your ecrypyted data:  " + encrypted1.base64.toString());
    encryptedconfirmPassword= encrypted1.base64.toString();
    setState(() {
      //_confirmpasswordcontroller.text = encryptedconfirmPassword;
    });*/
    final input1 = _confirmpasswordcontroller.text;
    final bytes1 = utf8.encode(input1); // Convert string to bytes

    final password1 = sha256.convert(bytes1); // Perform SHA-256 hashing

    encryptedconfirmPassword=password1.toString();
    print('SHA-256 Hash encryptedconfirmPassword : ${encryptedconfirmPassword.toString()}');

    final input2 = _newpasswordcontroller.text;
    final bytes2 = utf8.encode(input2); // Convert string to bytes

    final password2 = sha256.convert(bytes2); // Perform SHA-256 hashing

    encryptedPassword=password2.toString();
    print('SHA-256 Hash encryptedPassword : ${encryptedPassword.toString()}');

    setState(() {
      updatePasswordRequest.userId=widget.userid;
      updatePasswordRequest.newPassword=encryptedPassword;
      updatePasswordRequest.confirmPassword=encryptedconfirmPassword;

    });

    _mainBloc.add(UpdatePasswordEvents(
        updatepassword_request: updatePasswordRequest, token: token));

  }


}




