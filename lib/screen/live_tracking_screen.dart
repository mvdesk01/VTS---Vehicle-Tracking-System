import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:geocoding_platform_interface/src/models/placemark.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:loading_overlay/loading_overlay.dart';
import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snippet_coder_utils/FormHelper.dart';
import 'package:location/location.dart' as loc;
import 'package:geolocator/geolocator.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:geolocator_platform_interface/src/enums/location_accuracy.dart'
as lc;
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/live/live_tracking_filter_response.dart';
import 'package:flutter_vts/model/live/live_tracking_response.dart';
import 'package:flutter_vts/model/live/start_location_response.dart';
import 'package:flutter_vts/model/live/vehicle_status_with_count_response.dart';
import 'package:flutter_vts/model/pin_pull_info.dart';
import 'package:flutter_vts/screen/live_tracking/live_tracking_detail_screen.dart';
import 'package:flutter_vts/screen/live_tracking/live_tracking_filter_screen.dart';
import 'package:flutter_vts/screen/live_tracking/live_tracking_map_setting_screen.dart';
import 'package:flutter_vts/screen/vehicle_status_details_screen.dart';
import 'package:flutter_vts/service/map_pin_pull.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:flutter_vts/util/menu_drawer.dart';

import '../model/live/nextlocation_imei.dart';
import '../model/live/startlocation_imei.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';

import 'HttpClientManager.dart';

class NumberList {
  String number;
  int index;
  NumberList({required this.number, required this.index});
}

class LiveTrackingScreen extends StatefulWidget {
  bool? label;
  bool? cluster;
  LiveTrackingScreen({
    Key? key,
    this.label,
    this.cluster,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => LiveTrackingScreenState();
}

class LiveTrackingScreenState extends State<LiveTrackingScreen> {
  static const double cameraZoom = 16.0;
  static const double cameraTilt = 80;
  static const double cameraBearing = 30;
  static const LatLng sourceLocation = LatLng(18.6298, 73.7997);
  static const LatLng destLocation = LatLng(18.619970, 73.782850);
  GoogleMapController? mapController;
  final Completer<GoogleMapController> _controller = Completer();
  var maptype = MapType.normal;
  bool trafficlayer=false;
  final Set<Marker> _markers = <Marker>{};
  final List<Marker> _markerlist = [];
  final Set<Marker> _searchmarkerlist = {};

  List list = [];
  String selectedVehicle = "";
  String vehicledropdown = "";
  String selectedvehicleno = "";
  String? _currentAddress;
  Position? _currentPosition;
  loc.Location gps = loc.Location();
  List<LiveTrackingDetail>? liveTrackingDetails = [];
  List<LiveStatusCountList>? livetrackingstatus = [];

// for my drawn routes on the map
  final Set<Polyline> _polylines = <Polyline>{};
  List<LatLng> polylineCoordinates = [];
  PolylinePoints? polylinePoints;


  BitmapDescriptor? sourceIcon;
  BitmapDescriptor? markerbitmap;
  BitmapDescriptor? destinationIcon;
  BitmapDescriptor? LiveLocationStatusIcon;

  LocationData? currentLocation;
  LocationData? destinationLocation;
  Location? location;
  double pinPillPosition = -100;
  PinInformation currentlySelectedPin = PinInformation(
      pinPath: '',
      avatarPath: '',
      location: LatLng(18.607809, 73.747849),
      locationName: '',
      labelColor: Colors.grey);
  PinInformation? sourcePinInfo;
  PinInformation? destinationPinInfo;
  bool selectedRadio = false;
  String radioItemHolder = 'Total';
  String radioItemHolder1 = '';

  late bool _isLoading = false;
  late MainBloc _mainBloc;
  TextEditingController searchController = new TextEditingController();
  List<SearchLiveTrackingResponse> searchliveTrackingResponse = [];
  List<StartLocationResponse> startLocationResponse = [];
  List<StartLocationImei> startLocationResponseime = [];
  List<NextLocationImei> nextLocationResponseime = [];

  //late SharedPreferences sharedPreferences;
  late String userName = "";
  late String vendorName = "", branchName = "", userType = "";
  late int branchid = 1, vendorid = 1;
  late String token = "";
  List<VehicleStatusWithCountResponse> vehicleStatusWithCountResponse = [];
  late Timer timer;

  // Group Value for Radio Button.
  int id = 1;
  late int id1 = -1;

  LatLng showLocation =
  const LatLng(18.59671088, 73.7104284573); //location to show in map
  LatLng searchLiveTrackingLocation =
  const LatLng(27.7089427, 85.3086209); //location to show in map

  int radioidValue = 1;
  late var filterLiveTrackingresult;

  late bool searchFilter = false;
  late bool searchVehicle = false;

  late LiveTrackingFilterResponse liveTrackingFilterResponse;
  List<String> selectedvehicleSrNolist = [];
  late String araiNonarai = "";

  bool activeStatus=false;
  bool maptypeStatus=false;
  final storage = FlutterSecureStorage();

  Timer? _liveTrackingTimer; // global timer for continuous updates
  Timer? _liveUpdateTimer;

  // For animate marker method
  LatLng _lastPosition = const LatLng(0, 0);
  Marker? _vehicleMarker;
  Timer? _markerAnimationTimer;
  List<LatLng> _routePoints = []; // for polyline path
  String vehicleStatusCount = "";
  int count = 0;
  @override
  void initState() {
    super.initState();
    _mainBloc = BlocProvider.of(context);

    // setState(() {
    //   getmarkers(0);
    // });
    getdata();
    _getCurrentPosition();
    // setState(() {});
    googlemapImage();
    location = Location();
    polylinePoints = PolylinePoints();
    location!.onLocationChanged.listen((LocationData cLoc) {
      currentLocation = cLoc;
      updatePinOnMap();
    });
    // set custom marker pins
    setSourceAndDestinationIcons();
    // set the initial location
    // setInitialLocation();
    /*timer = Timer.periodic(Duration(seconds: 10), (Timer t) => )*/
    _getVehicleStatusWithCount();

    // getstartlocation("865006049169296");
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

  Future<Set<Marker>> getmarkers(int flag) async {
    Set<Marker> markers = {};

    // CASE 0: Default marker
    if (flag == 0) {
      markers.add(
        const Marker(
          markerId: MarkerId("default_marker"),
          position: LatLng(18.6298, 73.7997),
          icon: BitmapDescriptor.defaultMarker,
        ),
      );
    }

    // CASE 1: Live Tracking response (all vehicles)
    else if (flag == 1) {
      searchVehicle = false;

      for (LiveTrackingDetail location in liveTrackingDetails ?? []) {
        final lat = double.tryParse(location.latitude ?? "0") ?? 0;
        final lng = double.tryParse(location.longitude ?? "0") ?? 0;
        if (lat == 0 && lng == 0) continue;

        final markerId = MarkerId(LatLng(lat, lng).toString());
        final markerIcon = await _getMarkerIconForStatus(
          radioItemHolder1 ?? "",
          location.vehicleStatus ?? "",
          location.vehicleType ?? "",
        );

        final newPos = LatLng(lat, lng);

        markers.add(
          Marker(
            markerId: markerId,
            position: newPos,
            icon: markerIcon,
            infoWindow: InfoWindow(
              title: location.vehicleRegNo ?? "",
              snippet: location.driverName ?? "",
              onTap: () => _openVehicleDetails(location.transactionId),
            ),
          ),
        );

        // Focus camera on last vehicle
        mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: newPos, zoom: 17),
          ),
        );

        // If running → animate continuously
    /*    if (location.vehicleStatus == "Running") {
          // _startLiveUpdate(data.transactionId, pos, markerId);
          _startLiveUpdate(
            imei: location.imei!,
            transactionId: location.transactionId,
            prevTime: location.previousTime!,
            prevDate: DateFormat("yyyy-MM-dd").format(location.date! as DateTime),
            prevImei: location.imei!,
          );
        }*/
        if (location.vehicleStatus == "Running") {
          // Convert prevDate (dd/MM/yyyy) → yyyy-MM-dd
          String formattedDate = "";
          try {
            final parsedDate = DateFormat("dd/MM/yyyy").parse(location.date!);
            formattedDate = DateFormat("yyyy-MM-dd").format(parsedDate);
          } catch (e) {
            formattedDate = location.date!; // fallback if parse fails
          }

          _startLiveUpdate(
            imei: location.imei!,
            transactionId: location.transactionId,
            prevTime: location.previousTime!,
            prevDate: formattedDate,
            prevImei: location.imei!,
          );
        } /*else if(location.vehicleStatus != "Running"){
          stopLiveUpdate();
        }*/

      }
    }

    // CASE 2: Filtered vehicles
    else if (flag == 2) {
      for (var data in liveTrackingFilterResponse.data ?? []) {
        final lat = double.parse(data.latitude ?? "0");
        final lng = double.parse(data.longitude ?? "0");
        final markerIcon = await _getStatusIcon(data.vehicleStatus ?? "");
        final pos = LatLng(lat, lng);

        markers.add(
          Marker(
            markerId: MarkerId(data.transactionId ?? "${lat}_${lng}"),
            position: pos,
            icon: markerIcon,
            infoWindow: InfoWindow(
              title: data.driverName ?? "",
              snippet: data.vehicleRegNo ?? "",
              onTap: () => _openVehicleDetails(data.transactionId),
            ),
          ),
        );

        mapController?.animateCamera(
          CameraUpdate.newCameraPosition(CameraPosition(target: pos, zoom: 17)),
        );

        // if (data.vehicleStatus == "Running") {
        //   _startLiveUpdate(data.transactionId, pos, MarkerId(data.transactionId ?? ""));
        // }
      }
    }

    // CASE 3: Search result → single vehicle
    else if (flag == 3) {
      for (var data in searchliveTrackingResponse) {
        final lat = double.parse(data.latitude ?? "0");
        final lng = double.parse(data.longitude ?? "0");
        final pos = LatLng(lat, lng);

        final markerIcon = await _getStatusIcon(data.vehicleStatus ?? "");

        final markerId = MarkerId(data.transactionId.toString() ?? "${lat}_${lng}");

        markers.add(
          Marker(
            markerId: markerId,
            position: pos,
            icon: markerIcon,
            infoWindow: InfoWindow(
              title: data.driverName ?? "",
              snippet: data.vehicleRegNo ?? "",
              onTap: () => _openVehicleDetails(data.transactionId),
            ),
          ),
        );

        // Auto zoom into searched vehicle
        mapController?.animateCamera(
          CameraUpdate.newCameraPosition(CameraPosition(target: pos, zoom: 17)),
        );

        // If running → enable continuous tracking
    /*    if (data.vehicleStatus == "Running") {
          // _startLiveUpdate(data.transactionId, pos, markerId);
          _startLiveUpdate(
            imei: data.imei!,
            transactionId: data.transactionId,
            prevTime: data.previousTime!,
            prevDate: DateFormat("yyyy-MM-dd").format(data.date! as DateTime),
            prevImei: data.imei!,
          );
        }*/
        if (data.vehicleStatus == "Running") {
          // Convert prevDate (dd/MM/yyyy) → yyyy-MM-dd
          String formattedDate = "";
          try {
            final parsedDate = DateFormat("dd/MM/yyyy").parse(data.date!);
            formattedDate = DateFormat("yyyy-MM-dd").format(parsedDate);
          } catch (e) {
            formattedDate = data.date!; // fallback if parse fails
          }

          _startLiveUpdate(
            imei: data.imei!,
            transactionId: data.transactionId,
            prevTime: data.previousTime!,
            prevDate: formattedDate,
            prevImei: data.imei!,
          );
        }

      }
    }

    // CASE 4: Start Location Response
    else {
      for (var data in startLocationResponse) {
        final lat = double.parse(data.latitude ?? "0");
        final lng = double.parse(data.longitude ?? "0");
        final pos = LatLng(lat, lng);

        final markerIcon = await _getStatusIcon(data.vehicleStatus ?? "");

        _searchmarkerlist.add(
          Marker(
            markerId: MarkerId("${lat}_${lng}"),
            position: pos,
            icon: markerIcon,
            infoWindow: InfoWindow(
              title: data.driverName ?? "",
              snippet: data.vehicleRegNo ?? "",
              onTap: () => _openVehicleDetails(data.transactionId),
            ),
          ),
        );
      }
      return _searchmarkerlist;
    }

    // Update state
    setState(() {
      _markerlist
        ..clear()
        ..addAll(markers);
    });

    return markers;
  }


  Future<BitmapDescriptor> _getMarkerIconForStatus(
      String filter,
      String vehicleStatus,
      String vehicleType,
      ) async
  {
    String assetPath;

    switch (filter) {
      case "STOP":
        assetPath = (vehicleType == "4")
            ? "assets/stopped_truck.png"
            : "assets/stop_car.png";
        break;
      case "IDLE":
        assetPath = (vehicleType == "4")
            ? "assets/idle_truck.png"
            : "assets/idle_car.png";
        break;
      case "RUNNING":
        assetPath = (vehicleType == "4")
            ? "assets/running_truck.png"
            : "assets/running_car.png";
        break;
      case "INACTIVE":
        assetPath = (vehicleType == "4")
            ? "assets/inactive_truck.png"
            : "assets/inactive_car.png";
        break;
      case "OVERSPEED":
        assetPath = "assets/overspeed_truck.png";
        break;
      default: // TOTAL or fallback
        assetPath = (vehicleStatus == "Stop")
            ? "assets/stop_car.png"
            : (vehicleStatus == "Running")
            ? "assets/running_car.png"
            : (vehicleStatus == "Idle")
            ? "assets/idle_car.png"
            : (vehicleStatus == "Overspeed")
            ? "assets/overspeed_truck.png"
            : "assets/inactive_car.png";
    }

    Uint8List markerIcon = await _getBytesFromAsset(assetPath, 85);
    return BitmapDescriptor.fromBytes(markerIcon);
  }

  Future<BitmapDescriptor> _getStatusIcon(String vehicleStatus) async {
    String assetPath;
    switch (vehicleStatus) {
      case "Stop":
        assetPath = "assets/stop_car.png";
        break;
      case "Running":
        assetPath = "assets/running_car.png";
        break;
      case "Idle":
        assetPath = "assets/idle_car.png";
        break;
      case "Overspeed":
        assetPath = "assets/overspeed_truck.png";
        break;
      default:
        assetPath = "assets/inactive_car.png";
    }
    Uint8List markerIcon = await _getBytesFromAsset(assetPath, 85);
    return BitmapDescriptor.fromBytes(markerIcon);
  }

  void _openVehicleDetails(int? transactionId) {
    if (transactionId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => MainBloc(webService: WebService()),
          child: LiveTrackingDetailsScreen(
            transactionId: transactionId,
            araiNonarai: "arai",
          ),
        ),
      ),
    );
  }

  void _startLiveUpdate({
    required String imei,
    required int transactionId,
    required String prevTime,
    required String prevDate,
    required String prevImei,
  })
  {
    stopLiveUpdate();

    _liveUpdateTimer = Timer.periodic(const Duration(seconds: 3), (Timer t) {
      _mainBloc.add(
        NextLocationIMEIEvents(
          vendorId: vendorid,
          branchId: branchid,
          token: token,
          araiNonarai: 'arai',
          currentimeiNUmber: imei,
          prevTransactionId: transactionId,
          prevDate: prevDate,
          prevTime: prevTime,
          prevIMEINo: prevImei,
        ),
      );
    });
  }

  void stopLiveUpdate() {
    if (_liveUpdateTimer != null) {
      _liveUpdateTimer!.cancel();
      _liveUpdateTimer = null;
    }
  }

  _getVehicleStatusWithCount() {
    _mainBloc.add(VehicleStatusWithCountEvents(
        token: token,
        vendorId: vendorid,
        branchId: branchid,
        araiNonarai: "arai"));
    timer = Timer.periodic(Duration(seconds: 13), (Timer t) {
    //print("_getVehicleStatusWithCount  Called---");
    _mainBloc.add(VehicleStatusWithCountEvents(
        token: token,
        vendorId: vendorid,
        branchId: branchid,
        araiNonarai: "arai"));
     });
  }

  getdata() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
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

    if (token != "") {
      _getVehicleStatusWithCount();
    }
  }
//! LIve Tracking data is here--------------------------->
  getlivetrackingdetail(String status) {
    _mainBloc.add(LiveTrackingEvents(
        token: token,
        vendorId: vendorid,
        branchId: branchid,
        TrackingStatus: status ?? "TOTAL",
        araiNonarai: "arai"));
  }

  void setSourceAndDestinationIcons() async {
    BitmapDescriptor.fromAssetImage(
        const ImageConfiguration(devicePixelRatio: 2.0),
        'assets/driving_pin.png')
        .then((onValue) {
      sourceIcon = onValue;
    });
    BitmapDescriptor.fromAssetImage(
        const ImageConfiguration(devicePixelRatio: 2.0),
        'assets/destination_map_marker.png')
        .then((onValue) {
      destinationIcon = onValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    CameraPosition initialCameraPosition = const CameraPosition(
        zoom: cameraZoom,
        tilt: cameraTilt,
        bearing: cameraBearing,
        target: sourceLocation);
    if (currentLocation != null) {
      initialCameraPosition = CameraPosition(
          target:
          LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
          zoom: cameraZoom,
          tilt: cameraTilt,
          bearing: cameraBearing);
    }
    return Scaffold(
        drawer: MenuDrawer(),
        appBar: AppBar(
          title: searchVehicle
              ? Container(
            width: double.infinity,
            height: 40,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5)),
            child: Center(
              child: FormHelper.dropDownWidget(
                context,
                // "Select product",
                selectedVehicle == '' ? "Select" : selectedVehicle,
                this.vehicledropdown,
                this.list,
                    (onChangeVal) {
                  setState(() {
                    this.vehicledropdown = onChangeVal;
                    // vehicleid=int.parse(onChangeVal);
                    //print("Selected Product : $onChangeVal");
                    for (int i = 0; i < list.length; i++) {
                      if (onChangeVal == list[i]['vsrNo'].toString()) {
                        //print(
                        // "Vehicle list was //printed here-------------->" +
                        //  list[i]['vehicleRegNo']);
                        selectedvehicleno = list[i]['vehicleRegNo'];
                        _mainBloc.add(SearchLiveTrackingEvents(
                            token: token,
                            vendorId: vendorid,
                            branchId: branchid,
                            araiNonarai: "arai",
                            trackingStatus: "TOTAL" /*radioItemHolder1*/,
                            searchText: list[i]['vehicleRegNo']));

                        if (selectedvehicleno != "") {
                          // getVehicleStatus();
                        }
                        // ✅ stop live update if running
                        stopLiveUpdate();

                        // ✅ clear radio status + marker list
                        radioItemHolder1 = "";
                        id1 = -1;
                        _markerlist.clear();
                        _vehicleMarker = null;
                        _routePoints.clear();
                      }
                    }
                  });
                },
                    (onValidateval) {
                  if (onValidateval == null) {
                    return "Please select country";
                  }
                  return null;
                },
                borderColor: MyColors.whiteColorCode,
                borderFocusColor: MyColors.whiteColorCode,
                borderRadius: 10,
                optionValue: "vsrNo",
                optionLabel: "vehicleRegNo",
                // paddingLeft:20
              ),
            ),
          )
              : Text("LIVE TRACKING"),
          actions: [
            searchVehicle
                ? Container()
                : GestureDetector(
              onTap: () {
                setState(() {
                  searchVehicle = true;
                });
              },
              child: Container(
                margin: EdgeInsets.only(right: 10),
                child: Image.asset(
                  "assets/search.png",
                  height: 40,
                  width: 40,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                _filterResult();
                _markers.clear();
              },
              child: Container(
                margin: EdgeInsets.only(right: 10),
                child: Image.asset(
                  "assets/filter.png",
                  height: 40,
                  width: 40,
                ),
              ),
            ),
          ],
        ),
        /*body: _livevehicletracking(
            initialCameraPosition)*/
      body: Stack(
        children: [
          // your existing tracking widget
          _livevehicletracking(initialCameraPosition),

          // Loading vehicle data progress bar
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircularProgressIndicator(
                      strokeWidth: 4,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Fetching vehicle data...",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

        ],
      ),

    );
  }

  Future<String> getvehiclelist() async {
    // setState(() {
    //   _isLoading = true;
    // });
    String url = Constant.vehicleFillSrnoUrl + "" + vendorid.toString() + "/" + branchid.toString();
    final HttpClient customClient = HttpClientManager().client;

    final request = await customClient.getUrl(Uri.parse(url));
    request.headers.set('Application-Content','application/json');
    request.headers.set('Authorization', "Bearer ${token}");

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    // final response = await http.get(
    //   Uri.parse(url),
    //   headers: <String, String>{
    //     // 'Content-Type': 'application/json; charset=UTF-8',
    //     'Authorization': "Bearer ${token}",
    //   },
    // );
    //print(response.body);
    //  var resBody = json.decode(response.body);
    // Convert JSON String into Dart Map
    final resBody = jsonDecode(responseBody);
    setState(() {
      vehicledropdown = resBody['data'][0]['vehicleRegNo'];
      list = resBody['data'];
      _isLoading = false;
    });
    /* for(int i=0;i<vehicleSrNolist.length;i++){
      list.add(vehicleSrNolist[i].vehicleRegNo!);
    }*/
    //print("list legth 1 ${list.length}");
    //print("list legth ${resBody['data'][0]['vehicleRegNo']}");

    return "Success";
  }

  String handleVehicleStatusCount(int i){
    String displayCount = "";

    if (vehicleStatusWithCountResponse[i].statusId.toString() == "4" && vehicleStatusWithCountResponse[i].count != 0) {

      count++;
      if (count == 4) {
        displayCount = vehicleStatusWithCountResponse[i].count.toString();
        count = 0;
      }
    } else {
      displayCount = vehicleStatusWithCountResponse[i].count.toString();
    }
    return displayCount;
  }

  _livevehicletracking(CameraPosition initialCameraPosition) {
    return BlocListener<MainBloc, MainState>(
      listener: (context, state) async {
        if (state is LiveTrackingLoadingState) {
          setState(() {
            _isLoading = true;   // ✅ show loader
          });
          //print(
          //   "Map is Enter in the loading state-----------------------------------2");
        } else if (state is LiveTrackingLoadedState) {
          setState(() {
            _isLoading = false;
            _markerlist.clear();
            liveTrackingDetails!.clear();
          });
          if (state.liveTrackingResponse.liveTrackingDetails != null) {
            // setState(() {
            //   // _markerlist.clear();
            // });
            //print("VTSProject live data is ------------------------------");

            liveTrackingDetails!.addAll(state.liveTrackingResponse.liveTrackingDetails!);
            //print("liveTrackingDetails length----------"+liveTrackingDetails!.length.toString());

            // for (int i = 0; i < liveTrackingDetails!.length; i++) {
            //   //print("${i}----"+"lat"+liveTrackingDetails!.elementAt(i).latitude.toString()+"   Long  "+liveTrackingDetails!.elementAt(i).longitude.toString());
            // }
            setState(() {});
            getmarkers(1);
          } else {
            if (state.liveTrackingResponse.message != null) {
              setState(() {
                _markerlist.clear();
              });
              getmarkers(0);

              //print(
              //    "VTSProject  1------------${state.liveTrackingResponse.message!}------------------");

              Fluttertoast.showToast(
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
                msg: state.liveTrackingResponse.message!.toString(),
              );
            } else {
              getmarkers(0);

              Fluttertoast.showToast(
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
                msg: "Record not found for given input ...!",
              );
              //print("VTSProject 2-----------------------------");
            }
          }
        } else if (state is LiveTrackingErrorState) {
          setState(() {
            _isLoading = false;
          });
          //! Vehicle status count loading state------(idle,stop,.....)
        } else if (state is VehicleStatusWithCountLoadingState) {
          //print("V is enter------------");
          setState(() {
            _isLoading = false;
          });
        } else if (state is VehicleStatusWithCountLoadedState) {
          setState(() {
            _isLoading = false;
          });
          if (state.vehicleStatusWithCountResponse.length != 0) {
            setState(() {
              id1 = int.parse(state.vehicleStatusWithCountResponse[0].statusId!);
              radioItemHolder1 = state.vehicleStatusWithCountResponse[0].status!;
            });
            //print("RadioItemholder--------------------->" +
            //       radioItemHolder1.toString() +
            //     "------------>id1" +
            //    id1.toString());
          }
          vehicleStatusWithCountResponse = state.vehicleStatusWithCountResponse;
          getvehiclelist();
        } else if (state is VehicleStatusWithCountErrorState) {
          setState(() {
            _isLoading = false;
          });
          //! Search live vehicle state---------------------->
        } else if (state is SearchLiveTrackingLoadingState) {
          setState(() {
            _isLoading = true;
          });
        } else if (state is SearchLiveTrackingLoadedState) {
          //print("Enter in the search loaded state--------->");

          setState(() {
            _isLoading = false;
            searchliveTrackingResponse = state.searchliveTrackingResponse;
            _searchmarkerlist.clear();
            // searchLiveTrackingLocation=LatLng(double.parse(state.searchliveTrackingResponse[0].latitude!), double.parse(state.searchliveTrackingResponse[0].longitude!));

            // _markerlist.clear();
          });

          getmarkers(3);
          // //print("Your Start location is there---------->" +
          //     state.searchliveTrackingResponse[0].latitude.toString());
        } else if (state is SearchLiveTrackingErrorState) {
          setState(() {
            _isLoading = false;
            _markerlist.clear();
          });

          Fluttertoast.showToast(
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 1,
            msg: "Record not found for given input ...!",
          );
        } else if (state is StartLocationLoadingState) {
          setState(() {
            _isLoading = true;
          });
        } else if (state is StartLocationLoadedState) {
          setState(() {
            _isLoading = false;
            _searchmarkerlist.clear();
            startLocationResponse = state.startLocationResponse;
            // showStartLocation=LatLng(double.parse(state.startLocationResponse[0].latitude!),double.parse(state.startLocationResponse[0].longitude!)/*27.7089427, 85.3086209*/);
          });
          // BitmapDescriptor.fromAssetImage(
          //     const ImageConfiguration(devicePixelRatio: 2.0,size: Size(20,20)),
          //     'assets/stopped_truck.png')
          //     .then((onValue) {
          //       setState(() {
          //         LiveLocationStatusIcon = onValue;
          //       });
          // });
          // getmarkers(4);

          // getStartLocationMakers(state.startLocationResponse[0].latitude!,state.startLocationResponse[0].longitude!);

          if (state.startLocationResponse[0].vehicleStatus == "Running") {
            //  getNextlocation(state.startLocationResponse[0].imei!,);
          }
        } else if (state is StartLocationErrorState) {
          setState(() {
            _isLoading = false;
          });
        } else if (state is NextLocationLoadingState) {
          setState(() {
            _isLoading = true;
          });
        } else if (state is NextLocationLoadedState) {
          setState(() {
            _isLoading = false;
          });
        } else if (state is NextLocationErrorState) {
          setState(() {
            _isLoading = false;
          });
        } else if (state is StartLocationIMEILoadingState) {
          setState(() {
            _isLoading = true;
          });
          //! Start locatiom IMEI Number loaded state--------------------------------->
        } else if (state is StartLocationIMEILoadedState) {
          // //print("Your Start location is there---------->");
          // setState(() {
          //   _isLoading = false;
          //   _searchmarkerlist.clear();
          //   startLocationResponseime = state.startLocationResponse;
          //   // showStartLocation=LatLng(double.parse(state.startLocationResponse[0].latitude!),double.parse(state.startLocationResponse[0].longitude!)/*27.7089427, 85.3086209*/);
          // });
          // // BitmapDescriptor.fromAssetImage(
          // //     const ImageConfiguration(devicePixelRatio: 2.0,size: Size(20,20)),
          // //     'assets/stopped_truck.png')
          // //     .then((onValue) {
          // //       setState(() {
          // //         LiveLocationStatusIcon = onValue;
          // //       });
          // // });
          // getmarkers(4);
          //
          // // getStartLocationMakers(state.startLocationResponse[0].latitude!,state.startLocationResponse[0].longitude!);
          //
          // if (state.startLocationResponse[0].vehicleStatus == "Running") {
          //   getNextlocation(
          //       state.startLocationResponse[0].imei,
          //       state.startLocationResponse[0].transactionId,
          //       state.startLocationResponse[0].date,
          //       state.startLocationResponse[0].previousTime,
          //       state.startLocationResponse[0].imei);
          // }

          setState(() {
            _isLoading = false;
            _markerlist.clear();
          });

          if (state.startLocationResponse.isNotEmpty) {
            final loc = state.startLocationResponse.first;
            final lat = double.tryParse(loc.latitude ?? "0") ?? 0.0;
            final lng = double.tryParse(loc.longitude ?? "0") ?? 0.0;

            if (lat != 0.0 && lng != 0.0) {
              final updatedMarker = Marker(
                markerId: MarkerId(loc.imei ?? "live"),
                position: LatLng(lat, lng),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor
                    .hueGreen),
                infoWindow: InfoWindow(
                  title: loc.vehicleRegNo ?? "Running Vehicle",
                  snippet: loc.driverName ?? "",
                ),
              );

              setState(() {
                _markerlist
                  ..clear()
                  ..add(updatedMarker);
              });

              // animate camera smoothly to new point
              mapController?.animateCamera(
                CameraUpdate.newLatLng(LatLng(lat, lng)),
              );
            }
          }


          /*    if (state.startLocationResponse[0].vehicleStatus == "Running") {
                final v = state.startLocationResponse[0];
                _startLiveUpdate(
                  imei: v.imei,
                  transactionId: v.transactionId,
                  prevTime: v.previousTime,
                  prevDate: DateFormat("yyyy-MM-dd").format(v.date as DateTime),
                  prevImei: v.imei,
                );
              }*/
          if (state.startLocationResponse[0].vehicleStatus == "Running") {
            // Convert prevDate (dd/MM/yyyy) → yyyy-MM-dd
            String formattedDate = "";
            try {
              final parsedDate = DateFormat("dd/MM/yyyy").parse(
                  state.startLocationResponse[0].date!);
              formattedDate = DateFormat("yyyy-MM-dd").format(parsedDate);
            } catch (e) {
              formattedDate =
              state.startLocationResponse[0].date!; // fallback if parse fails
            }

            _startLiveUpdate(
              imei: state.startLocationResponse[0].imei!,
              transactionId: state.startLocationResponse[0].transactionId,
              prevTime: state.startLocationResponse[0].previousTime!,
              prevDate: formattedDate,
              prevImei: state.startLocationResponse[0].imei!,
            );
          }

      } else if (state is StartLocationIMEIErrorState) {
          setState(() {
            _isLoading = false;
          });
          //! NextLocation IMEI Loading state---------------------->
        } else if (state is NextLocationIMEILoadingState) {
          // setState(() {
          //   _isLoading = true;
          // });
        } else if (state is NextLocationIMEILoadedState) {
          setState(() {
            _isLoading = false;
            // don’t clear _markerlist here → animation will update marker instead
          });

          if (state.startLocationResponse.isNotEmpty) {
            final loc = state.startLocationResponse.first;
            final lat = double.tryParse(loc.latitude ?? "0") ?? 0.0;
            final lng = double.tryParse(loc.longitude ?? "0") ?? 0.0;

            if (lat != 0.0 && lng != 0.0) {
              final newPos = LatLng(lat, lng);

              // ✅ choose proper icon
              final markerIcon = await _getMarkerIconForStatus(
                radioItemHolder1 ?? "",
                loc.vehicleStatus ?? "",
                loc.vehicleType ?? "",
              );

              // if first time → create marker
              if (_vehicleMarker == null) {
                /// old working marker code
                // final marker = Marker(
                //   markerId: MarkerId(loc.imei ?? "live"),
                //   position: newPos,
                //   icon: markerIcon,
                //   infoWindow: InfoWindow(
                //     title: loc.vehicleRegNo ?? "Running Vehicle",
                //     snippet: loc.driverName ?? "",
                //     onTap: () => _openVehicleDetails(loc.transactionId),
                //   ),
                // );

                final marker = Marker(
                  markerId: MarkerId(loc.imei ?? "live"),
                  position: newPos,
                  icon: markerIcon,
                  rotation: 0, // ✅ initial rotation
                  anchor: const Offset(0.5, 0.5), // center pivot so it rotates naturally
                  infoWindow: InfoWindow(
                    title: loc.vehicleRegNo ?? "Running Vehicle",
                    snippet: loc.driverName ?? "",
                    onTap: () => _openVehicleDetails(loc.transactionId),
                  ),
                );

                setState(() {
                  _markerlist
                    ..clear()
                    ..add(marker);
                  _vehicleMarker = marker;
                  _lastPosition = newPos;
                  _routePoints = [newPos]; // start route
                });

                // move camera to first position
                mapController?.animateCamera(CameraUpdate.newLatLngZoom(newPos, 17),);
              } else {
                // subsequent updates → smooth animate marker
                _animateMarker(loc.imei ?? "live", newPos);
              }
            }
          }

          // continue live update logic (date formatting)
          if (state.startLocationResponse[0].vehicleStatus == "Running" /*&& radioItemHolder1 == "RUNNING"*/) {
            String formattedDate = "";
            try {
              final parsedDate = DateFormat("dd/MM/yyyy")
                  .parse(state.startLocationResponse[0].date!);
              formattedDate = DateFormat("yyyy-MM-dd").format(parsedDate);
            } catch (e) {
              formattedDate = state.startLocationResponse[0].date!; // fallback
            }

            _startLiveUpdate(
              imei: state.startLocationResponse[0].imei!,
              transactionId: state.startLocationResponse[0].transactionId,
              prevTime: state.startLocationResponse[0].previousTime!,
              prevDate: formattedDate,
              prevImei: state.startLocationResponse[0].imei!,
            );
          }
        }
        else if (state is NextLocationIMEIErrorState) {
          setState(() {
            _isLoading = false;
          });
        }
      },
      //! Radio button is present----------------------------
      child: Column(
        children: [
          vehicleStatusWithCountResponse.length == 0
              ? Container()
              : Expanded(
            flex: 2,
            child: ListView.builder(
                shrinkWrap: true,
                itemCount: vehicleStatusWithCountResponse.length,
                scrollDirection: Axis.horizontal,
                physics: ClampingScrollPhysics(),
                itemBuilder: (context, i) {
                  // return Center(child: VideoCard());

                  return Padding(
                    padding: const EdgeInsets.only(left: 10.0),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 35,
                          child: Radio(
                            // activeColor: Colors.green,
                            value: id1,
                            groupValue: int.parse(vehicleStatusWithCountResponse[i].statusId!),
                            onChanged: (value) {
                              setState(() {
                                radioItemHolder1 = vehicleStatusWithCountResponse[i].status!;
                                id1 = int.parse(vehicleStatusWithCountResponse[i].statusId!);
                                if (radioItemHolder1 != "RUNNING"){
                                  print("radioItemHolder1 status is not running call stopLiveUpdate ");
                                  stopLiveUpdate();
                                }
                                //print(radioItemHolder1);
                                _searchmarkerlist.clear();
                                // ✅ clear radio status + marker list
                                radioItemHolder1 = "";
                                id1 = -1;
                                _markerlist.clear();
                                _vehicleMarker = null;
                                _routePoints.clear();

                                getlivetrackingdetail(radioItemHolder1.toString());
                              });
                            },
                          ),
                        ),
                        Expanded(
                            child: Text( handleVehicleStatusCount(i),
                                style: const TextStyle(fontWeight: FontWeight.bold))),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                                vehicleStatusWithCountResponse[i].status!,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: vehicleStatusWithCountResponse[i]
                                        .status ==
                                        "RUNNING"
                                        ? const ui.Color.fromARGB(
                                        255, 74, 172, 79)
                                        : vehicleStatusWithCountResponse[i]
                                        .status ==
                                        "IDLE"
                                        ? const ui.Color.fromARGB(
                                        255, 233, 215, 60)
                                        : vehicleStatusWithCountResponse[i]
                                        .status ==
                                        "INACTIVE"
                                        ? Colors.blue
                                        : vehicleStatusWithCountResponse[i]
                                        .status ==
                                        "STOP"
                                        ? Colors.red
                                        : vehicleStatusWithCountResponse[i]
                                        .status ==
                                        "OVERSPEED"
                                        ? Colors.orange
                                        : Colors.grey)),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
          ),


          Expanded(
              flex: 11,
              child: Container(
                child: GoogleMap(
                  markers: Set<Marker>.of(_markerlist),
                  polylines: {
                    Polyline(
                      polylineId: PolylineId("route"),
                      color: Colors.blue,
                      width: 4,
                      points: _routePoints,
                    ),
                  },
                  onMapCreated: (controller) async {
                    setState(() {
                      mapController = controller;
                    });
                  },
                  zoomControlsEnabled: true,
                  // initialCameraPosition: initialCameraPosition,
                  myLocationEnabled: true,
                  mapType:maptypeStatus?MapType.satellite:MapType.normal ,
                  //maptype,
                  //   MapType.normal,

                  initialCameraPosition: CameraPosition(
                    //innital position in map
                    target: showLocation, //initial position
                    zoom: 8.0, //initial zoom level
                  ),
                  trafficEnabled: activeStatus?true:false,
                ),
              )
          ),
          Row(children: [
              Text("Traffic Layer",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,color: Colors.black87),
                  textAlign:TextAlign.start
              ),
              //),),
              Padding(
                padding: const EdgeInsets.only(top: 5.0,right: 15),
                child:
                Checkbox(
                    value: activeStatus,
                    activeColor: Colors.red,
                    checkColor: Colors.white,
                    onChanged: (checkvalue)  {
                      setState(()  {
                        activeStatus = checkvalue!;
                        //print("checkvalue---" +activeStatus.toString());

                      });
                    }),
              ),

              /* Expanded(
                child:*/
              Padding(
                padding: const EdgeInsets.only(top: 4.0,),
                //const EdgeInsets.only(left:10,bottom: 5.0,top: 12.0),

                child:
                Text("Map Type",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,color: Colors.black87),
                    textAlign:TextAlign.start
                ),
              ),
              //  ),
              Padding(
                padding: const EdgeInsets.only(top: 5.0),
                child:Checkbox(
                    value: maptypeStatus,
                    activeColor: Colors.red,
                    checkColor: Colors.white,
                    onChanged: (checkvalue)  {
                      setState(()  {
                        maptypeStatus = checkvalue!;
                        //print("checkvalue---" +maptypeStatus.toString());
                      });
                    }),
              ),
            ],
          )
        ],
      ),
    );
  }

  void _animateMarker(String markerId, LatLng newPos) async {
    if (_lastPosition == null) {
      _lastPosition = newPos;
      return;
    }

    final oldPos = _lastPosition!;
    final steps = 60; // more steps = smoother & slower
    final stepLat = (newPos.latitude - oldPos.latitude) / steps;
    final stepLng = (newPos.longitude - oldPos.longitude) / steps;

    for (int i = 1; i <= steps; i++) {
      final lat = oldPos.latitude + stepLat * i;
      final lng = oldPos.longitude + stepLng * i;
      final intermediate = LatLng(lat, lng);

      setState(() {
        _vehicleMarker = _vehicleMarker?.copyWith(
          positionParam: intermediate,
        );
        _markerlist
          ..clear()
          ..add(_vehicleMarker!);

        // keep path polyline smooth
        _routePoints.add(intermediate);
      });

      // ✅ slower movement → feels like following road
      await Future.delayed(const Duration(milliseconds: 50));
    }

    _lastPosition = newPos;

    // keep camera following vehicle smoothly
    mapController?.animateCamera(
      CameraUpdate.newLatLng(newPos),
    );
  }

  googlemapImage() async {
    markerbitmap = await BitmapDescriptor.fromAssetImage(
      ImageConfiguration(),
      "assets/driving_pin.png",
    );
  }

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

  getNextlocation(String imei, int transcationID, String prevTime,
      String prevDate, String prevImei)
  {
    timer = Timer.periodic(Duration(seconds: 1), (Timer t) {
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
    });
  }

  Future<BitmapDescriptor> _locationIcon() async {
    return await BitmapDescriptor.fromAssetImage(
        const ImageConfiguration(devicePixelRatio: 2.0, size: Size(20, 20)),
        startLocationResponse[0].vehicleStatus == 'Stop'
            ? 'assets/stopped_truck.png'
            : 'assets/idle_truck.png');
  }

  Future<void> _getCurrentPosition() async {
    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) return;
    // await Geolocator.getCurrentPosition(
    //     desiredAccuracy: lc.LocationAccuracy.high)
    //     .then((Position position) {
    //   setState(() => _currentPosition = position);
    //   //print("Current location----------->" +
    //   // _currentPosition!.latitude.toString());
    //   _markerlist.clear();
    //   setState(() {});
    //   _markerlist.add(Marker(
    //       position:
    //       LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
    //       markerId: MarkerId(
    //           LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
    //               .toString())));
    //   mapController?.animateCamera(CameraUpdate.newCameraPosition(
    //       CameraPosition(
    //           target: LatLng(
    //               _currentPosition!.latitude, _currentPosition!.longitude),
    //           zoom: 17)));
    // }).catchError((e) {
    //   debugPrint(e);
    // });
  }
  //! handle the google permission----------------
  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      gps.requestService();
      setState(() {});
      openAppSettings();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Location services are disabled. Please enable the services')));
      return false;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permissions are denied')));
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Location permissions are permanently denied, we cannot request permissions.')));
      return false;
    }

    return true;
  }

  void setInitialLocation() async {
    // set the initial location by pulling the user's
    // current location from the location's getLocation()
    currentLocation = await location!.getLocation();

    // hard-coded destination for this example
    destinationLocation = LocationData.fromMap({
      "latitude": destLocation.latitude,
      "longitude": destLocation.longitude
    });
  }

  void showPinsOnMap() {
    // get a LatLng for the source location
    // from the LocationData currentLocation object
    var pinPosition =
    LatLng(currentLocation!.latitude!, currentLocation!.longitude!);
    // get a LatLng out of the LocationData object
    var destPosition =
    LatLng(destinationLocation!.latitude!, destinationLocation!.longitude!);

    sourcePinInfo = PinInformation(
        locationName: "Start Location",
        location: sourceLocation,
        pinPath: "assets/driving_pin.png",
        avatarPath: "assets/friend1.jpeg",
        labelColor: Colors.blueAccent);

    destinationPinInfo = PinInformation(
        locationName: "End Location",
        location: destLocation,
        pinPath: "assets/destination_map_marker.png",
        avatarPath: "assets/friend2.jpeg",
        labelColor: Colors.purple);

    // add the initial source location pin
    _markers.add(Marker(
      markerId: const MarkerId('sourcePin'),
      position: pinPosition,
      onTap: () {
        setState(() {
          currentlySelectedPin = sourcePinInfo!;
          pinPillPosition = 0;
        });
      }, /* icon: sourceIcon!*/
    ));
    // destination pin
    _markers.add(Marker(
      markerId: const MarkerId('destPin'),
      position: destPosition,
      onTap: () {
        setState(() {
          currentlySelectedPin = destinationPinInfo!;
          pinPillPosition = 0;
        });
      }, /*icon: destinationIcon!*/
    ));
    // _markers.add(Marker(markerId: MarkerId('1'),position: LatLng(17.4837, 78.3158),
    //   icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),));
    // _markers.add(Marker(markerId: MarkerId('2'),position: LatLng(17.5169, 78.3428),
    //     infoWindow: InfoWindow(
    //         title: "Miyapur",onTap: (){},snippet: "Miyapur"
    //     )));
    // set the route lines on the map from source to destination
    // for more info follow this tutorial
    setPolylines();
  }

  _filterResult() async {
    filterLiveTrackingresult = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => BlocProvider(
                create: (context) {
                  return MainBloc(webService: WebService());
                },
                child: LiveTrackingFilterScreen())));

    if (filterLiveTrackingresult != null &&
        filterLiveTrackingresult.containsKey('SearchFilter')) {
      searchFilter = filterLiveTrackingresult["SearchFilter"];
    }

    if (filterLiveTrackingresult != null &&
        filterLiveTrackingresult.containsKey('SelectedVehicleList')) {
      selectedvehicleSrNolist = filterLiveTrackingresult["SelectedVehicleList"];
    }

    if (filterLiveTrackingresult != null &&
        filterLiveTrackingresult.containsKey('LiveTrackingData')) {
      liveTrackingFilterResponse = filterLiveTrackingresult["LiveTrackingData"];
      setState(() {
        if (liveTrackingFilterResponse.data![0].latitude == "000000000" &&
            liveTrackingFilterResponse.data![0].longitude == "000000000") {
          getmarkers(0);
          Fluttertoast.showToast(
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 1,
            msg: " Data Not Found....!",
          );
        } else {
          _markerlist.clear();
          getmarkers(2);
        }
      });
    }

    if (filterLiveTrackingresult != null &&
        filterLiveTrackingresult.containsKey('araiNonarai')) {
      araiNonarai = filterLiveTrackingresult["araiNonarai"];
    }
  }

  void setPolylines() async {
    PolylineResult result = await polylinePoints!.getRouteBetweenCoordinates(
        "",
        PointLatLng(currentLocation!.latitude!, currentLocation!.longitude!),
        PointLatLng(
            destinationLocation!.latitude!, destinationLocation!.longitude!),
        travelMode: TravelMode.driving,
        wayPoints: [PolylineWayPoint(location: "My Current Location")]);

    if (result.points.isNotEmpty) {
      for (var point in result.points) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }

      setState(() {
        _polylines.add(Polyline(
            width: 120, // set the width of the polylines
            polylineId: const PolylineId("poly"),
            color: const Color.fromARGB(255, 40, 122, 198),
            points: polylineCoordinates));
      });
    }
  }

  void updatePinOnMap() async {
    // create a new CameraPosition instance
    // every time the location changes, so the camera
    // follows the pin as it moves with an animation
    CameraPosition cPosition = CameraPosition(
      zoom: cameraZoom,
      tilt: cameraTilt,
      bearing: cameraBearing,
      target: LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
    );
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(cPosition));
    // do this inside the setState() so Flutter gets notified
    // that a widget update is due
    setState(() {
      // updated position
      var pinPosition = LatLng(
          currentLocation!.latitude ?? 0, currentLocation!.longitude ?? 0);

      //print("PinPOS: " +
      //    pinPosition.latitude.toString() +
      // pinPosition.longitude.toString());

      //print("AvatarPath: ${sourcePinInfo!.avatarPath}");
      //print("LableColor: ${sourcePinInfo!.labelColor}");
      // //print(sourcePinInfo!.location!.latitude);
      // //print(sourcePinInfo!.location!.longitude);
      // //print(sourcePinInfo!.locationName);
      // //print(sourcePinInfo!.pinPath);

      //sourcePinInfo!.location = pinPosition;

      // //print(
      //     "PINCODe: ${sourcePinInfo!.location!.latitude.toString()} ${sourcePinInfo!.location!.longitude.toString()}");

      // the trick is to remove the marker (by id)
      // and add it again at the updated location
      // _markers.removeWhere((m) => m.markerId.value == 'sourcePin');
      // _markers.add(Marker(
      //     markerId: const MarkerId('sourcePin'),
      //     onTap: () {
      //       setState(() {
      //         currentlySelectedPin = sourcePinInfo!;
      //         pinPillPosition = 0;
      //       });
      //     },
      //     position: pinPosition, // updated position
      //     icon: sourceIcon!));
    });
  }
  @override
  void deactivate() {
    // TODO: implement deactivate
    super.deactivate();
    // //print("cancel");
    timer.cancel();
  }
  @override
  void dispose() {
    location!.onLocationChanged.listen((LocationData cLoc) {}).cancel();
    timer.cancel();
    super.dispose();
  }
}