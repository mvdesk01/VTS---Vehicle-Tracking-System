
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_vts/model/login/login_response.dart';
import 'globals.dart';
import  'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_vts/util/constant.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_vts/screen/login/login_screen.dart';

class InactivityManager with WidgetsBindingObserver {
  static final InactivityManager _instance = InactivityManager._internal();

  factory InactivityManager() => _instance;

  InactivityManager._internal();
 // static late SharedPreferences sharedPreferences;
  final storage = FlutterSecureStorage();

  Timer? _inactivityTimer;
   int _inactivityDuration = 900; // 20 minutes in seconds 1200
  late String token = "";
  //late SharedPreferences sharedPreferences;
  late String userName = "";
  late String vendorName = "", branchName = "", userType = "";
  late int branchid = 0, vendorid = 0,userId=0;

  void startTimer() {
    _resetTimer();
  }
 void _resetTimer()  {
      getData();
      print("Setting _inactivityDuration-----------" + _inactivityDuration.toString());
    print('User reset timerrrrrrrrrrrr');
    try{
      print('User reset timerrrrrrrrrrrr try block---');

      _inactivityTimer?.cancel();
    _inactivityTimer = Timer(Duration(seconds: _inactivityDuration), _handleInactivity);
    }catch (error, _) {
  print('User reset timerrrrrrrrrrrr catch block---'+error.toString());
}

  }
  Future<void> getData()
  async {
    // sharedPreferences = await SharedPreferences.getInstance();
    // //if(await shared Preferences.setBool("isSwitched", isSwitched)!);
    // if (sharedPreferences.getInt("InactivityTimeOut") != null) {
    //   _inactivityDuration = sharedPreferences.getInt("InactivityTimeOut")!;
    //   print("Setting _inactivityDuration-----------here" + _inactivityDuration.toString());
    // }

    String? inactivityTimeOut = await storage.read(key: 'InactivityTimeOut');

  //  print("inactivityTimeOut--**********---- ${inactivityTimeOut}");

    if( inactivityTimeOut ==null )
      {
        print("inactivityTimeOut--**********---- is nullllll so it assigned as 900");
        _inactivityDuration=900;
      }
    else
      {
        print("inactivityTimeOut--**********---- ${inactivityTimeOut}");
        _inactivityDuration=int.parse(inactivityTimeOut!)*60;

      }


    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    print("token--**********---- ${token}");

    String? userIdd = await storage.read(key: 'UserID');
    userId=int.parse(userIdd!);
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





  }

  void _handleInactivity() {
    // Handle inactivity, e.g., logout the user
    print('User has been inactive for 20 minutes.');
   _logoutUser();
  }

  void _logoutUser() {


    updateLogout(

        "application",
        vendorid,
        branchid,
        userId,
        "123456789123456",
       token) .then((value) =>
        print("--------------HERE---------------${value.message}--------------"));
    // Implement your logout logic here
    // Example:
    // Navigator.of(Navigator.of(context).context).pushReplacementNamed('/login');
    print('_logoutUser called...');
    navigatorKey.currentState?.pushReplacementNamed('/login');
   // Navigator.pushNamed(context, '/login');
   // navigationService.replaceWith('/login');
  }

  Future<LoginResponse> updateLogout(

      String menuCaption,
      int vendorSrNo,
      int branchsrno,
      int userId,
      String sessionId,
      String token) async {
    print(Constant.updatelogoutUrl);
    final response = await http.post(
      Uri.parse(Constant.updatelogoutUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(<String, String>{
        'menuCaption': menuCaption,
        'vendorSrNo': vendorSrNo.toString(),
        'branchSrNo': branchsrno.toString(),
        'userId': userId.toString(),
        'sessionId': sessionId.toString(),
      }),
    );
    print("updateLogout------->"+response.body );
    print("updateLogout statusCode ------->"+response.statusCode.toString() );

    if (response.statusCode == 200) {

    } else {
    }
    return LoginResponse.fromJson(jsonDecode(response.body));
  }
  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      print('User reset timerrrrrrrrrrrr  resumed');
      _inactivityTimer?.cancel();
     // startTimer();
    }else if (state == AppLifecycleState.detached) {
      print(' AppLifecycleStatedetached ');

      String? loginScreenFlag = await storage.read(key: 'IsLoginScreenPaused');
      print('User reset timerrrrrrrrrrrr AppLifecycleStatedetached  loginScreenFlag-'+loginScreenFlag!);


      if(!(loginScreenFlag=="true")) {
        _inactivityTimer?.cancel();
        updateLogout(
            "application",
            vendorid,
            branchid,
            userId,
            "123456789123456",
            token
        ).then((value) =>
            print("--------------HERE---------------${value
                .message}--------------"));
      }
    }
    else if (state == AppLifecycleState.inactive) {
      print('User reset timerrrrrrrrrrrr inactive ');


      String? loginScreenFlag = await storage.read(key: 'IsLoginScreenPaused');
      print('User reset timerrrrrrrrrrrr inactive  loginScreenFlag-'+loginScreenFlag!);


      if(!(loginScreenFlag=="true"))
      {
      //  _inactivityTimer?.cancel();
      startTimer();
      }
    }
    else if (state == AppLifecycleState.paused) {

      //  _inactivityTimer?.cancel();
   //   String? isActivityPausedValue = await storage.read(key: 'isActivityPaused');
     // print('User reset timerrrrrrrrrrrr paused  -'+isActivityPausedValue!);


      String? loginScreenFlag = await storage.read(key: 'IsLoginScreenPaused');
      print('User reset timerrrrrrrrrrrr paused  loginScreenFlag-'+loginScreenFlag!);


      if(!(loginScreenFlag=="true"))
        {
          await storage.write(key: 'isActivityPaused', value:"true");

          String? isActivityPausedValue = await storage.read(key: 'isActivityPaused');
          print('User reset timerrrrrrrrrrrr paused  -'+isActivityPausedValue!);
          startTimer();
        }



    }

  }




}
