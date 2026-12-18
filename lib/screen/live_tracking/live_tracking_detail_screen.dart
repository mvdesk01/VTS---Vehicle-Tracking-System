import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vts/model/live/VtsLivePoi.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/live/live_tracking_response.dart';
import 'package:flutter_vts/model/vehicle_history/vehicle_history_filter_response.dart';
import 'package:flutter_vts/screen/master/alert/alert_master_screen.dart';
import 'package:flutter_session_manager/flutter_session_manager.dart';
import 'dart:math' as math;
import 'package:flutter_vts/screen/notification/notification_screen.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:solid_bottom_sheet/solid_bottom_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:share_plus/share_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_webservice/directions.dart' as stepdirection;

import '../../model/live/nextlocation_imei.dart';
import '../../model/live/start_location_response.dart';
import '../../model/live/startlocation_imei.dart';
import '../../model/live/vts_live_geo_response.dart';
import '../../util/constant.dart';
import 'dart:ui' as ui;
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LiveTrackingDetailsScreen extends StatefulWidget {
  int transactionId;
  String araiNonarai;
  // double start_point_latitude;
  // double start_point_longitude;
  // double end_point_latitude;
  // double end_point_longitude;
  LiveTrackingDetailsScreen({
    Key? key,
    required this.transactionId,
    required this.araiNonarai,
    // required this.start_point_latitude,
    // required this.start_point_longitude,
    // required this.end_point_latitude,
    // required this.end_point_longitude
  }) : super(key: key);

  @override
  _LiveTrackingDetailsScreenState createState() =>
      _LiveTrackingDetailsScreenState();
}

class _LiveTrackingDetailsScreenState extends State<LiveTrackingDetailsScreen>
    with TickerProviderStateMixin {
  Completer<GoogleMapController> controller1 = Completer();
  double _lat = 18.5204;
  double _lng = 73.8567;
  late CameraPosition currentPosition;
  late Timer timer;
  SolidController _controller = SolidController();
  bool toggleIcon = true;
  final Set<Marker> _marker = {};
   Set<Circle> _circles = {};
  Set<Circle> _circle = Set();
  final List<Marker> _markers = <Marker>[];
  Animation<double>? _animation;

  Map<MarkerId, Marker> markers = {};
  Set<Polygon> _polygons = {};
  Set<Polyline> polyliness = {};

  static late LatLng latLng = new LatLng(18.6298, 73.7997);
  late LatLng showLocation =
  LatLng(27.7089427, 85.3086209); //location to show in map
  late GoogleMapController mapController;
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  AnimationController? animationController;
  Animation<double>? animation;
  late String token = "";
  //late SharedPreferences sharedPreferences;
  late String userName = "";
  late String vendorName = "", branchName = "", userType = "";
  late int branchid = 0, vendorid = 0;
  int speed = 20;
  Map<PolylineId, Polyline> polylines = {};
  //Set<Polyline> _polylines = {};

  PolylinePoints polylinePoints = PolylinePoints();
  Completer<GoogleMapController> googleMapController = Completer();
  List<StartLocationImei> startLocationResponseime = [];
  List<NextLocationImei> nextlocationresponseime = [];
  List<VtsLiveGeo> vtslivegeo = [];
  List<VtsLivePoi> vtslivepoi = [];

  double? livelat;
  double? livlong;
  double? nextlivelat;
  double? nextlivelong;
  List<LatLng> newLatlongCoordinates = [];
  final _mapMarkerSC = StreamController<List<Marker>>();

  bool activeStatus=false;

  String licenseExpireDate="";

  String alertCode="";

  StreamSink<List<Marker>> get _mapMarkerSink => _mapMarkerSC.sink;

  double? nextlivelng;
  double? centerlat;
  double? centerlng;
  double? livelong;
  double? nextliveeelat;
  int? firstcallapi;
  double? nextliveeelng;
  String startLocVehicleStatus="";
  late bool isPlayClick = false;
  Set<Rectangle> rectangles = {}; // Set to hold multiple rectangles
  List<List<LatLng>> coordinatesList = [];
  late List<LiveTrackingByIdResponse> liveTrackingByIdRespons = [];
  List<String> speedList = [
    'X1',
    'X2',
    'X3',
    'X4',
    'X5',
    'X6',
    'X7',
    'X8',
    'X9',
    'X10'
  ];
  var maptype = MapType.normal;

  String dropdownvalue = 'X1';
  late String formattedDate;
  List<LatLng> listtLatLong = <LatLng>[];
  late String imei;
  late int transcationID;
  late String prevTime;
  late String prevDate;
  late String prevImei;
  String speedforCar="";
  String status="";
  String address="";
  String vehicleType="";
  String vehicleRegNo="";
  String distanceTravel="";
  String alertIndication="";
  String PrevalertIndication="";
  bool PrevalertpoigeoRect=false;
  bool PrevalertpoigeoCircle=false;
  bool PrevalertpoigeoPolygon=false;
  String mobileNo="";

  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();

  String date="";
  String time="";
  final storage = FlutterSecureStorage();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _mainBloc = BlocProvider.of(context);
    getdata();
    // timer = Timer.periodic(
    //     Duration(seconds: 10), (Timer t) => getlivetackingByIdDetail());
   // print("We have call your getdata each and everytime 10 sec ");
  }

  @override
  void dispose() {
    setState(() {
      timer.cancel();

    });
    super.dispose();
  }

  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    // Calculate distance using Haversine formula
    const int earthRadius = 6371; // Radius of the earth in km

    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);

    double a = (math.sin(dLat / 2) * math.sin(dLat / 2)) +
        (math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2));
    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  //  print("Here is your C value---------->" + c.toString());
    return earthRadius * c;
  }

  double _toRadians(double degree) {
     return degree * (math.pi / 180);
  }

  //! NextLocation Ime Number------------------>
  getNextlocation(String imei, int transcationID, String prevTime,
      String prevDate, String prevImei) {
   //timer = Timer.periodic(Duration(seconds: 10), (Timer t) {
    //  print("Every 10 second-------");
    //  print("Date------------"+prevDate.toString());
      // _mainBloc.add(NextLocationEvents(vendorId: vendorid,branchId: branchid,token: token, araiNonarai: 'nonarai'));
      _mainBloc.add(NextLocationIMEIEvents(
          vendorId: vendorid,
          branchId: branchid,
          token: token,
          araiNonarai: 'arai',
          currentimeiNUmber: imei,
          prevTransactionId: transcationID,
          prevDate: prevDate,
          prevTime: prevTime,
          prevIMEINo: prevImei));
 //  });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black38,
        title: Text("hii"
            /*liveTrackingByIdRespons.length == 0
            ? ""
            : liveTrackingByIdRespons[0].driverName!*/
        ),
        actions: [
          const SizedBox(
            width: 8.0,
          ),
         /* IconButton(
              onPressed: (){
                setState(() {
                 // timer.cancel();
                  Navigator.of(context).pop();

                });

              },
              icon: Icon(Icons.arrow_back,size: 33,color:Colors.white ,)
          ),*/
            Padding(
              padding: const EdgeInsets.only(left:50,bottom: 5.0,top: 15.0),
              child:  Text(liveTrackingByIdRespons.length == 0
                  ? ""
                  : liveTrackingByIdRespons[0].driverName!,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold,color: Colors.white),
                  textAlign:TextAlign.center
              ),
            ),
          Expanded(
            child:Padding(
              padding: const EdgeInsets.only(left:10,bottom: 5.0,top: 15.0),
              child:  Text("Traffic Layer",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,color: Colors.white70),
                  textAlign:TextAlign.right
              ),
            ),),
          Checkbox(
              value: activeStatus,
              activeColor: Colors.red,
              checkColor: Colors.white,
              onChanged: (checkvalue)  {
                setState(()  {
                activeStatus = checkvalue!;
              //  print("checkvalue---" +activeStatus.toString());
                 });
              }),
        ],

      ),
      /*appBar: CustomAppBar()
          .getCustomAppBar(liveTrackingByIdRespons.length == 0
        ? ""
        : liveTrackingByIdRespons[0].driverName!
        , _scaffoldKey, 10, context),*/
      floatingActionButton: isPlayClick
          ? null
          : liveTrackingByIdRespons.length == 0
          ? null
          : FloatingActionButton(
          mini: true,
          backgroundColor: Colors.white,
          child: _controller.isOpened
              ? const Icon(
            Icons.keyboard_arrow_up_sharp,
            color: Colors.grey,
          )
              : const Icon(
            Icons.keyboard_arrow_up_sharp,
            color: Colors.grey,
          ),
          onPressed: () {
            _controller.isOpened
                ? _controller.hide()
                : _controller.show();
          }),
      bottomSheet: isPlayClick
          ? BottomAppBar(
        shape: CircularNotchedRectangle(),
        child: Container(
          padding:
          EdgeInsets.only(top: 10, left: 15, right: 15, bottom: 10),
          // height: 65,
          // color: MyColors.blackColorCode,
          child: Row(
            // mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Image.asset(
                "assets/paly_icon.png",
                height: 40,
                width: 40,
              ),
              Image.asset(
                "assets/pause_icon.png",
                height: 40,
                width: 40,
              ),
              Image.asset(
                "assets/stop_icon.png",
                height: 40,
                width: 40,
              ),
              Text(
                "Speed :",
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(
                width: 90,
                height: 40,
                child: Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                    color: Colors.green,
                  ),
                  child: DropdownButton(
                    value: dropdownvalue,
                    underline: SizedBox(),
                    icon: const Icon(Icons.keyboard_arrow_down),
                    items: speedList.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Container(
                          /* decoration: BoxDecoration(
                          border: Border.all(color:MyColors.text3greyColorCode )
                        ),*/
                            padding: EdgeInsets.only(left: 8, right: 12),
                            child: Text(items,
                                style: TextStyle(fontSize: 18))),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      )
          : SolidBottomSheet(
        minHeight: MediaQuery.of(context).size.height / 4,
        maxHeight: MediaQuery.of(context).size.height / 1.5,
        controller: _controller,
        draggableBody: true,
        headerBar: liveTrackingByIdRespons.length == 0
            ? Container()
            : Container(
          decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.0),
                  topRight: Radius.circular(20.0))),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(left: 24.0, top: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        margin: EdgeInsets.only(right: 10),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: status ==
                                "Stop"
                                ? MyColors.analyticStoppedColorCode
                                : status ==
                                "Nodata"
                                ? MyColors
                                .analyticnodataColorCode
                                : status ==
                                "Overspeed"
                                ? MyColors
                                .analyticoverSpeedlColorCode
                                : status ==
                                "Running"
                                ? MyColors
                                .analyticGreenColorCode
                                : status ==
                                "Idle"
                                ? MyColors
                                .analyticIdelColorCode
                                : status ==
                                "Inactive"
                                ? MyColors
                                .analyticActiveColorCode
                                : status ==
                                "Total"
                                ? MyColors
                                .yellowColorCode
                                : MyColors
                                .blackColorCode),
                      ),
                      Text(
                        status,
                        style: TextStyle(
                            color: status ==
                                "Stop"
                                ? MyColors.analyticStoppedColorCode
                                : status ==
                                "Nodata"
                                ? MyColors
                                .analyticnodataColorCode
                                : status ==
                                "OverSpeed"
                                ? MyColors
                                .analyticoverSpeedlColorCode
                                : status==
                                "Running"
                                ? MyColors
                                .analyticGreenColorCode
                                : status==
                                "Idle"
                                ? MyColors
                                .analyticIdelColorCode
                                :status ==
                                "Inactive"
                                ? MyColors
                                .analyticActiveColorCode
                                : status ==
                                "Total"
                                ? MyColors
                                .yellowColorCode
                                : MyColors
                                .blackColorCode,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  Row(
                    children: [
                      Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.20),
                            borderRadius: const BorderRadius.all(
                                Radius.circular(0)),
                          ),
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Center(
                                  child: Text(
                                    date +
                                        "|" +
                                        time,
                                    style: TextStyle(
                                        color: MyColors.blueColorCode,
                                        fontSize: 12),
                                  )),
                            ),
                          )),
                      const SizedBox(
                        width: 10.0,
                      ),
                      Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.20),
                            borderRadius: const BorderRadius.all(
                                Radius.circular(0)),
                          ),
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Center(
                                  child: Text(
                                    "Speed : " +

                                        speedforCar
                                         +
                                        "- kph",
                                    style: TextStyle(
                                        color: MyColors.blueColorCode,
                                        fontSize: 12),
                                  )),
                            ),
                          )),
                      const SizedBox(
                        width: 5.0,
                      ),
                      Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.20),
                            borderRadius: const BorderRadius.all(
                                Radius.circular(0)),
                          ),
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Center(
                                  child: Text(
                                    "Distance: " +
                                        distanceTravel
                                        /*   liveTrackingByIdRespons[0]
                                            .speed!
                                            .toString() */
                                        +
                                        "- kms",
                                    style: TextStyle(
                                        color: MyColors.blueColorCode,
                                        fontSize: 12),
                                  )),
                            ),
                          ))
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        body: liveTrackingByIdRespons.length == 0
            ? Container()
            : ListView(
          children: [
            Padding(
              padding: const EdgeInsets.only(
                  left: 24.0, top: 16.0, right: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // widget.vehicleHistoryByIdDetailResponse[0].address!=null ?
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                         /*   liveTrackingByIdRespons[0].address!*/
                            address

                        ),
                      ),
                      SizedBox(
                        height: 16,
                      ),
                    ],
                  ),

                  // :Container(),
                  // widget.vehicleHistoryByIdDetailResponse[0].address!=null ?  const SizedBox(
                  //   height: 16.0,
                  // ):Container(),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            // _callNumber(liveTrackingByIdRespons[0].!) ;
                            makePhoneCall(mobileNo);
                          },
                          child: Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(100.0),
                              color: MyColors.greenColorCode,
                            ),
                            child: const Icon(
                              Icons.phone,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: 16.0,
                        ),
                         Text(
                          // widget.vehicleHistoryByIdDetailResponse[0].mobileNumber!
                          //  "+99 9999999999"
                                mobileNo
                        ),
                        const SizedBox(
                          width: 16.0,
                        ),
                        GestureDetector(
                          onTap: () {
                           /* Share.share(liveTrackingByIdRespons[0]
                                .address! +
                                "\n" +
                                liveTrackingByIdRespons[0]
                                    .vehicleRegNo!);*/

                            Share.share('https://www.google.com/maps/search/?api=1&query='
                                '${nextlivelat},${nextlivelng}');
                          },
                          child: Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(100.0),
                              color: Colors.grey[800],
                            ),
                            child: const Icon(
                              Icons.share,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 16.0,
                  ),
                  Text(
                    // liveTrackingByIdRespons[0].expi
                 "License Expire On:   "+licenseExpireDate,

                    style: TextStyle(color: MyColors.blueColorCode),
                  ),
                  const SizedBox(
                    height: 16.0,
                  ),

                  const Divider(),
                  const SizedBox(
                    height: 8.0,
                  ),
                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                                borderRadius:
                                BorderRadius.circular(100.0),
                                border:
                                Border.all(color: Colors.grey)),
                            child: Icon(
                              Icons.power_settings_new_rounded,
                              size: 18,
                              color: liveTrackingByIdRespons[0]
                                  .ignition ==
                                  "OFF"
                                  ? MyColors.text4ColorCode
                                  : MyColors.analyticGreenColorCode,
                            ),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Text("IGN",
                              style: TextStyle(
                                  fontSize: 10,
                                  color: liveTrackingByIdRespons[0]
                                      .ignition ==
                                      "OFF"
                                      ? MyColors.text4ColorCode
                                      : MyColors
                                      .analyticGreenColorCode))
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(100.0),
                              border:
                              Border.all(color: Colors.grey),
                            ),
                            child: Icon(
                              Icons.battery_charging_full_outlined,
                              size: 18,
                              color: liveTrackingByIdRespons[0]
                                  .mainPowerStatus ==
                                  "0"
                                  ? MyColors.text4ColorCode
                                  : MyColors.analyticGreenColorCode,
                            ),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Text(
                            "PWR",
                            style: TextStyle(
                                fontSize: 10,
                                color: liveTrackingByIdRespons[0]
                                    .mainPowerStatus ==
                                    "0"
                                    ? MyColors.text4ColorCode
                                    : MyColors
                                    .analyticGreenColorCode),
                          )
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                                borderRadius:
                                BorderRadius.circular(100.0),
                                border:
                                Border.all(color: Colors.grey)),
                            child: Icon(
                              Icons.ac_unit,
                              size: 18,
                              color: liveTrackingByIdRespons[0]
                                  .ac ==
                                  "OFF"
                                  ? MyColors.text4ColorCode
                                  : MyColors.analyticGreenColorCode,
                            ),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Text("AC",
                              style: TextStyle(
                                  fontSize: 10,
                                  color: liveTrackingByIdRespons[0]
                                      .ac ==
                                      "OFF"
                                      ? MyColors.text4ColorCode
                                      : MyColors
                                      .analyticGreenColorCode))
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                                borderRadius:
                                BorderRadius.circular(100.0),
                                border:
                                Border.all(color: Colors.grey)),
                            child: Icon(
                              Icons.car_rental,
                              size: 18,
                              color: liveTrackingByIdRespons[0]
                                  .door ==
                                  "OFF"
                                  ? MyColors.text4ColorCode
                                  : MyColors.analyticGreenColorCode,
                            ),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Text("DOOR",
                              style: TextStyle(
                                  fontSize: 10,
                                  color: liveTrackingByIdRespons[0]
                                      .door ==
                                      "OFF"
                                      ? MyColors.text4ColorCode
                                      : MyColors
                                      .analyticGreenColorCode))
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                                borderRadius:
                                BorderRadius.circular(100.0),
                                border:
                                Border.all(color: Colors.grey)),
                            child: Icon(
                              Icons.wifi,
                              size: 18,
                              color: liveTrackingByIdRespons[0]
                                  .gpsFix ==
                                  "OFF"
                                  ? MyColors.text4ColorCode
                                  : MyColors.analyticGreenColorCode,
                            ),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Text("GPS",
                              style: TextStyle(
                                  fontSize: 10,
                                  color: liveTrackingByIdRespons[0]
                                      .gpsFix ==
                                      "OFF"
                                      ? MyColors.text4ColorCode
                                      : MyColors
                                      .analyticGreenColorCode))
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 8.0,
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    title: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.menu,
                              size: 16,
                            ),
                            SizedBox(
                              width: 16,
                            ),
                            Text(
                              "Odometer",
                              style: TextStyle(fontSize: 14),
                            )
                          ],
                        ),
                        Text(liveTrackingByIdRespons[0]
                            .odometer!
                            .toString()
                          // "99999"
                        )
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    title: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.menu,
                              size: 16,
                            ),
                            SizedBox(
                              width: 16,
                            ),
                            Text(
                              "Parking",
                              style: TextStyle(fontSize: 14),
                            )
                          ],
                        ),
                        Row(
                          children: [
                            Column(
                              mainAxisAlignment:
                              MainAxisAlignment.end,
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                Text(
                                  liveTrackingByIdRespons[0]
                                      .parking!
                                      .atLastStop!
                                      .toString(),
                                  // "00:00",
                                  style: TextStyle(fontSize: 14),
                                ),
                                SizedBox(
                                  height: 4,
                                ),
                                Text(
                                  "At last Stop",
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(
                              width: 48.0,
                            ),
                            Column(
                              mainAxisAlignment:
                              MainAxisAlignment.end,
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                Text(
                                  liveTrackingByIdRespons[0]
                                      .parking!
                                      .total!
                                      .toString(),
                                  // "00:00",
                                  style: TextStyle(fontSize: 14),
                                ),
                                SizedBox(
                                  height: 4,
                                ),
                                Text(
                                  "Total",
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    title: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.menu,
                              size: 16,
                            ),
                            SizedBox(
                              width: 16,
                            ),
                            Text(
                              "Running Duration",
                              style: TextStyle(fontSize: 14),
                            )
                          ],
                        ),
                        Row(
                          children: [
                            Column(
                              mainAxisAlignment:
                              MainAxisAlignment.end,
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                Text(
                                  liveTrackingByIdRespons[0]
                                      .runningDuration!
                                      .atLastStop!,
                                  // "00:00",
                                  style: TextStyle(fontSize: 14),
                                ),
                                SizedBox(
                                  height: 4,
                                ),
                                Text(
                                  "At last Stop",
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(
                              width: 48.0,
                            ),
                            Column(
                              mainAxisAlignment:
                              MainAxisAlignment.end,
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                Text(
                                  liveTrackingByIdRespons[0]
                                      .runningDuration!
                                      .total!
                                      .toString(),
                                  // "00:00",
                                  style: TextStyle(fontSize: 14),
                                ),
                                SizedBox(
                                  height: 4,
                                ),
                                Text(
                                  "Total",
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    title: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.menu,
                              size: 16,
                            ),
                            SizedBox(
                              width: 16,
                            ),
                            Text(
                              "Running Distance",
                              style: TextStyle(fontSize: 14),
                            )
                          ],
                        ),
                        Row(
                          children: [
                            Column(
                              mainAxisAlignment:
                              MainAxisAlignment.end,
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                Text(
                                  liveTrackingByIdRespons[0]
                                      .runningDistance!
                                      .fromLastStop!,
                                  // "00:00",
                                  style: TextStyle(fontSize: 14),
                                ),
                                SizedBox(
                                  height: 4,
                                ),
                                Text(
                                  "From last Stop",
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(
                              width: 48.0,
                            ),
                            Column(
                              mainAxisAlignment:
                              MainAxisAlignment.end,
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                Text(
                                  liveTrackingByIdRespons[0]
                                      .runningDistance!
                                      .total!,
                                  // "00:00",
                                  style: TextStyle(fontSize: 14),
                                ),
                                SizedBox(
                                  height: 4,
                                ),
                                Text(
                                  "Total",
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.all(0),
                    title: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.menu,
                              size: 16,
                            ),
                            SizedBox(
                              width: 16,
                            ),
                            Text(
                              "Alerts",
                              style: TextStyle(fontSize: 14),
                            )
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => BlocProvider(
                                        create: (context) {
                                          return MainBloc(
                                              webService:
                                              WebService());
                                        },
                                        child: NotificationScreen(
                                          isappbar: true,
                                        ))));
                          },
                          child: Column(
                            mainAxisAlignment:
                            MainAxisAlignment.end,
                            crossAxisAlignment:
                            CrossAxisAlignment.end,
                            children: [
                              Text(
                                liveTrackingByIdRespons[0]
                                    .alerts!
                                    .length
                                    .toString(),
                                // "4",
                                style: TextStyle(
                                    fontSize: 14,
                                    color: MyColors.redColorCode),
                              ),
                              SizedBox(
                                height: 4,
                              ),
                              Text(
                                "View",
                                style: TextStyle(
                                    fontSize: 12,
                                    color: MyColors.redColorCode),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
      body: _livetracking(),
    );
  }
checkMarkerInsideGeoPoi(LatLng tapPosition,String imei,String vehicleRegNo,String vehicleType)
  {

    bool isInside = isPointInsideRectangles(tapPosition);
   // print('Tapped point is inside rectangles:-------------------- $isInside');

    // You can perform actions based on whether the point is inside a rectangle or not
    if(isInside==true)
    {
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "   inside geofence.... !",
      );
      String alertCode="GEO" ;
      String alertIndication="geofence" ;

      postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

    }
    isPointInsideCircle(tapPosition, imei, vehicleRegNo, vehicleType);
    _onMapTap(tapPosition, imei, vehicleRegNo, vehicleType);
  }
  //! GetDirection for Polyline---------------------
  getDirections(double? fromlatitude, double? fromlongitude, double? tolatitude,
      double? tolongitude ,String speedForCarMove,String VahicleStatus ,String vehicleType) async {

    List<LatLng> polylineCoordinates = [];
    polylineCoordinates.clear();
   // print("getDirection called----");
  /* // print("Here is your polylines lat and long------>" +
        fromlatitude.toString( ) +
        "------->" +
        tolatitude.toString());*/
    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      "AIzaSyBq-UKJ9jnohrxF_fG4dnhTgRDoSkuWxSM",
      PointLatLng(fromlatitude!, fromlongitude!),
      PointLatLng(tolatitude!, tolongitude!),
      travelMode: TravelMode.driving,     //walking
    );

    if (result.points.isNotEmpty) {
      result.points.forEach((PointLatLng point) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
        setState(() {});
      });
    } else if (result.errorMessage != null) {
     // print("Error message: ${result.errorMessage}");

    } else {
     // print("No route found");
    }
    //polulineCoordinates is the List of longitute and latidtude.

    //addPolyLine(polylineCoordinates);

   // print("now called------------");

    for (int i = 0; i < polylineCoordinates.length; i++) {
      //Future.delayed(const Duration(seconds: 10)).then((value) {
    /*//  print("latLongggggg  iii------------>" +
          polylineCoordinates[i].latitude.toString() + "," +
          polylineCoordinates[i].longitude.toString());*/
      setState(() {
        livelat = polylineCoordinates[i].latitude;
        livelong = polylineCoordinates[i].longitude;
      });

      //  Future.delayed(const Duration(seconds: 10)).then((value) {
      for (int j = i + 1; j < polylineCoordinates.length; j++) {
   /*  //   print("latLongggggg jjjj------------>" +
            polylineCoordinates[j].latitude.toString() + "," +
            polylineCoordinates[j].longitude.toString());*/
        setState(() {
          nextlivelat = polylineCoordinates[j].latitude;
          nextlivelong = polylineCoordinates[j].longitude;



        });
        newLatlongCoordinates.add(new LatLng(livelat!,  livelong!));
        newLatlongCoordinates.add(new LatLng(nextlivelat!,  nextlivelong!));

     //   print("Polyline cleared----------=======================================================================-");
        // Future.delayed(const Duration(seconds: 1)).then((value) {
        animateCar(
            livelat!,
            livelong!,
            nextlivelat!,
            nextlivelong!,
            _mapMarkerSink,
            this,
            mapController,
            8000,                    //final-8000
            VahicleStatus,
            vehicleType
          //  1
        );
        //await Future.delayed(const Duration(milliseconds: 100));
        await Future.delayed(const Duration(milliseconds: 800));//final -800
        // await Future.delayed(const Duration(seconds: 1));

        setState(() {
          polyliness.clear();
        });
        addPolyLine(newLatlongCoordinates);

        double distance=calculateDistance(livelat!,livelong!,nextlivelat!,nextlivelong!);
     //   print("DISTANCE IS HERE FOR ${i}  ---  "+distance.toString());
        /*   if(speedForCarMove.contains("005"))
        {
          print("IF BLOCK_______"+dropdownvalue.toString());
          animateCar(
              livelat!,
              livelong!,
              nextlivelat!,
              nextlivelong!,
              _mapMarkerSink,
              this,
              mapController,
              3000
          );
          await Future.delayed(const Duration(milliseconds: 100));
        }
        else if(speedForCarMove.contains("004")){
          print("Else IF  BLOCK_______"+dropdownvalue.toString());
          animateCar(
              livelat!,
              livelong!,
              nextlivelat!,
              nextlivelong!,
              _mapMarkerSink,
              this,
              mapController,
              4000
          );
          await Future.delayed(const Duration(milliseconds: 200));
        }
        else if(speedForCarMove.contains("003")){

          print("Else IF  BLOCK_______"+dropdownvalue.toString());

          animateCar(
              livelat!,
              livelong!,
              nextlivelat!,
              nextlivelong!,
              _mapMarkerSink,
              this,
              mapController,
              4000
          );
          await Future.delayed(const Duration(milliseconds: 300));

        }
        else if(speedForCarMove.contains("002")){

          print("Else IF  BLOCK_______"+dropdownvalue.toString());

          animateCar(
              livelat!,
              livelong!,
              nextlivelat!,
              nextlivelong!,
              _mapMarkerSink,
              this,
              mapController,
              6000
          );
          await Future.delayed(const Duration(milliseconds: 400));

        }
        else {
          print("Else BLOCK_______"+dropdownvalue.toString());
          animateCar(
              livelat!,
              livelong!,
              nextlivelat!,
              nextlivelong!,
              _mapMarkerSink,
              this,
              mapController,
              7000
          );
          await Future.delayed(const Duration(milliseconds: 500));
        }*/

        // });
        //     polylineCoordinates.add(new LatLng(livelat!, livelong!));
        //   polylineCoordinates.add(new LatLng(nextlivelat!, nextlivelong!));

        // addPolyLine(polylineCoordinates);
        break;
      }
      //  });
      //   });
    }

    getNextlocation(imei, transcationID, prevTime, formattedDate, prevImei);


  }
  String formatDate(String dateStr) {
    final date = DateFormat('dd/MM/yyyy').parse(dateStr);
    final day = DateFormat('dd').format(date);
    final month = DateFormat('MMM').format(date)[0].toLowerCase() +
        DateFormat('MMM').format(date).substring(1);
    final year = date.year;
    return '$day-$month-$year';
  }

  animateCar(
      double fromLat, //Starting latitude
      double fromLong, //Starting longitude
      double toLat, //Ending latitude"
      double toLong, //Ending longitude
      StreamSink<List<Marker>>
      mapMarkerSink, //Stream build of map to update the UI
      TickerProvider
      provider, //Ticker provider of the widget. This is used for animation
      GoogleMapController controller, //Google map controller of our widget
      int secondss,
      String vehicleStatus,
      String vehicleType
      ) async {
  //  print("animatecar called---------");
    //  status=true;
    LatLng newPosforCamera = LatLng(fromLat, fromLong);
    controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: newPosforCamera, zoom: 15.5)));
    setState(() async {
      final double bearing =
      getBearing(LatLng(fromLat, fromLong), LatLng(toLat, toLong));
    //  print("Bearing-=-=-=-=-=-=-=-=-=-=-=-=-=-=-="+bearing.toString());
      var carMarker = Marker(
        markerId: const MarkerId("driverMarker"),
        position: LatLng(fromLat, fromLong),
        icon: //BitmapDescriptor.defaultMarker,
        await BitmapDescriptor.fromAssetImage(
            const ImageConfiguration(
                devicePixelRatio: 2.0, size: Size(25, 25)),
            'assets/mmm.png'),

        /*BitmapDescriptor.fromBytes(
            await getBytesFromAsset('asset/icons/ic_car_top_view.png', 60)),*/
        //anchor: const Offset(0.5, 0.5),
        // flat: true,
        rotation: bearing,
        // draggable: false
      );
      //  _markers.add(carMarker);


      _markers.clear();


      //Adding initial marker to the start location.

      mapMarkerSink.add(_markers);

      final animationController = AnimationController(
        duration:  Duration(milliseconds: secondss), //Animation duration of marker
        vsync: provider, //From the widget
      );

      Tween<double> tween = Tween(begin: 0, end: 1);

      _animation = tween.animate(animationController)
        ..addListener(() async {
          //We are calculating new latitude and logitude for our marker
          final v = _animation!.value;
          double lng = v * toLong + (1 - v) * fromLong;
          double lat = v * toLat + (1 - v) * fromLat;
          LatLng newPos = LatLng(lat, lng);

       //  checkMarkerInsideGeoPoi( newPos, imei, vehicleRegNo, vehicleType);
          //print("new latlong"+newPos.toString());
          //Removing old marker if present in the marker array
          /* setState(() {
           polyliness.clear();
         });

          newLatlongCoordinates.add(newPos);
*/
       //   print("newLatlongCoordinates Length--------------------"+newLatlongCoordinates.length.toString());
          //     addPolyLine(newLatlongCoordinates);
          if (_markers.contains(carMarker)) _markers.remove(carMarker);
/*
          Uint8List markerIcon;

          if(vehicleType=="1")
          {

            if(vehicleStatus=="Stop"){
              markerIcon =
              await _getBytesFromAsset("assets/stopped_truck.png", 85);
            }else if(vehicleStatus=="Running"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_running_truck11.png", 85);
            }else if(vehicleStatus=="Idle"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_idle_truck.png", 85);
            }else if(vehicleStatus=="Overspeed"){
              markerIcon =
              await _getBytesFromAsset("assets/stopped_truck.png", 85);
            }
            else{
              markerIcon =
              await _getBytesFromAsset("assets/live_track_no_data_truck.png", 85);
            }
          }
          else if(vehicleType=="4")
          {
            if(vehicleStatus=="Stop"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_stopped_Bus.png", 85);
            }else if(vehicleStatus=="Running"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_running_Bus.png", 85);
            }else if(vehicleStatus=="Idle"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_idle_Bus.png", 85);
            }else if(vehicleStatus=="Overspeed"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_stopped_Bus.png", 85);
            }
            else{
              markerIcon =
              await _getBytesFromAsset("assets/live_track_nodata_Bus.png", 85);
            }
          }
          else if(vehicleType=="2")
          {
            if(vehicleStatus=="Stop"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_stop_car.png", 85);
            }else if(vehicleStatus=="Running"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_running_car.png", 85);
            }else if(vehicleStatus=="Idle"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_idle_car.png", 85);
            }else if(vehicleStatus=="Overspeed"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_stop_car.png", 85);
            }
            else{
              markerIcon =
              await _getBytesFromAsset("assets/live_track_nodata_car.png", 85);
            }
          }
          else if(vehicleType=="3")
          {
            if(vehicleStatus=="Stop"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_stopped_Bike.png", 85);
            }else if(vehicleStatus=="Running"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_running_Bike.png", 85);
            }else if(vehicleStatus=="Idle"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_idle_Bike.png", 85);
            }else if(vehicleStatus=="Overspeed"){
              markerIcon =
              await _getBytesFromAsset("assets/live_track_stopped_Bike.png", 85);
            }
            else{
              markerIcon =
              await _getBytesFromAsset("assets/live_track_stopped_Bike.png", 85);
            }
          }
          else{
            print("ELSE PART____________________________");
            markerIcon =
            await _getBytesFromAsset("assets/live_track_running_car.png", 85);
          }*/
      //    print("Vehicle Status===-----------------------"+vehicleStatus.toString());
          //New marker location
          carMarker = Marker(
            markerId: const MarkerId("driverMarker"),
            position: newPos,
            /*icon:
            //BitmapDescriptor.defaultMarker,
          await BitmapDescriptor.fromAssetImage(
              const ImageConfiguration(
                  devicePixelRatio: 2.0, size: Size(25, 25)),
              'assets/car.png'),*/
            icon:
         //   BitmapDescriptor.fromBytes(markerIcon),
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 0.5, size: Size(1, 1)),
                vehicleStatus == 'Stop'
                    ? 'assets/live_track_stop_car.png'
                    : vehicleStatus == 'Running'
                    ? 'assets/car.png'
                    : vehicleStatus == 'Idle'
                    ? 'assets/live_track_idle_car.png'
                    : vehicleStatus == 'OverSpeed'
                    ? 'assets/live_track_stop_car.png'
                    : 'assets/live_track_inactive_car.png'
            ),
          /*  await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 0.5, size: Size(1, 1)),
                 'assets/car.png'

            ),*/
            // anchor: const Offset(0.5, 0.5),
            //flat: true,
            rotation: bearing,
            //  draggable: false
          );
          //Adding new marker to our list and updating the google map UI.
          _markers.add(carMarker);
          mapMarkerSink.add(_markers);
          //Moving the google camera to the new animated location.
        });
      //Starting the animation
      animationController.forward();
    });



  }
  //! GetBytes from Assets--------------------------->
  static Future<Uint8List> _getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }
// Calculate bearing between two LatLng points
  double getBearing(LatLng start, LatLng end) {
    double startLat = _degreesToRadians(start.latitude);
    double startLng = _degreesToRadians(start.longitude);
    double endLat = _degreesToRadians(end.latitude);
    double endLng = _degreesToRadians(end.longitude);

    double dLng = endLng - startLng;
    double y = math.sin(dLng) * math.cos(endLat);
    double x = math.cos(startLat) * math.sin(endLat) -
        math.sin(startLat) * math.cos(endLat) * math.cos(dLng);
    double bearing = math.atan2(y, x);
    return _radiansToDegrees(bearing);
  }

  // Convert degrees to radians
  double _degreesToRadians(double degrees) {
    return degrees * math.pi / 180.0;
  }

  // Convert radians to degrees
  double _radiansToDegrees(double radians) {
    return radians * 180.0 / math.pi;
  }
  addPolyLine(List<LatLng> polylineCoordinates) {
    PolylineId id = PolylineId("poly");
    Polyline polyline = Polyline(
      polylineId: id,
      color: Colors.red,
      points: polylineCoordinates,
      width: 3,
    );
    //  polylines[id] = polyline;
    polyliness.add(polyline);
    setState(() {});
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
*/


    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
  //  print("token--**********---- ${token}");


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

  //  print("branchid ${branchid}   Vendor id   ${vendorid}");

   /* print("" +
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
        userType);*/

    if (token != "" ||
        vendorid != 0 ||
        branchid != 0 ||
        vendorName != "" ||
        branchName != "") {
      getlivetackingByIdDetail();

      //postAlertNotification();

    }

  }
  void makePhoneCall(String mobileNumber) async {
    String phoneNumber = 'tel:+91 ${mobileNumber}'; // Replace with the desired phone number
    if (await canLaunch(phoneNumber)) {
      await launch(phoneNumber);
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }

  getlivetackingByIdDetail() {
    _mainBloc.add(LiveTrackingByIdEvents(
        vendorId: vendorid,
        branchId: branchid,
        token: token,
        araiNonarai: widget.araiNonarai /*'nonarai'*/,
        transactionId: widget.transactionId));
  }
  // vendorSrNo": 14,
  // "branchSrNo": 130,
  // "imei": "865006049274880",
  // "vehicleRegNo": "MH12TV9502",
  // "vehicleType": "4",
  // "alertCode": "GEO",
  // "alertIndication": "Geofenc",
  // "acUser": "Techno",
  // "araiNonarai": "arai"
 checkAlertINdication(String alertIndication)
 {

         if(alertIndication=="Alert – Connect back to main battery")
         {
           alertCode="BR06";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Alert – emergency State OFF")
         {
           alertCode="EA11";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Alert – Emergency state ON*")
         {
           alertCode="EA10";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Alert – Ignition OFF")
         {
           alertCode="IF08";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Alert – Ignition ON")
         {
           alertCode="IN07";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Alert – Low battery")
         {
           alertCode="BL04";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Alert – Low battery removed")
         {
           alertCode="BL05";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Harsh Acceleration")
         {
           alertCode="HA14";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Harsh Braking")
         {
           alertCode="HB13";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="History Data")
         {
           alertCode="NR02";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Over Speed")
         {
           alertCode="OVERSPEED";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Rash Turning")
         {
           alertCode="RT15";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Vehicle Idle")
         {
           alertCode="IDLE";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Vehicle Inactive")
         {
           alertCode="INACTIVE";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else  if(alertIndication=="Vehicle Stop")
         {
           alertCode="STOP";
           postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

         }
         else{

         }


 }

  postAlertNotification(String imei,String vehicleRegNo,String vehicleType,String alertCode,String alertIndication)
  {
   // print("  postAlertNotification-------------------------Called");
    _mainBloc.add(PostLiveAlertNotificationEvents(
        vendorId: vendorid,
        branchId: branchid,
        token: token,
        imei: imei,
        vehicleRegNo:vehicleRegNo ,
        vehicleType: vehicleType,
        alertCode: alertCode,
        alertIndication: alertIndication,
        acUser: userName,
        araiNonarai: 'arai'
        //widget.araiNonarai
    ));
       /* vendorId: vendorid,
        branchId: branchid,
        token: token,
        imei: '',
        vehicleRegNo: '',
        vehicleType: '',
        alertCode: '',
        alertIndication: '',
        acUser: '',
        araiNonarai: widget.araiNonarai */

   // ));
  }
  //! Start Location by IMEI No.---------------------->
  getstartlocation(String imei) {
    // timer = Timer.periodic(Duration(seconds: 1), (Timer t) {
    // _mainBloc.add(StartLocationEvents(vendorId: vendorid,branchId: branchid,token: token, araiNonarai: 'nonarai'));
    _mainBloc.add(StartLocationIMEIEvents(
        vendorId: vendorid,
        branchId: branchid,
        token: token,
        araiNonarai: 'arai',
        imeiNUmber: imei));
  }

  getgeodetailscreen(String vehicleno) {
   // print("getgeodetail called----");

    _mainBloc.add(VTSLiveGeofenceEvent(
        token: token, vendorid: vendorid, branchid: branchid, vehicleregNo: vehicleno));
  }
  getpoidetailscreen(String vehicleno) {
   // print("getPOIIIIIdetail called----");

    _mainBloc.add(VTSLivePOIEvent(
        token: token, vendorid: vendorid, branchid: branchid, vehicleregNo: vehicleno));
  }

  _livetracking() {
    //! Bloc Listner Startfrom here----------------->
    return BlocListener<MainBloc, MainState>(
      listener: (context, state) {
        if (state is LiveTrackingByIdLoadingState) {
        } else if (state is LiveTrackingByIdLoadedState) {
          setState(() {
            liveTrackingByIdRespons.addAll(state.liveTrackingByIdResponse);
          });

          showLocation = LatLng(
              double.parse(state.liveTrackingByIdResponse[0].latitude!),
              double.parse(state.liveTrackingByIdResponse[0].longitude!));

          if (liveTrackingByIdRespons.length != 0) {
            getstartlocation(state.liveTrackingByIdResponse[0].imei!);

            mobileNo=state.liveTrackingByIdResponse[0].mobileNo!;
         //   print("MOBILE NO---------------------------------------->>>>>>>>>>>"+mobileNo.toString());
            licenseExpireDate=state.liveTrackingByIdResponse[0].licenseExpireDate!;
          //  print("licenseExpireDate NO---------------------------------------->>>>>>>>>>>"+licenseExpireDate.toString());

            // callFirstApiThenSecondApi(
            //     token, 1, 1, "arai", state.liveTrackingByIdResponse[0].imei!);
            setState(() {
              livelat =
                  double.parse(state.liveTrackingByIdResponse[0].latitude!);
              livlong =
                  double.parse(state.liveTrackingByIdResponse[0].longitude!) ;
             // print("longiiiiitude"+state.liveTrackingByIdResponse[0].longitude!);

            //  print("livlong========================="+livlong.toString());

              // nextliveeelng=livlong;
              //  nextliveeelat=livelat;

              /*  print("---nextliveeelat--"+nextliveeelat.toString() +
                  "---nextliveeelng--"+nextliveeelng.toString()
                  );*/
/*=========================================================================================*/
              //getadd();
              mapController.animateCamera(CameraUpdate.newCameraPosition(
                  CameraPosition(
                      target: LatLng(livelat!, livlong!), zoom: 17)));
            });
          } else {
            Fluttertoast.showToast(
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
              msg: "Record not found for given input ...!",
            );
          }
        } else if (state is LiveTrackingByIdErrorState) {
          setState(() {});
        }
        else if (state is StartLocationIMEILoadingState) {
        //  print("Enter in the loading state--------------->");
          setState(() {
            _isLoading = true;
          });
        }
        else if (state is StartLocationIMEILoadedState)
        {
        //  print("Your Start location is there---------->");

          setState(() async {
            _isLoading = false;

            startLocationResponseime = state.startLocationResponse;
                 vehicleRegNo=state.startLocationResponse[0].vehicleRegNo;
                 imei=state.startLocationResponse[0].imei;
            getgeodetailscreen(state.startLocationResponse[0].vehicleRegNo);
            getpoidetailscreen(state.startLocationResponse[0].vehicleRegNo);



            setState(() {
              livelat = double.parse(state.startLocationResponse[0].latitude);
              livlong = double.parse(state.startLocationResponse[0].longitude);
           //   print("livelat==="+livelat.toString()+"livelong==="+livelong.toString());
              nextliveeelat=livelat;
              nextliveeelng=livelong;
              firstcallapi=1;
             // print("nextliveeelat==="+nextliveeelat.toString()+"nextliveeelng==="+nextliveeelng.toString());
              startLocVehicleStatus=state.startLocationResponse[0].vehicleStatus;
            });


            LatLng startLatLong=new LatLng(livelat!, livlong!);
            formattedDate = formatDate(state.startLocationResponse[0].date);

            // getNextlocation(imei, transcationID, prevTime, prevDate, prevImei)
            listtLatLong.add(startLatLong);

            _markers.add(Marker(
              markerId: MarkerId('Tapped Location'),
              position: startLatLong,

              icon:

              await BitmapDescriptor.fromAssetImage(
                  const ImageConfiguration(
                      devicePixelRatio: 0.5, size: Size(1, 1)),


                  startLocVehicleStatus == 'Stop'
                      ? 'assets/live_track_stop_car.png'
                      : startLocVehicleStatus == 'Running'
                      ? 'assets/car.png'
                      : startLocVehicleStatus == 'Idle'
                      ? 'assets/live_track_idle_car.png'
                      : startLocVehicleStatus == 'Overspeed'
                      ? 'assets/live_track_stop_car.png'
                      : 'assets/inactive_car.png'

              ),

              /*await BitmapDescriptor.fromAssetImage(
                  const ImageConfiguration(
                      devicePixelRatio: 1.0, size: Size(20, 20)),
                  'assets/car.png'),*/

            ));




          //  //print(("start location marker added------------------");
            imei=state.startLocationResponse[0].imei;
            transcationID=state.startLocationResponse[0].transactionId;
            prevTime= state.startLocationResponse[0].previousTime;
            prevImei=state.startLocationResponse[0].imei;
            getNextlocation(
                state.startLocationResponse[0].imei,
                state.startLocationResponse[0].transactionId,
                state.startLocationResponse[0].previousTime,
                formattedDate,
                state.startLocationResponse[0].imei);

          });

          // getStartLocationMakers(state.startLocationResponse[0].latitude!,state.startLocationResponse[0].longitude!);
        } else if (state is StartLocationIMEIErrorState) {
          setState(() {
            _isLoading = false;
          });
          //! NextLocationIMIEState----------->
        }
        else if (state is NextLocationIMEILoadingState) {
         // //print(("Enter in the next loading locationIMEI----------");
          setState(() {
            _isLoading = true;
          });
        } else if (state is NextLocationIMEILoadedState) {
       //   //print(("Enter in the next loaded locationIMEI----------");
          setState(()   {
            _isLoading = false;

            nextlivelat = double.parse(state.startLocationResponse[0].latitude);
            nextlivelng =
                double.parse(state.startLocationResponse[0].longitude);
            speedforCar=state.startLocationResponse[0].speed;

            distanceTravel=state.startLocationResponse[0].distancetravel;
            // /*mapController.animateCamera(CameraUpdate.newCameraPosition(
            //     CameraPosition(
            //         target: LatLng(nextlivelat, nextlivelng), zoom: 17)));*/
            status=state.startLocationResponse[0].vehicleStatus.toString();
            time= state.startLocationResponse[0].time.toString();
            date= state.startLocationResponse[0].date.toString();
            address=state.startLocationResponse[0].address.toString();
            vehicleType=state.startLocationResponse[0].vehicleType.toString();


            alertIndication=state.startLocationResponse[0].alertIndication.toString();
           // alertIndication=state.startLocationResponse[0].al.toString();

            if( PrevalertIndication ==  "" )
            {
                  Fluttertoast.showToast(
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1,
                    msg: "   ${alertIndication}...!   ",
                  );
               //   //print(("IF PART___________________");
                  setState(() {
                    PrevalertIndication=alertIndication;
                  });
                  checkAlertINdication(alertIndication);
            }
         //   //print(("PrevalertIndication=============================="+PrevalertIndication.toString());
         //   print("alertIndication=============================="+alertIndication.toString());

            if(PrevalertIndication!=alertIndication){

              Fluttertoast.showToast(
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
                msg: "    ${alertIndication}...!   ",
              );

              checkAlertINdication(alertIndication);

           //   print("Else IF PART___________________");

            }
            else{
            //  print("Else PART___________________");
            }

       /*     print(nextliveeelat.toString() +
                nextliveeelng.toString() +
                "next location latitude and longitude start from here----------->" +
                nextlivelat.toString() +
                nextlivelng.toString());*/
            listtLatLong.add(new LatLng(nextlivelat!, nextlivelng!));
            if(firstcallapi==1){

             // print("iffff");
              //%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
              getNextlocation(imei, transcationID, prevTime, formattedDate, prevImei);
              setState(() {
                firstcallapi=2;

              });
            }
            else
            {
            //  print("else-----------------------------------");
              getDirections(nextliveeelat, nextliveeelng, nextlivelat!, nextlivelng!,speedforCar,status,vehicleType);
              //checkMarkerInsideGeoPoi( LatLng(nextliveeelat!, nextliveeelng!), imei, vehicleRegNo, vehicleType);

            }

//getmarkers(nextliveeelat!, nextlivelng!, nextlivelat!, nextlivelng!);
            setState(() {
              nextliveeelat=nextlivelat;
              nextliveeelng=nextlivelng;
            });
            /*  double distance = calculateDistance(
                livelat!, livlong!, nextlivelat!, nextlivelng!);
            int speed = int.parse(state.startLocationResponse[0].speed);
            int time = distance ~/ speed;
            print("Here is the total time taken for the devices----------->" +
                time.toString());*/

            /*   animateCar(
              livelat!,
              livlong!,
              nextlivelat!,
              nextlivelng!,
              _mapMarkerSink,
              this,
              mapController,
            );
*/

/*
            animation = Tween<double>(begin: 0.0, end: 1.0)
                .animate(animationController!)
              ..addListener(() {
                // Update car position based on animation value
                LatLng currentLocation = LatLng(
                  livelat! + (nextlivelat! - livelat!) * animation!.value,
                  livlong! + (nextlivelng! - livlong!) * animation!.value,
                );

                // Update car marker position

                // Move camera to the updated car position
                mapController
                    ?.animateCamera(CameraUpdate.newLatLng(currentLocation));

                setState(() {});
              });*/
            setState(() {});
          });
        } else if (state is NextLocationIMEIErrorState) {
          setState(() {
            _isLoading = false;
          });
          //! VTSLive Geofence--------------->
        } else if (state is VTSLiveGeofenceLoadingState) {
          print("Enter in the  GEO loading state--------");
          setState(() {
            _isLoading = true;
          });
        } else if (state is VTSLiveGeofenceLoadedState) {
          setState(() {
            _isLoading = false;
            vtslivegeo = state.vtsLiveGeo;
          });
          geofenceDraw(vtslivegeo);
         print(" vtslivegeo.length.toString()================="+ vtslivegeo.length.toString());
        /*  centerlat = double.parse(state.vtsLiveGeo[0].circleCenterLat);
          centerlng = double.parse(state.vtsLiveGeo[0].circleCenterLng);
          print("Center lan" +
              centerlat.toString() +
              "---------->" +
              centerlng.toString());
          getcircle(centerlat!, centerlng!);*/
          setState(() {});
        } else if (state is VTSLiveGeofenceErrorState) {
          setState(() {
            _isLoading = false;
          });
        }
        //--------------------------------------------
        else if (state is VTSLivePOILoadingState) {
          print("Enter in the  VTSLivePOI loading state--------");
          setState(() {
            _isLoading = true;
          });
        } else if (state is VTSLivePOILoadedState) {
          print("Enter in the  VTSLivePoi  Loaded  state--------");

          setState(() {
            _isLoading = false;
            vtslivepoi = state.vtsLivepoi;
          });
          poiDraw(vtslivepoi);

          setState(() {});
        } else if (state is VTSLivePOIErrorState) {
          setState(() {
            _isLoading = false;
          });
        }
      },
      child:

      SizedBox(
        height: double.infinity,
        width: double.infinity,
        child: GoogleMap(
          initialCameraPosition:
          CameraPosition(target: LatLng(18.6298, 73.7997)),
          markers:  Set<Marker>.of(_markers),
          circles: _circle,
          polygons: _polygons,
          //polylines: _polylines,
          polylines: polyliness,
           trafficEnabled: activeStatus?true:false,
        /*  onTap: (LatLng tapPosition) {
           bool isInside = isPointInsideRectangles(tapPosition);
            print('Tapped point is inside rectangles:-------------------- $isInside');
            // You can perform actions based on whether the point is inside a rectangle or not
            if(isInside==true)
            {
              Fluttertoast.showToast(
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
                msg: "inside geofence(Rect).... !",
              );
            }
             isPointInsideCircle(tapPosition);

            _onMapTap(tapPosition);

          //  checkMarkerInsideGeoPoi(tapPosition,"865006049274880","MH12TV9502","4");



          },*/
        /*//$$$$$$$$$$$$$$$$$$$$$  polylines: Set<Polyline>.of(polylines.values),
          {
                Marker(
                  markerId: MarkerId('current'),
                  position: LatLng(_lat, _lng),
                )
              },*/
         // trafficEnabled: true ,
          onMapCreated: (GoogleMapController controller) {
            setState(() {
              mapController = controller;
            });

          },
        ),
      ),

    );

  }
   geofenceDraw(  List<VtsLiveGeo> vtslivegeo )
   {
      print("geofence data==="+vtslivegeo.length.toString());
      for(int i=0;i<vtslivegeo.length;i++)
        {
          print("----${i}---");
          print("circle Radius ${i}---------"+vtslivegeo.elementAt(i).circleRadius);
          print("circle centerlat ${i}---------"+vtslivegeo.elementAt(i).circleCenterLat);
          print("circle centerlong ${i}---------"+vtslivegeo.elementAt(i).circleCenterLng);
          if(vtslivegeo.elementAt(i).circleRadius !="")
          {
            LatLng latLng=new LatLng(double.parse(vtslivegeo.elementAt(i).circleCenterLat),
                double.parse(vtslivegeo.elementAt(i).circleCenterLng));
            // _drawCircle( double.parse(vtslivegeo.elementAt(i).circleRadius),  latLng);
            setState(() {
              // _circle.clear();
              _circle.add(
                Circle(
                  circleId: CircleId('circle${i}'),
                  center: latLng,
                  radius: double.parse(vtslivegeo.elementAt(i).circleRadius),
                  strokeWidth: 2,
                  strokeColor: Colors.red,
                  fillColor: Colors.red.withOpacity(0.2),
                ),
              );
              // _showInfoWindowAtCircleCenter();

            });
            print("Circle is Drawn-----------------------");
          }

          if(vtslivegeo.elementAt(i).rectangleBounds !="")
          {
          //  LatLng(18.4529856601215, 73.86535473167895)/500.0;
            if(vtslivegeo.elementAt(i).rectangleBounds.contains("/"))
              {
                print("split string--"+vtslivegeo.elementAt(i).rectangleBounds!.split("/").toString());
                List<String> splitString=vtslivegeo.elementAt(i).rectangleBounds!.split("/");
                String s1=splitString[0];
                String s2=splitString[1];
                String latitude;
                String longitude;
                if(s1.contains("LatLng("))
                  {
                    String s=s1.replaceAll("LatLng(", "");
                    String ss=s.replaceAll(")", "");

                    print("SS-------------"+ss.toString());
                    List<String> splitStringg=ss.split(",");
                    latitude=splitStringg[0];
                    longitude=splitStringg[1];
                    print("latitude-------------"+latitude.toString());
                    print("SSSS-------------"+longitude.toString());


                    double lat = double.parse(latitude!);
                    double lng = double.parse(longitude!);

                    double delta = double.parse(s2) / 111300; // meters to degrees conversion
                    LatLngBounds rectangleBounds = LatLngBounds(
                      southwest: LatLng(lat - delta, lng - delta),
                      northeast: LatLng(lat + delta, lng + delta),
                    );

                    print("southwest---------------------"+LatLng(lat - delta, lng - delta).toString());
                    print("northeast---------------------"+LatLng(lat + delta, lng + delta).toString());
                    rectangles.add(Rectangle(
                       LatLngBounds(
                    southwest: LatLng(lat - delta, lng - delta),
                      northeast: LatLng(lat + delta, lng + delta),
                    )
                    ));

                        print("Addedddd-------------");
                    setState(() {
                   //   _polygons.clear();
                      _polygons.add(
                        Polygon(
                          polygonId: PolygonId('rectangle${i}'),
                          points: [
                            rectangleBounds.southwest,
                            LatLng(rectangleBounds.northeast.latitude, rectangleBounds.southwest.longitude),
                            rectangleBounds.northeast,
                            LatLng(rectangleBounds.southwest.latitude, rectangleBounds.northeast.longitude),
                          ],
                          strokeWidth: 2,
                          strokeColor: Colors.red,
                          fillColor: Colors.red.withOpacity(0.2),
                        ),
                      );
                    });
                  }
                print("S1-------------"+s1.toString());
                print("S2-------------"+s2.toString());
              }
         else{
           print("else---");
            }



            /*  double lat = center.latitude;
            double lng = center.longitude;

            double delta = radius / 111300; // meters to degrees conversion
            LatLngBounds rectangleBounds = LatLngBounds(
              southwest: LatLng(lat - delta, lng - delta),
              northeast: LatLng(lat + delta, lng + delta),
            );

            setState(() {
              _polygons.clear();
              _polygons.add(
                Polygon(
                  polygonId: PolygonId('rectangle'),
                  points: [
                    rectangleBounds.southwest,
                    LatLng(rectangleBounds.northeast.latitude, rectangleBounds.southwest.longitude),
                    rectangleBounds.northeast,
                    LatLng(rectangleBounds.southwest.latitude, rectangleBounds.northeast.longitude),
                  ],
                  strokeWidth: 2,
                  strokeColor: Colors.red,
                  fillColor: Colors.red.withOpacity(0.2),
                ),
              );
            });*/


          //  print("rectangle is Drawn-----------------------");
          }
          print(" polygonPath ${i}---------"+vtslivegeo.elementAt(i).polygonPath);
        /*  [LatLng(18.492458156265428, 73.82225632667542), LatLng(18.491434626181604, 73.82283568382263),
            LatLng(18.490732237444792, 73.82140304893255), LatLng(18.491198059178544, 73.82071070373058),
            LatLng(18.49206864957621, 73.8208394497633),
            LatLng(18.492458156265428, 73.82225632667542)]*/
          if(vtslivegeo.elementAt(i).polygonPath!="")
          {
            if(vtslivegeo.elementAt(i).polygonPath.contains("LatLng"))
            {
              List<String> splitString=vtslivegeo.elementAt(i).polygonPath!.split("),");
              List<String> splitStringg=[];
              for(int i=0;i<splitString.length;i++)
                {
                  String s1=splitString[i].replaceAll("LatLng(", "").replaceAll("[", "").replaceAll(")]", "");
                  splitStringg!.add(s1);
                  print("splitString  ${i}"+s1.toString());
                }
              List<LatLng> listLatlonggg=[];
              for(int i=0;i<splitStringg.length;i++)
              {
                String finalStringg=splitStringg.elementAt(i);
                print("splitStringgggggggggg ${i}"+splitStringg.elementAt(i).toString());

                List<String> finalString=finalStringg.split(",");
                String s1=finalString[0];
                String s2=finalString[1];
                LatLng latlong=new LatLng(double.parse(s1), double.parse(s2));
               print("LATLONGGGGGG---"+latlong.toString());
                listLatlonggg.add(latlong);
              }
              coordinatesList.add(listLatlonggg);
              print("LATLONGGG LISTT LENGTH___"+listLatlonggg.length.toString());
              /*polylines.add(
                Polyline(
                  polylineId: PolylineId('polyline'),
                  points: listLatlonggg,
                  color: Colors.red,
                  width: 3,
                ),
              );*/

           /*     final polygon = Polygon(
                  polygonId: PolygonId('uniquePolygonId${i}'),
                  points: listLatlonggg,
                  strokeWidth: 2,
                  strokeColor: Colors.red,
                  fillColor: Colors.red.withOpacity(0.3),
                );

                setState(() {
                  _polygons.add(polygon);
                });*/

              _polygons = Set.from(
                  coordinatesList.map(
                        (coordinates) => Polygon(
                      polygonId: PolygonId(coordinates.toString()),
                      points: coordinates,
                      strokeWidth: 2,
                      strokeColor: Colors.red,
                      fillColor: Colors.red.withOpacity(0.3),
                    ),
                  ),
              );
              print("PolyLine Added--------");

            }
          }
        }



    }


    poiDraw(List<VtsLivePoi> vtslivepoi)
    {
      print("POI  data==="+vtslivepoi.length.toString());
      for(int i=0;i<vtslivepoi.length;i++)
      {
        print("----${i}---");
        print("circle Radius ${i}---------"+vtslivepoi.elementAt(i).tolerance.toString());
        print("circle centerlat ${i}---------"+vtslivepoi.elementAt(i).locationLatitude);

        print("circle centerlong ${i}---------"+vtslivepoi.elementAt(i).locationLongitude);

        if(vtslivepoi.elementAt(i).tolerance.toString() !="")
        {
          LatLng latLng=new LatLng(double.parse(vtslivepoi.elementAt(i).locationLatitude),
              double.parse(vtslivepoi.elementAt(i).locationLongitude));
          // _drawCircle( double.parse(vtslivegeo.elementAt(i).circleRadius),  latLng);
          setState(() {
            // _circle.clear();
            _circle.add(
              Circle(
                circleId: CircleId('circle${i}'),
                center: latLng,
                radius: double.parse(vtslivepoi.elementAt(i).tolerance.toString()),
                strokeWidth: 2,
                strokeColor: Colors.green,
                fillColor: Colors.greenAccent.withOpacity(0.2),
              ),
            );
            // _showInfoWindowAtCircleCenter();

          });
          print("POI Circle is Drawn###########################");
        }
      }
    }
  void _onMapTap(LatLng tappedPoint,String imei,String vehicleRegNo,String vehicleType) {
    // Check if the tapped point is inside any of the polygons
    for (Polygon polygon in _polygons) {

      if (isPointInsidePolygon(tappedPoint, polygon.points)) {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: "   Inside geofence.... !",
        );
   print("Tapped point is inside the polygon:" );

        String alertCode="GEO" ;
        String alertIndication="geofence" ;
        postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);
        // Do something when a tap is inside a polygon
        return;
      }
    }
    print('Tapped point is outside all polygons');
    // Do something when a tap is outside all polygons
  }
  bool isPointInsidePolygon(LatLng point, List<LatLng> polygonPoints) {
    var oddNodes = false;
    var j = polygonPoints.length - 1;
    for (var i = 0; i < polygonPoints.length; i++) {
      if (polygonPoints[i].latitude < point.latitude &&
          polygonPoints[j].latitude >= point.latitude ||
          polygonPoints[j].latitude < point.latitude &&
              polygonPoints[i].latitude >= point.latitude) {
        if (polygonPoints[i].longitude +
            (point.latitude - polygonPoints[i].latitude) /
                (polygonPoints[j].latitude - polygonPoints[i].latitude) *
                (polygonPoints[j].longitude - polygonPoints[i].longitude) <
            point.longitude) {
          oddNodes = !oddNodes;
        }
      }
      j = i;
    }

    return oddNodes;
  }
/*
  void _drawCircle(double radius, LatLng center) {
    print ("Circle is drawn---");
    setState(() {
     // _circle.clear();
      _circle.add(
        Circle(
          circleId: CircleId('circle'),
          center: center,
          radius: radius,
          strokeWidth: 2,
          strokeColor: Colors.red,
          fillColor: Colors.red.withOpacity(0.2),
        ),
      );
      // _showInfoWindowAtCircleCenter();

    });
  }
*/
  bool isPointInsideRectangles(LatLng point) {
    for (Rectangle rect in rectangles) {
      if (rect.bounds.contains(point)) {
        return true;
      }
    }
    return false;
  }

   isPointInsideCircle(LatLng point,String imei,String vehicleRegNo,String vehicleType) {
    print("CIRCLE_________________"+_circle.toString());
    print("CIRCLE_________________"+_circle.first.toString());


      for (Circle circle in _circle) {
      final double distance = calculateDistancee(circle.center, point);
      if (distance <= circle.radius!) {
        print('Tapped point is inside ${circle.fillColor.value.toString()}');
        // Perform actions as needed when point is inside the circle
        //break;
        if(circle.fillColor.value.toString()=="871646006") {


          Fluttertoast.showToast(
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 1,
            msg: "  Inside geofence.... !",
          );

          String alertCode="GEO" ;
          String alertIndication="geofence" ;

          postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

        }else if(circle.fillColor.value.toString()=="862580910")
        {
          Fluttertoast.showToast(
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 1,
            msg: " Inside POI.... !",
          );
          String alertCode="POI" ;
          String alertIndication="POI" ;

          postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

        }

     //   return true; //871646006 862580910

      }
    }
   // return false;

  }
  double calculateDistancee(LatLng point1, LatLng point2) {
    const int earthRadius = 6371000; // Earth's radius in meters
    double lat1 = point1.latitude;
    double lon1 = point1.longitude;
    double lat2 = point2.latitude;
    double lon2 = point2.longitude;

    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);

    double a =math.pow(math.sin(dLat / 2), 2) +
        math.pow(math.sin(dLon / 2), 2) * math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2));
    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }
  Set<Marker> getmarkers(
      double livelat, double livlong, double nextlivelat, nextlivelong) {
    //markers to place on map

    _marker.add(Marker(
      //add second marker
        markerId: MarkerId(showLocation.toString()),
        position: LatLng(livelat,
            livlong /*27.7099116, 85.3132343*/ /*18.6298, 73.7997*/), //position of marker
        infoWindow: InfoWindow(
          //popup info
          title: startLocationResponseime[0].driverName,
          snippet: startLocationResponseime[0].vehicleRegNo,
        ),
        icon: BitmapDescriptor.defaultMarker));
    _marker.add(Marker(
      //add second marker
      markerId: MarkerId(showLocation.toString()),
      position: LatLng(nextlivelat,
          nextlivelong /*27.7099116, 85.3132343*/ /*18.6298, 73.7997*/), //position of marker
      infoWindow: InfoWindow(
        //popup info
        title: startLocationResponseime[0].driverName,
        snippet: startLocationResponseime[0].vehicleRegNo,
      ),
      icon: BitmapDescriptor.defaultMarker, //Icon for Marker
    ));

    return _marker;
  }

  Set<Circle> getcircle(double centerlat, double centerlng) {
    _circle.add(Circle(
      circleId: CircleId("circle_1"),
      center: LatLng(centerlat, centerlng),
      radius: 1000, // radius in meters
      fillColor: Color.fromRGBO(255, 0, 0, 0.5),
      strokeColor: Colors.redAccent,
      strokeWidth: 2,
    ));
    return _circle;
  }
}
class Rectangle {
  LatLngBounds bounds;

  Rectangle(this.bounds);
}
