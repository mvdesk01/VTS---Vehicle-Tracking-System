import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
  final storage = FlutterSecureStorage();
  bool _isSignatureValid = false;

  @override
void initState()  {

    _checkSignature();

    //sessionManager.init();
  //  webService.getClient();
   // fetchData();
  //  _makeSecureRequest();
    //askForPermmision();
    setdata();
    _mainBloc = BlocProvider.of(context);
    // getConnectivity();

    subscription = Connectivity().onConnectivityChanged.listen(
          (List<ConnectivityResult> results) async {
        if (results.contains(ConnectivityResult.mobile) ||
            results.contains(ConnectivityResult.wifi)) {
          // Internet available
        } else {
          Fluttertoast.showToast(
            msg: "No Internet Connection",
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 3,
          );
        }
      },
    );
  }

  Future<void> _checkSignature() async {
    bool isValid = await SignatureVerifier.verifySignature();
    String Sign = await SignatureVerifier.AddSignature();
    print("Signature: "+ Sign);
    setState(() {
      _isSignatureValid = isValid;
    });
    await storage.write(key: 'IsLoginScreenPaused', value: "true");

    if (!_isSignatureValid) {
      showInvalidSignatureDialog(context);
      Fluttertoast.showToast(msg: "App's signature is not valid",
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 3);
      print("Signature is invalid. The app may be tampered with.");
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
          child: const AlertDialog(
            title: Text("Invalid Signature"),
            content: Text(
                "The app signature is invalid. The application may not be secure."),
            // actions: <Widget>[
            //   TextButton(
            //     child: Text("OK"),
            //     onPressed: () {
            //       Navigator.of(context).pop();
            //       // Optionally, you can close the app or take other actions here
            //     },
            //   ),
            // ],
          ),
        );
      },
    );
  }

  void _makeSecureRequest() async {
    try {

      print("_makeSecureRequest Called..............");

      await SslPinningPlugin.check(
        serverURL: 'https://vtsgpsapi.m-techinnovations.com',
        headerHttp: {},
        allowedSHAFingerprints: [
        'B2:0C:F2:29:98:0D:63:24:23:01:68:BA:16:0B:BF:79:92:36:B0:F0:A4:BD:14:C6:51:85:A6:27:0C:8F:BB:A5'
        ],
        timeout: 100,
        sha: SHA.SHA256,
      );
      print("_makeSecureRequest Called22222222..............");


      final uri = Uri.https(
        'vtsgpsapi.m-techinnovations.com',
        '/api/ApiKey/GetApi', // Replace with the actual endpoint you want to access

      );

    // Open the request with the custom HttpClient
    final request = await http.get(uri);

    // Set the authorization header with the token
    final String token = 'eyJhbGciOiJodHRwOi8vd3d3LnczLm9yZy8yMDAxLzA0L3htbGRzaWctbW9yZSNobWFjLXNoYTI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJWVFNTRVJWSUNFQUNDRVNTVE9LRU4iLCJqdGkiOiJjZjNiNTM5MC1kNTk2LTRkMWUtYjg3MC1mOWY0Zjc1MDYyYTYiLCJpYXQiOiIxOS8wOC8yMDI0IDEwOjQ5OjA1IEFNIiwibmFtZSI6ImFkbWluIiwibmFtZWlkIjoiMSIsIlVzZXJJZCI6IjEiLCJVc2VyTmFtZSI6ImFkbWluIiwiRmlyc3ROYW1lIjoiYWRtaW4iLCJMYXN0TmFtZSI6Ikc5RXQ3ak5aZ0tlVHA0SkM4TVBOTFE9PSIsIlN1cGVyVXNlciI6IlkiLCJFbWFpbCI6ImppdGVuZHJhLnRyaXBhdGhpQG0tdGVjaGluZGlhLmNvbSIsImV4cCI6MTcyNDE1MDk0NSwiaXNzIjoiTVRFQ0hJTk5PVkFUSU9OTFREIiwiYXVkIjoiQU5ZQ0xJRU5UIn0.v9mK6kJogVAqkNxX_im4V1mTVuAVu6YrhS5J0fwNCyM'; // Replace with your actual token


      final response = await http.get(
        Uri.parse(Constant.getGoogleMapApiKey),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },

      );
      print("_makeSecureRequest response.............."+response.body.toString());
      print("_makeSecureRequest response.............."+response.statusCode.toString());

   // var response = await http.get(Uri.parse('https://yourserver.com/endpoint'));
      if (response.statusCode == 200) {
        print('_makeSecureRequest Response: ${response.body}');
      } else {
        print('_makeSecureRequest Failed to load data');
      }
    } catch (e) {
      print('_makeSecureRequest SSL Pinning failed: $e');
    }
  }

  Future<void> fetchData() async {
    try {
      // Load the pinned certificate from assets
      final pinnedCertificateData = await rootBundle.load('assets/m-techinnovations-com.pem');
      final pinnedCertificate = pinnedCertificateData.buffer.asUint8List();
   //   pinnedCertificateHash--b3e06c85d25e6385b65d111d05e0256febb8b77124886b3a7f8c48f60b2c33f6--google
      // Compute the SHA-256 hash of the pinned certificate
      final pinnedCertificateHash = sha256.convert(pinnedCertificate).toString();
      print("pinnedCertificateHash--"+pinnedCertificateHash.toString());

      // Create a custom HttpClient with certificate pinning

      final client = HttpClient()
        ..badCertificateCallback = (X509Certificate cert, String host, int port) {
          // Compute the SHA-256 hash of the server's certificate

          print("Callback called with host: $host, port: $port");
          final serverCertificateHash = sha256.convert(cert.der).toString();
          // Compare the hash of the server's certificate with the pinned certificate hash

          print("serverCertificateHash--"+serverCertificateHash.toString());
          print("pinnedCertificateHash--"+pinnedCertificateHash.toString());


          if(serverCertificateHash == pinnedCertificateHash)
          {
            print("true....");
          }else{
            print("false....");

          }
          return serverCertificateHash == pinnedCertificateHash;
        };
      final securityContext = SecurityContext.defaultContext;
      try {
        final certificate =await rootBundle.load('assets/m-techinnovations-com.pem');
        securityContext.setTrustedCertificatesBytes(certificate.buffer.asUint8List());


      } catch (e) {
        print('Error loading certificate: $e');
      }
      final customClient = HttpClient(context: securityContext);
      // Create a custom HttpClient

      // Use the custom HttpClient in the `http` package
      //final clientt = http.Client(customClient);



      // Define the complete URL with endpoint and query parameters
      final uri = Uri.https(
        'vtsgpsapi.m-techinnovations.com',
        '/api/ApiKey/GetApi', // Replace with the actual endpoint you want to access

      );

      // Open the request with the custom HttpClient
      final request = await client.getUrl(uri);

      // Set the authorization header with the token
      final String token = 'eyJhbGciOiJodHRwOi8vd3d3LnczLm9yZy8yMDAxLzA0L3htbGRzaWctbW9yZSNobWFjLXNoYTI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJWVFNTRVJWSUNFQUNDRVNTVE9LRU4iLCJqdGkiOiJjZjNiNTM5MC1kNTk2LTRkMWUtYjg3MC1mOWY0Zjc1MDYyYTYiLCJpYXQiOiIxOS8wOC8yMDI0IDEwOjQ5OjA1IEFNIiwibmFtZSI6ImFkbWluIiwibmFtZWlkIjoiMSIsIlVzZXJJZCI6IjEiLCJVc2VyTmFtZSI6ImFkbWluIiwiRmlyc3ROYW1lIjoiYWRtaW4iLCJMYXN0TmFtZSI6Ikc5RXQ3ak5aZ0tlVHA0SkM4TVBOTFE9PSIsIlN1cGVyVXNlciI6IlkiLCJFbWFpbCI6ImppdGVuZHJhLnRyaXBhdGhpQG0tdGVjaGluZGlhLmNvbSIsImV4cCI6MTcyNDE1MDk0NSwiaXNzIjoiTVRFQ0hJTk5PVkFUSU9OTFREIiwiYXVkIjoiQU5ZQ0xJRU5UIn0.v9mK6kJogVAqkNxX_im4V1mTVuAVu6YrhS5J0fwNCyM'; // Replace with your actual token
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');

      // Send the request and get the response
      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();



      print("responseBody here-------------"+responseBody +"response"+response.statusCode.toString());




      // Define the complete URL with endpoint and query parameters
      final uri1 = Uri.https(
        'vtsgpsapi.m-techinnovations.com',
        '/api/ApiKey/GetApi', // Replace with the actual endpoint you want to access

      );

      // Open the request with the custom HttpClient
      final request1 = await customClient.getUrl(uri1);

      // Set the authorization header with the token
      final String token1 = 'eyJhbGciOiJodHRwOi8vd3d3LnczLm9yZy8yMDAxLzA0L3htbGRzaWctbW9yZSNobWFjLXNoYTI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJWVFNTRVJWSUNFQUNDRVNTVE9LRU4iLCJqdGkiOiJjZjNiNTM5MC1kNTk2LTRkMWUtYjg3MC1mOWY0Zjc1MDYyYTYiLCJpYXQiOiIxOS8wOC8yMDI0IDEwOjQ5OjA1IEFNIiwibmFtZSI6ImFkbWluIiwibmFtZWlkIjoiMSIsIlVzZXJJZCI6IjEiLCJVc2VyTmFtZSI6ImFkbWluIiwiRmlyc3ROYW1lIjoiYWRtaW4iLCJMYXN0TmFtZSI6Ikc5RXQ3ak5aZ0tlVHA0SkM4TVBOTFE9PSIsIlN1cGVyVXNlciI6IlkiLCJFbWFpbCI6ImppdGVuZHJhLnRyaXBhdGhpQG0tdGVjaGluZGlhLmNvbSIsImV4cCI6MTcyNDE1MDk0NSwiaXNzIjoiTVRFQ0hJTk5PVkFUSU9OTFREIiwiYXVkIjoiQU5ZQ0xJRU5UIn0.v9mK6kJogVAqkNxX_im4V1mTVuAVu6YrhS5J0fwNCyM'; // Replace with your actual token
      request1.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token1');

      // Send the request and get the response
      final response1 = await request1.close();
      final responseBody1 = await response1.transform(utf8.decoder).join();



      print("responseBody111111 here-------------"+responseBody1 +"response"+response1.statusCode.toString());

    } catch (e) {
      print('Error: $e');
    }
  }
  @override
  dispose() {
    subscription.cancel();
    super.dispose();
  }

  getConnectivity() {
    print("getconnectivitycalled");
    subscription = Connectivity().onConnectivityChanged.listen(
          (List<ConnectivityResult> results) async {
        if (results.contains(ConnectivityResult.mobile) ||
            results.contains(ConnectivityResult.wifi)) {
          // Internet available
        } else {
          Fluttertoast.showToast(
            msg: "No Internet Connection",
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 3,
          );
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
    print(
        "here is your ecrypyted data---------->" + encrypted.base64.toString());*/

    final input = passwordController.text;
    final bytes = utf8.encode(input); // Convert string to bytes

    final digest = sha256.convert(bytes); // Perform SHA-256 hashing
    print('SHA-256 Hash: ${digest.toString()}');

    //utf8.decodeStream(byteStream)
    
    _mainBloc.add(LoginEvents(
        username: usernameController.text, password: digest.toString()));
  }
  Future<void> saveList(List<String> list) async {
    // Convert list to JSON string
    String jsonString = jsonEncode(list);
    // Save JSON string to secure storage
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
      print("dashboard-----------"+dashboard.toString());

    }

    if (sharedPreferences.getBool("LiveTracking") != null) {
      setState(() {
        liveTracking = sharedPreferences.getBool("LiveTracking")!;
      });

      print("LiveTracling-----------"+liveTracking.toString());
    }

    if (sharedPreferences.getBool("VehicleStatus") != null) {
      setState(() {
        vehicleStatus = sharedPreferences.getBool("VehicleStatus")!;
      });
      print("vehicleStatus-----------"+vehicleStatus.toString());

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


      print("dashboard-----------" + dashboard.toString());
    }

    if (sharedPreferences.getBool("LiveTracking") != null) {
      setState(() {
        liveTracking = sharedPreferences.getBool("LiveTracking")!;
      });

      print("LiveTracling-----------" + liveTracking.toString());
    }

    if (sharedPreferences.getBool("VehicleStatus") != null) {
      setState(() {
        vehicleStatus = sharedPreferences.getBool("VehicleStatus")!;
      });
      print("vehicleStatus-----------" + vehicleStatus.toString());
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
    print("login Screen dashboard-----------"+dashboard.toString());
    String? liveTrackingg = await storage.read(key: 'LiveTracking');

    if(liveTrackingg=="true")
    {
      liveTracking=true;
    }
    else if(liveTrackingg=="false")
    {
      liveTracking=false;

    }
    print("login Screen LiveTracling-----------"+liveTracking.toString());
    String? vehicleStatuss = await storage.read(key: 'VehicleStatus');

    if(vehicleStatuss=="true")
    {
      vehicleStatus=true;
    }
    else if(vehicleStatuss=="false")
    {
      vehicleStatus=false;

    }
    print("login Screen vehicleStatus-----------"+vehicleStatus.toString());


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

          print('_deviceId: android $_deviceId');

        });
        print('_deviceId: android $_deviceId');

      } else if (Theme.of(context).platform == TargetPlatform.iOS) {
        final IosDeviceInfo iosInfo = await deviceInfoPlugin.iosInfo;
        setState(() {
          _deviceId = iosInfo.identifierForVendor; // iOS ID
        });
        print('_deviceId: ios $_deviceId');

      }
    } catch (e) {
      print('Error getting device ID: $e');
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
    } else {

     /* if (passwordController.text != string) {
        Fluttertoast.showToast(
          msg: "Please Enter Valid Password",
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
        );
      } else {*/
        // Encrypted encrypted =
        //     encryptWithAES(passwordController.text, usernameController.text);
        print("success");
        firstdata();

      /*  _mainBloc.add(LoginEvents(
            username: usernameController.text,
            password: passwordController.text));*/ //passwordController.text));
      //}
    }
  }

  //

/*  _des() async{
    const string = "Techno@8521\$"; // base64
    const key = "r0b1nr0y"; // base64
    const iv = "xxx="*/ /*{ 0x12, 0x34, 0x56, 0x78, 0x90, 0xab, 0xcd, 0xef }*/ /*;


    var decrypted = await HlDes.desDecrypt(data: string, iv: iv, key: key);
    print("decrypted = $decrypted");

    final encrypted = await HlDes.desEncrypt(data: decrypted, iv: iv, key: key);
    print("encrypted = $encrypted");
  }*/

  _encrypt1() async {
    /* const key = "r0b1nr0y";
    final iv = "123456788";*/
    const string =
        "Java, android, ios, get the same result by DES encryption and decryption.";
    const key = "u1BvOHzUOcklgNpn1MaWvdn9DT4LyzSX";
    const iv = "12345678";

    var encrypt = await FlutterDes.encrypt(string, key, iv: iv);
    print(encrypt);
    if (encrypt != null) {
      var decrypt = await FlutterDes.decrypt(encrypt, key, iv: iv);
      var encryptHex = await FlutterDes.encryptToHex(string, key, iv: iv);
      var decryptHex = await FlutterDes.decryptFromHex(encryptHex, key, iv: iv);
      var encryptBase64 = await FlutterDes.encryptToBase64(string, key, iv: iv);
      var decryptBase64 = await FlutterDes.decryptFromBase64(
          encryptBase64.toString(), key,
          iv: iv);
    }
  }

  _encrypt() {
    final plainText = /*'admin123'*/ /*'Techno@123'*/ passwordController.text;

    final key = Key.fromLength(16);
    final iv = IV.fromLength(8);
    final encrypter = Encrypter(AES(key));

    final encrypted = encrypter.encrypt(plainText, iv: iv);
    print(encrypted.base64);

    final decrypted = encrypter.decrypt(encrypted, iv: iv);
    print(decrypted);

    if (encrypted != null) {
      _mainBloc.add(LoginEvents(
          username: usernameController.text, password: encrypted.base64));
    }

    /*final encrypted1 = encrypter.encrypt("KJO4M39YLFf7WFiGo2z8cA==", iv: iv);

    final decrypted1 = encrypter.decrypt(encrypted1, iv: iv);
    print(decrypted1);*/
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
      progressIndicator: CircularProgressIndicator(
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
            else if (state is LoginLoadedState) {
              setState(() {
                _isLoading = false;
              });
            /*  if (state.loginResponse.message != null) {
                 Fluttertoast.showToast(
                  msg:  state.loginResponse.message == ""
                      ? "Login successful"
                      : "Please Enter Valid Username and Password" ,
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
              }*/
              if (value) {
              /*  sharedPreferences.setString(
                    "Password", passwordController.text);
                sharedPreferences.setString(
                    "UsernameSave", usernameController.text);*/


                await storage.write(key: 'Password', value:passwordController.text);
                await storage.write(key: 'UsernameSave', value: usernameController.text);

              } else {
                await storage.write(key: 'Password', value:"");

                await storage.write(key: 'UsernameSave', value:"");

                //sharedPreferences.setString("Password", "");
              //  sharedPreferences.setString("UsernameSave", "");
              }

              //here


              if (state.loginResponse.data != null) {


                if (state.loginResponse.data!.token != null) {
                 /* sharedPreferences.setString(
                      "auth_token", state.loginResponse.data!.token!);*/

                  await storage.write(key: 'auth_token', value:state.loginResponse.data!.token!);

                  token=state.loginResponse.data!.token!;
                  // _updateLogin(state.loginResponse.data!.token!);
                }
                if (state.loginResponse.data!.userName != null) {
                 /* sharedPreferences.setString(
                      "Username", state.loginResponse.data!.userName!);*/

                  await storage.write(key: 'Username', value:state.loginResponse.data!.userName!);


                }
                if (state.loginResponse.data!.vendorSrNo != null) {
                  /*sharedPreferences.setInt(
                      "VendorId", state.loginResponse.data!.vendorSrNo!);*/


                  await storage.write(key: 'VendorId', value:state.loginResponse.data!.vendorSrNo!.toString());

                  vendorId=state.loginResponse.data!.vendorSrNo!;
                }
                /*sharedPreferences.setInt(
                    "BranchId", state.loginResponse.data!.branchSrNo!);*/

                await storage.write(key: 'BranchId', value:state.loginResponse.data!.branchSrNo!.toString());


                branchId=state.loginResponse.data!.branchSrNo!;
               /* sharedPreferences.setInt(
                    "UserID", state.loginResponse.data!.userId!);*/

                await storage.write(key: 'UserID', value:state.loginResponse.data!.userId!.toString());



                userId= state.loginResponse.data!.userId!;
               /* sharedPreferences.setString(
                    "VendorName", state.loginResponse.data!.vendorName!);*/

                await storage.write(key: 'VendorName', value:state.loginResponse.data!.vendorName!);

               /* sharedPreferences.setString(
                    "BranchName", state.loginResponse.data!.branchName!);*/

                await storage.write(key: 'BranchName', value:state.loginResponse.data!.branchName!);

               /* sharedPreferences.setString(
                    "UserType", state.loginResponse.data!.userType!);*/

                await storage.write(key: 'UserType', value:state.loginResponse.data!.userType!);

                /*sharedPreferences.setString("LastLoginDateTime",
                    state.loginResponse.data!.lastLoginTime!);*/

                await storage.write(key: 'LastLoginDateTime', value:state.loginResponse.data!.lastLoginTime!);


            /*    sharedPreferences.setString("superUser",
                    state.loginResponse.data!.superUser!);
*/
                await storage.write(key: 'superUser', value:state.loginResponse.data!.superUser!);


                superUser=state.loginResponse.data!.superUser!;

                if (state.loginResponse.data!.token != null &&
                    state.loginResponse.data!.vendorSrNo != null &&
                    state.loginResponse.data!.branchSrNo != null &&
                    state.loginResponse.data!.userId != null) {
               /*   sharedPreferences.setString(
                      "auth_token", state.loginResponse.data!.token!);*/

                  await storage.write(key: 'auth_token', value:state.loginResponse.data!.token!);

                 /* sharedPreferences.setInt(
                      "branchSrNo", state.loginResponse.data!.branchSrNo!);*/
                  await storage.write(key: 'branchSrNo', value:state.loginResponse.data!.branchSrNo!.toString());

                  getGoogleMapApiKey();
            //      await storage.write(key: 'isActivityPaused', value:passwordController.text);
                String? isActivityPausedValue = await storage.read(key: 'isActivityPaused');
                 // print('isActivityPaused...'+isActivityPausedValue!);

                if(isActivityPausedValue==null)
                  {
                    print('isActivityPaused...is nnull');

                    isActivityPaused=false;

                  }
                else if(isActivityPausedValue=="true")
                  {
                    print('isActivityPaused...is true');

                    isActivityPaused=true;
                  }
                else{
                  print('isActivityPaused...is else part');

                }



            print('isActivityPaused...'+isActivityPaused.toString());

                  if(isActivityPaused==false)
                    {
                      print('isActivityPaused...IFFFFFF');

                     /* updateLogout(
                          "application",
                          state.loginResponse.data!.vendorSrNo!,
                          state.loginResponse.data!.branchSrNo!,
                          userId,
                          "123456789123456",
                          token) .then((value) =>
                          print("LOgin Page--------------HERE---------------${value.message}--------------"));
                */      // Implement your logout logic here
                      // Example:
                      // Navigator.of(Navigator.of(context).context).pushReplacementNamed('/login');
                      print('Login Page _logoutUser called...');


                      _updateLogin(
                          state.loginResponse.data!.token!,
                          state.loginResponse.data!.vendorSrNo!,
                          state.loginResponse.data!.branchSrNo!,
                          state.loginResponse.data!.userId!);


                    }
                  else{
                    print('isActivityPaused...ELSEEEE');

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
            } else if (state is LoginErrorState) {
              setState(() {
                _isLoading = false;
              });
             /* Fluttertoast.showToast(
                msg: "   Failed To Connect Server...!   ",
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );*/
            } else if (state is UpdateLoginLoadingState) {
              setState(() {
                _isLoading = true;
              });
            } else if (state is UpdateLoginLoadedState) {
              setState(() {
                _isLoading = false;
              });
              print("UpdateLoginLoadedState-------------->"+state.loginResponse.message.toString());
           //============================================================
              //Your account is currently logged in on another device. Please log out from that device.
             /* Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => MainScreen()));*/
                    String message=state.loginResponse.message.toString();
              if(message=="Please Logout another device.")
                {
                  Fluttertoast.showToast(
                    msg: " Your account is currently logged in on another device. Please log out from that device...! ",
                    toastLength: Toast.LENGTH_LONG,
                    gravity: ToastGravity.CENTER,
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                    fontSize: 16.0,
                  );
              //    UpdateLoginLoadedState-------------->Login Audit record saved successfully.
                }else {
                if (superUser == "Y") {

                  /* print("dashboard-----------"+dashboard.toString());
                        print("LiveTracling-----------"+liveTracking.toString());
                        print("vehicleStatus-----------"+vehicleStatus.toString());*/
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
                  print(
                      "***************CheckMenuRightsEvents Called**********");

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
                 print("assignmenuList"+assignmenuList.first.toString());
                print("assignmenuList"+assignmenuList.length.toString());

             //   sharedPreferences.setStringList("assignMenuList", assignmenuList);
                await saveList(assignmenuList);
                print("menuList length----"+menuList.length.toString());
                // Read the list
                List<String>? list = await readList();
                print("menuList length..................>>>> "+list!.length.toString());
              }
              else
              {
                Fluttertoast.showToast(
                  msg: state.assignMenuRights.message,
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
              }

            /*  print("dashboard-----------"+dashboard.toString());
              print("LiveTracling-----------"+liveTracking.toString());
              print("vehicleStatus-----------"+vehicleStatus.toString());*/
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
              print("GoogleMapKeyLoadingState............................");

            } else if (state is GoogleMapKeyLoadedState) {
              setState(()  {
                _isLoading = false;
                print("GoogleMapKeyLoadedState......................................"+state.keyResponse.value!.toString());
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
                  decoration: BoxDecoration(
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      Checkbox(
                          value: value,
                          onChanged: (checkvalue) async {
                            setState(()  {

                              value = checkvalue!;
                              print("Check Box Selection Value---->"+value.toString());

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
                          print(string);
                          setdata();

                        //  firstdata();


                        ///here.................

                          loginbloc();
                          // _encrypt();
                          print("pressed1");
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
                      print(value);

                    },onError: (e) {
                      print(e);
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

                  print("pressed2");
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
      print("Failed to check battery optimizations: '${e.message}'.");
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
      String url = "https://vtsgpsapi.m-techinnovations.com/api/ApiKey/GetApi";

      print("getGoogleMapApiKey... " + url);
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{

          'Authorization': "Bearer ${token}",
        },
      );
      print("vendore list response body"+response.body.toString());
      var resBody = json.decode(response.body);


      setState(() {
       String  apiKey = resBody['value'];
        //vendorelist = resBody['data'];
        //  _isLoading = false;
        print("apiKey--${apiKey}");
      });



   *//*   for (int i = 0; i <= vendorelist.length; i++) {
        print("vendorelist legth ${resBody['data'][i]['vendorName']}");
        print("vendoreid legth ${resBody['data'][i]['vendorId']}");
        vendorename.add(resBody['data'][i]['vendorName']);
        vendoreId.add(resBody['data'][i]['vendorId']);
        print("vendorename list" + vendorename.toString());
        print("vendore sr no*****"+vendoreId.toString());
      }
      print("vendoreId sr no----------"+vendoreId.length.toString());*//*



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
