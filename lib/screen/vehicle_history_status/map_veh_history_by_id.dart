
import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vts/screen/transctions/vts_get_geofence/geofence_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:vector_math/vector_math.dart' as math;
import 'package:geocoding/geocoding.dart';
import '../../bloc/main_bloc.dart';
import '../../model/vehicle/vehicle_fill_response.dart';
import '../../model/vehicle_history/vts_history_speed_parameter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:custom_info_window/custom_info_window.dart';
import '../../util/MyColor.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class MapLiveTrackingDetailsScreen extends StatefulWidget {
  static const id = "HOME_SCREEN";
  String fromdate;
  String todate;
  String totime;
  String fromtime;
  String selectedVehicle;
  String index;
  //LatLng latlong;

  //String imei;
  List<VehicleStatusDatum>? data = [];

  MapLiveTrackingDetailsScreen({
    Key? key,
    //  required this.latitude,
    //  required this.longitude,
    required this.fromdate,
    required this.todate,
    required this.totime,
    required this.fromtime,
    //  required this.imei,
    required this.data,
    required  this.selectedVehicle,
    required  this.index
    //  required  this.latlong


  }) : super(key: key);
  @override
  _MapLiveTrackingDetailsScreenState createState() => _MapLiveTrackingDetailsScreenState();
}
GoogleMapController? mapController;
final Set<Marker> _marker = {};
List<VTSHistorySpeedData> vtshistoryspeeddata = [];
late Timer timer;
late MainBloc _mainBloc;
//PolylinePoints polylinePoints = PolylinePoints();
double? latitude;
double? long;
late String token = "";
final Geocoding geocoding = Geocoding();
Map<PolylineId, Polyline> polylines = {}; //polylines to show direction
List<Map<String, double>> midpointlist = [];
int pagenumber = 1;
//late SharedPreferences sharedPreferences;
List<VehicleStatusDatum>? vehicleHistoryData = [];
List<LatLng> listLatLong=[];
late LatLng fromLatLong;
late LatLng ToLatLong;
double? livelat;
double? livelong;
double? nextlivelat;
double? nextlivelong;

class _MapLiveTrackingDetailsScreenState extends State<MapLiveTrackingDetailsScreen> with TickerProviderStateMixin {
  final List<Marker> _markers = <Marker>[];
  Animation<double>? _animation;
  late GoogleMapController _controller;
  List<LatLng> listLatLong=[];
  List<LatLng> polyLatLong=[];
  List<LatLng> completeLatLong=[];

  LatLng currentLocation =  LatLng(19.870492,75.425163);
  //20.02141008, 75.3938038); // Initial location 18.650707911636786, 73.80934416864052
  LatLng targetLocation = LatLng(19.873062,75.422836);
  //    20.0311651, 75.395712);
  final _mapMarkerSC = StreamController<List<Marker>>();
  Map<PolylineId, Polyline> polylines = {};
  late LatLng stopLat;
  late LatLng startLat;
  double? livelat;
  double? livelong;
  double? nextlivelat;
  double? nextlivelong;

  bool slowmarkerMove=false;

  bool stopButtonClicked =false;
  bool PauseClicked =false;

  bool stopflag=false;

  int pauseNumber=0;

  bool startButtonClicked=false;
  int startclickCount=0;

  final storage = FlutterSecureStorage();
  StreamSink<List<Marker>> get _mapMarkerSink => _mapMarkerSC.sink;

  Stream<List<Marker>> get mapMarkerStream => _mapMarkerSC.stream;
  var status=false;
  late String addressFromLatLong;
  late int startspeedLimit;
  late String startspeed;
  late String startDistanceTravel;
  late String startDrivername;
  late String startDate;
  late String startTime;
  late String startNoOfSatelite;

  late String addressToLatLong;
  late int endspeedLimit;
  late String  endspeed;
  late String endDistanceTravel;
  late String endDrivername;
  late String endDate;
  late String endTime;
  late String endNoOfSatelite;
  late CustomInfoWindowController _customInfoWindowController;
  late String SelectedVehiclename;

  List<Map<String, double>> waypointlist = [];
  String dropdownvalue = '1X';
  var items = ['1X', '2X','3X','4X','5X'];
  String index="";
  //late SharedPreferences sharedPreferences;
  late String googleMapApiKey;

  late LatLng indexLatLng;
  @override
  void initState() {
    super.initState();
    /* getDirections(18.71686,73.64801,
        19.90830,75.34652);*/
    //Starting the animation after 1 second.
/*Future.delayed(const Duration(seconds: 1)).then((value) {
      animateCar(
        20.02141008, 75.3938038,
        20.0221 , 75.39366,
        _mapMarkerSink,
        this,
        _controller,
      );
    });*/
    index=widget.index;
    //print("INdex---------------"+index);
    //print("fromdate"+widget.fromdate);
    //print("fromdate"+widget.selectedVehicle);

    SelectedVehiclename=widget.selectedVehicle!;
    //print("SelectedVehiclename"+SelectedVehiclename);
    _customInfoWindowController = CustomInfoWindowController();
    vehicleHistoryData!.clear();
    listLatLong.clear();
    pagenumber = 1;
    _mainBloc = BlocProvider.of(context);
    _marker.clear();
    // vehicleHistoryData!.add(widget.data!.first);
    //print("data----------->"+widget.data!.length.toString());

    //print("vehicleHistoryData----------->"+vehicleHistoryData!.length.toString());
    fromLatLong=new LatLng(double.parse(widget.data!.first.latitude!),
        double.parse(widget.data!.first.longitude!));
    ToLatLong=new LatLng(double.parse(widget.data!.last.latitude!),
        double.parse(widget.data!.last.longitude!));
    getdata();
/*  Future<String> addr=  getAddressFromLatLng(double.parse(widget.data!.first.latitude!),
        double.parse(widget.data!.first.longitude!)) ;
    setState(() {});

    addr.then((value) {
      addressFromLatLong = value;
      setState(() {});
      //print("addressFromLatLong--------"+addressFromLatLong.toString());

    });*/
    addressFromLatLong=widget.data!.first.address!;
    startspeedLimit=widget.data!.first.speedLimit!;
    startspeed=widget.data!.first.speed!;
    startDistanceTravel=widget.data!.first.distancetravel!;
    startDrivername=widget.data!.first.driverName!;
    startDate=widget.data!.first.date!;
    startTime=widget.data!.first.time!;
    startNoOfSatelite=widget.data!.first.noOfSatelite!;


    addressToLatLong=widget.data!.last.address!;
    endspeedLimit=widget.data!.last.speedLimit!;
    endspeed=widget.data!.last.speed!;
    endDistanceTravel=widget.data!.last.distancetravel!;
    endDrivername=widget.data!.last.driverName!;
    endDate=widget.data!.last.date!;
    endTime=widget.data!.last.time!;
    endNoOfSatelite=widget.data!.last.noOfSatelite!;


/*    Future<String> addr1=  getAddressFromLatLng(double.parse(widget.data!.last.latitude!),
        double.parse(widget.data!.last.longitude!)) ;
    setState(() {});
    addr1.then((value) {
      addressToLatLong = value;
      setState(() {});
      //print("addressToLatLong--------"+addressToLatLong.toString());

    });*/
    int lengthoflist = widget.data!.length;
    double a=lengthoflist/30;



  }
  getdata() async {
   /* sharedPreferences = await SharedPreferences.getInstance();

    if (sharedPreferences.getString("GoogleMapApiKey") != null) {
      googleMapApiKey = sharedPreferences.getString("GoogleMapApiKey")!;
    }*/

    String? userTypee = await storage.read(key: 'GoogleMapApiKey');
    googleMapApiKey=userTypee!;


    //print("googleMapApiKey----"+googleMapApiKey.toString());
    //print("latLng list length--------"+listLatLong.length.toString());

    //print("fromlatlong----------"+fromLatLong.latitude.toString());
    for(int i=0;i<widget.data!.length;i++)
    {
      LatLng latLng=new LatLng(double.parse(widget.data!.elementAt(i)!.latitude!),
          double.parse(widget.data!.elementAt(i)!.longitude!)
      );
      listLatLong.add(latLng);
      setState(() {


        polyLatLong.add(latLng);
        Map<String, double> waypoint = {
          "latitude": double.parse(widget.data!.elementAt(i)!.latitude!),
          "longitude":  double.parse(widget.data!.elementAt(i)!.longitude!)!
        };
        waypointlist.add(waypoint);
      });
      //print("latitude----"+widget.data!.elementAt(i)!.latitude.toString()+","+widget.data!.elementAt(i)!.longitude.toString());
      // //print("latitude----${i}"+widget.data!.elementAt(i)!.longitude.toString());
    }
    //print("latLng list length--------"+listLatLong.length.toString());
    //print("polyLatLong list length--------"+polyLatLong.length.toString());
    startLat=new LatLng(listLatLong.first.latitude, listLatLong.first.longitude);
    stopLat=new LatLng(listLatLong.last.latitude, listLatLong.last.longitude);

    if (index=="")
    {

    }else{

      int indexforLoc=int.parse(index);

      indexLatLng=new LatLng(double.parse(widget.data!.elementAt(indexforLoc)!.latitude!),
          double.parse(widget.data!.elementAt(indexforLoc)!.longitude!));

      _markers.add(Marker(
        //add first marker
        markerId:
        MarkerId("indexMarker"),
        position: indexLatLng,//position of marker
        icon: BitmapDescriptor.defaultMarker,

        infoWindow: InfoWindow(
            title: "      Location      ",
            snippet:"Address: "+widget.data!.elementAt(indexforLoc)!.address.toString()),

      ));
    }

    /*-------------------------------------------------------------------------------------*/









    /*-------------------------------------------------------------------------------------*/
    _markers.add(Marker(
      //add first marker
      markerId:
      MarkerId("fromLocation"),
      position: startLat,//position of marker
      //  infoWindow: InfoWindow(title: "${i}"),
      icon: //BitmapDescriptor.defaultMarker,
      await BitmapDescriptor.fromAssetImage(
          const ImageConfiguration(
              devicePixelRatio: 1.0, size: Size(20, 20)),

          'assets/startMarker.png'),
      infoWindow: InfoWindow(
          title: " Start Location  ",
          snippet:"Address: "+addressFromLatLong.toString()),

    ));
    _markers.add(Marker(
      //add first marker
        markerId:
        MarkerId("toLocation"),
        position: stopLat,//position of marker
        //  infoWindow: InfoWindow(title: "${i}"),
        icon: //BitmapDescriptor.defaultMarker
        await BitmapDescriptor.fromAssetImage(
            const ImageConfiguration(
                devicePixelRatio: 1.0, size: Size(20, 20)),

            'assets/EndMarker.png'),
        infoWindow:
        InfoWindow(
          title: "End Location ",
          snippet:"Address: "+addressToLatLong.toString()
          ,)
    ));



    addPolyLine1(polyLatLong);
    setState(() {

    });

  }
  // Future<String> getAddressFromLatLng(double latitude, double longitude) async {
  //   try {
  //     //print("getAddressFromLatLng called--------------------->");
  //
  //     List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
  //
  //     Placemark place = placemarks[0];
  //     //${place.street}"+"-"+"${place.name}"+","+
  //     var address = "${place.locality}"+","+"${place.subAdministrativeArea}"+","+"${place.administrativeArea}"+","+"${place.postalCode}"+","+"${place.country}";
  //     //print("Address--------------------->"+address);
  //     setState(() {});
  //     return address;
  //     //"${place.name}${place.locality}${place.postalCode}${place.country}";
  //   } catch (e) {
  //     return "Unable to get address for this location.";
  //   }
  // }
  Future<String> getAddressFromLatLng(
      double latitude, double longitude) async {
    try {
      List<Placemark> placemarks =
      await geocoding.placemarkFromCoordinates(
        latitude,
        longitude,
      );

      Placemark place = placemarks[0];

      var address = "${place.locality}" +
          "," +
          "${place.subAdministrativeArea}" +
          "," +
          "${place.administrativeArea}" +
          "," +
          "${place.postalCode}" +
          "," +
          "${place.country}";

      setState(() {});
      return address;
    } catch (e) {
      return "Unable to get address for this location.";
    }
  }

  getLatLongforPolyline(double? fromlatitude, double? fromlongitude, double? tolatitude,
      double? tolongitude) async {
    List<LatLng> polylineCoordinates = [];
    //print("Here is your polylines lat and long------>" +
  /*      fromlatitude.toString() +
        "------->" +
        tolatitude.toString());*/

    List<PolylineWayPoint> polylineWayPoints = waypointlist
        .map((point) => PolylineWayPoint(
        location: "${point['latitude']},${point['longitude']}"))
        .toList();

    // PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
    //   googleMapApiKey,
    //   PointLatLng(fromlatitude!, fromlongitude!),
    //   PointLatLng(tolatitude!, tolongitude!),
    //
    //   travelMode: TravelMode.driving,
    //   // wayPoints: polylineWayPoints!,
    // );
    final polylinePoints = PolylinePoints(
      apiKey: googleMapApiKey,
    );

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(fromlatitude!, fromlongitude!),
        destination: PointLatLng(tolatitude!, tolongitude!),
        mode: TravelMode.driving,
        // wayPoints: polylineWayPoints,
      ),
    );

    if (result.points.isNotEmpty) {
      //   listLatLong.add(currentLocation);

      result.points.forEach((PointLatLng point) {
        ////print("points--------->"+point.latitude.toString()+" , "+point.longitude.toString());

        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
        setState(() {});
      });
    } else if (result.errorMessage != null) {
      //print("Error message: ${result.errorMessage}");
    } else {
      //print("No route found");
    }
    startLat=new LatLng(polylineCoordinates.first.latitude, polylineCoordinates.first.longitude);
    stopLat=new LatLng(polylineCoordinates.last.latitude, polylineCoordinates.last.longitude);

    /* //polylineCoordinates is the List of longitute and latidtude.
    addPolyLine1(polylineCoordinates);
    _markers.add(Marker(
      //add first marker
      markerId:
      MarkerId("fromLocation"),
      position: startLat,//position of marker
      //  infoWindow: InfoWindow(title: "${i}"),
      icon: //BitmapDescriptor.defaultMarker,
      await BitmapDescriptor.fromAssetImage(
          const ImageConfiguration(
              devicePixelRatio: 1.0, size: Size(20, 20)),
          'assets/startMarker.png'),
      infoWindow: InfoWindow(
          title: "      Location      ",
          snippet:"Address: "+addressFromLatLong.toString()),
      *//*  *//**//*  infoWindow: InfoWindow(
        title: addressFromLatLong.toString()
      )*//**//*onTap: () {
     *//**//* _customInfoWindowController.addInfoWindow!(
        Column(
          children: [

            clippy.Triangle.isosceles(
              edge:clippy.Edge.BOTTOM,
              child: Container(
                color:  Color(0xFFE3C97F),
                width: 20.0,
                height: 20.0,
              ),
            ),
            Expanded(
              child: Container(

                decoration: BoxDecoration(
                color: Color(0xFFE3C97F),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                   *//**//**//**//*   Icon(
                        Icons.account_circle,
                      color:  Color(0xFF5678D9),
                        size: 30,
                      ),*//**//**//**//*
                    *//**//**//**//*  SizedBox(
                        width: 348.0,
                      ),*//**//**//**//*
                      SingleChildScrollView(
                        child:Column(
                            children: [
                            Column(
                            children: [

                            Text(
                                "Location",
                                style:
                                Theme.of(context).textTheme.headline6?.copyWith(
                                  color: Color(0xFF100E0E),
                                ),
                              ),
                            ]
                            ),
                              Column(
                                children: [
                                 // Flexible(child:
                                  Text("Address : ${addressFromLatLong}")

                                   // ,)

                                ],
                              ) //your widgets here
                            ]
                      ),
                      ),

                    ],
                  ),
                ),
                width: 1750,
                height:950,
              ),
            ),
            clippy.Triangle.isosceles(
              edge:clippy.Edge.BOTTOM,
              child: Container(
             color:  Color(0xFFE3C97F),
                width: 20.0,
                height: 20.0,
              ),
            ),
          ],
        ),
        startLat,
      );*//**//*
    },*//*
    ));
    _markers.add(Marker(
      //add first marker
        markerId:
        MarkerId("toLocation"),
        position: stopLat,//position of marker
        //  infoWindow: InfoWindow(title: "${i}"),
        icon: //BitmapDescriptor.defaultMarker
        await BitmapDescriptor.fromAssetImage(
            const ImageConfiguration(
                devicePixelRatio: 1.0, size: Size(20, 20)),
            'assets/EndMarker.png'),
        infoWindow:
        InfoWindow(
          title: "      Location      ",
          snippet:"Address: "+addressToLatLong.toString()
          ,)
    ));*/
  }


  // getDirections(double? fromlatitude, double? fromlongitude, double? tolatitude,
  //     double? tolongitude) async {
  //   List<LatLng> polylineCoordinates = [];
  //   //print("Here is your polylines lat and long------>" +
  //     /*  fromlatitude.toString() +
  //       "------->" +
  //       tolatitude.toString());*/
  //   //print("waypoint list length---"+waypointlist.length.toString());
  //   List<PolylineWayPoint> polylineWayPoints = waypointlist
  //       .map((point) => PolylineWayPoint(
  //       location: "${point['latitude']},${point['longitude']}"))
  //       .toList();
  //   PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
  //     googleMapApiKey,
  //     PointLatLng(fromlatitude!, fromlongitude!),
  //     PointLatLng(tolatitude!, tolongitude!),
  //     travelMode: TravelMode.driving,
  //     wayPoints: polylineWayPoints,
  //   );
  //
  //   if (result.points.isNotEmpty) {
  //     //   listLatLong.add(currentLocation);
  //     listLatLong.clear();
  //     result.points.forEach((PointLatLng point) {
  //       LatLng latLng=new LatLng(point.latitude, point.longitude);
  //       //print("points--------->"+point.latitude.toString()+" , "+point.longitude.toString());
  //       setState(() {
  //         listLatLong.add(latLng);
  //       });
  //       polylineCoordinates.add(LatLng(point.latitude, point.longitude));
  //       addPolyLine(polylineCoordinates);
  //       setState(() {});
  //     });
  //   } else if (result.errorMessage != null) {
  //     //print("Error message: ${result.errorMessage}");
  //   } else {
  //     //print("No route found");
  //   }
  //   //polulineCoordinates is the List of longitute and latidtude.
  //   MoveMarkeralongWithPolyLine();
  //   //addPolyLine1(polylineCoordinates);
  // }
  getDirections(
      double? fromlatitude,
      double? fromlongitude,
      double? tolatitude,
      double? tolongitude,
      ) async {
    List<LatLng> polylineCoordinates = [];

    List<PolylineWayPoint> polylineWayPoints = waypointlist
        .map(
          (point) => PolylineWayPoint(
        location: "${point['latitude']},${point['longitude']}",
      ),
    )
        .toList();

    final polylinePoints = PolylinePoints(
      apiKey: googleMapApiKey,
    );

    PolylineResult result =
    await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(fromlatitude!, fromlongitude!),
        destination: PointLatLng(tolatitude!, tolongitude!),
        mode: TravelMode.driving,
        wayPoints: polylineWayPoints,
      ),
    );

    if (result.points.isNotEmpty) {
      listLatLong.clear();

      result.points.forEach((PointLatLng point) {
        LatLng latLng = LatLng(
          point.latitude,
          point.longitude,
        );

        setState(() {
          listLatLong.add(latLng);
        });

        polylineCoordinates.add(
          LatLng(point.latitude, point.longitude),
        );

        addPolyLine(polylineCoordinates);

        setState(() {});
      });
    } else if (result.errorMessage != null) {
      //print("Error message: ${result.errorMessage}");
    } else {
      //print("No route found");
    }

    MoveMarkeralongWithPolyLine();

    //addPolyLine1(polylineCoordinates);
  }

  MoveMarkeralongWithPolyLine() {
    //print("MoveMarkeralongWithPolyLine called");
    setState(() async {
      //  listLatLong.add(targetLocation);
      //print("listLatLong length---------->" + listLatLong.length.toString());
      List<LatLng> polylineCoordinates = [];

      // Future.delayed(const Duration(seconds: 1)).then((value) async {
      for (int i = 0; i < listLatLong.length; i++) {
        //Future.delayed(const Duration(seconds: 10)).then((value) {
        if (PauseClicked == true)
        {
          //print("Pause Clicked--i-------"+i.toString());
          setState(() {
            pauseNumber=i-1;
            //print("PauseNumber-----------"+pauseNumber.toString());
          });

          break;
        }else
        {
          //print("latLongggggg  iii------------>" +
            /*  listLatLong[i].latitude.toString() + "," +
              listLatLong[i].longitude.toString());*/
          setState(() {
            livelat = listLatLong[i].latitude;
            livelong = listLatLong[i].longitude;
          });

          //  Future.delayed(const Duration(seconds: 10)).then((value) {
          for (int j = i + 1; j < listLatLong.length; j++) {
            //print("latLongggggg jjjj------------>" +
           /*     listLatLong[j].latitude.toString() + "," +
                listLatLong[j].longitude.toString());*/
            setState(() {
              nextlivelat = listLatLong[j].latitude;
              nextlivelong = listLatLong[j].longitude;


            });
            //print("status---" + status.toString());
            // Future.delayed(const Duration(seconds: 1)).then((value) {
            setState(() {
              status = true;
            });
            //print("status--->>>" + status.toString());

            double distance=calculateDistance(livelat!,livelong!,nextlivelat!,nextlivelong!);
            //print("DISTANCE IS HERE FOR ${i}  ---  "+distance.toString());
            if(PauseClicked==false)
            {
              if(dropdownvalue=="5X" && stopButtonClicked==false )

              {
                //print("IF BLOCK_______"+dropdownvalue.toString());
                animateCar(
                    livelat!,
                    livelong!,
                    nextlivelat!,
                    nextlivelong!,
                    _mapMarkerSink,
                    this,
                    _controller,
                    3000  //4000
                );
                await Future.delayed(const Duration(milliseconds: 1500));  //100 //3000

              }
              else if(dropdownvalue=="4X" && stopButtonClicked==false){

                //print("Else IF  BLOCK_______"+dropdownvalue.toString());

                animateCar(
                    livelat!,
                    livelong!,
                    nextlivelat!,
                    nextlivelong!,
                    _mapMarkerSink,
                    this,
                    _controller,
                    6000
                );
                await Future.delayed(const Duration(milliseconds: 5000)); //200

              }
              else if(dropdownvalue=="3X" && stopButtonClicked==false){

                //print("Else IF  BLOCK_______"+dropdownvalue.toString());

                animateCar(
                    livelat!,
                    livelong!,
                    nextlivelat!,
                    nextlivelong!,
                    _mapMarkerSink,
                    this,
                    _controller,
                    7000
                );
                await Future.delayed(const Duration(milliseconds: 6000)); //300

              }
              else if(dropdownvalue=="2X" && stopButtonClicked==false){

                //print("Else IF  BLOCK_______"+dropdownvalue.toString());

                animateCar(
                    livelat!,
                    livelong!,
                    nextlivelat!,
                    nextlivelong!,
                    _mapMarkerSink,
                    this,
                    _controller,
                    8000
                );
                await Future.delayed(const Duration(milliseconds: 7000));   //400

              }
              else if(dropdownvalue=="1X" && stopButtonClicked==false){


                //print("Else BLOCK_______" + dropdownvalue.toString());
                animateCar(
                    livelat!,
                    livelong!,
                    nextlivelat!,
                    nextlivelong!,
                    _mapMarkerSink,
                    this,
                    _controller,
                    9000    //7000
                );
                await Future.delayed(const Duration(milliseconds: 8000));  //500
              }
              else{
                //print("Stop Clicked--------------");
              }
            }
            else
            {
              //print("Pause Clicked-------------->>>"+i.toString());
              // break;
            }



            // });
            polylineCoordinates.add(new LatLng(livelat!, livelong!));
            polylineCoordinates.add(new LatLng(nextlivelat!, nextlivelong!));

            // addPolyLine(polylineCoordinates);
            break;
          }
          //  });
          //   });
        }



      }
    });
    // });
  }




  PauseButtonMoveMarkeralongWithPolyLine(int pausenumber) {
    //print("MoveMarkeralongWithPolyLine called");
    setState(() async {
      //  listLatLong.add(targetLocation);
      PauseClicked=false;
      //print("listLatLong length---------->" + listLatLong.length.toString());
      List<LatLng> polylineCoordinates = [];
      // Future.delayed(const Duration(seconds: 1)).then((value) async {



      for (int i =pausenumber ; i < listLatLong.length; i++) {
        //Future.delayed(const Duration(seconds: 10)).then((value) {

        //print(" Pause NO   latLongggggg  iii${i}------------>" +
        /*    listLatLong[i].latitude.toString() + "," +
            listLatLong[i].longitude.toString());*/
        setState(() {
          livelat = listLatLong[i].latitude;
          livelong = listLatLong[i].longitude;
        });

        //  Future.delayed(const Duration(seconds: 10)).then((value) {


        if (PauseClicked == true)
        {
          //print("Pause Clicked--i-------"+i.toString());
          setState(() {
            pauseNumber=i-1;
            //print("PauseNumber-----------"+pauseNumber.toString());
          });
          PauseClicked=false;

          break;
        }else {
          for (int j = i + 1; j < listLatLong.length; j++) {
            //print("latLongggggg jjjj ${j}------------>" +
              /*  listLatLong[j].latitude.toString() + "," +
                listLatLong[j].longitude.toString());*/
            setState(() {
              nextlivelat = listLatLong[j].latitude;
              nextlivelong = listLatLong[j].longitude;
            });
            //print("status---" + status.toString());
            // Future.delayed(const Duration(seconds: 1)).then((value) {
            setState(() {
              status = true;
            });
            //print("status--->>>" + status.toString());

            double distance = calculateDistance(
                livelat!, livelong!, nextlivelat!, nextlivelong!);
            //print("DISTANCE IS HERE FOR ${i}  ---  " + distance.toString());
            if (PauseClicked == false) {
              if (dropdownvalue == "5X" && stopButtonClicked == false) {
                //print("IF BLOCK_______" + dropdownvalue.toString());
                animateCar(
                    livelat!,
                    livelong!,
                    nextlivelat!,
                    nextlivelong!,
                    _mapMarkerSink,
                    this,
                    _controller,
                    3000
                );
                await Future.delayed(const Duration(milliseconds: 1500));
              }
              else if (dropdownvalue == "4X" && stopButtonClicked == false) {
                //print("Else IF  BLOCK_______" + dropdownvalue.toString());

                animateCar(
                    livelat!,
                    livelong!,
                    nextlivelat!,
                    nextlivelong!,
                    _mapMarkerSink,
                    this,
                    _controller,
                    6000
                );
                await Future.delayed(const Duration(milliseconds: 5000));
              }
              else if (dropdownvalue == "3X" && stopButtonClicked == false) {
                //print("Else IF  BLOCK_______" + dropdownvalue.toString());

                animateCar(
                    livelat!,
                    livelong!,
                    nextlivelat!,
                    nextlivelong!,
                    _mapMarkerSink,
                    this,
                    _controller,
                    7000
                );
                await Future.delayed(const Duration(milliseconds: 6000));
              }
              else if (dropdownvalue == "2X" && stopButtonClicked == false) {
                //print("Else IF  BLOCK_______" + dropdownvalue.toString());

                animateCar(
                    livelat!,
                    livelong!,
                    nextlivelat!,
                    nextlivelong!,
                    _mapMarkerSink,
                    this,
                    _controller,
                    8000
                );
                await Future.delayed(const Duration(milliseconds: 7000));
              }
              else if (dropdownvalue == "1X" && stopButtonClicked == false) {
                //print("Else BLOCK_______" + dropdownvalue.toString());
                animateCar(
                    livelat!,
                    livelong!,
                    nextlivelat!,
                    nextlivelong!,
                    _mapMarkerSink,
                    this,
                    _controller,
                    9000
                );
                await Future.delayed(const Duration(milliseconds: 8000));
              }

              else {
                //print("Stop Clicked--------------");
              }
            }
            else {
              //print("Pause Clicked-------------->>>" + i.toString());
              // break;
            }

            // });
            polylineCoordinates.add(new LatLng(livelat!, livelong!));
            polylineCoordinates.add(new LatLng(nextlivelat!, nextlivelong!));

            // addPolyLine(polylineCoordinates);
            break;
          }
        }
        //  });
        //   });
      }




    });
    // });
  }
  double _toRadians(double degree) {
    return degree * (pi / 180);
  }

  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    // Calculate distance using Haversine formula
    const int earthRadius = 6371; // Radius of the earth in km

    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);

    double a = (sin(dLat / 2) * sin(dLat / 2)) +
        (cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2));
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    //print("Here is your distance value---------->" + c.toString());
    return earthRadius * c;
  }

  addPolyLine(List<LatLng> polylineCoordinates) {
    PolylineId id = PolylineId("poly1");
    Polyline polyline = Polyline(
      polylineId: id,
      points: polylineCoordinates,
      width: 5,
    );
    polylines[id] = polyline;
    setState(() {});
  }
  addPolyLine1(List<LatLng> polylineCoordinates) {
    PolylineId id = PolylineId("poly1");
    Polyline polyline = Polyline(
      polylineId: id,
      points: polylineCoordinates,
      width: 5,
      color:Color(0xFFF30A0A),

    );
    polylines[id] = polyline;
    setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    final currentLocationCamera = const CameraPosition(
      target: LatLng(18.71686,73.64801),
      zoom: 16.4746,
    );

    final googleMap = StreamBuilder<List<Marker>>(
        stream: mapMarkerStream,
        builder: (context, snapshot) {
          return GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition:// currentLocationCamera,
            CameraPosition(
              //innital position in map
              target:fromLatLong ,
              // LatLng(27.7089427, 85.3086209), //initial position
              zoom: 10.0, //initial zoom level
            ),
            rotateGesturesEnabled: false,
            tiltGesturesEnabled: false,
            mapToolbarEnabled: false,
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,

            onMapCreated: (GoogleMapController controller) {
              _controller = controller;
            },
            markers: //_marker,
            Set<Marker>.of(_markers),
            //snapshot.data ?? []),
            polylines: Set<Polyline>.of(polylines.values),
            padding: EdgeInsets.all(8),
          );
        });

    return Scaffold(
        appBar: AppBar(

          title:  Text("${SelectedVehiclename} HISTORY"),


        ),
        body: Stack(
          children: [

            googleMap,
            CustomInfoWindow(
              controller: _customInfoWindowController,
              height: 75,
              width: 150,
              offset: 50,
            ),
          ],
        ),
        bottomNavigationBar: BottomAppBar(
          child: Container(

              height: 110,
              color: Color(0xFF94969B),
              child:
              SingleChildScrollView(
                //  mainAxisAlignment: MainAxisAlignment.spaceAround,
                //  crossAxisAlignment: CrossAxisAlignment.center,
                scrollDirection: Axis.horizontal,
                child:
                Padding(
                    padding: const EdgeInsets.only(
                        top: 20.0, left: 15, right: 90, bottom: 10),
                child: Row(
                  //  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        /*  Row(      mainAxisAlignment: MainAxisAlignment.center,
                        //  crossAxisAlignment = CrossAxisAlignment.center,
                        children: [

                          Text("    ${widget.fromdate}",style: TextStyle(  fontSize: 15,
                            fontWeight: FontWeight.bold,  color: MyColors.whiteColorCode,
                          ),) ,
                          Text("   To   ",style: TextStyle(  fontSize: 15,
                            fontWeight: FontWeight.bold,  color: MyColors.whiteColorCode,
                          ),
                          )
                          ,Text("${widget.todate}",style: TextStyle(  fontSize: 15,
                            fontWeight: FontWeight.bold,  color: MyColors.whiteColorCode,
                          ),),Container(

                            margin: const EdgeInsets.only(left:200 ,top: 1),
                            child:Text("                      ",
                                style: TextStyle(
                                  color: MyColors.whiteColorCode,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                )),
                          )
                        ],
                      ),*/
                        Expanded(child:
                        Row(

                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            /* Text("                ${widget.fromtime}",style: TextStyle(  fontSize: 15,
                            fontWeight: FontWeight.bold,color: MyColors.whiteColorCode,
                          ),) ,
                          Text("      To   ",style: TextStyle(  fontSize: 15,
                            fontWeight: FontWeight.bold,  color: MyColors.whiteColorCode,
                          ))
                          ,Text("${widget.totime}",style: TextStyle(  fontSize: 15,
                            fontWeight: FontWeight.bold,color: MyColors.whiteColorCode,
                          ),),*/
                            SingleChildScrollView(
                              //    mainAxisAlignment: MainAxisAlignment.spaceAround,
                              //  crossAxisAlignment: CrossAxisAlignment.center,
                                scrollDirection: Axis.horizontal,
                                child:
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top:5, left: 5, right: 5, bottom: 5),
                                  child:
                                  Container(

                                    margin: const EdgeInsets.only(left:10 ,top: 1,right:10),
                                    child:Text(" Play :",
                                        style: TextStyle(
                                          color: MyColors.whiteColorCode,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        )),
                                  ),
                                )),

                            GestureDetector(
                              onTap: (){
                                //print("---------------");
                                //  stopButtonClicked=false;
                                //PauseClicked=false
                                startButtonClicked=true;
                                startclickCount++;
                                if(startclickCount==1)
                                {
                                  getDirections(double.parse(widget.data!.first.latitude!), double.parse(widget.data!.first.longitude!),
                                      double.parse(widget.data!.last.latitude!), double.parse(widget.data!.last.longitude!));

                                }
                                else if(PauseClicked && startButtonClicked) {
                                  //print("PAusseCLickedddd----------");
                                  PauseButtonMoveMarkeralongWithPolyLine(
                                      pauseNumber);
                                }
                                else if(stopButtonClicked && startButtonClicked)
                                {
                                  //print("stopButtonClicked----------");
                                  getDirections(double.parse(widget.data!.first.latitude!), double.parse(widget.data!.first.longitude!),
                                      double.parse(widget.data!.last.latitude!), double.parse(widget.data!.last.longitude!));
                                  stopButtonClicked=false;
                                }
                                else{
                                  PauseButtonMoveMarkeralongWithPolyLine(
                                      pauseNumber);
                                  //print("Again start clicked------------------");
                                }
                                //    PauseClicked=false;
                                CameraPosition(
                                  //innital position in map
                                  target:fromLatLong ,
                                  // LatLng(27.7089427, 85.3086209), //initial position
                                  zoom: 15.0, //initial zoom level
                                );

                                //print("stopButtonClicked---------------"+stopButtonClicked.toString());
                                //print("PauseClicked---------------"+PauseClicked.toString());
                                ////print("---------------");


/*
                              else if(startButtonClicked ){
                                getDirections(double.parse(widget.data!.first.latitude!), double.parse(widget.data!.first.longitude!),
                                    double.parse(widget.data!.last.latitude!), double.parse(widget.data!.last.longitude!));


                                //print("startButtonClicked false ----------");

                              }
                              else{

                              }*/

                                //   slowmarkerMove=true;
                                //MoveMarkeralongWithPolyLine();



                              },

                              child:

                              Container(
                                margin: const EdgeInsets.only(left:1 ,top: 1,right: 10),

                                padding: EdgeInsets.only(
                                    left: 5, right: 5, top: 5, bottom: 5),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: MyColors.textBoxBorderColorCode,
                                      width: 1.5),
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(10)),
                                  color:Colors.black45,
                                ),
                                child: Icon(
                                  Icons.send,
                                  color: MyColors.whiteColorCode,
                                ),
                              ),
                            ),


                            GestureDetector(
                              onTap: (){
                                //print("stop---------------");
                                PauseClicked=true;
                                stopButtonClicked=false;
                                startButtonClicked=false;
                              },

                              child:

                              Container(
                                margin: const EdgeInsets.only(left:1 ,top: 1,right: 10),

                                padding: EdgeInsets.only(
                                    left: 5, right: 5, top: 5, bottom: 5),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: MyColors.textBoxBorderColorCode,
                                      width: 1.5),
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(10)),
                                  color:Colors.black45,
                                ),
                                child: Icon(
                                  Icons.pause,
                                  color: MyColors.whiteColorCode,
                                ),
                              ),
                            ),


                            GestureDetector(
                              onTap: (){
                                //print("stop---------------");
                                stopButtonClicked=true;
                                PauseClicked=false;
                                pauseNumber=0;
                                startButtonClicked=false;

                              },

                              child:

                              Container(
                                margin: const EdgeInsets.only(left:1 ,top: 1,right: 10),

                                padding: EdgeInsets.only(
                                    left: 5, right: 5, top: 5, bottom: 5),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: MyColors.textBoxBorderColorCode,
                                      width: 1.5),
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(10)),
                                  color:Colors.black45,
                                ),
                                child: Icon(
                                  Icons.stop,
                                  color: MyColors.whiteColorCode,
                                ),
                              ),
                            ),
                            /* GestureDetector(
                            onTap: (){
                              //print("---------------");
                              CameraPosition(
                                //innital position in map
                                target:fromLatLong ,
                                // LatLng(27.7089427, 85.3086209), //initial position
                                zoom: 15.0, //initial zoom level
                              );
                              getDirections(double.parse(widget.data!.first.latitude!), double.parse(widget.data!.first.longitude!),
                                  double.parse(widget.data!.last.latitude!), double.parse(widget.data!.last.longitude!));
                           slowmarkerMove=false;
                              //MoveMarkeralongWithPolyLine();

                            },

                            child: Container(
                              margin: const EdgeInsets.only(left:1 ,top: 1,right: 10),

                              padding: EdgeInsets.only(
                                  left: 5, right: 5, top: 5, bottom: 5),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: MyColors.textBoxBorderColorCode,
                                    width: 2),
                                borderRadius:
                                BorderRadius.all(Radius.circular(10)),
                                color: MyColors.appDefaultColorCode,
                              ),
                              child: Icon(
                                Icons.fast_forward,
                                color: MyColors.whiteColorCode,
                              ),
                            ),),*/

                            /* Expanded(
                              flex:1,*/

                            Container(

                              margin: const EdgeInsets.only(left:30,top: 1,right:10),
                              child:Text(" Speed:",
                                  style: TextStyle(
                                    color: MyColors.whiteColorCode,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  )),
                            ),
                            Container(
                              //height: 40.0,
                              // width:70,
                              padding: EdgeInsets.only(
                                  left: 18, right: 5, top: 2, bottom: 2),
                              // margin: EdgeInsets.only(left: 10.0, right: 10.0),
                              //color:Colors.white70,
                              margin: const EdgeInsets.only(left:2 ,top: 2,right: 2),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color:Colors.white70,
                                    //MyColors.textBoxBorderColorCode,
                                    width: 1.5),
                                borderRadius:
                                BorderRadius.all(Radius.circular(10)),
                                color:Colors.white70,
                                //MyColors.blackColorCode,
                              ),
                              child: DropdownButton(
                                // Initial Value
                                alignment: Alignment.topRight,
                                value: dropdownvalue,
                                //    dropdownColor: MyColors.whiteColorCode,
                                // Down Arrow Icon

                                // Array list of items
                                items: items.map((String items) {
                                  return DropdownMenuItem(
                                    value: items,
                                    child: Text(items,
                                      selectionColor: MyColors.whiteColorCode,
                                      textAlign:TextAlign.center,
                                    ),
                                  );
                                }).toList(),
                                // After selecting the desired option,it will
                                // change button value to selected value
                                onChanged: (String? newValue) {
                                  setState(() {
                                    dropdownvalue = newValue!;
                                  });
                                },
                              ),
                            )
                            // )

                          ],
                        ))
                        ,
                        /*Container(

                      margin: const EdgeInsets.only(left:400 ,top: 1,right: 10),
                      child:Text("Play Back :",
                          style: TextStyle(
                            color: MyColors.whiteColorCode,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          )),
                    )*/

                      ],
                    ),
                    Row(

                      children: [
                        /*  GestureDetector(
                      onTap: (){
                        //print("---------------");
                        CameraPosition(
                          //innital position in map
                          target:fromLatLong ,
                          // LatLng(27.7089427, 85.3086209), //initial position
                          zoom: 15.0, //initial zoom level
                        );
                        getDirections(double.parse(widget.data!.first.latitude!), double.parse(widget.data!.first.longitude!),
                       double.parse(widget.data!.last.latitude!), double.parse(widget.data!.last.longitude!));

                        },

                   child: Container(
                      margin: const EdgeInsets.only(left:1 ,top: 7,right: 20),

                      padding: EdgeInsets.only(
                          left: 10, right: 10, top: 10, bottom: 10),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: MyColors.textBoxBorderColorCode,
                            width: 2),
                        borderRadius:
                        BorderRadius.all(Radius.circular(10)),
                        color: MyColors.appDefaultColorCode,
                      ),
                      child: Icon(
                        Icons.send,
                        color: MyColors.whiteColorCode,
                      ),
                    ),),*/
                      ],
                    )
                    /* Container(
                padding: EdgeInsets.only(
                    left: 15, right: 15, top: 10, bottom: 10),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: MyColors.textBoxBorderColorCode,
                      width: 2),
                  borderRadius:
                  BorderRadius.all(Radius.circular(10)),
                  color: MyColors.appDefaultColorCode,
                ),
                child: Icon(
                  Icons.send,
                  color: MyColors.whiteColorCode,
                ),
            ),*/
                  ],
                ),
                )
              ),

          ),
        ));
  }

  setUpMarker() async {
    const currentLocationCamera = LatLng(18.71686,73.64801);

    final pickupMarker = Marker(
        markerId: MarkerId("${currentLocationCamera.latitude}"),
        position: LatLng(
            currentLocationCamera.latitude, currentLocationCamera.longitude),
        icon: BitmapDescriptor.defaultMarker
      /*BitmapDescriptor.fromBytes(
          await getBytesFromAsset('asset/icons/ic_car_top_view.png', 70)),*/
    );

    //Adding a delay and then showing the marker on screen
    //   await Future.delayed(const Duration(milliseconds: 1));

    _markers.add(pickupMarker);
    _mapMarkerSink.add(_markers);
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }

  animateCar(
      double fromLat, //Starting latitude
      double fromLong, //Starting longitude
      double toLat, //Ending latitude
      double toLong, //Ending longitude
      StreamSink<List<Marker>>
      mapMarkerSink, //Stream build of map to update the UI
      TickerProvider
      provider, //Ticker provider of the widget. This is used for animation
      GoogleMapController controller, //Google map controller of our widget

      int secondss,
      ) async {
    status=true;
    LatLng newPosforCamera = LatLng(fromLat, fromLong);

    controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: newPosforCamera, zoom: 14.5)));//12.5
    final double bearing =
    getBearing(LatLng(fromLat, fromLong), LatLng(toLat, toLong));
    setState(() {
      _markers.clear();

    });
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
      // rotation: bearing,
      // draggable: false
    );
    setState(() {
      _markers.clear();

    });
    //Adding initial marker to the start location.
    //  _markers.add(carMarker);
    // mapMarkerSink.add(_markers);

    final animationController = AnimationController(
      //duration: const Duration(milliseconds: 1000),
      duration:  Duration(milliseconds: secondss),//Animation duration of marker
      vsync: provider, //From the widget
    );

    Tween<double> tween = Tween(begin: 0, end: 1);

    _animation = tween.animate(animationController)
      ..addListener
        (
              () async
          {
            //We are calculating new latitude and logitude for our marker
            final v = _animation!.value;
            double lng = v * toLong + (1 - v) * fromLong;
            double lat = v * toLat + (1 - v) * fromLat;
            LatLng newPos = LatLng(lat, lng);
            completeLatLong.add(newPos);
          //  //print("newLatLong--------->"+newPos.toString());
            if(PauseClicked==true){

            }else{
              if(stopButtonClicked==false)
              {
                //Removing old marker if present in the marker array
                if (_markers.contains(carMarker)) _markers.remove(carMarker);
                //New marker location
                _markers.add(Marker(
                  //add first marker
                    markerId:
                    MarkerId("fromLocation"),
                    position: startLat, //position of marker
                    //  infoWindow: InfoWindow(title: "${i}"),
                    icon: //BitmapDescriptor.defaultMarker,
                    await BitmapDescriptor.fromAssetImage(
                        const ImageConfiguration(
                            devicePixelRatio: 1.0, size: Size(20, 20)),

                        'assets/startMarker.png'), infoWindow: InfoWindow(
                    title: addressFromLatLong.toString()
                )
                ));

                _markers.add(Marker(
                  //add first marker
                    markerId:
                    MarkerId("toLocation"),
                    position: stopLat, //position of marker
                    //  infoWindow: InfoWindow(title: "${i}"),
                    icon: //BitmapDescriptor.defaultMarker
                    await BitmapDescriptor.fromAssetImage(
                        const ImageConfiguration(
                            devicePixelRatio: 1.0, size: Size(20, 20)),

                        'assets/EndMarker.png'), infoWindow: InfoWindow(
                    title: addressToLatLong.toString()
                )
                ));

                if (index == "") {

                }
                else {
                  int indexforLoc = int.parse(index);

                  indexLatLng = new LatLng(double.parse(
                      widget.data!.elementAt(indexforLoc)!.latitude!),
                      double.parse(
                          widget.data!.elementAt(indexforLoc)!.longitude!));

                  _markers.add(Marker(
                    //add first marker
                    markerId:
                    MarkerId("indexMarker"),
                    position: indexLatLng, //position of marker
                    icon: BitmapDescriptor.defaultMarker,

                    infoWindow: InfoWindow(
                        title: " Address: " +
                            widget.data!.elementAt(indexforLoc)!.address
                                .toString(),
                        snippet: "Address: " +
                            widget.data!.elementAt(indexforLoc)!.address
                                .toString()),

                  ));
                }
                carMarker = Marker(
                  markerId: const MarkerId("driverMarker"),
                  position: newPos,
                  icon: //BitmapDescriptor.defaultMarker,
                  /* BitmapDescriptor.fromBytes(
                await getBytesFromAsset('asset/icons/ic_car_top_view.png', 50)),*/
                  await BitmapDescriptor.fromAssetImage(
                      const ImageConfiguration(
                          devicePixelRatio: 2.0, size: Size(25, 25)),
                      'assets/mmm.png'),

                  // anchor: const Offset(0.5, 0.5),
                  //flat: true,
                  //   rotation: bearing,
                  //  draggable: false
                );
                //Adding new marker to our list and updating the google map UI.
                _markers.add(carMarker);
                mapMarkerSink.add(_markers);
                //Moving the google camera to the new animated location.
              }

              else
              {
                //print("Stop Clickeddd----------");
              }
            }
          }



      );
    //Starting the animation
    animationController.forward();
  }

  double getBearing(LatLng begin, LatLng end) {
    //print("bearing----");
    double lat = (begin.latitude - end.latitude).abs();
    double lng = (begin.longitude - end.longitude).abs();
    status=true;

    if (begin.latitude < end.latitude && begin.longitude < end.longitude) {
      return math.degrees(atan(lng / lat));
    } else if (begin.latitude >= end.latitude &&
        begin.longitude < end.longitude) {
      return (90 - math.degrees(atan(lng / lat))) + 90;
    } else if (begin.latitude >= end.latitude &&
        begin.longitude >= end.longitude) {
      return math.degrees(atan(lng / lat)) + 180;
    } else if (begin.latitude < end.latitude &&
        begin.longitude >= end.longitude) {
      return (90 - math.degrees(atan(lng / lat))) + 270;
    }
    return -1;
  }


}
