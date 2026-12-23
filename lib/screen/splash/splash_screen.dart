import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vts/screen/AppSettings.dart';
import 'package:flutter_vts/screen/BatteryOptimization.dart';
import 'package:flutter_vts/screen/onboarding/OnboardingScreen.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:safe_device/safe_device.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_vts/screen/login/login_screen.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:root_tester/root_tester.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';

import 'package:open_settings_plus/open_settings_plus.dart';
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isFirstTime = true;
  bool _isOptimized = false;
  bool _isBackgroundRestricted= false;
  String _integrityStatus = "Checking...";

  static const   platform = MethodChannel('com.vts.gps/permissions');
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    initRootTester();
    // _checkIntegrity();  // NEED UNCOMMENT

    //   _checkBatteryOptimization();


    //_showDialog(context);

    //openAppSettings();

    //  checkPermissions(context);
    //openBatteryOptimizationSettings();
    // gotonextpage();
  }


  Future<void> _checkIntegrity() async {
    final checker = AppIntegrityChecker();
    final integrityToken = await checker.checkAppIntegrity();
    final jailbroken01 = await checker.isDeviceJailbroken01();
    final jailbroken02 = await checker.isDeviceJailbroken02();

    setState(() {
      _integrityStatus = integrityToken != null
          ? "Integrity Passed"
          : "Integrity Check Failed";
    });

    if(integrityToken == null){
      showInvalidSignatureDialog(context);
    }
    if(jailbroken01){
      showInvalidJailbrokenDialog(context);
    }
    if(jailbroken02){
      showInvalidJailbrokenDialog(context);
    }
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
            title: Icon(Icons.crisis_alert_outlined),
            content: Text("Integrity Check Failed"),
            actions: <Widget>[
              TextButton(
                child: Text("OK"),
                onPressed: () {
              exit(0);                  // Optionally, you can close the app or take other actions here
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void showInvalidJailbrokenDialog(BuildContext context) {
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
            title: Icon(Icons.crisis_alert_outlined),
            content: Text("Integrity Check Failed, Device is Rooted or jail broken"),
            actions: <Widget>[
              TextButton(
                child: Text("OK"),
                onPressed: () {
                exit(0);                  // Optionally, you can close the app or take other actions here
                },
              ),
            ],
          ),
        );
      },
    );
  }


/*  Future<void> checkPermissions(BuildContext context) async {

    final PermissionState aks = await PermissionsPlugin.isIgnoreBatteryOptimization;

    PermissionState resBattery;
    if(aks != PermissionState.GRANTED)
      resBattery = await PermissionsPlugin.requestIgnoreBatteryOptimization;

   // //print(resBattery);

  *//*  Map<Permission, PermissionState> permission = await PermissionsPlugin
        .checkPermissions([
      Permission.ACCESS_FINE_LOCATION,
      Permission.ACCESS_COARSE_LOCATION,
      Permission.READ_PHONE_STATE
    ]);

    if( permission[Permission.ACCESS_FINE_LOCATION] != PermissionState.GRANTED ||
        permission[Permission.ACCESS_COARSE_LOCATION] != PermissionState.GRANTED ||
        permission[Permission.READ_PHONE_STATE] != PermissionState.GRANTED ) {

      try {
        permission = await PermissionsPlugin
            .requestPermissions([
          Permission.ACCESS_FINE_LOCATION,
          Permission.ACCESS_COARSE_LOCATION,
          Permission.READ_PHONE_STATE
        ]);
      } on Exception {
        debugPrint("Error");
      }

      if( permission[Permission.ACCESS_FINE_LOCATION] == PermissionState.GRANTED &&
          permission[Permission.ACCESS_COARSE_LOCATION] == PermissionState.GRANTED &&
          permission[Permission.READ_PHONE_STATE] == PermissionState.GRANTED )
        //print("Login ok");
      else
        permissionsDenied(context);

    } else {
      //print("Login ok");*//*
    }*/


  void permissionsDenied(BuildContext context){
    showDialog(context: context, builder: (BuildContext _context) {
      return SimpleDialog(
        title: const Text("Permisos denegados"),
        children: <Widget>[
          Container(
            padding: EdgeInsets.only(left: 30, right: 30, top: 15, bottom: 15),
            child: const Text(
              "Debes conceder todo los permiso para poder usar esta aplicacion",
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.black54
              ),
            ),
          )
        ],
      );
    });
  }
  gotonextpage() {
    Timer(Duration(seconds: 3), () {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => OnboardingScreen()));
    });
  }
/*  Future<void> openBatteryOptimizationSettings() async {
    try {
      await platform.invokeMethod('Battery Usage');
    } on PlatformException catch (e) {
      //print("Failed to open battery optimization settings: '${e.message}'.");
    }
  }*/
  /* void openBatteryOptimizationSettings() async {
    const url = 'package:android.settings.IGNORE_BATTERY_OPTIMIZATION_SETTINGS';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      // Handle the error
    }
  }*/

  /* Future<void> _checkBatteryOptimization() async {
    bool isOptimized = await BatteryOptimization.isBatteryOptimizationEnabled();
    setState(() {
      _isOptimized = isOptimized;
    });

    //print("_isOptimized--"+_isOptimized.toString());
  }*/

  void _showDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Text('Important Notice',
            style: TextStyle(color: Colors.red, fontSize: 19 ),

          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Please allow background activity to ensure the app functions correctly. You can adjust this setting in the ',
                style: TextStyle(fontSize: 15),
              ),

              Text(
                ' Go To Setting > Battery >  Allow Background Activity ',
                style: TextStyle(fontSize: 15, color: Colors.blue),
              ),
              InkWell(
                child: Text(
                  ' Go to settings ',
                  style: TextStyle(color: Colors.red, fontSize: 19, decoration: TextDecoration.underline ),
                ),
                onTap: () {
                  // Handle the link tap
                  //print('Link tapped');

                  openAppSettings();
                },
              ),
            ],
          ),
          actions: <Widget>[
            /* ElevatedButton(
              child: Text('Ok'),
              onPressed: () {
                Navigator.of(context).pop();
                exit(0);
              },
            ),
            ElevatedButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
                exit(0);
              },
            ),*/



            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // OK Button
                TextButton(
                  onPressed: () {
                    // Print or use the selected value
                    // Close the dialog
                    // _checkBackgroundRestriction();
                    //print('ok '+_isBackgroundRestricted.toString());

                    /*if(_isBackgroundRestricted) {
                     Fluttertoast.showToast(
                       msg: " Please Allow Background Activity ...! ",
                       toastLength: Toast.LENGTH_LONG,
                       timeInSecForIosWeb: 1,
                       gravity: ToastGravity.CENTER,
                       backgroundColor: Colors.red,
                       textColor: Colors.white,
                     );
                   }
                   else{
                     _checkFirstTime();
                   }*/

                    _checkBackgroundRestrictionn();

                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.blue,
                    //primary: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                /* SizedBox(width: 16),
                // Cancel Button
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    exit(0);

                    },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.blue,
                    primary: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),*/
                // Space between Cancel and OK buttons

              ],
            ),
          ],
        );
      },
    );
  }
  void openAppSettings() async {
    /* final intent = AndroidIntent(
      action: 'android.settings.APPLICATION_DETAILS_SETTINGS',
      package: 'com.vts.gps', // Replace with your app's package name
      //data: Uri.parse('package:com.yourcompany.yourapp'), // Replace with your app's package name
      flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
    );

  await AndroidIntentLauncher.launch(intent);*/
    /*Intent intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
        Uri.parse("package:" + getPackageName()));
    intent.addCategory(Intent.CATEGORY_DEFAULT);
    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
    startActivity(intent);
*/
    /* AndroidIntent intent = AndroidIntent(
      action: 'android.settings.SETTINGS',
    );
    await intent.launch();*/


    /* AndroidIntent intent1 = AndroidIntent(
      action: 'android.settings.SETTINGS',
      package: 'com.vts.gps',
      flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
      data: 'package:com.vts.gps',
    );
    await intent1.launch();*/
    OpenSettingsPlusAndroid settings=OpenSettingsPlusAndroid();
    settings.applicationDetails();
    //print(settings.deviceInfo());
    //await AndroidIntent.resolveIntent(intent); // Use this to resolve the intent before launching
    //await AndroidIntent.launch(intent); // Launch the intent
  }
  Future<void> _checkBackgroundRestriction() async {
    bool isRestricted = await BatteryOptimization.isBackgroundRestricted();
    setState(() {
      _isBackgroundRestricted = isRestricted;
    });
    //print("_isBackgroundRestricted--"+_isBackgroundRestricted.toString());
    if(_isBackgroundRestricted){
      //  AppSettings.openBatteryUsageSettings();
      _showDialog(context);
    }
    else
    {
      // OpenSettingsPlusAndroid settings=OpenSettingsPlusAndroid();
      //settings.applicationDetails();
      // //print(settings.deviceInfo());
      _checkFirstTime();
    }
  }
  Future<void> _checkBackgroundRestrictionn() async {
    bool isRestricted = await BatteryOptimization.isBackgroundRestricted();
    setState(() {
      _isBackgroundRestricted = isRestricted;
    });
    //print("_isBackgroundRestricted--"+_isBackgroundRestricted.toString());

    if(_isBackgroundRestricted){
      //  AppSettings.openBatteryUsageSettings();
      Fluttertoast.showToast(
        msg: " Please Allow Background Activity ...! ",
        toastLength: Toast.LENGTH_LONG,
        timeInSecForIosWeb: 1,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
    else
    {
      _checkFirstTime();

    }

  }

  Future<void> initRootTester() async {

    bool isRooted;
    try {
      isRooted = await SafeDevice.isJailBroken;
    } on PlatformException {
      isRooted = false;
    }
    //print("initRootTester--"+isRooted.toString());
    if(isRooted)
    {
      //print("initRootTester--"+"device is rooted ");
      // Toast.makeText(this, "Root access detected. This app cannot run on rooted devices.", Toast.LENGTH_LONG).show();

      Fluttertoast.showToast(
        msg: " Root access detected. This application cannot run on rooted devices...! ",
        toastLength: Toast.LENGTH_LONG,
        timeInSecForIosWeb: 1,
        gravity: ToastGravity.CENTER,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      Future.delayed(Duration(seconds: 2), () {
        exit(0);
      });
    }else
    {
      //print("initRootTester--"+"elseeee"+_isBackgroundRestricted.toString());
      _checkBackgroundRestriction();
      //print("initRootTester--"+"elseeee"+_isBackgroundRestricted.toString());




    }
  }


  Future<void> _checkFirstTime() async {
    //   SharedPreferences prefs = await SharedPreferences.getInstance();

    final storage = FlutterSecureStorage();
    //   bool isFirstTime = prefs.getBool('isFirstTime') ?? true;
    String? value = await storage.read(key: 'isFirstTime');

    //print("value---"+value.toString());

    if(value=="true"){
      setState(() {
        _isFirstTime =true;
      });
    }
    else if(value=="false")
    {
      setState(() {
        _isFirstTime =false;
      });
    }else{
      setState(() {
        _isFirstTime =true;
      });
    }
    //print("_isFirstTime---"+_isFirstTime.toString());


    if (_isFirstTime) {
      // Perform any necessary actions for the first time
      // For example, show a welcome screen or tutorial
      // Once done, update the value in shared preferences

      gotonextpage();
      //    prefs.setBool('isFirstTime', false);
      await storage.write(key: 'isFirstTime', value: "false");
    }else
    {
      Timer(Duration(seconds:1), () {
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => BlocProvider(
                    create: (context) {
                      return MainBloc(
                          webService: WebService());
                    },
                    child: LoginScreen())));
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Lottie.network(
                //     'https://assets4.lottiefiles.com/packages/lf20_b8ddk0iq.json',width: 128,height: 128),
                Image.asset(
                  "assets/vts_icon.png",
                  width: 194,
                  height: 75,
                ),
              ],
            ),
            Container(
              margin: EdgeInsets.only(left: 37, right: 37, bottom: 45),
              child: Text(
                "@ Copy 2022 M-Tech Innovations Ltd Pune Vehicle Tracking System",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: MyColors.textColorCode),
              ),
            )
          ],
        ),
      ),
    );
  }
}


class AppIntegrityChecker {
  static const platform = MethodChannel('com.vts.gps/battery_optimization');

  Future<bool> checkAppIntegrity() async {
    try {
      final bool result = await platform.invokeMethod('checkAppIntegrity');
      return result;
    } on PlatformException catch (e) {
      //print("Failed to check app integrity: ${e.message}");
      return false;
    }
  }

  Future<bool> isDeviceJailbroken01() async {
    try {
      final bool result = await platform.invokeMethod('isJailbroken');
      return result;
    } on PlatformException catch (e)
    {
      //print("Failed to detect jailbroken device: ${e.message}");
      return false;
    }
  }

  Future<bool> isDeviceJailbroken02() async {
    try {
      final bool result = await platform.invokeMethod('isJailbroken01');
      return result;
    } on PlatformException catch (e) {
      //print("Failed to detect jailbroken device: ${e.message}");
      return false;
    }
  }

}