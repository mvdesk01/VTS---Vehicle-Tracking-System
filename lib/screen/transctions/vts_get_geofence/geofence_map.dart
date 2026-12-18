import 'dart:async';
import 'dart:core';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:flutter_vts/model/live/VtsLivePoi.dart';
import 'package:flutter_vts/model/live/startlocation_imei.dart';
import 'package:flutter_vts/model/live/vts_live_geo_response.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/screen/transctions/vts_get_geofence/getting_routedetail.dart';
import 'dart:math';
import '../../../bloc/main_event.dart';
import '../../../model/live/live_tracking_response.dart';
import '../../../model/report/vehicle_vsrno.dart';
import '../../../model/vehicle/all_vehicle_detail_response.dart';
import 'package:google_maps_webservice/directions.dart' as stepdirection;
import 'package:google_maps_webservice/places.dart' as places;
import 'package:flutter_map_text_marker/flutter_map_text_marker.dart';
import 'package:label_marker/label_marker.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';
import 'package:dart_jts/dart_jts.dart' as jts;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VTSGeofenceMap extends StatefulWidget {
  double fromlatitude;
  double fromlongitude;
  double tolatitude;
  double tolongitude;
  List<Map<String, double>> coordinatesList;
  var routefromaddress, routetoaddress, midaddress,routeName;

  VTSGeofenceMap(
      {Key? key,
        required this.fromlatitude,
        required this.fromlongitude,
        required this.routefromaddress,
        required this.routetoaddress,
        required this.midaddress,
        required this.tolatitude,
        required this.routeName,
        required this.tolongitude,
        required this.coordinatesList})
      : super(key: key);

  @override
  State<VTSGeofenceMap> createState() => _VTSGeofenceMapState();
}

LatLng showLocation = const LatLng(27.7089427, 85.3086209);
late GoogleMapController mapController;

PolylinePoints polylinePoints = PolylinePoints();

Set<Marker> markers = Set(); //markers for google map
Map<PolylineId, Polyline> polylines = {}; //polylines to show direction
List<Map<String, double>> midpointlist = [];
List<LatLng> addPolygonLatlongList = [];

List<LatLng> polygonDrawLatLngList=[];
List<LatLng> polygonDrawLatLngList1=[];
List<LatLng> polygonDrawLatLngList2=[];

List<VehicleVSrNoData>? osvfdata = [];
late MainBloc _mainBloc;
List<VechileDetailsbyID>? vehiclelistbyid = [];
bool containerselected = false;
List<SearchLiveTrackingResponse> searchliveTrackingResponse = [];
double distance = 0.0;
var textselected="Select Vehicle";
var time;
bool track = false;
var hour, min;
double straightDistance = 0.0;
late places.GoogleMapsPlaces _places;
List<String> stepsList = [];
var googlesteps,
    runningstatus,
    drivername,
    datetime,
    timeforVehicle,
    address,
    lat,
    lng,
    speedlimit,
    speed,
    distancetravel,
    noOfSatelite,
    ignition;
var totaldistance=0.0;

class _VTSGeofenceMapState extends State<VTSGeofenceMap>  with TickerProviderStateMixin{
  double? fromlatitude;
  double? fromlongitude;
  double? tolatitude;
  double? tolongitude;

  double? midlatitude;
  double? midlongitude;
  late List<String> addressList;

  late String routeName;

  List<VtsLiveGeo> vtslivegeo = [];

  Set<Circle> _circle = Set();

  Set<Rectangle> rectangles = {};

  Set<Polygon> _polygons = {};

  Set<Polyline> polyliness = {};
  List<List<LatLng>> coordinatesList1 = [];
  int flag=1;
  int outFlag=1;

  List<VtsLivePoi> vtslivepoi = [];

  late List<LiveTrackingByIdResponse> liveTrackingByIdRespons = [];
  double? livelat;
  double? livlong;
  double? nextlivelng;
  double? nextlivelat;
  double? nextlivelong;
  List<LatLng> newLatlongCoordinates = [];
  final _mapMarkerSC = StreamController<List<Marker>>();

  Animation<double>? _animation;

  bool stop=false;

  StreamSink<List<Marker>> get _mapMarkerSink => _mapMarkerSC.sink;

  String speedforCar="";
  String status="";
//  String address="";
  String vehicleType="";
  String vehicleRegNo="";
  String distanceTravel="";
  String alertIndication="";
  double? centerlat;
  double? centerlng;
  double? livelong;
  double? nextliveeelat;
  int? firstcallapi;
  double? nextliveeelng;
  String startLocVehicleStatus="";
  final storage = FlutterSecureStorage();

  List<StartLocationImei> startLocationResponseime = [];

  // String vehicleRegNo="";
  late String imei;
  late String vehicelRegNo;
  late String formattedDate;
  List<LatLng> listtLatLong = <LatLng>[];
  late int transcationID;
  late String prevTime;
  late String prevDate;
  late String prevImei;
  late Timer timer;
  final List<Marker> _markers = <Marker>[];

  String date="";
  String PrevalertIndication="";
  bool PrevalertpoigeoRect=false;
  bool PrevalertpoigeoCircle=false;
  bool PrevalertpoigeoPolygon=false;
  // String time="";
  String prevRouteAlert="";
  String prevGeofencePolygonAlert="";

  String prevRouteOutsideAlert="";
    String googleMapApiKey="";
  late int branchid = 0, vendorid = 0;
  late String userName = "";

  @override
  initState()  {
    setState(() {
      fromlatitude = widget.fromlatitude;
      fromlongitude = widget.fromlongitude;
      tolatitude = widget.tolatitude;
      tolongitude = widget.tolongitude;
      midpointlist = widget.coordinatesList;
      routefromaddress=widget.routefromaddress;
      routetoaddress=widget.routetoaddress;
      midaddress=widget.midaddress;
      routeName=widget.routeName;
      //  polygonAddAroundRoute();
      addPolygonLatlongList.clear();
      containerselected=false;
      getdata();

    });

    //print("routetoaddress:"+routetoaddress);
    //print("midaddress:"+midaddress);
    /*  addressList = midaddress.split('\$');
    for (String address in addressList) {

      //print("address-----:"+address);

    }
    //print(fromlatitude.toString() + fromlongitude.toString());
    // LatLng midpoint = LatLng(midlatitude!, midlongitude!);
//midpointlist.clear();
    markers.clear();
    getsteps1();

    track = false;
    steps = false;
    //  containerselected = true;
    LatLng startingpoint = LatLng(fromlatitude!, fromlongitude!);
    LatLng destationpoint = LatLng(tolatitude!, tolongitude!);
    Map<String, double> destationpointcoordinates = {
      "latitude": tolatitude!,
      "longitude": tolongitude!
    };

    bool doesItContainValue(var tolatitude,var tolongitude)
    {
      return midpointlist.any((element) => element.values.contains(tolatitude)) &&  midpointlist.any((element) => element.values.contains(tolongitude));
    }
    bool a= doesItContainValue(tolatitude,tolongitude);
    //print("aa======================="+a.toString());
    addressList.add(routetoaddress);

    if(a==true)
      {
        //print("midpointlist contains destationpointcoordinates");

      }
    else {
      midpointlist.add(destationpointcoordinates);
    }
    //print("Here is your starting point----" + startingpoint.toString());
    //print("Here is your destationpoint point----" + destationpoint.toString());
    //print("Here is your midpointlist point---" + midpointlist.toString());
    //print("from address:"+routefromaddress);
    //print("addressList:------------"+addressList.toString());
      String fromAdd=routefromaddress;

    *//* var arrOfStr = routefromaddress.split(",", 2);
     String b="";
    for (String a in arrOfStr){
      //print("fromAddress a-----"+a);
      b=a;
    }*//*

    //print("fromAddress-----"+fromAdd);
    // midpointlist.forEach((element) {
    //   midlatitude = element['latitude'];
    //   midlongitude = element['longitude'];
    // });

    //! Markers are addeddd----------------
    String Str="BCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ";
    String address;
    String firstChar;
    for (int i = 0; i < midpointlist.length; i++) {
      firstChar=Str.characters.elementAt(i);
      //print ("firstChar = "+firstChar);

      address=addressList.elementAt(i);
      int j = i + 1;


     *//* var m1 = Marker(
          markerId: const MarkerId("driverMarker"),
          position:  LatLng(
              midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),
          icon: //BitmapDescriptor.defaultMarker,
          await BitmapDescriptor.fromAssetImage(
          const ImageConfiguration(
          devicePixelRatio: 2.0, size: Size(25, 25)),
    'assets/letter_aaa.png'),

    );
      _markers.add(m1);
*//*
      markers.addLabelMarker(LabelMarker(
        label: firstChar,
        markerId: MarkerId(i.toString()),
        position: LatLng(
            midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),
        backgroundColor: Colors.red,
        infoWindow:  InfoWindow(
            title: "${address}"
        ),
        icon:
        BitmapDescriptor.defaultMarker,
      )).then((value) {
        setState(() {});
      },
      );

     *//*
      markers.add(
        Marker(
          markerId: MarkerId(i.toString()),
          infoWindow: InfoWindow(title: "MidPoint ${j}"),
          position: LatLng(
              midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),

        ),
      );*//*
    }

    markers.addLabelMarker(LabelMarker(
      label: "A",
      markerId: MarkerId("Route:"+routefromaddress.toString()),
      position: LatLng(
          fromlatitude!, fromlongitude!),
      backgroundColor: Colors.red,
      infoWindow:
      InfoWindow(
      title: '${fromAdd.toString()}',

      //  snippet: '${fromAdd.toString()}',
      ),
      icon:
      BitmapDescriptor.defaultMarker,
    )).then((value) {

      setState(() {});
    },
    );*/
    addRoute();
    //getDirections();
    _mainBloc = BlocProvider.of(context);
    setState(() {});


    super.initState();
    getmarker(0);
  }
  double degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  double calculateAngle(double lat1, double lon1, double lat2, double lon2) {
    double dLat = degreesToRadians(lat2 - lat1);
    double dLon = degreesToRadians(lon2 - lon1);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(degreesToRadians(lat1)) * cos(degreesToRadians(lat2)) *
            sin(dLon / 2) * sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    double angle = c * 180 / pi;

    return angle*100;
  }


  List<LatLng> jsts2googleMaps(geometry) {
    var coordArray = geometry.getCoordinates();
    List<LatLng> GMcoords = [];
    for (var i = 0; i < coordArray.length; i++) {
      GMcoords.add(LatLng(coordArray[i].x, coordArray[i].y));
    }
    return GMcoords;
  }

  List<jts.Coordinate> googleMaps2JTS(List<LatLng> boundaries) {
    List<jts.Coordinate> coordinates = [];
    int length = 0;
    if (boundaries != null && boundaries.length != null) {
      length = boundaries.length;
    } else if (boundaries != null && boundaries.length != null) {
      length = boundaries.length;
    }
    for (int i = 0; i < length; i++) {
      if (boundaries.length != null) {
        coordinates.add(jts.Coordinate(boundaries.elementAt(i).latitude, boundaries.elementAt(i).longitude));
      } else if (boundaries.length != null) {
        coordinates.add(jts.Coordinate(boundaries.elementAt(i).latitude, boundaries.elementAt(i).longitude));
      }
    }
    return coordinates;
  }
  routemake(List<LatLng> overviewPath, double totaldistance)

  {
          //print("Total Distance-----------"+totaldistance.toString());

          totaldistance = totaldistance / 1000.0;

          //print("Total Distance 22-----------"+totaldistance.toString());

          if (totaldistance < 25) {
            totaldistance = .0 + totaldistance;
          }
          else if (totaldistance > 25 && totaldistance < 100) {
            totaldistance = .0 + totaldistance;
          }
          else {
            totaldistance = 2.0 + totaldistance;
          }
          //// Convert the distance to box around the route from miles to km
          totaldistance = totaldistance * 1.609344;
          var distance = totaldistance / 111.12;// Roughly 2km distence arround the route

          //print("distance-----------"+distance.toString());

          var overviewPathGeo = [];
          for (var i = 0; i < overviewPath.length; i++) {
            overviewPathGeo.add([overviewPath[i].longitude, overviewPath[i].latitude]);
          }
          //print("overviewPathGeo------------"+overviewPathGeo.length.toString());
      // var distance = 10 / 111.12;// Roughly 10km
          var distance1 = 2 / 111.12;
          var geoInput = {
            'type': 'LineString',
            'coordinates': overviewPathGeo
          };
          List<jts.Coordinate> geoInputJTS = googleMaps2JTS(overviewPath);
          //print("geoInputJTS------------"+geoInputJTS.length.toString());
          var geometryFactory = jts.GeometryFactory.defaultPrecision();
          var shell = geometryFactory.createLineString(geoInputJTS);
          //    //print("shell------------"+shell.points.getCoordinate(1).toString());
          //print("shell Size ------------"+shell.points.size().toString());

          var polygon = shell.buffer(distance);
          //print("polygon------------"+polygon.toString());

          var oLanLng = [];
          var oCoordinates = polygon.getCoordinates();

          //   eexteriorRing.getCoordinates();
          for (var i = 0; i < oCoordinates.length; i++) {
            var oItem = oCoordinates[i];
            oLanLng.add(LatLng(oItem.y, oItem.x));
          }

          //print(oLanLng.length.toString());
          //  _polygons.clear();
          _polygons.add(Polygon(
            polygonId: PolygonId('polygon11111111111111111'),
            points: jsts2googleMaps(polygon),
            strokeWidth: 3,
            strokeColor: Colors.black,
            fillColor: Colors.black26,
            //.withOpacity(0.3),
          ));
          /*  if (routePolygon != null && routePolygon.setMap != null)
                routePolygon.setMap(null);
              routePolygon = Polygon(jsts2googleMaps(polygon));
              routePolygon.map = map;*/




  }


 /* getAroundLatLong()
  {
    List<double> latList=[];
    List<LatLng> LatlongList=[];
    List<LatLng> pointssLeft = [];
    List<LatLng> pointssRight = [];
    int length=addPolygonLatlongList.length;
    double mid=length/2;
    int midValue=mid.toInt();
    //print("addPolygonLatlongList-------->>>>"+addPolygonLatlongList.length.toString());
    LatLng center =addPolygonLatlongList.elementAt(midValue);
    int i=160;
    //drawRoutePolygon(50000,center,i);
    double radius=0.002;

    *//*for(int i=0;i<1;i++)
     {
       LatLng latlongg=addPolygonLatlongList.elementAt(i);
       List<LatLng> pointss = [];//final-75 180
       //final-75 180



       for (int i = 0; i < 360; i += 90) {
         double lat = latlongg.latitude + radius * cos(i * pi / 180);
         double lng = latlongg.longitude + radius * sin(i * pi / 180);
         pointss.add(LatLng(lat, lng));
         LatlongList.add(LatLng(lat, lng));

        setState(() {
          _markers.add( Marker(
            //add first marker
              markerId:
              MarkerId("Location${i}"),
              position: LatLng(lat, lng),//position of marker
              //  infoWindow: InfoWindow(title: "${i}"),
              icon:BitmapDescriptor.defaultMarker,
              infoWindow:
              InfoWindow(
                title: 'Location ${i}',
              )
          ));
        });
         if(i==0 ||i==270)
         {
           pointssLeft.add(LatLng(lat, lng));
         }
         else
         {
           pointssRight.add(LatLng(lat, lng));
         }


       }

       //print("Point List Length----->>>>>>>>>>>>11111111"+pointss.length.toString());
       *//**//*   setState(() {
            _polygons.add(
              Polygon(
                polygonId: PolygonId('rectangless example${i}'),
                points:pointss,
                strokeWidth: 2,
                strokeColor: Colors.black12,
                fillColor: Colors.white10,
              ),
            );
          });*//**//*

     }*//*
    //Distance in Kilometer
    for(int i=0;i<addPolygonLatlongList.length;i++)
    {
      LatLng latlongg=addPolygonLatlongList.elementAt(i);
      List<LatLng> pointss = [];//final-75 180
      //final-75 180



      for (int i = 0; i < 360; i += 180) {
        double lat = latlongg.latitude + radius * cos(i * pi / 180);
        double lng = latlongg.longitude + radius * sin(i * pi / 180);
        pointss.add(LatLng(lat, lng));
        LatlongList.add(LatLng(lat, lng));
        if(i==0)
        {
          pointssLeft.add(LatLng(lat, lng));

        }
        else{
          pointssRight.add(LatLng(lat, lng));
        }


      }

      *//* double distanceInMeters = Geolocator.distanceBetween(latlongg.latitude,latlongg.longitude,
              pointss.elementAt(2).latitude,pointss.elementAt(2).longitude);
          double distanceInKilometers = distanceInMeters / 1000;
          //print("distanceInKilometers----===="+distanceInKilometers.toString());
*//*
      //print("Point List Length----->>>>>>>>>>>>22222222"+pointss.length.toString());
      *//*   setState(() {
            _polygons.add(
              Polygon(
                polygonId: PolygonId('rectangless example${i}'),
                points:pointss,
                strokeWidth: 2,
                strokeColor: Colors.black12,
                fillColor: Colors.white10,
              ),
            );
          });*//*

    }

    addPolyLines(pointssLeft);
    addPolyLiness(pointssRight);

    LatLng left=pointssLeft.first;
    LatLng right=pointssRight.first;
    List<LatLng> twoLatLng=[];
    List<LatLng> twoLatLngwhitePoly=[];
    twoLatLng.add(left);
    for(int i=1;i<2;i++)
    {
      LatLng latlongg=addPolygonLatlongList.first;
      LatLng latlonggsecond=addPolygonLatlongList.elementAt(1);

      //print("latlongg--"+latlongg.latitude.toString()+","+latlongg.longitude.toString());
      //print("latlonggsecond--"+latlonggsecond.latitude.toString()+","+latlonggsecond.longitude.toString());

      List<LatLng> pointss = [];//final-75 180
      //final-75 180
      double angle = calculateAngle(latlongg.latitude, latlongg.longitude, latlonggsecond.latitude, latlonggsecond.longitude);
      //Angle between the two points: 0.0037105998496224308 degrees(second point is right to first)
      // 0.000091977623588305 above same //0.0002236216643831369 degrees
      //print('Angle between the two points: $angle degrees');
      for (int i = 180; i < 360; i += 1) {
        double lat = latlongg.latitude + radius * cos(i * pi / 180);
        double lng = latlongg.longitude + radius * sin(i * pi / 180);
        pointss.add(LatLng(lat, lng));
        twoLatLng.add(LatLng(lat, lng));
        // LatlongList.add(LatLng(lat, lng));
        *//*  setState(() {
           _markers.add( Marker(
             //add first marker
               markerId:
               MarkerId("Loc${i}"),
               position: LatLng(lat, lng),//position of marker
               //  infoWindow: InfoWindow(title: "${i}"),
               icon:BitmapDescriptor.defaultMarker,
               infoWindow:
               InfoWindow(
                 title: 'Loc${i}',
               )
           ));
         });*//*

      }
      //print("Point List Length----->>>>>>>>>>>>"+pointss.length.toString());
    }
    //print("pointssRight--"+pointssRight.length.toString());

    //print("pointssLeft--"+pointssLeft.length.toString());


    twoLatLng.add(right);

    addPolyLinesss(twoLatLng);

    LatLng left1=twoLatLng.first;
    LatLng right1=twoLatLng.last;
    twoLatLngwhitePoly.add(left1);

    twoLatLngwhitePoly.add(right1);

    addPolyLinewhite(twoLatLngwhitePoly);
    double midpointLat = (left.latitude + right.latitude) / 2;
    double midpointLon = (left.longitude + right.longitude) / 2;

    //print('Midpoint Latitude: $midpointLat');
    //print('Midpoint Longitude: $midpointLon');
    *//*  setState(() {
       _markers.add( Marker(
         //add first marker
           markerId:
           MarkerId("MidLocation"),
           position: LatLng(midpointLat, midpointLon),//position of marker
           //  infoWindow: InfoWindow(title: "${i}"),
           icon:BitmapDescriptor.defaultMarker,
           infoWindow:
           InfoWindow(
             title: 'Location Mid',
           )
       ));
     });*//*




    //addRoutePolygon(LatlongList);


  }
*/
  addRoutePolygon(List<LatLng> polygonDrawLatLngList){
    _polygons.add(Polygon(
      polygonId: PolygonId('polygon_iddq'),
      points: polygonDrawLatLngList,
      strokeWidth: 2,
      strokeColor: Colors.black,
      fillColor: Colors.blue.withOpacity(0.3),
    ));
//  addPolyLine(polygonDrawLatLngList);

  }
  addRoutePolygonn(List<LatLng> polygonDrawLatLngList){
    _polygons.add(Polygon(
      polygonId: PolygonId('polygon_idd'),
      points: polygonDrawLatLngList,
      strokeWidth: 2,
      strokeColor: Colors.green,
      fillColor: Colors.blue.withOpacity(0.3),
    ));
//  addPolyLine(polygonDrawLatLngList);

  }
  addRoute() async {




    addressList = midaddress.split('\$');
    for (String address in addressList) {

      //print("address-----:"+address);

    }
    //print(fromlatitude.toString() + fromlongitude.toString());
    // LatLng midpoint = LatLng(midlatitude!, midlongitude!);
//midpointlist.clear();
    markers.clear();
    getsteps1();

    track = false;
    steps = false;
    //  containerselected = true;
    LatLng startingpoint = LatLng(fromlatitude!, fromlongitude!);
    LatLng destationpoint = LatLng(tolatitude!, tolongitude!);
    Map<String, double> destationpointcoordinates = {
      "latitude": tolatitude!,
      "longitude": tolongitude!
    };

    bool doesItContainValue(var tolatitude,var tolongitude)
    {
      return midpointlist.any((element) => element.values.contains(tolatitude)) &&  midpointlist.any((element) => element.values.contains(tolongitude));
    }
    bool a= doesItContainValue(tolatitude,tolongitude);
    //print("aa======================="+a.toString());
    addressList.add(routetoaddress);

    if(a==true)
    {
      //print("midpointlist contains destationpointcoordinates");

    }
    else {
      midpointlist.add(destationpointcoordinates);
    }
    //print("Here is your starting point----" + startingpoint.toString());
    //print("Here is your destationpoint point----" + destationpoint.toString());
    //print("Here is your midpointlist point---" + midpointlist.toString());
    //print("from address:"+routefromaddress);
    //print("addressList:------------"+addressList.toString());
    String fromAdd=routefromaddress;

    /* var arrOfStr = routefromaddress.split(",", 2);
     String b="";
    for (String a in arrOfStr){
      //print("fromAddress a-----"+a);
      b=a;
    }*/
    /* addPolygonLatlongList.add(LatLng(
          fromlatitude!, fromlongitude!));*/
    //print("fromAddress-----"+fromAdd);
    // midpointlist.forEach((element) {
    //   midlatitude = element['latitude'];
    //   midlongitude = element['longitude'];
    // });
    //! Markers are addeddd----------------
    //print("midpointlist.length----------->>>>>>>>"+midpointlist.length.toString());
    String Str="BCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ";
    String address;
    String firstChar;
    for (int i = 0; i < midpointlist.length; i++) {
      /*  LatLng Latlongforpolygon=LatLng(
            midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!);
       addPolygonLatlongList.add(Latlongforpolygon);
*/
      firstChar=Str.characters.elementAt(i);
      //print ("firstChar = "+firstChar);

      address=addressList.elementAt(i);
      int j = i + 1;


      /*  markers.addLabelMarker(LabelMarker(
          label: firstChar,
          markerId: MarkerId(i.toString()),
          position: LatLng(
              midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),
          backgroundColor: Colors.red,
          infoWindow:  InfoWindow(
              title: "${address}"
          ),
          icon:
          BitmapDescriptor.defaultMarker,
        )).then((value) {
          setState(() {});
        },
        );
*/


      if(firstChar=="B"){
        //print("B------------------");
        var m2=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position:LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),
            icon:// BitmapDescriptor.defaultMarker
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),

                'assets/letter_fina_b.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );

        _markers.add(m2);
      }
      else if(firstChar=="C"){
        //print("c------------------");

        var m3=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_c.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );

        _markers.add(m3);
      }
      else if(firstChar=="D"){
        //print("D------------------");

        var m4=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position:  LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_d.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m4);
      }
      else if(firstChar=="E"){
        //print("E------------------");

        var m5=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_e.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m5);
      }
      else if(firstChar=="F"){
        //print("F------------------");

        var m6=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_f.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m6);
      }
      else if(firstChar=="G"){
        var  m7=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position:  LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_g.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m7);

      }
      else if(firstChar=="H"){
        var m8=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position:  LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_h.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m8);

      }
      else if(firstChar=="I"){
        var m9=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_i.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m9);

      }
      else if(firstChar=="J"){
        var m10=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_j.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m10);

      }
      else if(firstChar=="K"){
        var m11=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_k.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m11);

      }
      else if(firstChar=="L"){
        var m12=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_l.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m12);

      }
      else if(firstChar=="M"){
        var m13=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_m.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m13);

      }
      else if(firstChar=="N"){
        var m14=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_n.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m14);

      }
      else if(firstChar=="O"){
        var m15=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_o.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m15);

      }
      else if(firstChar=="P"){
        var m16=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_p.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m16);

      }
      else if(firstChar=="Q"){
        var m17=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_q.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m17);

      }
      else if(firstChar=="R"){
        var m18=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_r.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m18);

      }
      else if(firstChar=="S"){
        var m19=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_s.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m19);

      }
      else if(firstChar=="T"){
        var m20=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_t.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m20);

      }
      else if(firstChar=="U"){
        var m21=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_u.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m21);

      }
      else if(firstChar=="V"){
        var m22=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_v.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m22);

      }
      else if(firstChar=="W"){
        var m23=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_w.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m23);

      }
      else if(firstChar=="X"){
        var m24=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_x.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m24);

      }
      else if(firstChar=="Y"){
        var m25=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position: LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_y.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m25);

      }
      else if(firstChar=="Z"){
        var m26=Marker(
            markerId:
            MarkerId("${i}.toString()"),
            position:LatLng(
                midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),//position of marker
            icon:
            await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(20, 20)),
                'assets/letter_final_z.png'),
            infoWindow:
            InfoWindow(
              title: "${address}"
              //snippet:"Address: "+addressToLatLong.toString()
              ,)
        );
        _markers.add(m26);

      }
      else{
        //print("Else part");

      }
    }

    /* markers.addLabelMarker(LabelMarker(
        label: "A",
        markerId: MarkerId("Route:"+routefromaddress.toString()),
        position: LatLng(
            fromlatitude!, fromlongitude!),
        backgroundColor: Colors.red,
        infoWindow:
        InfoWindow(
          title: '${fromAdd.toString()}',

          //  snippet: '${fromAdd.toString()}',
        ),
        icon:
        BitmapDescriptor.defaultMarker,
      )).then((value) {

        setState(() {});
      },
      );*/

    var m1=Marker(
      //add first marker
        markerId:
        MarkerId("toLocation"),
        position: LatLng(
            fromlatitude!, fromlongitude!),//position of marker
        //  infoWindow: InfoWindow(title: "${i}"),
        icon: //BitmapDescriptor.defaultMarker
        await BitmapDescriptor.fromAssetImage(
            const ImageConfiguration(
                devicePixelRatio: 1.0, size: Size(20, 20)),

            'assets/letter_finala.png'),
        infoWindow:
        InfoWindow(
          title: '${fromAdd.toString()}',
          //    snippet:"Address: "+startAdd.toString()
        )
    );
    _markers.add(m1);
  }
  getmarker(int flag) {
    if (flag == 1) {
      setState(() async {
        for (int i = 0; i < searchliveTrackingResponse.length; i++) {
          // Uint8List markerIconrunning =
          //       await _getBytesFromAsset("assets/running_car.png", 85);
          //        Uint8List markerIconstop =
          //       await _getBytesFromAsset("assets/stop_car.png", 85);
          //       Uint8List markerIconincative =
          //       await _getBytesFromAsset("assets/inactive_car.png", 85);
          runningstatus = searchliveTrackingResponse[i].vehicleStatus;
          drivername = searchliveTrackingResponse[i].driverName;
          datetime = searchliveTrackingResponse[i].date;
          timeforVehicle= searchliveTrackingResponse[i].time;
          address = searchliveTrackingResponse[i].address;
          lat = searchliveTrackingResponse[i].latitude;
          lng = searchliveTrackingResponse[i].longitude;
          speedlimit = searchliveTrackingResponse[i].speedLimit;
          speed = searchliveTrackingResponse[i].speed;
          distancetravel = searchliveTrackingResponse[i].distancetravel;
          ignition = searchliveTrackingResponse[i].ignition;
          noOfSatelite=searchliveTrackingResponse[i].noOfSatelite;

          var m101=Marker(
            //add second marker
            markerId: MarkerId(showLocation.toString()),
            position: LatLng(
                double.parse(searchliveTrackingResponse[i].latitude!),
                double.parse(searchliveTrackingResponse[i]
                    .longitude!)), //position of marker
            infoWindow: InfoWindow(
              //popup info
                title: searchliveTrackingResponse[i].driverName,
                snippet: searchliveTrackingResponse[i].vehicleRegNo,
                onTap: () {
                  //print("marker click");
                  /* Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child: MoveMarkerScreen(


                                  ))));*/
                }),
            icon: await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(10, 10)),
                searchliveTrackingResponse[i].vehicleStatus == 'Stop'
                    ? 'assets/stop_car.png'
                    : searchliveTrackingResponse[i].vehicleStatus == 'Running'
                    ? 'assets/running_car.png'
                    : searchliveTrackingResponse[i].vehicleStatus == 'Idle'
                    ? 'assets/idle_car.png'
                    : 'assets/inactive_car.png'), //Icon for Marker
          );

          _markers.add(m101);
          markers.add(Marker(
            //add second marker
            markerId: MarkerId(showLocation.toString()),
            position: LatLng(
                double.parse(searchliveTrackingResponse[i].latitude!),
                double.parse(searchliveTrackingResponse[i]
                    .longitude!)), //position of marker
            infoWindow: InfoWindow(
              //popup info
                title: searchliveTrackingResponse[i].driverName,
                snippet: searchliveTrackingResponse[i].vehicleRegNo,
                onTap: () {
                  //print("marker click");
                  /* Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child: MoveMarkerScreen(


                                  ))));*/
                }),
            icon: await BitmapDescriptor.fromAssetImage(
                const ImageConfiguration(
                    devicePixelRatio: 1.0, size: Size(10, 10)),
                searchliveTrackingResponse[i].vehicleStatus == 'Stop'
                    ? 'assets/stop_car.png'
                    : searchliveTrackingResponse[i].vehicleStatus == 'Running'
                    ? 'assets/running_car.png'
                    : searchliveTrackingResponse[i].vehicleStatus == 'Idle'
                    ? 'assets/idle_car.png'
                    : 'assets/inactive_car.png'), //Icon for Marker
          ));
          mapController?.animateCamera(CameraUpdate.newCameraPosition(
              CameraPosition(
                  target: LatLng(
                      double.parse(searchliveTrackingResponse[i].latitude!),
                      double.parse(searchliveTrackingResponse[i].longitude!)),
                  zoom: 17)));
        }
      });
    }
  }
  bool steps = false;
  List<String> directions = [];
  List<String> turnsList = [];
  //! getData-------------------------
  getdata() async {

    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");
    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);

    String? mapKey = await storage.read(key: 'GoogleMapApiKey');
    googleMapApiKey=mapKey!;
    //print("googleMapApiKey----"+googleMapApiKey.toString());

    String? userNamee = await storage.read(key: 'Username');
    userName=userNamee!;


/*
    sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
    }
    if (sharedPreferences.getInt("BranchId") != null) {
      branchId = sharedPreferences.getInt("BranchId")!;
      //print("branchId :: "+branchId.toString());
    }
    if (sharedPreferences.getInt("VendorId") != null) {
      vendorId = sharedPreferences.getInt("VendorId")!;
      //print("VendorId :: "+vendorId.toString());

    }
    if (sharedPreferences.getString("GoogleMapApiKey") != null) {
      googleMapApiKey = sharedPreferences.getString("GoogleMapApiKey")!;
    }
    //print("googleMapApiKey--................--"+googleMapApiKey.toString());
    if (sharedPreferences.getString("Username") != null) {
      userName = sharedPreferences.getString("Username")!;
    }*/
    if (token != "") {
      _mainBloc.add(VehicleVSrNoEvent(token: token, vendorId:vendorId , branchId: branchId));
    }
    setState(() {
      textselected="Select Vehicle";
      googlesteps="";
      runningstatus="";
      drivername="";
      datetime="";
      timeforVehicle="";
      address="";
      lat="";
      lng="";
      speedlimit="";
      speed="";
      distancetravel="";
      noOfSatelite="";
      ignition="";
    });
  }

//! Adding steps------------------
  List<Map<String, dynamic>> stepsList = [];
  List<stepdirection.Waypoint> waypoints = midpointlist
      .map((point) => stepdirection.Waypoint(
    value: "${point['latitude']},${point['longitude']}",
  ))
      .toList();
  getsteps() async {
    Map<String, double> coordinatesListtt = {
      "latitude": fromlatitude!,
      "longitude": fromlongitude!
    };
    coordinatesListForSteps.add(coordinatesListtt);
    for(int i=0;i<coordinatesList.length;i++) {
      coordinatesListForSteps.add(coordinatesList[i]);

    }
    // //print("coordinatesListForSteps--------------" +
    //   coordinatesListForSteps.toString());

    for(int i=0;i<coordinatesList.length;i++) {
      // coordinatesListForSteps.add(coordinatesList[i]);
      // //print("coordinatesListForSteps--------------" +
      //   coordinatesListForSteps.toString());
      // //print("coordinatesListForSteps--------------keys" + coordinatesList.elementAt(i).keys.toString());
      // //print("coordinatesListForSteps--------------values" +coordinatesList.elementAt(i).values.toString());
      String coordinate=coordinatesList.elementAt(i).values.toString();
      String coordinate1 = coordinate.replaceAll("(","");
      String coordinate2 = coordinate1.replaceAll(")","");

      //    //print("coordinate1"+coordinate2.toString());
      List<String> LatLongList=coordinate2.split(",");
      String latitudeForStep=LatLongList[0];
      String longitudeForStep=LatLongList[1];

      //  //print("latitudeForStep:======"+latitudeForStep.toString());
      //  //print("longitudeForStep:======"+longitudeForStep.toString());
      /*    for(int i=0;i<coordinatesListForSteps.length;i++) {
        //print("coordinatesListForSteps keys" + coordinatesListForSteps.elementAt(i).keys.toString());
        //print("coordinatesListForSteps--------------values" +coordinatesListForSteps.elementAt(i).values.toString());
        String coordinate=coordinatesListForSteps.elementAt(i).values.toString();
        String coordinate1 = coordinate.replaceAll("(","");
        String coordinate2 = coordinate1.replaceAll(")","");

        //print("coordinate1----------"+coordinate2.toString());
        List<String> LatLongList=coordinate2.split(",");
        String latitudeForStep1=LatLongList[0];
        String longitudeForStep1=LatLongList[1];

        //print("latitudeForStep1:----------"+latitudeForStep1.toString());
        //print("longitudeForStep1:---------"+longitudeForStep1.toString());
*/


      final googledirections = stepdirection.GoogleMapsDirections(
          apiKey: googleMapApiKey);
      final response = await googledirections.directionsWithLocation(
          stepdirection.Location(lat:fromlatitude!, lng: fromlongitude!),
          stepdirection.Location(lat: double.parse(latitudeForStep), lng: double.parse(longitudeForStep)!),
          travelMode: stepdirection.TravelMode.driving,
          waypoints: waypoints
      );

      if (response.isOkay) {
        final steps = response.routes.first.legs.expand((leg) => leg.steps);
//double totalDistance = response.routes.first.legs.fold(0, (sum, leg) => sum! + (leg.distance.value as int).toInt()) / 1000;
        double totalDistance = response.routes.first.legs.fold<double>(
            0, (sum, leg) => sum + (leg.distance.value ?? 0) / 1000);
        int totalTimeInSeconds = response.routes.first.legs
            .fold(0, (sum, leg) => sum + (leg.duration.value as int));

        setState(() {
          // distance = totalDistance / 1000; // convert to kilometers
          time = totalTimeInSeconds ~/ 60;
          hour = time ~/ 60;
          min = time % 60;
          /*   //print("here is your steps and time of the Api---------->" +
            waypoints.toString() +
            "-------------->" +
            min.toString());*/
        });
        stepsList.add({"instruction": routefromaddress, "icon":"assets/markerimage.png"});

        // convert to minutes
        steps.forEach((step) {
          String instruction =
          step.htmlInstructions.replaceAll(RegExp(r'<[^>]*>'), '');
          String icon;
          switch (step.maneuver) {
            case "turn-left":
              icon = "assets/left.png";
              break;
            case "turn-right":
              icon = "assets/right.png";
              break;
            default:
              icon = "assets/straight.png";
              break;
          }
          stepsList.add({"instruction": instruction, "icon": icon});
          // //print("stepList--------"+stepsList.toString());
        });
        stepsList.add({"instruction": routetoaddress, "icon":"assets/markerimage.png"});

        setState(() {});
      } else {
        //print('Error getting directions: ${response.errorMessage}');
      }}
    //}
  }

  List<Map<String, dynamic>> stepsList1 = [];
  List<stepdirection.Waypoint> waypoints1 = midpointlist
      .map((point) => stepdirection.Waypoint(
    value: "${point['latitude']},${point['longitude']}",
  ))
      .toList();
  getsteps1() async {
    addPolygonLatlongList.clear();
    List<String> midAddressAdress=[];
    completeAddressList.clear();

    completeAddressList.add(routefromaddress);
    midAddressAdress = midaddress.split('\$');
    for (String address in midAddressAdress) {

      //  //print("address-----:"+address);
      completeAddressList.add(address.toString());

    }
    completeAddressList.add(routetoaddress);

    //print("Complete Address-------------"+completeAddressList.toString());


    coordinatesListForSteps1.clear();
    Map<String, double> coordinatesListtt = {
      "latitude": fromlatitude!,
      "longitude": fromlongitude!
    };
    coordinatesListForSteps1.add(coordinatesListtt);
    for(int i=0;i<coordinatesList.length;i++) {
      coordinatesListForSteps1.add(coordinatesList[i]);

    }
    //print("coordinatesListForSteps--------------" +
      //  coordinatesListForSteps1.toString());

    //-----------------------------------------------------------------


    for(int i=0;i<completeAddressList.length;i++)
    {
      //print("Complete Address element-------------"+completeAddressList[i]);
      for(int j=i;j<coordinatesListForSteps1.length;j++) {
      /*  //print("coordinatesListForSteps--------------keys" +
            coordinatesListForSteps1
                .elementAt(j)
                .keys
                .toString());
        //print("coordinatesListForSteps--------------values" +
            coordinatesListForSteps1
                .elementAt(j)
                .values
                .toString());*/
        String coordinate = coordinatesListForSteps1
            .elementAt(j)
            .values
            .toString();
        String coordinate1 = coordinate.replaceAll("(", "");
        String coordinate2 = coordinate1.replaceAll(")", "");

        //print("coordinate1" + coordinate2.toString());
        List<String> LatLongList = coordinate2.split(",");
        String latitudeForStep = LatLongList[0];
        String longitudeForStep = LatLongList[1];

        //print("latitudeForStep:======" + latitudeForStep.toString());
        //print("longitudeForStep:======" + longitudeForStep.toString());

        for (int k = j; k < coordinatesList.length; k++) {

         /* //print("coordinatesListForSteps--------------values" +
              coordinatesList
                  .elementAt(k)
                  .values
                  .toString());*/
          String coordinate11 = coordinatesList
              .elementAt(k)
              .values
              .toString();
          String coordinate22 = coordinate11.replaceAll("(", "");
          String coordinate33 = coordinate22.replaceAll(")", "");

          //print("coordinate1" + coordinate33.toString());
          List<String> LatLongList1 = coordinate33.split(",");
          String latitudeForStep1 = LatLongList1[0];
          String longitudeForStep1 = LatLongList1[1];

          //print("latitudeForStep:======" + latitudeForStep1.toString());
          //print("longitudeForStep:======" + longitudeForStep1.toString());

          final googledirections = stepdirection.GoogleMapsDirections(
              apiKey: googleMapApiKey);
          final response = await googledirections.directionsWithLocation(
              stepdirection.Location(lat: double.parse(latitudeForStep)!,
                  lng: double.parse(longitudeForStep)!),
              stepdirection.Location(lat: double.parse(latitudeForStep1),
                  lng: double.parse(longitudeForStep1)!),
              travelMode: stepdirection.TravelMode.driving
            //waypoints: waypoints1
          );

          if (response.isOkay) {
            dynamic directions = response.routes[0].overviewPolyline.points;
            //["routes"][0]["overview_polyline"]['points'];
            PolylinePoints points = new PolylinePoints();
            List<PointLatLng> result = points.decodePolyline(directions);
            //print("result length------>>>"+result.length.toString());
            List<LatLng> po = [];
            result.forEach((f) {
              po.add(LatLng(f.latitude, f.longitude));
              addPolygonLatlongList.add(LatLng(f.latitude, f.longitude));
            });

            //print("po length------>>>"+po.length.toString());

            /*addPolyLine(addPolygonLatlongList);
          //print(" addPolyLine(addPolygonLatlongList)---------"+addPolygonLatlongList.length.toString());
           getAroundLatLong();
*/

            final steps = response.routes.first.legs.expand((leg) => leg.steps);
//double totalDistance = response.routes.first.legs.fold(0, (sum, leg) => sum! + (leg.distance.value as int).toInt()) / 1000;
            double totalDistance = response.routes.first.legs.fold<double>(
                0, (sum, leg) => sum + (leg.distance.value ?? 0) / 1000);
            int totalTimeInSeconds = response.routes.first.legs
                .fold(0, (sum, leg) => sum + (leg.duration.value as int));

            totaldistance+=totalDistance;

            //print("totaldistance=========="+totaldistance.toString());
            setState(() {
              distance = totalDistance / 1; // convert to kilometers
              time = totalTimeInSeconds ~/ 60;
              hour = time ~/ 60;
              min = time % 60;
              //print("here is your steps and time of the Api---------->" +
             /*     waypoints1.toString() +
                  "-------------->" +
                  min.toString()
                  +"------distance:---------->"+distance.toString()
              );*/
            });
            stepsList1.add({
              "instruction": completeAddressList[i],
              "icon": "assets/markerimage.png"
            });
            if(hour==0){
              stepsList1.add({
                "instruction":
                distance.toStringAsFixed(2) +
                    " km" +
                    " "
                        "About " +
                    " " +
                    min.toString() +" "+
                    "mins",
                "icon": "assets/whiteimage.jpg"
              });
            }else {
              stepsList1.add({
                "instruction":
                distance.toStringAsFixed(1) +
                    " km" +
                    " "
                        "About " +
                    hour.toString() +
                    " hrs" +
                    " " +
                    min.toString() +
                    " mins",
                "icon": "assets/whiteimage.jpg"
              });
            }
            // convert to minutes
            steps.forEach((step) {
              String instruction =
              step.htmlInstructions.replaceAll(RegExp(r'<[^>]*>'), '');
              String icon;
              switch (step.maneuver) {
                case "turn-left":
                  icon = "assets/left.png";
                  break;
                case "turn-right":
                  icon = "assets/right.png";
                  break;
                default:
                  icon = "assets/straight.png";
                  break;
              }
              stepsList1.add({"instruction": instruction, "icon": icon});
              // //print("stepList--------"+stepsList.toString());
            });
            /* stepsList1.add({
             "instruction": completeAddressList[i + 1],
             "icon": "assets/markerimage.png"
           });
*/
            setState(() {});
            break;
//continue;
          } else {
            //print('Error getting directions: ${response.errorMessage}');
          }
        }
        break;
        //  continue;
      }
      /*stepsList1.add({
         "instruction": routetoaddress,
         "icon": "assets/markerimage.png"
       });*/
      //print("completeAddressList[i]"+i.toString());
      //print("completeAddressList.length-"+completeAddressList.length.toString());

      if(i==completeAddressList.length-1)
      {
        //print("if block..");

        stepsList1.add({
          "instruction": routetoaddress,
          "icon": "assets/markerimage.png"
        });
      }
      else{
        //print("else block..");
      }
      continue;

    }
    routemake(addPolygonLatlongList,totaldistance);
    // @@@
    addPolyLine(addPolygonLatlongList);

    //print(" addPolyLine(addPolygonLatlongList)---------"+addPolygonLatlongList.length.toString());
    // getAroundLatLong();

    /* for(int i=0;i<coordinatesList.length;i++) {
      // coordinatesListForSteps.add(coordinatesList[i]);
      // //print("coordinatesListForSteps--------------" +
      //   coordinatesListForSteps.toString());
      //print("coordinatesListForSteps--------------keys" + coordinatesList.elementAt(i).keys.toString());
      //print("coordinatesListForSteps--------------values" +coordinatesList.elementAt(i).values.toString());
      String coordinate=coordinatesList.elementAt(i).values.toString();
      String coordinate1 = coordinate.replaceAll("(","");
      String coordinate2 = coordinate1.replaceAll(")","");

      //print("coordinate1"+coordinate2.toString());
      List<String> LatLongList=coordinate2.split(",");
      String latitudeForStep=LatLongList[0];
      String longitudeForStep=LatLongList[1];

      //print("latitudeForStep:======"+latitudeForStep.toString());
      //print("longitudeForStep:======"+longitudeForStep.toString());



      final googledirections = stepdirection.GoogleMapsDirections(

      final response = await googledirections.directionsWithLocation(
          stepdirection.Location(lat:fromlatitude!, lng: fromlongitude!),
          stepdirection.Location(lat: double.parse(latitudeForStep), lng: double.parse(longitudeForStep)!),
          travelMode: stepdirection.TravelMode.driving,
          waypoints: waypoints1
      );

      if (response.isOkay) {
        final steps = response.routes.first.legs.expand((leg) => leg.steps);
//double totalDistance = response.routes.first.legs.fold(0, (sum, leg) => sum! + (leg.distance.value as int).toInt()) / 1000;
        double totalDistance = response.routes.first.legs.fold<double>(
            0, (sum, leg) => sum + (leg.distance.value ?? 0) / 1000);
        int totalTimeInSeconds = response.routes.first.legs
            .fold(0, (sum, leg) => sum + (leg.duration.value as int));

        setState(() {
          // distance = totalDistance / 1000; // convert to kilometers
          time = totalTimeInSeconds ~/ 60;
          hour = time ~/ 60;
          min = time % 60;
          //print("here is your steps and time of the Api---------->" +
              waypoints1.toString() +
              "-------------->" +
              min.toString());
        });
        stepsList1.add({"instruction": routefromaddress, "icon":"assets/markerimage.png"});

        // convert to minutes
        steps.forEach((step) {
          String instruction =
          step.htmlInstructions.replaceAll(RegExp(r'<[^>]*>'), '');
          String icon;
          switch (step.maneuver) {
            case "turn-left":
              icon = "assets/left.png";
              break;
            case "turn-right":
              icon = "assets/right.png";
              break;
            default:
              icon = "assets/straight.png";
              break;
          }
          stepsList1.add({"instruction": instruction, "icon": icon});
          // //print("stepList--------"+stepsList.toString());
        });
        stepsList1.add({"instruction": routetoaddress, "icon":"assets/markerimage.png"});

        setState(() {});
      } else {
        //print('Error getting directions: ${response.errorMessage}');
      }}*/
    //}
  }

  //! GetDirection for Polyline---------------------
  getDirections() async {
    List<LatLng> polylineCoordinates = [];
    //  addPolygonLatlongList.clear();
    List<PolylineWayPoint> polylineWayPoints = midpointlist
        .map((point) => PolylineWayPoint(
        location: "${point['latitude']},${point['longitude']}"))
        .toList();

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleMapApiKey,

      PointLatLng(fromlatitude!, fromlongitude!),
      PointLatLng(tolatitude!, tolongitude!),
      travelMode: TravelMode.walking,
      wayPoints: polylineWayPoints,
    );

    if (result.points.isNotEmpty) {
      // getsteps();
      //setState(() {});
      result.points.forEach((PointLatLng point) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
        // addPolygonLatlongList.add(LatLng(point.latitude, point.longitude));
        //  addPolygonLatlongList1.add(LatLng(point.latitude, point.longitude));

        //print("polylineCoordinates length----"+polylineCoordinates.length.toString());
      });
    } else if (result.errorMessage != null) {
      //print("Error message: ${result.errorMessage}");
    } else {
      //print(polylineWayPoints.toList().toString());
      //print("No route found");
    }
    //polulineCoordinates is the List of longitute and latidtude.
    double totalDistance = 0;
    for (var i = 0; i < polylineCoordinates.length - 1; i++) {
      double calculateDistance(lat1, lon1, lat2, lon2) {
        var p = 0.017453292519943295;
        var a = 0.5 -
            cos((lat2 - lat1) * p) / 2 +
            cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
        return 12742 * asin(sqrt(a));
      }

      List<Map<String, dynamic>> stepsList = [];
      List<stepdirection.Waypoint> waypoints = midpointlist
          .map((point) => stepdirection.Waypoint(
        value: "${point['latitude']},${point['longitude']}",
      ))
          .toList();

      totalDistance += calculateDistance(
          polylineCoordinates[i].latitude,
          polylineCoordinates[i].longitude,
          polylineCoordinates[i + 1].latitude,
          polylineCoordinates[i + 1].longitude);
    }
    //print("Total distance to calculate--------->" + totalDistance.toString());

    setState(() {
      distance = totalDistance;
      time = distance ~/ 60;
    });
// addPolyLine(polylineCoordinates);
    //print("polylineCoordinates length----"+polylineCoordinates.length.toString());

    //print("addPolygonLatlongList length----"+addPolygonLatlongList.length.toString());
    //getAroundLatLong();
  }

//! Adding Polyline--------------------------------
  addPolyLine(List<LatLng> polylineCoordinates) {
    PolylineId id = PolylineId("poly");
    Polyline polylinee = Polyline(
      polylineId: id,
      color: Colors.black87,
      points: polylineCoordinates,
      width: 4,
      patterns: [PatternItem.dash(25), PatternItem.gap(15)],
    );
 //   polylines[id] = polyline;
    polyliness.add(polylinee);
    setState(() {});
  }
//! Adding Polyline--------------------------------
/*  addPolyLines(List<LatLng> polylineCoordinates) {
    PolylineId id = PolylineId("polyy123");
    Polyline polyline = Polyline(
      polylineId: id,
      color: Colors.red,
      points: polylineCoordinates,
      width: 4,
    );
    polylines[id] = polyline;
    setState(() {});
  }*/
  addPolyLines(List<LatLng> polylineCoordinates) {
    PolylineId id = PolylineId("polyy123");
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

  addPolyLiness(List<LatLng> polylineCoordinates) {
    PolylineId id = PolylineId("polyyy321");
    Polyline polyline = Polyline(
      polylineId: id,
      color: Colors.black,
      points: polylineCoordinates,
      width: 4,
    );
    polylines[id] = polyline;
    setState(() {});
  }
  addPolyLinesss(List<LatLng> polylineCoordinates) {
    PolylineId id = PolylineId("polyyymid");
    Polyline polyline = Polyline(
      polylineId: id,
      color: Colors.black,
      points: polylineCoordinates,
      width: 4,
    );
    polylines[id] = polyline;
    setState(() {});
  }
  addPolyLinewhite(List<LatLng> polylineCoordinates) {
    PolylineId id = PolylineId("polyyymidwhite");
    Polyline polyline = Polyline(
      polylineId: id,
      color: Colors.white,
      points: polylineCoordinates,
      width: 4,
    );
    polylines[id] = polyline;
    setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: steps
          ? AppBar(
        backgroundColor: Colors.black,
        title:  Text("${routeName}"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: GestureDetector(
                onTap: () {
                  steps = false;
                  setState(() {});
                },
                child: Icon(Icons.cancel)),
          )
        ],
      )
          : null,
      body: BlocListener<MainBloc, MainState>(
        listener: (context, state) {
          //! VechileId and vechile number in flutter---------------------
          if (state is VehicleVSrNoLoadingState) {
            //print("Over speed enter in the loading sate");
            const Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is VehicleVSrNoLoadedState) {
            if (state.vehiclevsrnoresponse.data != null) {
              //print("overspeed vehicle filter data is Loaded state");
              osvfdata!.clear();
              osvfdata!.addAll(state.vehiclevsrnoresponse.data!);
              osvfdata!.removeAt(0);

              // overspeedfilter!.addAll(state.overspeedFilter.data!);
              osvfdata!.forEach((element) {
                //print("Overspeed vehicle filter element is Printed");
              });
            }
          } else if (state is VehicleVSrNoErorrState) {
            //print("Something went Wrong  data VehicleVSrNoErorrState");
            Fluttertoast.showToast(
              msg: state.msg,
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
            );
          } else if (state is SearchLiveTrackingLoadingState) {
            setState(() {

              //  _isLoading = true;
            });
          } else if (state is SearchLiveTrackingLoadedState) {
            //print("Enter in the search loaded state--------->");

            setState(() {
              searchliveTrackingResponse = state.searchliveTrackingResponse;


              // searchLiveTrackingLocation=LatLng(double.parse(state.searchliveTrackingResponse[0].latitude!), double.parse(state.searchliveTrackingResponse[0].longitude!));

              // _markerlist.clear();


              _mainBloc.add(LiveTrackingByIdEvents(
                  vendorId: vendorId,
                  branchId: branchId,
                  token: token,
                  araiNonarai: "arai" /*'nonarai'*/,
                  transactionId: state.searchliveTrackingResponse.first.transactionId));



            });
            getmarker(1);
            // //print("Your Start location is there---------->" +
            //     state.searchliveTrackingResponse[0].latitude.toString());
          } else if (state is SearchLiveTrackingErrorState) {
            setState(() {
              //  markers.clear();
            });

            Fluttertoast.showToast(
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
              msg: "Record not found for given input ...!",
            );
          }

          else if (state is VTSLiveGeofenceLoadingState) {
            //print("Enter in the  GEO loading state--------");
            setState(() {
              //     _isLoading = true;
            });
          } else if (state is VTSLiveGeofenceLoadedState) {
            setState(() {
              //  _isLoading = false;
              vtslivegeo = state.vtsLiveGeo;
            });
            geofenceDraw(vtslivegeo);
            //getAroundLatLong();
            routemake(addPolygonLatlongList, totaldistance);
            /*  centerlat = double.parse(state.vtsLiveGeo[0].circleCenterLat);
          centerlng = double.parse(state.vtsLiveGeo[0].circleCenterLng);
          //print("Center lan" +
              centerlat.toString() +
              "---------->" +
              centerlng.toString());
          getcircle(centerlat!, centerlng!);*/
            setState(() {});
          } else if (state is VTSLiveGeofenceErrorState) {
            setState(() {
              //   _isLoading = false;
            });
          }

          else if (state is VTSLivePOILoadingState) {
            //print("Enter in the  VTSLivePOI loading state--------");
            setState(() {
              //_isLoading = true;
            });
          } else if (state is VTSLivePOILoadedState) {
            //print("Enter in the  VTSLivePoi  Loaded  state--------");

            setState(() {
              //  _isLoading = false;
              vtslivepoi = state.vtsLivepoi;
            });
            poiDraw(vtslivepoi);

            setState(() {});
          } else if (state is VTSLivePOIErrorState) {
            setState(() {
              //     _isLoading = false;
            });
          }

          else if (state is LiveTrackingByIdLoadingState) {
          } else if (state is LiveTrackingByIdLoadedState) {
            setState(() {
              liveTrackingByIdRespons.addAll(state.liveTrackingByIdResponse);
            });

            showLocation = LatLng(
                double.parse(state.liveTrackingByIdResponse[0].latitude!),
                double.parse(state.liveTrackingByIdResponse[0].longitude!));

            if (liveTrackingByIdRespons.length != 0) {
              getstartlocation(state.liveTrackingByIdResponse[0].imei!);


              // callFirstApiThenSecondApi(
              //     token, 1, 1, "arai", state.liveTrackingByIdResponse[0].imei!);
              setState(() {
                livelat =
                    double.parse(state.liveTrackingByIdResponse[0].latitude!);
                livlong =
                    double.parse(state.liveTrackingByIdResponse[0].longitude!) ;
                //print("longiiiiitude"+state.liveTrackingByIdResponse[0].longitude!);

                //print("livlong========================="+livlong.toString());

                // nextliveeelng=livlong;
                //  nextliveeelat=livelat;

                /*  //print("---nextliveeelat--"+nextliveeelat.toString() +
                  "---nextliveeelng--"+nextliveeelng.toString()
                  );*/
/*=========================================================================================*/
                //getadd();
                mapController!.animateCamera(CameraUpdate.newCameraPosition(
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
            //print("Enter in the loading state--------------->");
            setState(() {
              //  _isLoading = true;
            });
          }
          else if (state is StartLocationIMEILoadedState)
          {
            //print("Your Start location is there---------->");

            setState(() async {
              //   _isLoading = false;

              startLocationResponseime = state.startLocationResponse;
              vehicleRegNo=state.startLocationResponse[0].vehicleRegNo;
              imei=state.startLocationResponse[0].imei;
              //  getgeodetailscreen(state.startLocationResponse[0].vehicleRegNo);
              //   getpoidetailscreen(state.startLocationResponse[0].vehicleRegNo);



              setState(() {
                livelat = double.parse(state.startLocationResponse[0].latitude);
                livlong = double.parse(state.startLocationResponse[0].longitude);
                // //print("livelat==="+livelat.toString()+"livelong==="+livelong.toString());
                nextliveeelat=livelat;
                nextliveeelng=livelong;
                firstcallapi=1;
                //print("nextliveeelat==="+nextliveeelat.toString()+"nextliveeelng==="+nextliveeelng.toString());
                startLocVehicleStatus=state.startLocationResponse[0].vehicleStatus;
              });


              LatLng startLatLong=new LatLng(livelat!, livlong!);
              formattedDate = formatDate(state.startLocationResponse[0].date);

              // getNextlocation(imei, transcationID, prevTime, prevDate, prevImei)
              listtLatLong.add(startLatLong);

              markers.add(Marker(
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
              _markers.clear();
              routemake(addPolygonLatlongList, totaldistance);
              var m202=Marker(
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

              );
              _markers.add(m202);



              //print("start location marker added------------------");
              imei=state.startLocationResponse[0].imei;
              transcationID=state.startLocationResponse[0].transactionId;
              prevTime= state.startLocationResponse[0].previousTime;
              prevImei=state.startLocationResponse[0].imei;
              vehicelRegNo=state.startLocationResponse[0].vehicleRegNo;
              textselected==vehicelRegNo?
              getNextlocation(
                  state.startLocationResponse[0].imei,
                  state.startLocationResponse[0].transactionId,
                  state.startLocationResponse[0].previousTime,
                  formattedDate,
                  state.startLocationResponse[0].imei)
                  : print("Not Same----1");




            });

            // getStartLocationMakers(state.startLocationResponse[0].latitude!,state.startLocationResponse[0].longitude!);
          } else if (state is StartLocationIMEIErrorState) {
            setState(() {
              //  _isLoading = false;
            });
            //! NextLocationIMIEState----------->
          }
          else if (state is NextLocationIMEILoadingState) {
            //print("Enter in the next loading locationIMEI----------");
            setState(() {
              //  _isLoading = true;
            });
          } else if (state is NextLocationIMEILoadedState) {
            //print("Enter in the next loaded locationIMEI----------");
            setState(()   {
              //   _isLoading = false;


             // _markers.clear();
             //@@ addRoute();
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

              if( PrevalertIndication ==  "" )
              {
                Fluttertoast.showToast(
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                  msg: "${alertIndication}",
                );
                //print("IF PART___________________");
                setState(() {
                  PrevalertIndication=alertIndication;
                });

              }else if(PrevalertIndication!=alertIndication){

                Fluttertoast.showToast(
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                  msg: "${alertIndication}",
                );
                //print("Else IF PART___________________");

              }
              else{
                //print("Else PART___________________");
              }

              //print(nextliveeelat.toString() +
               /*   nextliveeelng.toString() +
                  "next location latitude and longitude start from here----------->" +
                  nextlivelat.toString() +
                  nextlivelng.toString());*/
              listtLatLong.add(new LatLng(nextlivelat!, nextlivelng!));
              if(firstcallapi==1){

                //print("iffff");
                //%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

                textselected==vehicelRegNo?
                  getNextlocation(imei, transcationID, prevTime, formattedDate, prevImei)
                :
                    //print("Not Same----2");
                setState(() {
                  firstcallapi=2;
               //   _markers.clear();
                });
              }
              else
              {
                //print("else-----------------------------------");
                stop=false;

                _onMapTap1(LatLng(nextlivelat!, nextlivelng!));
                textselected==vehicelRegNo?
                getDirectionss(nextliveeelat, nextliveeelng, nextlivelat!, nextlivelng!,
                    speedforCar,status,vehicleType)
                  :print("Not Same 3");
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
            //print("Here is the total time taken for the devices----------->" +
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
              //_isLoading = false;
            });
            //! VTSLive Geofence--------------->
          }
        },
        child: SafeArea(
          child: Stack(children: [
            SizedBox(
                height: double.infinity,
                width: double.infinity,
                child: GoogleMap(

                  //Map widget from google_maps_flutter package
                  zoomGesturesEnabled: true, //enable Zoom in, out on map
                  initialCameraPosition: CameraPosition(
                    //innital position in map
                    target: LatLng(
                        fromlatitude!, fromlongitude!), //initial position
                    zoom: 10.0, //initial zoom level
                  ),
                  markers: Set<Marker>.of(_markers), //markers to show on map
                  polylines: polyliness,
                     //polylines
                  mapType: MapType.normal, //map type
                  circles: _circle,
                  polygons: _polygons,
                  // polylines: polyliness,
                  onTap:(LatLng tapPosition) {
                   //_onMapTap1(tapPosition);
                   // checkMarkerInsideGeoPoi(tapPosition,"865006049274880","MH12TV9502","4");
                  } ,
                  onMapCreated: (controller) {
                    setState(() {
                      mapController = controller;
                    });
                  },

                )
            ),
            SizedBox(
              child: steps
                  ? null
                  : Container(
                height: 60.0,
                width: double.infinity,
                color: Colors.white,
                child: ListTile(
                  leading: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                    ),
                  ),
                  title: GestureDetector(
                    onTap: () {
                      containerselected = true;
                      setState(() {});
                    },
                    child: Container(
                      height: 50.0,
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(10.0)),
                      child:
                      ListTile(
                        title: Text(textselected ?? "Select Vehicle"),                                trailing:
                      containerselected?
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_up,
                        ),
                        onPressed: () {
                          containerselected = false;
                          setState(() {});
                        },
                      )
                          :

                      IconButton(
                        icon: Icon(
                            Icons.keyboard_arrow_down),

                        onPressed: () {
                          containerselected = true;
                          setState(() {});
                        },
                      ),

                      ),

                      /*  ListTile(
                                title: Text(textselected ?? "Select Vehicle"),
                                trailing: Icon(Icons.keyboard_arrow_down),
                              )*/


                    ),

                  ),
                ),
              ),
            ),
            containerselected
                ? Container(
              height: 200.0,
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.white),
              margin: EdgeInsets.only(left: 80.0, right: 30.0, top: 50.0),
              child: ListView.builder(
                itemCount: osvfdata!.length,
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {
                      containerselected = false;
                      textselected =
                          osvfdata![index].vehicleRegNo.toString();
                      //@@
                      _circle.clear();
                      _polygons.clear();
                      setState(() {
                        stop=true;

                      });
                      routemake(addPolygonLatlongList, totaldistance);
                      _mainBloc.add(SearchLiveTrackingEvents(
                          token: token,
                          vendorId: vendorId,
                          branchId: branchId,
                          araiNonarai: "arai",
                          trackingStatus: "TOTAL" /*radioItemHolder1*/,
                          searchText:
                          osvfdata![index].vehicleRegNo.toString()));

                      getgeodetailscreen(osvfdata![index].vehicleRegNo.toString());
                      getpoidetailscreen(osvfdata![index].vehicleRegNo.toString());

                      setState(() {});
                    },
                    child: SizedBox(
                        height: 40.0,
                        width: 50.0,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Text(
                              osvfdata![index].vehicleRegNo.toString()),
                        )),
                  );
                },
              ),
            )
                : SizedBox(),
            steps
                ? Container(
                margin: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height / 2),
                height: MediaQuery.of(context).size.height / 2,
                width: double.infinity,
                child: Card(
                  child: Column(children: [
                    SizedBox(
                      height: 50.0,
                      child: Center(
                        child: Text(
                          /*  "Diatance: " +
                                    distance.toStringAsFixed(2) +
                                    " km" +
                                    " "
                                        "Duration:- " +
                                    hour.toString() +
                                    " hrs" +
                                    " " +
                                    min.toString() +
                                    "min"*/"",

                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w400)),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: stepsList1.length,
                        itemBuilder: (BuildContext context, int index) {
                          return Container(
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: Color.fromARGB(
                                        255, 207, 205, 205))),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(left: 10.0),
                                    child: Image.asset(
                                      stepsList1[index]["icon"],
                                      height: 20.0,
                                      width: 20.0,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Container(
                                        width: MediaQuery.of(context)
                                            .size
                                            .width /
                                            1.2,
                                        child: Text(stepsList1[index]
                                        ["instruction"])),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ]),
                ))
                : Container(
                margin: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height / 1.22),
                height: 140.0,
                width: double.infinity,
                child: Card(
                  child: Container(
                      padding: EdgeInsets.all(20),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Text(
                              /*   "Diatance: " +
                                        distance.toStringAsFixed(2) +
                                        " km" +
                                        " "
                                            "Duration:- " +
                                        hour.toString() +
                                        " hrs" +
                                        " " +
                                        min.toString() +
                                        "min",*/"",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w400)),
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton(
                                    onPressed: () {
                                      //print("textselected"+textselected.toString());
                                      // textselected != null;
                                      if (textselected!="Select Vehicle") {
                                        track = true;
                                        steps = false;

                                        setState(() {});
                                      } else {
                                        Fluttertoast.showToast(
                                          toastLength: Toast.LENGTH_SHORT,
                                          timeInSecForIosWeb: 1,
                                          msg:
                                          "Please Select the Vehicle...!",
                                        );
                                      }
                                    },
                                    child: Text("Track")),
                                ElevatedButton(
                                    onPressed: () {
                                      //  getsteps();
                                      track = false;
                                      steps = true;
                                      setState(() {});

                                      // setState(() {});
                                    },
                                    child: Text("Step")),
                              ],
                            )
                          ],
                        ),
                      )),
                )),
            track
                ? Container(
              height: 300.0,
              width: double.infinity,
              margin: EdgeInsets.only(
                  left: 15.0,
                  right: 15.0,
                  top: MediaQuery.of(context).size.height / 2),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.0)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 30.0),
                        child: Text(
                          runningstatus.toString(),

                          /*  style: TextStyle(


                                    color: Color.fromARGB(255, 49, 113, 51),
                                    fontSize: 19.0,
                                    fontWeight: FontWeight.w400),*/
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color:runningstatus ==
                                  "Running"
                                  ? ui.Color.fromARGB(
                                  255, 74, 172, 79)
                                  : runningstatus==
                                  "Idle"
                                  ? ui.Color.fromARGB(
                                  255, 233, 215, 60)
                                  : runningstatus ==
                                  "Inactive"
                                  ? Colors.blue
                                  : runningstatus ==
                                  "Stop"
                                  ? Colors.red
                                  : runningstatus ==
                                  "Overspeed"
                                  ? Colors.orange
                                  : Colors.grey),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          track = false;
                          setState(() {});
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(right: 30.0),
                          child: Icon(
                            Icons.cancel,
                            color: Colors.grey,
                          ),
                        ),
                      )
                    ],
                  ),

                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [

                          Text(
                            "     Address :        ",
                            style: TextStyle(
                                color: Colors.black,fontWeight: FontWeight.bold,fontSize: 16.0),
                          ),
                          SizedBox(
                            height: 60.0,
                            width: MediaQuery.of(context).size.width/2.3,
                            child: Text(
                              address.toString(),
                              style: TextStyle(
                                  color: Colors.black, fontSize: 16.0),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        //  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,

                        children: [
                          Text(
                            "     Driver Name :  ",
                            style: TextStyle(
                                color: Colors.black,fontWeight: FontWeight.bold , fontSize: 16.0),
                          ),
                          Text(
                            drivername.toString(),
                            style: TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            "     Date  :             ",
                            style: TextStyle(
                                color: Colors.black,fontWeight: FontWeight.bold , fontSize: 16.0),
                          ),
                          Text(
                            datetime.toString() ,
                            style: TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            "     Time :              ",
                            style: TextStyle(
                                color: Colors.black,fontWeight: FontWeight.bold , fontSize: 16.0),
                          ),
                          Text(
                            timeforVehicle.toString(),
                            style: TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    // mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            "     Lat.Lng :       ",
                            style: TextStyle(
                                color: Colors.black,fontWeight: FontWeight.bold , fontSize: 16.0),
                          ),
                          /* Text(
                                  "${lat.toString()} | ${lng.toString()}",
                                  style: TextStyle(
                                      color: Colors.black, fontSize: 16.0),
                                ),*/

                          SizedBox(
                            height: 60.0,
                            width: MediaQuery.of(context).size.width/2.3,
                            child: Text(
                              "${lat.toString()} | ${lng.toString()}",
                              style: TextStyle(
                                  color: Colors.black, fontSize: 16.0),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,

                    // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        children: [
                          Text(
                            "     Speed Limit :  ",
                            style: TextStyle(
                                color: Colors.black,fontWeight: FontWeight.bold , fontSize: 16.0),
                          ),
                          Text(
                            speedlimit.toString(),
                            style: TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            "     Speed :            ",
                            style: TextStyle(
                                color: Colors.black,fontWeight: FontWeight.bold , fontSize: 16.0),
                          ),
                          Text(
                            speed.toString(),
                            style: TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                        ],
                      ),

                      Row(
                        children: [
                          Text(
                            "     No Of Satelite  :  ",
                            style: TextStyle(
                                color: Colors.black,fontWeight: FontWeight.bold , fontSize: 16.0),
                          ),
                          Text(
                            noOfSatelite.toString(),
                            style: TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            "     Ignition :             ",
                            style: TextStyle(
                                color: Colors.black,fontWeight: FontWeight.bold , fontSize: 16.0),
                          ),
                          Text(
                            ignition.toString(),
                            style: TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            )
                : SizedBox(),
          ]),
        ),
      ),
    );
  }

  getgeodetailscreen(String vehicleno) {
    //print("getgeodetail called----");

    _mainBloc.add(VTSLiveGeofenceEvent(
        token: token, vendorid: vendorId, branchid: branchId, vehicleregNo: vehicleno));
  }
  getpoidetailscreen(String vehicleno) {
    //print("getPOIIIIIdetail called----");

    _mainBloc.add(VTSLivePOIEvent(
        token: token, vendorid: vendorId, branchid: branchId, vehicleregNo: vehicleno));
  }

  geofenceDraw(  List<VtsLiveGeo> vtslivegeo )
  {
    //print("geofence data==="+vtslivegeo.length.toString());
    for(int i=0;i<vtslivegeo.length;i++)
    {
      //print("----${i}---");
      //print("circle Radius ${i}---------"+vtslivegeo.elementAt(i).circleRadius);
      //print("circle centerlat ${i}---------"+vtslivegeo.elementAt(i).circleCenterLat);
      //print("circle centerlong ${i}---------"+vtslivegeo.elementAt(i).circleCenterLng);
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
        //print("Circle is Drawn-----------------------");
      }

      if(vtslivegeo.elementAt(i).rectangleBounds !="")
      {
        //  LatLng(18.4529856601215, 73.86535473167895)/500.0;
        if(vtslivegeo.elementAt(i).rectangleBounds.contains("/"))
        {
          //print("split string--"+vtslivegeo.elementAt(i).rectangleBounds!.split("/").toString());
          List<String> splitString=vtslivegeo.elementAt(i).rectangleBounds!.split("/");
          String s1=splitString[0];
          String s2=splitString[1];
          String latitude;
          String longitude;
          if(s1.contains("LatLng("))
          {
            String s=s1.replaceAll("LatLng(", "");
            String ss=s.replaceAll(")", "");

            //print("SS-------------"+ss.toString());
            List<String> splitStringg=ss.split(",");
            latitude=splitStringg[0];
            longitude=splitStringg[1];
            //print("latitude-------------"+latitude.toString());
            //print("SSSS-------------"+longitude.toString());


            double lat = double.parse(latitude!);
            double lng = double.parse(longitude!);

            double delta = double.parse(s2) / 111300; // meters to degrees conversion
            LatLngBounds rectangleBounds = LatLngBounds(
              southwest: LatLng(lat - delta, lng - delta),
              northeast: LatLng(lat + delta, lng + delta),
            );

            //print("southwest---------------------"+LatLng(lat - delta, lng - delta).toString());
            //print("northeast---------------------"+LatLng(lat + delta, lng + delta).toString());
            rectangles.add(Rectangle(
                LatLngBounds(
                  southwest: LatLng(lat - delta, lng - delta),
                  northeast: LatLng(lat + delta, lng + delta),
                )
            ));

            //print("Addedddd-------------");
            /*setState(() {
              // _polygons.clear();
              _polygons.add(
                Polygon(
                  polygonId: PolygonId('Geofencerectangle${i}'),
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
          }
          //print("S1-------------"+s1.toString());
          //print("S2-------------"+s2.toString());
        }
        else{
          //print("else---");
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


        //  //print("rectangle is Drawn-----------------------");
      }
      //print(" polygonPath ${i}---------"+vtslivegeo.elementAt(i).polygonPath);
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
            //print("splitString  ${i}"+s1.toString());
          }
          List<LatLng> listLatlonggg=[];
          for(int i=0;i<splitStringg.length;i++)
          {
            String finalStringg=splitStringg.elementAt(i);
            //print("splitStringgggggggggg ${i}"+splitStringg.elementAt(i).toString());

            List<String> finalString=finalStringg.split(",");
            String s1=finalString[0];
            String s2=finalString[1];
            LatLng latlong=new LatLng(double.parse(s1), double.parse(s2));
            //print("LATLONGGGGGG---"+latlong.toString());
            listLatlonggg.add(latlong);
          }
          coordinatesList1.add(listLatlonggg);
          //print("LATLONGGG LISTT LENGTH___"+listLatlonggg.length.toString());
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

       /*   _polygons = Set.from(
            coordinatesList1.map(
                  (coordinates) => Polygon(
                polygonId: PolygonId(coordinates.toString()),
                points: coordinates,
                strokeWidth: 2,
                strokeColor: Colors.red,
                fillColor: Colors.red.withOpacity(0.3),
              ),
            ),
          );*/
          //print("PolyLine Added--------");

        }
      }
    }
  }

/*polygonAddAroundRoute()
{
*//*  _polygons = Set.from(
    coordinatesList1.map(
          (coordinates) => Polygon(
        polygonId: PolygonId(coordinates.toString()),
        points: coordinates,
        strokeWidth: 2,
        strokeColor: Colors.red,
        fillColor: Colors.red.withOpacity(0.3),
      ),
    ),
  );*//*
//print("length------------------------->>>>>>>>>>>"+midpointlist.length.toString());

  for (int i = 0; i < midpointlist.length; i++) {



  }

final geodesy = geodesy1.Geodesy();
final routeCoordinates = [
  LatLng(37.7749, -122.4194), // Example coordinates, replace with your own
  LatLng(37.7858, -122.4064),
  LatLng(37.7749, -122.3897),
  // Add more coordinates as needed
];
final polygonPoints = geodesy.buffer(routeCoordinates, 100) // Buffer the route by 100 meters
    .map((point) => LatLng(point.latitude, point.longitude))
    .toList();

  }*/
  checkMarkerInsideGeoPoi(LatLng tapPosition,String imei,String vehicleRegNo,String vehicleType)
  {

    bool isInside = isPointInsideRectangles(tapPosition);
    //print('Tapped point is inside rectangles:-------------------- $isInside');

    // You can perform actions based on whether the point is inside a rectangle or not
    if(isInside==true)
    {
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "inside geofence(Rect).... !",
      );
      String alertCode="GEO" ;
      String alertIndication="geofence" ;
      //postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

    }
    isPointInsideCircle(tapPosition, imei, vehicleRegNo, vehicleType);
    _onMapTap(tapPosition, imei, vehicleRegNo, vehicleType);
  }
  isPointInsideCircle(LatLng point,String imei,String vehicleRegNo,String vehicleType) {
    //print("CIRCLE_________________"+_circle.toString());
    //print("CIRCLE_________________"+_circle.first.toString());


    for (Circle circle in _circle) {
      final double distance = calculateDistancee(circle.center, point);
      if (distance <= circle.radius!) {
        //print('Tapped point is inside ${circle.fillColor.value.toString()}');
        // Perform actions as needed when point is inside the circle
        //break;
        if(circle.fillColor.value.toString()=="871646006") {


          Fluttertoast.showToast(
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 1,
            msg: "Inside geofence(Circle).... !",
          );

          String alertCode="GEO" ;
          String alertIndication="geofence" ;

          // postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

        }else if(circle.fillColor.value.toString()=="862580910")
        {
          Fluttertoast.showToast(
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 1,
            msg: "Inside POI.... !",
          );
          String alertCode="POI" ;
          String alertIndication="POI" ;

          //   postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);

        }

        //   return true; //871646006 862580910

      }
    }
    // return false;

  }

  bool isPointInsideRectangles(LatLng point) {
    for (Rectangle rect in rectangles) {
      if (rect.bounds.contains(point)) {
        return true;
      }
    }
    return false;
  }
  void _onMapTap(LatLng tappedPoint,String imei,String vehicleRegNo,String vehicleType) {
    // Check if the tapped point is inside any of the polygons
    for (Polygon polygon in _polygons) {

      if (isPointInsidePolygon(tappedPoint, polygon.points)) {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: "inside geofence(Polygon).... !",
        );
        //print("Tapped point is inside the polygon:" );

        String alertCode="GEO" ;
        String alertIndication="geofence" ;
        // postAlertNotification( imei, vehicleRegNo, vehicleType, alertCode, alertIndication);
        // Do something when a tap is inside a polygon
        return;
      }
    }
    //print('Tapped point is outside all polygons');
    // Do something when a tap is outside all polygons
  }

  void _onMapTap1(LatLng tappedPoint) {
    //print("ontap called....");
    //print("prevRouteAlert---------"+prevRouteAlert.toString());
    //print("prevGeofencePolygonAlert---------"+prevGeofencePolygonAlert.toString());
    //print("prevRouteOutsideAlert---------"+prevRouteOutsideAlert.toString());

    // Check if the tapped point is inside any of the polygons
    for (Polygon polygon in _polygons) {

      if (isPointInsidePolygon(tappedPoint, polygon.points))
      {
        //print("Color---------"+polygon.fillColor.value.toString());


        if(flag==1){
          Fluttertoast.showToast(
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 1,
            msg: "Vehicle is inside Route",
          );
          String alertCode="NR01";
          String alertIndicationn="  Vehicle is inside the defined route ";
          String vehicleType="1";
          postAlertNotification( imei, textselected, vehicleType, alertCode, alertIndicationn);
          //print("Vehicle is inside Route " );
          flag++;
          outFlag=1;

        }
        else{
        }




      }
      else{
        if(outFlag==1){
          Fluttertoast.showToast(
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 1,
            msg: "Vehicle is Outside of the Route",
          );
          //print("Vehicle is ouside of the  Route " );
          outFlag++;
          flag=1;
          String alertCode="NR01";
          String vehicleType="1";

          String alertIndicationn="  Vehicle is Out Of the Way with Define route  " ;
          postAlertNotification( imei, textselected, vehicleType, alertCode, alertIndicationn);
        }

      }
    }

  }

  postAlertNotification(String imei,String vehicleRegNo,String vehicleType,String alertCode,String alertIndication)
  {
    //print("  postAlertNotification-------------------------Called");
    _mainBloc.add(PostLiveAlertNotificationEvents(
        vendorId: vendorId,
        branchId: branchId,
        token: token,
        imei: imei,
        vehicleRegNo:vehicleRegNo ,
        vehicleType: vehicleType,
        alertCode: alertCode,
        alertIndication: alertIndication,
        acUser:userName ,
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
  poiDraw(List<VtsLivePoi> vtslivepoi)
  {
    //print("POI  data==="+vtslivepoi.length.toString());
    for(int i=0;i<vtslivepoi.length;i++)
    {
      //print("----${i}---");
      //print("circle Radius ${i}---------"+vtslivepoi.elementAt(i).tolerance.toString());
      //print("circle centerlat ${i}---------"+vtslivepoi.elementAt(i).locationLatitude);

      //print("circle centerlong ${i}---------"+vtslivepoi.elementAt(i).locationLongitude);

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
        //print("POI Circle is Drawn###########################");
      }
    }
  }
  getstartlocation(String imei) {
    // timer = Timer.periodic(Duration(seconds: 1), (Timer t) {
    // _mainBloc.add(StartLocationEvents(vendorId: vendorid,branchId: branchid,token: token, araiNonarai: 'nonarai'));
    _mainBloc.add(StartLocationIMEIEvents(
        vendorId: vendorId,
        branchId: branchId,
        token: token,
        araiNonarai: 'arai',
        imeiNUmber: imei));
  }

  String formatDate(String dateStr) {
    final date = DateFormat('dd/MM/yyyy').parse(dateStr);
    final day = DateFormat('dd').format(date);
    final month = DateFormat('MMM').format(date)[0].toLowerCase() +
        DateFormat('MMM').format(date).substring(1);
    final year = date.year;
    return '$day-$month-$year';
  }

  //! NextLocation Ime Number------------------>
  getNextlocation(String imei, int transcationID, String prevTime,
      String prevDate, String prevImei) {
   // timer = Timer.periodic(Duration(seconds: 10), (Timer t) {
      //print("Every 10 second-------");
      //print("Date------------"+prevDate.toString());
      // _mainBloc.add(NextLocationEvents(vendorId: vendorid,branchId: branchid,token: token, araiNonarai: 'nonarai'));
      _mainBloc.add(NextLocationIMEIEvents(
          vendorId: vendorId,
          branchId: branchId,
          token: token,
          araiNonarai: 'arai',
          currentimeiNUmber: imei,
          prevTransactionId: transcationID,
          prevDate: prevDate,
          prevTime: prevTime,
          prevIMEINo: prevImei));
 //   });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }
//! GetDirection for Polyline---------------------
  getDirectionss(double? fromlatitude, double? fromlongitude, double? tolatitude,
      double? tolongitude ,String speedForCarMove,String VahicleStatus ,String vehicleType) async {
    //print("Direction Called***************");
if(stop)
  {
    //print("Stop----------------");
    _markers.clear();
    polyliness.clear();
    routemake(addPolygonLatlongList, totaldistance);
  }
else {
  List<LatLng> polylineCoordinates = [];
  polylineCoordinates.clear();
  //print("getDirection called----");
  //print("Here is your polylines lat and long------>" +
     /* fromlatitude.toString() +
      "------->" +
      tolatitude.toString());*/
  PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
    "AIzaSyBq-UKJ9jnohrxF_fG4dnhTgRDoSkuWxSM",
    PointLatLng(fromlatitude!, fromlongitude!),
    PointLatLng(tolatitude!, tolongitude!),
    travelMode: TravelMode.driving, //walking
  );

  if (result.points.isNotEmpty) {
    result.points.forEach((PointLatLng point) {
      polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      setState(() {});
    });
  } else if (result.errorMessage != null) {
    //print("Error message: ${result.errorMessage}");
  } else {
    //print("No route found");
  }
  //polulineCoordinates is the List of longitute and latidtude.

  //addPolyLine(polylineCoordinates);

  //print("now called------------");

  for (int i = 0; i < polylineCoordinates.length; i++) {
    //Future.delayed(const Duration(seconds: 10)).then((value) {
    //print("latLongggggg  iii------------>" +
   /*     polylineCoordinates[i].latitude.toString() + "," +
        polylineCoordinates[i].longitude.toString());*/
    setState(() {
      livelat = polylineCoordinates[i].latitude;
      livelong = polylineCoordinates[i].longitude;
    });

    //  Future.delayed(const Duration(seconds: 10)).then((value) {
    for (int j = i + 1; j < polylineCoordinates.length; j++) {
      //print("latLongggggg jjjj------------>" +
         /* polylineCoordinates[j].latitude.toString() + "," +
          polylineCoordinates[j].longitude.toString());*/
      setState(() {
        nextlivelat = polylineCoordinates[j].latitude;
        nextlivelong = polylineCoordinates[j].longitude;
      });
      newLatlongCoordinates.add(new LatLng(livelat!, livelong!));
      newLatlongCoordinates.add(new LatLng(nextlivelat!, nextlivelong!));

      //print(
         // "Polyline cleared----------=======================================================================-");
      // Future.delayed(const Duration(seconds: 1)).then((value) {
      animateCar(
          livelat!,
          livelong!,
          nextlivelat!,
          nextlivelong!,
          _mapMarkerSink,
          this,
          mapController,
          8000,
          //final-8000
          VahicleStatus,
          vehicleType
        //  1
      );
      //await Future.delayed(const Duration(milliseconds: 100));
      await Future.delayed(const Duration(milliseconds: 800)); //final -800
      // await Future.delayed(const Duration(seconds: 1));

      setState(() {
        polyliness.clear();
      });
      addPolyLines(newLatlongCoordinates);
      addPolyLine(addPolygonLatlongList);

      double distance = calculateDistance(
          livelat!, livelong!, nextlivelat!, nextlivelong!);
      //print("DISTANCE IS HERE FOR ${i}  ---  " + distance.toString());
      /*   if(speedForCarMove.contains("005"))
        {
          //print("IF BLOCK_______"+dropdownvalue.toString());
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
          //print("Else IF  BLOCK_______"+dropdownvalue.toString());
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

          //print("Else IF  BLOCK_______"+dropdownvalue.toString());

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

          //print("Else IF  BLOCK_______"+dropdownvalue.toString());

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
          //print("Else BLOCK_______"+dropdownvalue.toString());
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
  textselected==vehicelRegNo?
  getNextlocation(imei, transcationID, prevTime, formattedDate, prevImei):print("Not Same ------4");
}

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
    //print("animatecar called---------");
    //  status=true;
    LatLng newPosforCamera = LatLng(fromLat, fromLong);
    controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: newPosforCamera, zoom: 15.5)));
    setState(() async {
      final double bearing =
      getBearing(LatLng(fromLat, fromLong), LatLng(toLat, toLong));
      //print("Bearing-=-=-=-=-=-=-=-=-=-=-=-=-=-=-="+bearing.toString());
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

      routemake(addPolygonLatlongList, totaldistance);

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

          // checkMarkerInsideGeoPoi( newPos, imei, vehicleRegNo, vehicleType);
          ////print("new latlong"+newPos.toString());
          //Removing old marker if present in the marker array
          /* setState(() {
           polyliness.clear();
         });

          newLatlongCoordinates.add(newPos);
*/
          //print("newLatlongCoordinates Length--------------------"+newLatlongCoordinates.length.toString());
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
            //print("ELSE PART____________________________");
            markerIcon =
            await _getBytesFromAsset("assets/live_track_running_car.png", 85);
          }*/
          //print("Vehicle Status===-----------------------"+vehicleStatus.toString());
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
            // anchor: const Offset(0.5, 0.5),
            //flat: true,
            rotation: bearing,
            //  draggable: false
          );
          //Adding new marker to our list and updating the google map UI.
          _markers.add(carMarker);
          //@@
         // addRoute();
          mapMarkerSink.add(_markers);
          //Moving the google camera to the new animated location.
        });
      //Starting the animation
      animationController.forward();
    });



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
  double _toRadians(double degree) {
    return degree * (math.pi / 180);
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
    //print("Here is your C value---------->" + c.toString());
    return earthRadius * c;
  }
}
class Rectangle {
  LatLngBounds bounds;

  Rectangle(this.bounds);
}
