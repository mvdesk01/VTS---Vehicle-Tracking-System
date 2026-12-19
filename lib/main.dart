import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/screen/InactivityManager.dart';
import 'package:flutter_vts/screen/TaskManager.dart';
import 'package:flutter_vts/screen/globals.dart';
import 'package:flutter_vts/screen/login/login_screen.dart';
import 'package:flutter_vts/screen/splash/splash_screen.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/simple_bloc_observer.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart' show rootBundle;
import 'package:crypto/crypto.dart';
import 'dart:convert'; // For utf8
import 'package:flutter_vts/screen/HttpClientManager.dart';

Future<void> main() async {
  Bloc.observer = SimpleBlocObserver();
  WidgetsFlutterBinding.ensureInitialized();
  WidgetsBinding.instance.addObserver(InactivityManager());
  TaskManager.setupTaskListener();
  await HttpClientManager().initialize();  ///need to resolve and uncomment this line


  runApp(
      const MyApp()
       );
}


class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);
  static const platform = MethodChannel('com.vts.gps/lifecycle');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(

      navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(
         appBarTheme: AppBarTheme(
            color: MyColors.appBarColorCode,
          ),
          primarySwatch: Colors.blue,
        ),
        // home: const VendorMasterScreen(),
        home: BlocProvider(
            create: (context) {
              return MainBloc(webService: WebService());
            },
            child:
            SplashScreen()
            // SplashScreen()/*NotificationScreen(isappbar: true,)*//*VehicleAnalyticsReportsStatusScreen(truckImage: '', analyticTiltle: '', colorCode: MyColors.whiteColorCode,)*//*NotificationScreen(isappbar: true,)*/
            ),
      routes: {
        '/login': (context) => BlocProvider(
            create: (context) {
              return MainBloc(webService: WebService());
            },
            child:
            LoginScreen()
          // SplashScreen()/*NotificationScreen(isappbar: true,)*//*VehicleAnalyticsReportsStatusScreen(truckImage: '', analyticTiltle: '', colorCode: MyColors.whiteColorCode,)*//*NotificationScreen(isappbar: true,)*/
        ),
        // Add other routes here
      },
      /*routes: <String, WidgetBuilder> {
      '/login': (BuildContext context) => new SplashScreen(),

    },*/
    );
  }

  @override
  void dispose() {
    //print("Your application is disposed....");

    WidgetsBinding.instance.removeObserver(InactivityManager());
  }
  @override
  void initState() {
    platform.setMethodCallHandler((call) async {
      if (call.method == 'onAppBackgrounded') {
       // _handleLogout();

        //print("Your application is onAppBackgrounded....");


      }
    });
  }



}


class CustomHttpClient extends http.BaseClient {
  final HttpClient _httpClient;

  CustomHttpClient(this._httpClient);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final ioRequest = await _httpClient.openUrl(request.method, request.url);

    // Set headers
    request.headers.forEach((key, value) {
      ioRequest.headers.set(key, value);
    });

    // Add the request body
    final requestBodyStream = request.finalize();
    await for (var data in requestBodyStream) {
      ioRequest.add(data);
    }

    // Close the request
    final ioResponse = await ioRequest.close();

    // Convert HttpClientResponse to StreamedResponse
    return http.StreamedResponse(
      ioResponse,
      ioResponse.statusCode,
      request: request,
      headers: _convertHeaders(ioResponse.headers),
    );
  }

  Map<String, String> _convertHeaders(HttpHeaders headers) {
    final Map<String, String> convertedHeaders = {};
    headers.forEach((name, values) {
      convertedHeaders[name] = values.join(', ');
    });
    return convertedHeaders;
  }
}
class InactivityDetectionWrapper extends StatefulWidget {
  final Widget child;

  InactivityDetectionWrapper({required this.child});

  @override
  _InactivityDetectionWrapperState createState() => _InactivityDetectionWrapperState();
}

/*class _InactivityDetectionWrapperState extends State<InactivityDetectionWrapper> {
  @override
  void initState() {
    super.initState();
    InactivityManager().startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (_) => InactivityManager().startTimer(),
      onTap: () => InactivityManager().startTimer(),
      child: widget.child,
    );
  }

  @override
  void dispose() {
    //print("Your application is disposed....!!!!!!!!");

  }
}*/



class _InactivityDetectionWrapperState extends State<InactivityDetectionWrapper> {
  @override
  void initState() {
    super.initState();
    InactivityManager().startTimer();
  }

  bool isLoginScreen(BuildContext context) {
    final routeName = ModalRoute.of(context)?.settings.name;
    return routeName == '/login'; // Replace with your actual login route name
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (_) {
        if (!isLoginScreen(context)) {
          InactivityManager().startTimer();
        }
      },
      onTap: () {
        if (!isLoginScreen(context)) {
          InactivityManager().startTimer();
        }
      },
      child: widget.child,
    );
  }

  @override
  void dispose() {
    //print("Your application is disposed....!!!!!!!!");
    super.dispose();
  }
}


