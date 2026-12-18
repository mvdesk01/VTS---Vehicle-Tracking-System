import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bcrypt/bcrypt.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart' hide Key;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/login/login_response.dart';
import 'package:flutter_vts/screen/forget/forget_password_screen.dart';
import 'package:flutter_vts/screen/main/main_screen.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/SecureStorageService.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:flutter_vts/util/session_manager.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart';
import 'package:flutter_des/flutter_des.dart';
import 'package:flutter/services.dart';
import '../../model/login/CheckAssignMenuRights.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:crypto/crypto.dart';
import 'dart:convert'; // For utf8
import 'package:ssl_pinning_plugin/ssl_pinning_plugin.dart';
//import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class LoginScreen extends StatefulWidget {
  // const LoginScreen({Key? key}) : super(key: key);
  @override
  _LoginScreenState createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  bool value = false;
  late MainBloc _mainBloc;
  TextEditingController usernameController = new TextEditingController();
  TextEditingController passwordController = new TextEditingController();
  late bool _isLoading = false;
  late bool isVisiblePassword = false;
  List<MenuList> menuList = [];
  List<String> assignmenuList = [];
  late StreamSubscription<ConnectivityResult> connectivitySubscription;
  bool isConnected = false;
  late StreamSubscription subscription;
  bool isDeviceConnected = false;
  bool isAlertSet = false;

  // late SessionManager sessionManager;
  SessionManager sessionManager = SessionManager();
   WebService webService=new WebService();

 //static  late SharedPreferences sharedPreferences;
  static const String string = "techno@8521\$";
  int vendorId = 0,
      branchId = 0,
      userId = 0;
  String token = "";

  late bool dashboard = false;

  late bool vehicleStatus = false;

  late bool liveTracking = false;

  String superUser = "";
   static   bool isActivityPaused=false;

  String? _deviceId = "";
  final SecureStorageService _secureStorageService = SecureStorageService();
  final storage = const FlutterSecureStorage();
  bool _isSignatureValid = false;

  final List<String> dataOptions = [
    '2G',
    '4G',
    'TEST',
  ];

  String? selectedDataTag = '2G';

  @override
void initState()  {

    // _checkSignature();   // NEED UNCOMMENT

    //sessionManager.init();
  //  webService.getClient();
   // fetchData();
  //  _makeSecureRequest();
    //askForPermmision();
    setdata();
    _mainBloc = BlocProvider.of(context);
    // getConnectivity();

    subscription = Connectivity().onConnectivityChanged.listen((
        ConnectivityResult result) async {
      // Got a new connectivity status!
      final connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult != ConnectivityResult.mobile &&
          connectivityResult != ConnectivityResult.wifi) {
        // I am not connected to a mobile network.
        Fluttertoast.showToast(msg: "No Internet Connection",
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 3);
      }
/*           else if (connectivityResult == ConnectivityResult.mobile && connectivityResult == ConnectivityResult.wifi)  {
        // I am connected to a mobile network.
        Fluttertoast.showToast(msg: "Internate Connected",
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 3);
      }*/


    });
  }

  Future<void> _checkSignature() async {
    bool isValid = await SignatureVerifier.verifySignature();
    String Sign = await SignatureVerifier.AddSignature();
    ////print"Signature: "+ Sign);
    setState(() {
      _isSignatureValid = isValid;
    });
    await storage.write(key: 'IsLoginScreenPaused', value: "true");

    if (!_isSignatureValid) {
      showInvalidSignatureDialog(context);
      Fluttertoast.showToast(msg: "App's signature is not valid",
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 3);
      ////print"Signature is invalid. The app may be tampered with.");
    }
    /*   else{
      Fluttertoast.showToast(msg: "App's signature is valid",
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 3);
    }*/
  }

  void showInvalidSignatureDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      // Prevent dismissing the dialog by tapping outside
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async {
            // Prevent the dialog from being dismissed by the system back button
            return false;
          },
          child:  AlertDialog(
            title: Text("Invalid Signature"),
            content: Text(
                "The app signature is invalid. The application may not be secure."),
            actions: <Widget>[
              TextButton(
                child: Text("OK"),
                onPressed: () {
                    exit(0);
                  // Optionally, you can close the app or take other actions here
                },
              ),
            ],
          ),
        );
      },
    );
  }

  dispose() {
    subscription.cancel();
    super.dispose();
  }

  getConnectivity() {
    ////print"getconnectivitycalled");
    subscription = Connectivity().onConnectivityChanged.listen(
          (ConnectivityResult result) async {
        ////print"subscription");
        final connectivityResult = await (Connectivity().checkConnectivity());
        ////print"isDeviceConnected" + isDeviceConnected.toString());
        if (!isDeviceConnected && isAlertSet == false) {
          // showDialogBox();
          setState(() => isAlertSet = true);
        }
      },
    );
  }

  firstdata() {
    String keySTR = "abcdefghijklmno9"; //16 byte
    String ivSTR = "abcdefghijklmnop"; //16 byte
    /*final key = encrypt.Key.fromUtf8(keySTR);
    final iv = encrypt.IV.fromUtf8(ivSTR);
    final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.cbc, padding: 'PKCS7'));
    final encrypted = encrypter.encrypt(passwordController.text, iv: iv);
    ////print
        "here is your ecrypyted data---------->" + encrypted.base64.toString());*/


    final input = passwordController.text;
    final bytes = utf8.encode(input); // Convert string to bytes

    final digest = sha256.convert(bytes); // Perform SHA-256 hashing
    ////print'SHA-256 Hash: ${digest.toString()}');

    //utf8.decodeStream(byteStream)
    final String passwordHashed = BCrypt.hashpw(
      input,
      BCrypt.gensalt(),
    );
    ////print'passwordHashed: $passwordHashed');
     //passwordHashed: $2a$10$1vN6WBDM19yFgac86MFyce8Q48NerVyzjhzspw6f44VSMJlXaqY3G
    //$2a$10$6wTsJN8LtREeNsuOhjxR1emznDYXNrHMS9bxW5Mj2yDjw9rylNgeq

  /*  String s='\$2a\$10\$6wTsJN8LtREeNsuOhjxR1emznDYXNrHMS9bx W5Mj2yDjw9rylNgeq';
    String s1='\$2a\$10\$9PqkfV/syVPcl3i9R8P1B.ZB2sr6IaAPfeNxwRFRI566oH9hGyuFS';
    final bool checkPassword = BCrypt.checkpw(input, s1,);
    ////print'passwordHashed checkpw: $checkPassword');*/
    // _mainBloc.add(LoginEvents(
    //     username: usernameController.text, password: input));
    _mainBloc.add(
      LoginEvents(
        username: usernameController.text,
        password: input,
        dataTag: selectedDataTag!,
      ),
    );
  }
  Future<void> saveList(List<String> list) async {
    // Convert list to JSON string
    String jsonString = jsonEncode(list);
    // Save JSON string to secure storag1
    await storage.write(key: 'assignmenuList', value: jsonString);
  }

  Future<List<String>?> readList() async {
    // Read JSON string from secure storage
    String? jsonString = await storage.read(key: 'assignmenuList');
    if (jsonString != null) {
      // Convert JSON string back to list
      List<dynamic> jsonList = jsonDecode(jsonString);
      // Cast to List<String>
      return jsonList.map((item) => item as String).toList();
    }
    return null;
  }

  Future<LoginResponse> updateLogout(
      String menuCaption,
      int vendorSrNo,
      int branchsrno,
      int userId,
      String sessionId,
      String token) async {
    ////printConstant.updatelogoutUrl);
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
    ////print"updateLogout------->"+response.body );
    ////print"updateLogout statusCode ------->"+response.statusCode.toString() );

    if (response.statusCode == 200) {

    } else {
    }
    return LoginResponse.fromJson(jsonDecode(response.body));
  }

  _updateLogin(String token, int vendorid, int branchid, int userid) {
    _mainBloc.add(UpdateLoginEvents(
        menuCaption: "application",
        vendorSrNo: vendorid,
        branchSrNo: branchid,
        sessionId: "123456789123456",
        userId: userid,
        token: token));
  }

/*  setdata() async {
    sharedPreferences = await SharedPreferences.getInstance();

    if (sharedPreferences.getBool("DashBoard") != null) {
      setState(() {
        dashboard = sharedPreferences.getBool("DashBoard")!;
      });
      ////print"dashboard-----------"+dashboard.toString());

    }

    if (sharedPreferences.getBool("LiveTracking") != null) {
      setState(() {
        liveTracking = sharedPreferences.getBool("LiveTracking")!;
      });

      ////print"LiveTracling-----------"+liveTracking.toString());
    }

    if (sharedPreferences.getBool("VehicleStatus") != null) {
      setState(() {
        vehicleStatus = sharedPreferences.getBool("VehicleStatus")!;
      });
      ////print"vehicleStatus-----------"+vehicleStatus.toString());

    }
    if (sharedPreferences.getBool("RememberMe") != null) {
      setState(() {
        value = sharedPreferences.getBool("RememberMe")!;
      });

      if (value) {
        if (sharedPreferences.getString("Password") != null) {
          if (sharedPreferences.getString("Password") == "") {
          } else {
            passwordController.text = sharedPreferences.getString("Password")!;
          }
        }
        if (sharedPreferences.getString("UsernameSave") != null) {
          if (sharedPreferences.getString("UsernameSave") == "") {
          } else {
            usernameController.text =
                sharedPreferences.getString("UsernameSave")!;
          }
        }


      }
    }
  }*/
  setdata() async {
    //........await _secureStorageService.write('secure_key', 'sensitive_value');
    // bool? dashboard = await _secureStorageService.read('DashBoard');
  /*  sharedPreferences = await SharedPreferences.getInstance();

    if (sharedPreferences.getBool("DashBoard") != null) {
      setState(() {
        dashboard = sharedPreferences.getBool("DashBoard")!;
      });


      ////print"dashboard-----------" + dashboard.toString());
    }

    if (sharedPreferences.getBool("LiveTracking") != null) {
      setState(() {
        liveTracking = sharedPreferences.getBool("LiveTracking")!;
      });

      ////print"LiveTracling-----------" + liveTracking.toString());
    }

    if (sharedPreferences.getBool("VehicleStatus") != null) {
      setState(() {
        vehicleStatus = sharedPreferences.getBool("VehicleStatus")!;
      });
      ////print"vehicleStatus-----------" + vehicleStatus.toString());
    }
*/

    String? dashboardd = await storage.read(key: 'DashBoard');

    if(dashboardd=="true")
    {
      dashboard=true;
    }
    else if(dashboardd=="false")
    {
      dashboard=false;

    }
    ////print"login Screen dashboard-----------"+dashboard.toString());
    String? liveTrackingg = await storage.read(key: 'LiveTracking');

    if(liveTrackingg=="true")
    {
      liveTracking=true;
    }
    else if(liveTrackingg=="false")
    {
      liveTracking=false;

    }
    ////print"login Screen LiveTracling-----------"+liveTracking.toString());
    String? vehicleStatuss = await storage.read(key: 'VehicleStatus');

    if(vehicleStatuss=="true")
    {
      vehicleStatus=true;
    }
    else if(vehicleStatuss=="false")
    {
      vehicleStatus=false;

    }
    ////print"login Screen vehicleStatus-----------"+vehicleStatus.toString());


    String? remvalue = await storage.read(key: 'RememberMe');

    if (remvalue == "true") {
      setState(() {
        value = true;
      });
    }
    else if (remvalue == "false") {
      setState(() {
        value = false;
      });
    }


    /* if (sharedPreferences.getBool("RememberMe") != null) {
      setState(() {
        value = sharedPreferences.getBool("RememberMe")!;
      });*/
    if (value) {
      String? password = await storage.read(key: 'Password');
      String? usernameSave = await storage.read(key: 'UsernameSave');


      /* if (sharedPreferences.getString("Password") != null) {
          if (sharedPreferences.getString("Password") == "") {
          } else {
            passwordController.text = sharedPreferences.getString("Password")!;
          }
        }
        if (sharedPreferences.getString("UsernameSave") != null) {
          if (sharedPreferences.getString("UsernameSave") == "") {
          } else {
            usernameController.text =
            sharedPreferences.getString("UsernameSave")!;
          }
        }*/


      if (password != null) {
        if (password == "") {} else {
          passwordController.text = password;
        }
      }
      if (usernameSave != null) {
        if (usernameSave == "") {} else {
          usernameController.text =
              usernameSave;
        }

    }
  }

  }
 /* Future<void> _getDeviceId() async {
    final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
    try {
      if (Theme.of(context).platform == TargetPlatform.android) {
        final AndroidDeviceInfo androidInfo = await deviceInfoPlugin.androidInfo;
        setState(() {
          _deviceId = androidInfo.androidId; // Android ID

          ////print'_deviceId: android $_deviceId');

        });
        ////print'_deviceId: android $_deviceId');

      } else if (Theme.of(context).platform == TargetPlatform.iOS) {
        final IosDeviceInfo iosInfo = await deviceInfoPlugin.iosInfo;
        setState(() {
          _deviceId = iosInfo.identifierForVendor; // iOS ID
        });
        ////print'_deviceId: ios $_deviceId');

      }
    } catch (e) {
      ////print'Error getting device ID: $e');
    }
  }*/

  loginbloc() async {
    if (usernameController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please Enter Username",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else if (usernameController.text.length < 4) {
      Fluttertoast.showToast(
        msg: "Please Enter Valid Username",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else if (passwordController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please Enter Password",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }  else if (selectedDataTag == null) {
      Fluttertoast.showToast(msg: "Please Select Data");
    }else {
        firstdata();
    }
  }


  @override
  Widget build(BuildContext context) {
   return WillPopScope(
      child:
        Scaffold(body: _loginscreen()),
   /*onWillPop:(() async {
     Navigator.pop(context);
     return true;
   }),*/
       onWillPop: () async {
     //    Navigator.pop(context, true);
        SystemNavigator.pop();
        // Navigator.pop(context, {"/login": true});
         return true;
       }

   );
  }

  _loginscreen() {
    return LoadingOverlay(
      isLoading: _isLoading,
      opacity: 0.5,
      color: Colors.white,
      progressIndicator: const CircularProgressIndicator(
        backgroundColor: Color(0xFFCE4A6F),
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
          listener: (context, state) async {
            if (state is LoginLoadingState) {
              setState(() {
                _isLoading = true;
              });
            }
            else if (state is LoginLoadedState)
            {
              setState(() {
                _isLoading = false;
              });
              if (value) {
                await storage.write(key: 'Password', value:passwordController.text);
                await storage.write(key: 'UsernameSave', value: usernameController.text);
              } else {
                await storage.write(key: 'Password', value:"");
                await storage.write(key: 'UsernameSave', value:"");
              }

              if (state.loginResponse.data != null) {
                if (state.loginResponse.data!.token != null) {
                  await storage.write(key: 'auth_token', value:state.loginResponse.data!.token!);
                  token=state.loginResponse.data!.token!;
                }
                if (state.loginResponse.data!.userName != null) {
                  await storage.write(key: 'Username', value:state.loginResponse.data!.userName!);
                }
                if (state.loginResponse.data!.vendorSrNo != null) {
                  await storage.write(key: 'VendorId', value:state.loginResponse.data!.vendorSrNo!.toString());
                  vendorId=state.loginResponse.data!.vendorSrNo!;
                }
                await storage.write(key: 'BranchId', value:state.loginResponse.data!.branchSrNo!.toString());
                branchId=state.loginResponse.data!.branchSrNo!;
                await storage.write(key: 'UserID', value:state.loginResponse.data!.userId!.toString());

                userId= state.loginResponse.data!.userId!;

                await storage.write(key: 'VendorName', value:state.loginResponse.data!.vendorName!);

                await storage.write(key: 'BranchName', value:state.loginResponse.data!.branchName!);

                await storage.write(key: 'UserType', value:state.loginResponse.data!.userType!);

                await storage.write(key: 'LastLoginDateTime', value:state.loginResponse.data!.lastLoginTime!);

                await storage.write(key: 'superUser', value:state.loginResponse.data!.superUser!);

                superUser=state.loginResponse.data!.superUser!;

                if (state.loginResponse.data!.token != null &&
                    state.loginResponse.data!.vendorSrNo != null &&
                    state.loginResponse.data!.branchSrNo != null &&
                    state.loginResponse.data!.userId != null) {
                  await storage.write(key: 'auth_token', value:state.loginResponse.data!.token!);
                  await storage.write(key: 'branchSrNo', value:state.loginResponse.data!.branchSrNo!.toString());

                  getGoogleMapApiKey();
            //      await storage.write(key: 'isActivityPaused', value:passwordController.text);
                String? isActivityPausedValue = await storage.read(key: 'isActivityPaused');
                 // ////print'isActivityPaused...'+isActivityPausedValue!);

                if(isActivityPausedValue==null)
                  {
                    ////print'isActivityPaused...is nnull');

                    isActivityPaused=false;

                  }
                else if(isActivityPausedValue=="true")
                  {
                    ////print'isActivityPaused...is true');

                    isActivityPaused=true;
                  }
                else{
                  ////print'isActivityPaused...is else part');

                }



            ////print'isActivityPaused...'+isActivityPaused.toString());

                  if(isActivityPaused==false)
                    {
                      ////print'isActivityPaused...IFFFFFF');

                      updateLogout(
                          "application",
                          state.loginResponse.data!.vendorSrNo!,
                          state.loginResponse.data!.branchSrNo!,
                          userId,
                          "123456789123456",
                          token) .then((value) =>
                         print("LOgin Page--------------HERE---------------${value.message}--------------"));
                      // Implement your logout logic here
                      // Example:
                      // Navigator.of(Navigator.of(context).context).pushReplacementNamed('/login');
                      ////print'Login Page _logoutUser called...');


                      _updateLogin(
                          state.loginResponse.data!.token!,
                          state.loginResponse.data!.vendorSrNo!,
                          state.loginResponse.data!.branchSrNo!,
                          state.loginResponse.data!.userId!);


                    }
                  else{
                    ////print'isActivityPaused...ELSEEEE');

                    _updateLogin(
                        state.loginResponse.data!.token!,
                        state.loginResponse.data!.vendorSrNo!,
                        state.loginResponse.data!.branchSrNo!,
                        state.loginResponse.data!.userId!);
                  }

                }

                // Navigator.pushReplacement(
                //     context, MaterialPageRoute(builder: (_) => MainScreen()));
              } else {
             /*   Fluttertoast.showToast(
                msg: "Username or password is incorrect ",
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );*/
              }

              /*  sessionManager.setUserToken(state.loginResponse.data!.token);
            sessionManager.setUserName(usernameController.text);
            sessionManager.setBranchId(state.loginResponse.data!.branchSrNo!);
            sessionManager.setVendorId(state.loginResponse.data!.vendorSrNo!);
            sessionManager.setUserType(state.loginResponse.data!.userType!);
            sessionManager.setVendorName(state.loginResponse.data!.vendorName!);
            sessionManager.setBranchName(state.loginResponse.data!.branchName!);*/

              // if(state.loginResponse.errors!=null){

              /* }else{
              Fluttertoast.showToast(
                msg: "User does not exist",
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );
            }*/
            }
            else if (state is LoginErrorState)
            {
              setState(() {
                _isLoading = false;
              });
             /* Fluttertoast.showToast(
                msg: "   Failed To Connect Server...!   ",
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );*/
            }

            else if (state is UpdateLoginLoadingState) {
              setState(() {
                _isLoading = true;
              });
            } else if (state is UpdateLoginLoadedState) {
              setState(() {
                _isLoading = false;
              });
              ////print"UpdateLoginLoadedState-------------->"+state.loginResponse.message.toString());
           //============================================================
              //Your account is currently logged in on another device. Please log out from that device.
             /* Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => MainScreen()));*/
                    String message=state.loginResponse.message.toString();
              if(message=="Please Logout another device.") {
                  // Fluttertoast.showToast(
                  //   msg: " Your account is currently logged in on another device. Please log out from that device...! ",
                  //   toastLength: Toast.LENGTH_LONG,
                  //   gravity: ToastGravity.CENTER,
                  //   backgroundColor: Colors.red,
                  //   textColor: Colors.white,
                  //   fontSize: 16.0,
                  // );
              //    UpdateLoginLoadedState-------------->Login Audit record saved successfully.

                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) =>
                    MainScreen(dashBoard: dashboard,
                      liveTracking: liveTracking,
                      vehicleStatus: vehicleStatus,
                    )));

                await storage.write(key: 'IsLoginScreenPaused', value: "false");

                }
              else {
                if (superUser == "Y") {
                  /* ////print"dashboard-----------"+dashboard.toString());
                        ////print"LiveTracling-----------"+liveTracking.toString());
                        ////print"vehicleStatus-----------"+vehicleStatus.toString());*/
                  Navigator.pushReplacement(
                      context, MaterialPageRoute(builder: (_) =>
                      MainScreen(dashBoard: dashboard,
                        liveTracking: liveTracking,
                        vehicleStatus: vehicleStatus,
                      )));

                  await storage.write(key: 'IsLoginScreenPaused', value: "false");

                }
                else {
                  _mainBloc.add(CheckMenuRightsEvents(
                      vendorSrNo: vendorId,
                      branchSrNo: branchId,
                      userId: userId,
                      token: token

                  ));
                  ////print"***************CheckMenuRightsEvents Called**********");

                  await storage.write(key: 'IsLoginScreenPaused', value: "false");

                }
              }
            } else if (state is UpdateLoginErrorState) {
              setState(() {
                _isLoading = false;
              });
            }

            else if (state is CheckMenuRightsLoadingState) {
              setState(() {
                _isLoading = true;
              });
            } else if (state is CheckMenuRightsLoadedState) {
              setState(() {
                _isLoading = false;
              });
              if(state.assignMenuRights.succeeded){
                menuList.clear();
                menuList.addAll(state.assignMenuRights.data.menuList);
                  for(int i=0;i<menuList.length;i++)
                    {
                      assignmenuList.add(menuList[i].menuCaption.toString());
                    }
                 ////print"assignmenuList"+assignmenuList.first.toString());
                ////print"assignmenuList"+assignmenuList.length.toString());

             //   sharedPreferences.setStringList("assignMenuList", assignmenuList);
                await saveList(assignmenuList);
                ////print"menuList length----"+menuList.length.toString());
                // Read the list
                List<String>? list = await readList();
                ////print"menuList length..................>>>> "+list!.length.toString());
              }
              else
              {
                Fluttertoast.showToast(
                  msg: state.assignMenuRights.message,
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
              }

            /*  ////print"dashboard-----------"+dashboard.toString());
              ////print"LiveTracling-----------"+liveTracking.toString());
              ////print"vehicleStatus-----------"+vehicleStatus.toString());*/
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => MainScreen(dashBoard: dashboard,
                liveTracking: liveTracking,
                vehicleStatus: vehicleStatus,)));

              await storage.write(key: 'IsLoginScreenPaused', value: "false");

            }
            else if (state is CheckMenuRightsErrorState) {
              setState(() {
                _isLoading = false;
              });
            }
            else if (state is GoogleMapKeyLoadingState) {
              setState(() {
                _isLoading = true;
              });
              ////print"GoogleMapKeyLoadingState............................");

            } else if (state is GoogleMapKeyLoadedState) {
              setState(()  {
                _isLoading = false;
                ////print"GoogleMapKeyLoadedState......................................"+state.keyResponse.value!.toString());
                /*sharedPreferences.setString(
                    "GoogleMapApiKey", state.keyResponse.value!.toString());*/
              });
              await storage.write(key: 'GoogleMapApiKey', value: state.keyResponse.value!.toString());

            }
            else if (state is CheckMenuRightsErrorState) {
              setState(() {
                _isLoading = false;
              });
            }
          },
          child: SingleChildScrollView(
            child: Stack(alignment: Alignment.bottomCenter, children: [
              // Image.asset("assets/login.png",width: MediaQuery.of(context).size.width,fit: BoxFit.cover,)
              Container(
                  height: MediaQuery.of(context).size.height,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                      image: DecorationImage(
                          image: AssetImage("assets/login.png"),
                          fit: BoxFit.cover
                          // fit: BoxFit.fill
                          )),
                  child: _loginmainfield()),
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 50),
                      child: Text(
                        "@ Copy 2022 M-Tech Innovations Ltd Pune",
                        style: TextStyle(
                            color: MyColors.whiteColorCode, fontSize: 18),
                      ),
                    ),
                    Text(
                      "Vehicle Tracking System",
                      style: TextStyle(
                          color: MyColors.whiteColorCode, fontSize: 18),
                    ),
                  ],
                ),
              )
            ]),
          )
          /*Container(
            height: MediaQuery.of(context).size.height,
            width:double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/login.png"),
                fit: BoxFit.cover
                // fit: BoxFit.fill
              )
            ),
            child: _loginmainfield()
        ),*/
          ),
    );
  }

  _loginmainfield() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      // crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          "assets/vtsgps_icon.png",
          width: 144,
          height: 53,
        ),
        Card(
          margin: EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            // side: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Container(
            padding: EdgeInsets.only(left: 14, right: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 15, bottom: 8.0),
                      child: Text("User Name",
                          style: TextStyle(
                              fontSize: 18, color: MyColors.blackColorCode)),
                    )),
                SizedBox(
                  height: 70,
                  child: TextField(
                    controller: usernameController,
                    enabled: true, // to trigger disabledBorder
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Color(0xFFF2F2F2),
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
// hintText: "HintText",
                      hintStyle: TextStyle(
                          fontSize: 16, color: MyColors.textBoxColorCode),
                      errorText: "",
                    ),
                    // onChanged: _authenticationFormBloc.onPasswordChanged,
                    obscureText: false,
                  ),
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        "Password",
                        style: TextStyle(
                            fontSize: 18, color: MyColors.blackColorCode),
                      ),
                    )),
                SizedBox(
                  height: 70,
                  child: TextField(
                    controller: passwordController,
                    enabled: true, // to trigger disabledBorder
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Color(0xFFF2F2F2),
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
                      // hintText: "HintText",
                      hintStyle: TextStyle(
                          fontSize: 16, color: MyColors.textBoxColorCode),
                      errorText: "",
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
                    ),
                    // onChanged: _authenticationFormBloc.onPasswordChanged,
                    obscureText: isVisiblePassword ? false : true,
                  ),
                ),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      "Select Data",
                      style: TextStyle(
                        fontSize: 18,
                        color: MyColors.blackColorCode,
                      ),
                    ),
                  ),
                ),

                SizedBox(
                  height: 65,
                  child: DropdownButtonFormField<String>(
                    value: selectedDataTag,
                    isExpanded: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF2F2F2),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(
                          width: 1,
                          color: MyColors.textBoxBorderColorCode,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(
                          width: 1,
                          color: MyColors.buttonColorCode,
                        ),
                      ),
                    ),
                    hint: const Text("Select Data"),
                    items: dataOptions.map((String item) {
                      return DropdownMenuItem<String>(
                        value: item,
                        child: Text(item),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedDataTag = newValue;
                      });
                    },
                  ),
                ),


                Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      Checkbox(
                          value: value,
                          onChanged: (checkvalue) async {
                            setState(()  {

                              value = checkvalue!;
                              ////print"Check Box Selection Value---->"+value.toString());

                          //    sharedPreferences.setBool("RememberMe", value);

                            });
                            await storage.write(key: 'RememberMe', value: value.toString());

                          }),
                      Text(
                        "Remember me",
                        style: TextStyle(
                            fontSize: 18, color: MyColors.blackColorCode),
                      )
                    ],
                  ),
                ),
                ConstrainedBox(
                    constraints: new BoxConstraints(
                      maxHeight: 70.0,
                    ),
                    // ignore: deprecated_member_use
                    child: MaterialButton(
                        onPressed: () async {
                          setdata();
                        //  firstdata();
                          loginbloc();
                          // _encrypt();
                          ////print"pressed1");
                          // _encrypt1();


                        getConnectivity();
                          //_getDeviceId();

                        },
                        color: MyColors.blueColorCode,
                        height: 50,
                        minWidth: MediaQuery.of(context).size.width,
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap, // add this
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide.none),
                        child: Container(
                            child: Text(
                          "Login",
                          style: TextStyle(
                              color: MyColors.whiteColorCode, fontSize: 20),
                        )))),
                GestureDetector(
                  onTap: () async {
                    /* Future<String> lan=SessionManager.getLanguageCode();
                    await lan.then((value) {
                      ////printvalue);

                    },onError: (e) {
                      ////printe);
                    });*/
                     Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => BlocProvider(
                                create: (context) {
                                  return MainBloc(webService: WebService());
                                },
                                child: ForgetPasswordScreen()
                            )));
                     await storage.write(key: 'IsLoginScreenPaused', value: "false");

                    // _encrypt();
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 10.0),
                    child: Text(
                      "Forgot Password",
                      style: TextStyle(
                          decoration: TextDecoration.underline,
                          color: MyColors.blueColorCode,
                          fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        /* Padding(
          padding: const EdgeInsets.only(top: 50),
          child: Text("@ Copy 2022 M-Tech Innovations Ltd Pune",style: TextStyle(color: MyColors.whiteColorCode,fontSize: 18),),
        ),
        Text("Vehicle Tracking System",style: TextStyle(color: MyColors.whiteColorCode,fontSize: 18),),
*/
      ],
    );
  }

/*  _loginfield() {
    return Column(
      children: [
        Lottie.network(
            'https://assets4.lottiefiles.com/packages/lf20_b8ddk0iq.json',
            width: 56,
            height: 57),
        Padding(
          padding: const EdgeInsets.only(top: 17.0, bottom: 26),
          child: Image.asset(
            "assets/vtsgps.png",
            width: 147,
            height: 44,
          ),
        ),
        Container(
          margin: EdgeInsets.only(left: 37, right: 37, bottom: 45),
          child: Text(
            "Login",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, color: MyColors.textColorCode),
          ),
        ),
        Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text("User Name", style: TextStyle(fontSize: 18)),
            )),
        TextField(
          controller: usernameController,
          enabled: true, // to trigger disabledBorder
          decoration: InputDecoration(
            filled: true,
            fillColor: Color(0xFFF2F2F2),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              borderSide: BorderSide(width: 1, color: MyColors.buttonColorCode),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              borderSide: BorderSide(width: 1, color: Colors.orange),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              borderSide:
                  BorderSide(width: 1, color: MyColors.textBoxBorderColorCode),
            ),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(
                  width: 1,
                )),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(width: 1, color: Colors.black)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide:
                    BorderSide(width: 2, color: MyColors.buttonColorCode)),
// hintText: "HintText",
            hintStyle:
                TextStyle(fontSize: 16, color: MyColors.textBoxColorCode),
            errorText: "",
          ),
          // onChanged: _authenticationFormBloc.onPasswordChanged,
          obscureText: false,
        ),
        Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 10.0, bottom: 8),
              child: Text(
                "Password",
                style: TextStyle(fontSize: 18),
              ),
            )),
        TextField(
          controller: passwordController,
          enabled: true, // to trigger disabledBorder
          decoration: InputDecoration(
            filled: true,
            fillColor: Color(0xFFF2F2F2),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              borderSide: BorderSide(width: 1, color: MyColors.buttonColorCode),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              borderSide: BorderSide(width: 1, color: Colors.orange),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              borderSide:
                  BorderSide(width: 1, color: MyColors.textBoxBorderColorCode),
            ),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(
                  width: 1,
                )),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(width: 1, color: Colors.black)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide:
                    BorderSide(width: 2, color: MyColors.buttonColorCode)),
            // hintText: "HintText",
            hintStyle:
                TextStyle(fontSize: 16, color: MyColors.textBoxColorCode),
            errorText: "",
          ),
          // onChanged: _authenticationFormBloc.onPasswordChanged,
          obscureText: true,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10.0),
          child: Row(
            children: [
              Checkbox(
                  value: value,
                  onChanged: (checkvalue) {
                    setState(() {
                      value = checkvalue!;
                    });
                  }),
              Text(
                "Remember me",
                style: TextStyle(fontSize: 18),
              )
            ],
          ),
        ),
        ConstrainedBox(
            constraints: new BoxConstraints(
              maxHeight: 70.0,
            ),
            // ignore: deprecated_member_use
            child: MaterialButton(
                onPressed: () {
                 loginbloc();

                  ////print"pressed2");
                 // firstdata();
                },
                color: MyColors.buttonColorCode,
                height: 50,
                minWidth: MediaQuery.of(context).size.width,
                materialTapTargetSize:
                    MaterialTapTargetSize.shrinkWrap, // add this
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide.none),
                child: Container(
                    child: Text(
                  "Login",
                  style:
                      TextStyle(color: MyColors.whiteColorCode, fontSize: 20),
                )))),
      ],
    );
  }*/

  Future<bool> _isIgnoringBatteryOptimizations() async {
    const platform = MethodChannel('com.example/permissions');
    try {
      final bool result = await platform.invokeMethod('isIgnoringBatteryOptimizations');
      return result;
    } on PlatformException catch (e) {
      ////print"Failed to check battery optimizations: '${e.message}'.");
      return false;
    }
  }

  void getGoogleMapApiKey() {
   //get  Goggle map key hherer....


    _mainBloc.add(GoogleMapKeyEvent(

        token: token

    ));



  }
/*  Future<String> getGoogleMapApiKey() async {
    try {
      setState(() {
        //  _isLoading = true;
      });
      String url = "https://vtsapitesting.m-techinnovations.com:444/api/ApiKey/GetApi";

      ////print"getGoogleMapApiKey... " + url);
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{

          'Authorization': "Bearer ${token}",
        },
      );
      ////print"vendore list response body"+response.body.toString());
      var resBody = json.decode(response.body);


      setState(() {
       String  apiKey = resBody['value'];
        //vendorelist = resBody['data'];
        //  _isLoading = false;
        ////print"apiKey--${apiKey}");
      });



   *//*   for (int i = 0; i <= vendorelist.length; i++) {
        ////print"vendorelist legth ${resBody['data'][i]['vendorName']}");
        ////print"vendoreid legth ${resBody['data'][i]['vendorId']}");
        vendorename.add(resBody['data'][i]['vendorName']);
        vendoreId.add(resBody['data'][i]['vendorId']);
        ////print"vendorename list" + vendorename.toString());
        ////print"vendore sr no*****"+vendoreId.toString());
      }
      ////print"vendoreId sr no----------"+vendoreId.length.toString());*//*


    }catch(error){
      setState(() {
        // _isLoading=false;
      });
    }
    return "Success";
  }*/


}


class SignatureVerifier {
  static const MethodChannel _channel = MethodChannel('com.vts.gps/battery_optimization');

  static Future<bool> verifySignature() async {
    final bool isValid = await _channel.invokeMethod('verifySignature');
    return isValid;
  }

  static Future<String> AddSignature() async {
    final String Signature = await _channel.invokeMethod('AppSignature');
    return Signature;
  }
}
