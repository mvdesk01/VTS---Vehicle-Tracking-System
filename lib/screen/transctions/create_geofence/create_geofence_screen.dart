import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/model/filter/branch_response.dart';
import 'package:flutter_vts/model/report/vehicle_vsrno.dart';
import 'package:flutter_vts/screen/HttpClientManager.dart';
import 'package:flutter_vts/screen/transctions/create_geofence/save_geofence_dialog.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/alert/add_alert_master_requesy.dart';
import 'package:flutter_vts/model/alert/vehicle_fill_srno_response.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_vts/model/geofence/search_geofence_create_response.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:flutter_vts/util/custome_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:snippet_coder_utils/FormHelper.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:flutter_google_places/flutter_google_places.dart';
// import 'package:google_maps_webservice/places.dart';
import 'dart:async';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:location/location.dart' as loc;
import '../../../model/filter/Vendor_response.dart';
import '../../../model/route_define/custom_textfield.dart';
import '../../../model/vehicle/all_vehicle_detail_response.dart';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;


class CreateGeofenceScreen extends StatefulWidget {
  const CreateGeofenceScreen({Key? key}) : super(key: key);

  @override
  _CreateGeofenceScreenState createState() => _CreateGeofenceScreenState();
}

class _CreateGeofenceScreenState extends State<CreateGeofenceScreen> {
  TextEditingController _vendorNamecontroller = new TextEditingController();
  TextEditingController _branchNamecontroller = new TextEditingController();
  TextEditingController _geofenceNamecontroller = new TextEditingController();
  TextEditingController _descriptiCncontroller = new TextEditingController();
  TextEditingController _toleranceController = new TextEditingController();
  GoogleMapController? _mapController;
  late LatLng tappedPoint=new LatLng(0, 0);
  Set<Circle> _circles = {};
  Set<Marker> _markers = {};
  List<LatLng> tappedPoints = [];
  Set<Polyline> _polylines = {};

  Set<Polygon> _polygons = {};
  bool rectangleClicked=false;
  bool circleClicked=false;
  bool polylineClicked=false;
  bool polygonClicked=false;

  double? circleRadius;

  double? rectangleRadius;
  bool onseaerchtextn = false;
  TextEditingController searchController = new TextEditingController();
  late double latitude;
  late double longitute;
  bool alertbox = false;
  bool category = false;
  var geofencename, description, tolerance;
  bool iscontainerselected = false;
  bool isVendorcontainerselected = false;
  bool isBranchcontainerselected = false;
  var vehiclename,  longlatitude, longlongitude, checkstatus,VendorName, BranchName;
  late int selectedVendorid = 0, selectedbranchid = 0;
  List<BranchDatum> branchList = [];
  late Map<String,int> vehicleid ={};
  late List<Map<String,int>> vvehicleid=[] ;
  static late LatLng latLng = new LatLng(18.6298,73.7997);
  final mapErrorScaffoldKey = GlobalKey<ScaffoldState>();
  final Set<Marker> _marker = {};
  String dropdownvalueprovider = 'Area';
  List provideritems = ["Area", "Stay in Zone", "Stay Away from zone"];
  String categorydropdown = '';
  String dropdownvalue = 'Y';
  var categoryvalue, status;
  bool geostatus = false;
  // List of items in our dropdown menu
  List items = ['Y', 'N'];
  late String userName = "";
 //late String googleMapApiKey;
  String googleMapApiKey = '';

  int _searchRequestId = 0;
  late String vendorName = "", branchName = "", userType = "";
  late int branchid = 1, vendorid = 1;
  String overlaytype="";

  String circleBoundss="";
  String circlerRdiuss="";
  String circleAreas="";
  String circlehectaress="";
  String circleKilometers="";
  String circleMiless="";
  String circleCenterLats="";
  String circleCenterLngs="";
  String polygonPaths="";
  String polygonAreas="";
  String polygonhectaress="";
  String polygonKilometers="";
  String polygonMiless="";
  String rectanglebonds="";
  String rectangleareas="";
  String rectanglehectaress="";
  String rectanglekilometers="";
  String rectanglemiless="";
  late String token = "";
  String superUser="";
  List<VendorDatum> vendorList = [];
  List<VehicleVSrNoData>? osvfdata = [];
  late bool _isLoading = false;
  List categoryDataList = [];
  List<String> list = [];
  List<VehiclesDetail> vehicleSrNoDetailslist = [];
  List<VehiclesDetail> selectedvehicleSrNoDetailslist = [];
  List<VechileDetailsbyID>? vehiclelistbyid = [];
  List<VehicleDatums> vehicleSrNolist = [];
  bool activeStatus = false;
  String location = "";
  String addresslocation = "";
  late MainBloc _mainBloc;
  String? _currentAddress;
  Position? _currentPosition;
  loc.Location gps = loc.Location();
  late var vehicleresult;
  final storage = FlutterSecureStorage();

  bool isInsideOneCompany=false;

  bool isBranchListOneItem=false;
  final HttpClient customClient = HttpClientManager().client;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getCurrentPosition();
    // _handleLocationPermission();
    _mainBloc = BlocProvider.of(context);

    getdata();


    setState(() {});


  }

  //! For Address----------------------


  List<Prediction> _predictions = [];

  // void _onSearchTextChanged(String value) async {
  //   if (value.isNotEmpty) {
  //     onseaerchtextn = true;
  //     setState(() {});
  //     final _placesApiClient =
  //     GoogleMapsPlaces(apiKey: googleMapApiKey);
  //
  //     PlacesAutocompleteResponse response = await _placesApiClient.autocomplete(
  //       value,
  //       language: "en",
  //       types: [],
  //       components: [Component(Component.country, "IND")],
  //     );
  //     setState(() {
  //       _predictions = response.predictions;
  //     });
  //   } else {
  //     setState(() {
  //       _predictions = [];
  //     });
  //   }
  // }
  void _onSearchTextChanged(String value) async {
    final requestId = ++_searchRequestId;

    if (value.isNotEmpty) {
      onseaerchtextn = true;
      setState(() {});

      try {
        final response = await _fetchGooglePlaces(
          'autocomplete',
          {
            'input': value,
            'language': 'en',
            'components': 'country:in',
          },
        );

        if (!mounted || requestId != _searchRequestId) {
          return;
        }

        if (response['status'] == 'OK') {
          final predictions = response['predictions'] as List;

          setState(() {
            _predictions = predictions
                .map(
                  (item) => Prediction.fromJson(
                item as Map<String, dynamic>,
              ),
            )
                .toList();
          });
        } else {
          setState(() {
            _predictions = [];
          });

          debugPrint(
            'Places status: ${response['status']}',
          );
        }
      } catch (e) {
        if (!mounted || requestId != _searchRequestId) {
          return;
        }

        setState(() {
          _predictions = [];
        });

        debugPrint('Unable to fetch place predictions');
      }
    } else {
      setState(() {
        _predictions = [];
      });
    }
  }
  void _onPredictionSelected(Prediction prediction) async {
    try {
      final placeId = prediction.placeId;

      if (placeId == null || placeId.isEmpty) {
        return;
      }

      ++_searchRequestId;

      final details = await _fetchGooglePlaces(
        'details',
        {
          'place_id': placeId,
          'fields': 'geometry',
        },
      );

      if (!mounted) return;

      if (details['status'] != 'OK') {
        debugPrint(
          'Place details status: ${details['status']}',
        );
        return;
      }

      final placeLocation =
      details['result']['geometry']['location'];

      final double selectedLatitude =
      (placeLocation['lat'] as num).toDouble();

      final double selectedLongitude =
      (placeLocation['lng'] as num).toDouble();

      LatLng latLng = LatLng(
        selectedLatitude,
        selectedLongitude,
      );

      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: latLng,
            zoom: 17,
          ),
        ),
      );

      _markers.add(
        Marker(
          markerId: MarkerId("Selected Address"),
          position: latLng,
          icon: BitmapDescriptor.defaultMarker,
        ),
      );

      longlatitude = selectedLatitude;
      longlongitude = selectedLongitude;

      setState(() {
        _predictions = [];
      });
    } catch (e) {
      debugPrint('Unable to retrieve place details');
    }
  }
  // void _onPredictionSelected(Prediction prediction) async {
  //   final _placesApiClient =
  //   GoogleMapsPlaces(apiKey: googleMapApiKey);
  //   PlacesDetailsResponse details =
  //       await _placesApiClient.getDetailsByPlaceId(prediction.placeId!);
  //
  //   LatLng latLng = LatLng(details.result.geometry!.location.lat,
  //       details.result.geometry!.location.lng);
  //   _mapController?.animateCamera(CameraUpdate.newCameraPosition(
  //       CameraPosition(target: latLng, zoom: 17)));
  //   _markers.add(Marker(
  //     markerId: MarkerId("Selected Address"),
  //     position: latLng,
  //     icon: BitmapDescriptor.defaultMarker,
  //   ));
  //   longlatitude = details.result.geometry!.location.lat;
  //   longlongitude = details.result.geometry!.location.lng;
  //   setState(() {
  //     _predictions = [];
  //   });
  // }

  //! handle the google permission----------------
  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;
    

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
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

  Future<void> _getCurrentPosition() async {
    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) return;
    await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high)
        .then((Position position) {
      setState(() => _currentPosition = position);
      //print("Permission-----------" + hasPermission.toString());
  /*    //print("Here is you current location----------" +
          _currentPosition!.latitude.toString() +
          "" +
          _currentPosition!.longitude.toString() +
          "" +
          _currentAddress.toString());*/
    }).catchError((e) {
      debugPrint(e);
    });
  }

  getdata() async {


    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");
    String? userNamee = await storage.read(key: 'Username');
    userName=userNamee!;

    // String? mapKey = await storage.read(key: 'GoogleMapApiKey');
    // googleMapApiKey=mapKey!;
    String? mapKey = await storage.read(key: 'GoogleMapApiKey');
    googleMapApiKey = mapKey ?? '';
    //print("googleMapApiKey----"+googleMapApiKey.toString());
    String? vendorNamee = await storage.read(key: 'VendorName');
    vendorName=vendorNamee!;


    String? branchNamee = await storage.read(key: 'BranchName');
    branchName=branchNamee!;
    String? userTypee = await storage.read(key: 'UserType');
    userType=userTypee!;

    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);

    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;


   /* sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
    }
    if (sharedPreferences.getString("Username") != null) {
      userName = sharedPreferences.getString("Username")!;
    }
    if (sharedPreferences.getString("GoogleMapApiKey") != null) {
      googleMapApiKey = sharedPreferences.getString("GoogleMapApiKey")!;
    }
    //print("googleMapApiKey----"+googleMapApiKey.toString());

    vendorName = sharedPreferences.getString("VendorName")!;
    branchName = sharedPreferences.getString("BranchName")!;
    userType = sharedPreferences.getString("UserType")!;
    vendorid = sharedPreferences.getInt("VendorId")!;
    branchid = sharedPreferences.getInt("BranchId")!;
    superUser = sharedPreferences.getString("superUser")!;*/
    //print("superUser----"+superUser.toString());
    VendorName=vendorName;
    BranchName=branchName;
    selectedVendorid=vendorid;
    selectedbranchid=branchid;

    if (userType != "") {
      _vendorNamecontroller.text = vendorName;
      _branchNamecontroller.text = branchName;
    }
    if (token != "") {
      getCompanylist();
      getBranchList(vendorid);
      getVehicleList(vendorid, branchid);
    }
  }
  Future<Map<String, dynamic>> _fetchGooglePlaces(
      String endpoint,
      Map<String, String> parameters,
      ) async {
    if (googleMapApiKey.isEmpty) {
      googleMapApiKey =
          await storage.read(key: 'GoogleMapApiKey') ?? '';
    }

    if (googleMapApiKey.isEmpty) {
      throw StateError('Google Maps API key unavailable');
    }

    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/$endpoint/json',
      {
        ...parameters,
        'key': googleMapApiKey,
      },
    );

    final response = await http.get(uri).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body)
      as Map<String, dynamic>;
    }

    throw Exception(
      'Google Places request failed: ${response.statusCode}',
    );
  }
getVehicleList(vendorid,branchid)
{
  _mainBloc.add(VehicleVSrNoEvent(token: token, vendorId: vendorid, branchId: branchid));

}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("CREATE GEOFENCE"),
      ),
      body: _addvehiclemaster(),
      bottomNavigationBar: BottomAppBar(
        child: SizedBox(
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      _descriptiCncontroller.text = "";
                      _geofenceNamecontroller.text = "";
                      _toleranceController.text = "";
                      vehiclename = "--select--";
                      VendorName=vendorName;
                      location = "";
                      status = '--select--';
                      categoryvalue = "--select--";
                      searchController.text = "";
                      BranchName=branchName;
                      vehicleSrNolist.clear();
                      osvfdata?.clear();
                      getBranchList(vendorid);
                        getVehicleList(vendorid, branchid);
                      setState(() {});
                    },
                    child: Icon(
                      Icons.phonelink_erase_rounded,
                      color: MyColors.text4ColorCode,
                    ),
                  ),
                  Text("Clear",
                      style: TextStyle(
                          color: MyColors.text4ColorCode,
                          decoration: TextDecoration.underline,
                          fontSize: 20)),
                ],
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(Icons.close,
                          size: 25, color: MyColors.text4ColorCode)),
                  Text(
                    "Close",
                    style: TextStyle(
                        color: MyColors.text4ColorCode,
                        decoration: TextDecoration.underline,
                        fontSize: 20),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {},
                child: InkWell(
                  onTap: () {

                    if(circleClicked==true)
                    {
                      //print("circle clicked---");
                      overlaytype="Circle";
                    }
                    else if(rectangleClicked==true)
                    {
                      //print("rectangleClicked clicked---");
                      overlaytype="Rectangle";
                    }
                    else if(polygonClicked==true)
                    {
                      //print("Polygon clicked---");

                      overlaytype="Polygon";
                    }
                    else{
                      //print("Not yet clicked---");
                      overlaytype=" ";

                    }
                    //print("vehiclename--"+vehiclename.toString());
                    //print("vehicleid--"+vehicleid.toString());

                    if(_geofenceNamecontroller.text.isNotEmpty &&
                        _descriptiCncontroller.text.isNotEmpty &&
                        _toleranceController.text.isNotEmpty
                        && vvehicleid!=null
                    )
                    {
                      //print("vehiclename--"+vehiclename.toString());
                      //print("vehicleid--"+vvehicleid.length.toString());
                          //print("Address Location==="+addresslocation.toString());

                      if (geofencename.toString().length<3)
                              {
                                //print("IFFFF-----------");

                                Fluttertoast.showToast(
                                  msg: "GeofenceName can not be less then 4 character..!!!",
                                  toastLength: Toast.LENGTH_SHORT,
                                  timeInSecForIosWeb: 1,
                                );
                              }
                              else if (geofencename.toString().contains(" "))
                              {
                                //print(" Else IFFFF-----------111");

                                Fluttertoast.showToast(
                                  msg: "Geofence Name Must be in Alphabets only..!!!",
                                  toastLength: Toast.LENGTH_SHORT,
                                  timeInSecForIosWeb: 1,
                                );
                              }

                             else if(description.toString().length<3){
                                //print(" Else IFFFF-----------222");

                                Fluttertoast.showToast(
                                  msg: "Description Must be 3 Digit..!!!",
                                  toastLength: Toast.LENGTH_SHORT,
                                  timeInSecForIosWeb: 1,
                                );
                              }
                              else if( addresslocation==""){
                                //print(" Else IFFFF-----------333");

                                Fluttertoast.showToast(
                                  msg: "Must search the Address..!!!",
                                  toastLength: Toast.LENGTH_SHORT,
                                  timeInSecForIosWeb: 1,
                                );
                              } else if (overlaytype==" ")
                              {
                                //print(" Else IFFFF-----------444");

                                Fluttertoast.showToast(
                                  msg: "Must Draw Circle/Rectangle/Polygon On Map..!!!",
                                  toastLength: Toast.LENGTH_SHORT,
                                  timeInSecForIosWeb: 1,
                                );
                              }
                                else if(vvehicleid.length==0)
                                {
                                  Fluttertoast.showToast(
                                    msg: "Please Select Vehicle From List..!!!",
                                    toastLength: Toast.LENGTH_SHORT,
                                    timeInSecForIosWeb: 1,
                                  );
                                }
                      else if(status==null)
                      {
                        Fluttertoast.showToast(
                          msg: "Please Select Status..!!!",
                          toastLength: Toast.LENGTH_SHORT,
                          timeInSecForIosWeb: 1,
                        );
                      }

                              else if (overlaytype!=" ") {
                                //print(" Else IFFFF-----------555" +
                                 //   tappedPoint.toString()+overlaytype.toString());

                              /*  if (tappedPoint.latitude == 0 &&
                                    tappedPoint.longitude == 0) {
                                  //print("ifffffffffffffffff");
                                  Fluttertoast.showToast(
                                    msg: "Must Draw Circle/Rectangle/Polygon On Map..!!!",
                                    toastLength: Toast.LENGTH_SHORT,
                                    timeInSecForIosWeb: 1,
                                  );
                                }*/
                                //print("circleAreas=="+circleAreas.toString());
                                //print("rectangleareas=="+rectangleareas.toString());
                                //print("polygonAreas=="+polygonAreas.toString());
                                //print("vehicleid=="+vvehicleid.length.toString());
                                //print("staus=="+status.toString());

                                if (circleAreas=="00000" && rectangleareas=="00000" && polygonAreas=="00000") {
                                  //print("ifffffffffffffffff");
                                  Fluttertoast.showToast(
                                    msg: "Must Draw Circle/Rectangle/Polygon On Map..!!!",
                                    toastLength: Toast.LENGTH_SHORT,
                                    timeInSecForIosWeb: 1,
                                  );
                                }

                              else{
                                //print("call api here-----------");
                                _mainBloc.add(AddGeofenceEvents(
                                    token: token,
                                    vendorid: selectedVendorid,
                                    branchid: selectedbranchid,
                                    geofencename: geofencename,
                                    category: categoryvalue,
                                    description: description,
                                    tolerance: int.parse(tolerance),
                                    showgeofence: status,
                                    latitude: longlatitude.toString() ??
                                        _currentPosition!.latitude.toString(),
                                    longitude: longlongitude.toString() ??
                                        _currentPosition!.longitude.toString(),
                                    overlaytype: overlaytype,
                                    rectanglebond: rectanglebonds,
                                    rectanglearea:rectangleareas,
                                    rectanglehectares: rectanglehectaress,
                                    rectanglekilometer: rectanglekilometers,
                                    rectanglemiles: rectanglemiless,
                                    address: addresslocation.toString(),
                                    vehicleid: vvehicleid,
                                    circleBounds:circleBoundss,
                                    circleRadius:circlerRdiuss,
                                    circleArea:circleAreas,
                                    circlehectares:circlehectaress,
                                    circleKilometer:circleKilometers,
                                    circleMiles:circleMiless,
                                    circleCenterLat:circleCenterLats,
                                    circleCenterLng:circleCenterLngs,
                                    polygonPath:polygonPaths,
                                    polygonArea:polygonAreas,
                                    polygonhectares:polygonhectaress,
                                    polygonKilometer:polygonKilometers,
                                    polygonMiles:polygonMiless
                                ));


                              }
                              }
                    }
                    else{
                      final snackBar = SnackBar(
                        content: const Text("Fill Required Detail"),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                    }
                  },
                  child: Container(
                    alignment: Alignment.center,
                    width: 148,
                    height: 56,
                    margin: const EdgeInsets.only(left: 15),
                    padding: const EdgeInsets.only(
                        top: 6.0, bottom: 6, left: 20, right: 20),
                    decoration: BoxDecoration(
                        color: MyColors.buttonColorCode,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        border:
                            Border.all(color: MyColors.textBoxBorderColorCode)),
                    child: Text(
                      "Save",
                      style: TextStyle(
                          color: MyColors.whiteColorCode, fontSize: 20),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

// AllVehicleDetailEvents -----------
  _addvehiclemaster() {
    return LoadingOverlay(
      isLoading: _isLoading,
     //opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: Color(0xFFCE4A6F),
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context, state) {
          //! VechileId and vechile number in flutter---------------------
          if (state is VehicleVSrNoLoadingState) {
            //print("VehicleVSrNoLoadingState enter in the loading sate");
            const Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is VehicleVSrNoLoadedState) {
            if(state.vehiclevsrnoresponse.succeeded ==true)
              {
                if (state.vehiclevsrnoresponse.data != null) {
                  //print("VehicleVSrNoLoadingState data is Loaded state");
                  osvfdata!.clear();

                  osvfdata!.addAll(state.vehiclevsrnoresponse.data!);

                  // overspeedfilter!.addAll(state.overspeedFilter.data!);
                  osvfdata!.forEach((element) {
                    //print("VehicleVSrNoLoadingState element is Printed");
                  });
                    //print("iscontainerselected---"+iscontainerselected.toString());
                }

              }
            else{
              iscontainerselected=false;


            }

          } else if (state is VehicleVSrNoErorrState) {
            //print("Something went Wrong  data VehicleVSrNoErorrState");
            Fluttertoast.showToast(
              msg: state.msg,
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
            );
          }
          //! AddGeofence Create--------
          if (state is AddGeofenceLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is AddGeofenceLoadedState) {
            setState(() {
              _isLoading = false;
            });
            if(state.addGeofenceResponse.data !=null)
              {

                //print("IFFFFFFFFF");

                SaveGeofenceDialog().popUp(context,
                    "Well done! Record Save Successfully....!!");
              }
            if(state.addGeofenceResponse.errors!=null)
              {
                Fluttertoast.showToast(
                  msg:  "Only Alphanumeric value allow in GeofenceName",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
              }

          } else if (state is AddGeofenceErrorState) {
            setState(() {
              _isLoading = false;
            });
            Fluttertoast.showToast(
              msg: state.msg,
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
            );
          }
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
                top: 20.0, left: 15, right: 15, bottom: 20),
            child: Column(
              children: [
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Text(
                            "Vendor Name",
                            style: TextStyle(fontSize: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )),
                /*TextField(
                  controller: _vendorNamecontroller,
                  enabled: false, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.whiteColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide:
                          BorderSide(width: 1, color: MyColors.buttonColorCode),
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
                            width: 1, color: MyColors.textBoxBorderColorCode)),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)),
                    hintText: "Type here",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textFieldHintColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),*/
                GestureDetector(
                  onTap: () {
                    if(isInsideOneCompany){
                      setState(() {
                        isVendorcontainerselected = false;

                      });

                    }else{
                      setState(() {
                        isVendorcontainerselected = true;

                      });

                    }
                    setState(() {});
                  },
                  child:
                  /*Container(

                    margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                    height: 50.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(width: 1.0, color: Colors.grey),
                    ),
                    *//*height: 40.0,
                    width: double.infinity,
                    margin: EdgeInsets.only(left: 20.0, right: 20.0),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(color: Colors.grey)),*//*



                    child: ListTile(
                      leading: Text(VendorName ?? "--select--"),
                      trailing: Icon(Icons.keyboard_arrow_down),
                    ),
                  ),*/

                  isInsideOneCompany?
                  Container(
                    margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                    height: 50.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(width: 1.0, color: Colors.grey),

                    ),
                    /* height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*/
                    child: ListTile(
                      tileColor: MyColors.textFieldBackgroundColorCode,
                      leading: Text(VendorName ?? vendorName.toString()),
                      // enabled: false,

                    ),
                  )
                      :
                  Container(
                    margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                    height: 50.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(width: 1.0, color: Colors.grey),

                    ),
                    /* height: 40.0,
                            width: double.infinity,
                            margin: EdgeInsets.only(left: 20.0, right: 20.0),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10.0),
                                border: Border.all(color: Colors.grey)),*/
                    child: ListTile(
                      leading: Text(VendorName ?? vendorName.toString()),
                      trailing:
                      isVendorcontainerselected?
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_up,
                        ),
                        onPressed: () {
                          isVendorcontainerselected = false;
                          setState(() {});
                        },
                      )
                          :

                      IconButton(
                        icon: Icon(
                            Icons.keyboard_arrow_down),

                        onPressed: () {

                          if(isInsideOneCompany){

                          }else {
                            isVendorcontainerselected = true;

                            isBranchcontainerselected = false;
                            iscontainerselected = false;
                            category = false;
                            geostatus = false;

                            setState(() {});
                          }
                        },
                      ),

                    ),

                  ),
                ),
                isVendorcontainerselected
                    ? Card(
                  elevation: 3.0,
                  child: Container(
                    height: 150.0,
                    width: double.infinity,
                    margin: EdgeInsets.only(left: 20.0, right: 20.0),
                    child: ListView.builder(
                      itemCount: vendorList!.length,
                      itemBuilder: (BuildContext context, int index) {
                        return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GestureDetector(
                              onTap: () {
                                isVendorcontainerselected = false;
                                selectedVendorid = vendorList![index].vendorId;
                                VendorName = vendorList![index]
                                    .vendorName
                                    .toString();
                                setState(() {});
                                    //print("VendorName---"+VendorName.toString());
                                //print("selectedVendorid---"+selectedVendorid.toString());
                                branchList.clear();
                                vehicleSrNolist.clear();
                                BranchName="--Select--";
                                vehiclename="--Select--";
                                getBranchList(
                                    vendorList[index].vendorId!);
                                osvfdata!.clear();
                                iscontainerselected=false;
                                isBranchcontainerselected=false;
                                //vehicleSrNolist.clear();
                                /*setState(() {
                                  selectedVendorid =
                                  vendorList[index].vendorId!;
                                  selectedbranchid = 0;
                                  branchList.clear();
                                 *//* getBranchList(
                                      vendorList[index].vendorId!);*//*
                                });*/
                              },
                              child: SizedBox(
                                height: 40.0,
                                width: 50.0,
                                child: Text(vendorList![index]
                                    .vendorName
                                    .toString()),
                              ),
                            ));
                      },
                    ),
                  ),
                )
                    : SizedBox(),
               /* vendorList.length == 0
                    ? Container()
                    : GridView.builder(
                  // physics: NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 10 / 4,
                      mainAxisSpacing: 6.0,
                      crossAxisSpacing: 6.0,
                    ),
                    itemCount: vendorList.length,
                    itemBuilder: (context, index) {
                      return Container(
                          padding: EdgeInsets.all(10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: MyColors.dateIconColorCode,
                              borderRadius:
                              BorderRadius.all(Radius.circular(22))),
                          child: Row(
                            children: [
                              Expanded(
                                  child: Text(
                                    vendorList[index]
                                        .vendorName!,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: MyColors.whiteColorCode,
                                        fontSize: 16),
                                  )),
                              GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      vendorList
                                          .removeAt(index);
                                    });
                                  },
                                  child: Icon(
                                    Icons.close,
                                    color: MyColors.whiteColorCode,
                                  ))
                            ],
                          ));
                    }),*/

                /*Container(
                  decoration: BoxDecoration(
                      color: MyColors.textFieldBackgroundColorCode,
                      border: Border.all(color: MyColors.textBoxBorderColorCode,width: 2)
                  ),
                  child: DropdownButton(
                    value: dropdownvalue,
                    underline: SizedBox(),
                    icon: const Icon(Icons.keyboard_arrow_down),
                    items: items.map((String items) {
                      return DropdownMenuItem(
                        value: items,
                        child: Container(
                          */ /* decoration: BoxDecoration(
                            border: Border.all(color:MyColors.text3greyColorCode )
                          ),*/ /*
                            padding: EdgeInsets.only(left: 10),
                            width: MediaQuery.of(context).size.width-58,
                            child: Text(items,style: TextStyle(fontSize: 18))
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        dropdownvalue = newValue!;
                      });
                    },
                  ),
                ),*/
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 17, bottom: 8),
                      child: Row(
                        children: [
                          Text(
                            "Branch Name",
                            style: TextStyle(fontSize: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )),

                GestureDetector(
                  onTap: () {
                    //print("vendor Name---"+VendorName.toString());
                    if(VendorName==null)
                      {
                        Fluttertoast.showToast(
                          msg: "Please Select Vendor Name..!!!",
                          toastLength: Toast.LENGTH_SHORT,
                          timeInSecForIosWeb: 1,
                        );
                      }
                    else
                      {
                        if(isBranchListOneItem){
                          isBranchcontainerselected = false;

                        }
                        else{
                          isBranchcontainerselected = true;

                        }

                      }
                    setState(() {});
                  },
                  child:
                 /* Container(
                   *//* height: 40.0,
                    width: double.infinity,
                    margin: EdgeInsets.only(left: 20.0, right: 20.0),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(color: Colors.grey)),*//*


                    margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                    height: 50.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(width: 1.0, color: Colors.grey),
                    ),

                    child: ListTile(
                      leading: Text(BranchName ?? "--select--"),
                      trailing: Icon(Icons.keyboard_arrow_down),
                    ),
                  ),*/
                  isBranchListOneItem
                      ?
                  Container(
                    margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                    height: 50.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(width: 1.0, color: Colors.grey),

                    ),
                    /* height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*/
                    child: ListTile(
                      tileColor: MyColors.textFieldBackgroundColorCode,
                      leading: Text(BranchName ?? branchName.toString()),
                      // enabled: false,

                    ),
                  )
                      :
                  Container(
                    margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                    height: 50.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(width: 1.0, color: Colors.grey),

                    ),
                    /* height: 40.0,
                            width: double.infinity,
                            margin: EdgeInsets.only(left: 20.0, right: 20.0),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10.0),
                                border: Border.all(color: Colors.grey)),*/
                    child: ListTile(
                      leading: Text(BranchName ?? branchName.toString()),
                      trailing:
                      isBranchcontainerselected?
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_up,
                        ),
                        onPressed: () {
                          isBranchcontainerselected = false;
                          setState(() {});
                        },
                      )
                          :

                      IconButton(
                        icon: Icon(
                            Icons.keyboard_arrow_down),

                        onPressed: () {
                          isBranchcontainerselected = true;

                          isVendorcontainerselected=false;

                          iscontainerselected=false;
                          category=false;
                          geostatus=false;

                          setState(() {});
                        },
                      ),

                    ),

                  ),
                ),
                isBranchcontainerselected
                    ? Card(
                  elevation: 3.0,
                  child: Container(
                    height: 150.0,
                    width: double.infinity,
                    margin: EdgeInsets.only(left: 20.0, right: 20.0),
                    child: ListView.builder(
                      itemCount: branchList!.length,
                      itemBuilder: (BuildContext context, int index) {
                        return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GestureDetector(
                              onTap: () {
                                isBranchcontainerselected = false;
                                iscontainerselected=false;
                                isVendorcontainerselected = false;
                                selectedbranchid = branchList![index].branchId;
                                BranchName = branchList![index]
                                    .branchName
                                    .toString();


                                //print("selectedbranchid---"+selectedbranchid.toString());
                                osvfdata!.clear();
                                setState(() {});
                                getVehicleList(

                                selectedVendorid,selectedbranchid);


                                /*setState(() {
                                  selectedVendorid =
                                  vendorList[index].vendorId!;
                                  selectedbranchid = 0;
                                  branchList.clear();
                                 *//* getBranchList(
                                      vendorList[index].vendorId!);*//*
                                });*/
                              },
                              child: SizedBox(
                                height: 40.0,
                                width: 50.0,
                                child: Text(branchList![index]
                                    .branchName
                                    .toString()),
                              ),
                            ));
                      },
                    ),
                  ),
                )
                    : SizedBox(),

                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 17.0, bottom: 8),
                      child: Row(
                        children: [
                          Text(
                            "Geofence Name",
                            style: TextStyle(fontSize: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )),
                TextField(
                  onChanged: (value) {
                    geofencename = value.toString();
                    setState(() {});
                  },
                  controller: _geofenceNamecontroller,
                  enabled: true, // to trigger disabledBorder
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(
                        RegExp('^[a-zA-Z][a-zA-Z ]*')),
                  ],
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.whiteColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide:
                          BorderSide(width: 1, color: MyColors.buttonColorCode),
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
                            width: 1, color: MyColors.textBoxBorderColorCode)),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)),
                    hintText: "Type here",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textFieldHintColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text(
                            "Category",
                            style: TextStyle(fontSize: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )),
                GestureDetector(
                  onTap: () {
                    category = true;
                    setState(() {});
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: MyColors.textBoxBorderColorCode, width: 2),
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      color: MyColors.whiteColorCode,
                    ),
                    width: MediaQuery.of(context).size.width,
                    height: 50.0,
                    child: ListTile(
                      leading: Text(categoryvalue ?? "--Select--"),
                      trailing:
                      //Icon(Icons.keyboard_arrow_down),
                      category?
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_up,
                        ),
                        onPressed: () {
                          category = false;
                          setState(() {});
                        },
                      )
                          :

                      IconButton(
                        icon: Icon(
                            Icons.keyboard_arrow_down),

                        onPressed: () {
                          category = true;
                          isBranchcontainerselected=false;
                          isVendorcontainerselected=false;
                          iscontainerselected=false;
                          geostatus=false;

                          setState(() {});
                        },
                      ),
                    ),
                  ),
                ),
                category
                    ? Card(
                        child: SizedBox(
                          height: 100.0,
                          width: MediaQuery.of(context).size.width,
                          child: ListView.builder(
                            itemCount: provideritems.length,
                            itemBuilder: (BuildContext context, int index) {
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: GestureDetector(
                                  onTap: () {
                                    category = false;
                                    categoryvalue =
                                        provideritems[index].toString();
                                    setState(() {});
                                    //print("Category Value==="+categoryvalue);
                                  },
                                  child: Text(
                                    provideritems[index].toString(),
                                    style: TextStyle(color: Colors.black),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      )
                    : SizedBox(),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 17, bottom: 8.0),
                      child: Row(
                        children: [
                          Text(
                            "Description",
                            style: TextStyle(fontSize: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )),
                TextField(
                  controller: _descriptiCncontroller,
                  onChanged: (value) {
                    description = value.toString();
                  },
                  enabled: true, // to trigger disabledBorder
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(
                        RegExp('^[a-zA-Z][a-zA-Z ]*')),
                  ],
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.whiteColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide:
                          BorderSide(width: 1, color: MyColors.buttonColorCode),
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
                            width: 1, color: MyColors.textBoxBorderColorCode)),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)),
                    hintText: "Type here",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textFieldHintColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text(
                            "Tolerance",
                            style: TextStyle(fontSize: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )),
                TextField(
                  onChanged: (value) {
                    tolerance = value.toString();
                  },
                  controller: _toleranceController,
                  enabled: true, // to trigger disabledBorder
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly
                  ],
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: MyColors.whiteColorCode,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide:
                          BorderSide(width: 1, color: MyColors.buttonColorCode),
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
                            width: 1, color: MyColors.textBoxBorderColorCode)),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(
                            width: 2, color: MyColors.buttonColorCode)),
                    hintText: "Type here",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textFieldHintColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                  keyboardType: TextInputType.number,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text(
                            "Select Vehicle",
                            style: TextStyle(fontSize: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )),
                GestureDetector(
                  onTap: () {
                    //print("BranchName"+BranchName.toString());
                    if(BranchName==null || BranchName== "--Select--" )
                      {
                        Fluttertoast.showToast(
                          msg: "Please Select Branch Name..!!!",
                          toastLength: Toast.LENGTH_SHORT,
                          timeInSecForIosWeb: 1,
                        );
                      }

                    else{
                      iscontainerselected=true;

                    }
                    setState(() {});
                  },
                  child: Container(
                   /* height: 40.0,
                    width: double.infinity,
                    margin: EdgeInsets.only(left: 20.0, right: 20.0),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(color: Colors.grey)),*/

                    margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                    height: 50.0,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(width: 1.0, color: Colors.grey),
                    ),


                    child: ListTile(
                      leading: Text(vehiclename ?? "--select--"),
                      trailing:
                      iscontainerselected?
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_up,
                        ),
                        onPressed: () {
                          iscontainerselected = false;
                          setState(() {});
                        },
                      )
                          :

                      IconButton(
                        icon: Icon(
                            Icons.keyboard_arrow_down),

                        onPressed: () {
                          iscontainerselected = true;
                          isBranchcontainerselected=false;
                          isVendorcontainerselected=false;
                          category=false;
                          geostatus=false;


                          setState(() {});
                        },
                      ),
                     // Icon(Icons.keyboard_arrow_down),
                    ),


                  ),
                ),
                iscontainerselected
                    ?
                /*Card(
                        elevation: 3.0,
                        child: Container(
                          height: 150.0,
                          width: double.infinity,
                          margin: EdgeInsets.only(left: 20.0, right: 20.0),
                          child: ListView.builder(
                            itemCount: osvfdata!.length,
                            itemBuilder: (BuildContext context, int index) {
                              return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: GestureDetector(
                                    onTap: () {
                                      iscontainerselected = false;
                                      isBranchcontainerselected = false;
                                      isVendorcontainerselected = false;
                                      vehicleid = osvfdata![index].vsrNo;
                                      //print("vehicleid--------------------->>>>>>>>>>>"+vehicleid.toString());
                                      vehiclename = osvfdata![index]
                                          .vehicleRegNo
                                          .toString();
                                      setState(() {});
                                    },
                                    child: SizedBox(
                                      height: 40.0,
                                      width: 50.0,
                                      child: Text(osvfdata![index]
                                          .vehicleRegNo
                                          .toString()),
                                    ),
                                  ));
                            },
                          ),
                        ),
                      )*/

                Card(
                  elevation: 3.0,
                  child: Container(
                    height: 150.0,
                    width: double.infinity,
                    margin: EdgeInsets.only(left: 20.0, right: 20.0),
                    child: ListView.builder(
                      itemCount: osvfdata!.length,
                      itemBuilder: (BuildContext context, int index) {
                        return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GestureDetector(
                              onTap: () {
                                iscontainerselected = false;
                                var data= osvfdata![index].vsrNo;
                                if(data=="ALL" )
                                {
                                  for(int i=1;i<osvfdata!.length;i++){
                                    vehicleid ={
                                      "vehicleId":osvfdata!.elementAt(i).vsrNo
                                    };
                                    vvehicleid.add(vehicleid);
                                    //print("vehicleid length----------"+vvehicleid.length.toString());

                                    //vehicleid.add("vehicleId",osvfdata!.elementAt(i).vsrNo);
                                  }
                                  //print("vehicleid length----------"+vehicleid.length.toString());
                                }else{
                                  vehicleid ={
                                    "vehicleId":osvfdata![index].vsrNo
                                  };
                                  vvehicleid.add(vehicleid);

                                  //print("vehicleid length----------"+vvehicleid.length.toString());

                                }


                                vehiclename = osvfdata![index]
                                    .vehicleRegNo
                                    .toString();
                                setState(() {});
                              },
                              child: SizedBox(
                                height: 40.0,
                                width: 50.0,
                                child: Text(osvfdata![index]
                                    .vehicleRegNo
                                    .toString()),
                              ),
                            ));
                      },
                    ),
                  ),
                )
                    : SizedBox(),
                selectedvehicleSrNoDetailslist.length == 0
                    ? Container()
                    : GridView.builder(
                        // physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 10 / 4,
                          mainAxisSpacing: 6.0,
                          crossAxisSpacing: 6.0,
                        ),
                        itemCount: selectedvehicleSrNoDetailslist.length,
                        itemBuilder: (context, index) {
                          return Container(
                              padding: EdgeInsets.all(10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: MyColors.dateIconColorCode,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(22))),
                              child: Row(
                                children: [
                                /*  Expanded(
                                      child: */
                                      Text(
                                    selectedvehicleSrNoDetailslist[index]
                                        .vehicleRegNo!,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: MyColors.whiteColorCode,
                                        fontSize: 16),
                                  ),
                                 // ),
                                  GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedvehicleSrNoDetailslist
                                              .removeAt(index);
                                        });
                                      },
                                      child: Icon(
                                        Icons.close,
                                        color: MyColors.whiteColorCode,
                                      ))
                                ],
                              ));
                        }),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 8),
                      child: Row(
                        children: [
                          Text(
                            "Status",
                            style: TextStyle(fontSize: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )),
                GestureDetector(
                  onTap: () {
                    geostatus = true;
                    setState(() {});
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: MyColors.textBoxBorderColorCode, width: 2),
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      color: MyColors.whiteColorCode,
                    ),
                    width: MediaQuery.of(context).size.width,
                    height: 50.0,
                    child: ListTile(
                      leading: Text(status ?? "--Select--"),
                      trailing:
                      geostatus?
                      IconButton(
                        icon: Icon(
                          Icons.keyboard_arrow_up,
                        ),
                        onPressed: () {
                          geostatus = false;
                          setState(() {});
                        },
                      )
                          :

                      IconButton(
                        icon: Icon(
                            Icons.keyboard_arrow_down),

                        onPressed: () {
                          geostatus = true;
                          isBranchcontainerselected=false;
                          isVendorcontainerselected=false;
                          iscontainerselected=false;
                          category=false;
                          setState(() {});
                        },
                      ),                      //Icon(Icons.keyboard_arrow_down),
                    ),
                  ),
                ),
                geostatus
                    ? Card(
                        child: SizedBox(
                          height: 100.0,
                          width: MediaQuery.of(context).size.width,
                          child: ListView.builder(
                            itemCount: items.length,
                            itemBuilder: (BuildContext context, int index) {
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: GestureDetector(
                                  onTap: () {
                                    geostatus = false;
                                    status = items[index].toString();
                                    setState(() {});
                                  },
                                  child: Text(
                                    items[index].toString(),
                                    style: TextStyle(color: Colors.black),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      )
                    : SizedBox(),
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    BlocBuilder<MainBloc, MainState>(
                      builder: (context, state) {
                        return Container(
                          margin: const EdgeInsets.only(top: 17, bottom: 8),
                          height: 500,
                          decoration: BoxDecoration(
                              color: MyColors.appDefaultColorCode,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10))),
                          child:
                         /* GoogleMap(
                            zoomGesturesEnabled: true,
                            myLocationEnabled:
                                true, //enable Zoom in, out on map
                            myLocationButtonEnabled: true,

                            initialCameraPosition: CameraPosition(
                              //innital position in map
                              target: LatLng(
                                  _currentPosition!.latitude == null
                                      ? 18.5204
                                      : _currentPosition!.latitude,
                                  _currentPosition!.longitude == null
                                      ? 73.8567
                                      : _currentPosition!
                                          .longitude), //initial position
                              zoom: 13.0,
                              //initial zoom level
                            ),
                            markers: _marker,
                            onMapCreated: (controller) {
                              //method called when map is created
                              setState(() {
                                mapController = controller;
                              });
                            },
                          ),*/

                          GoogleMap(
                            onMapCreated: (controller) {
                              _mapController = controller;
                            },
                            gestureRecognizers: {
                              Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer())
                            },
                            onTap:
                             /*(LatLng latLng) {
              _addMarker(latLng);
            },*/
                                (LatLng point) {
                   //  _addCircle(point);
                              tappedPoint=point;
                              if(circleClicked==true){
                                circleBoundss="00000";
                                circlerRdiuss="00000";
                                circleAreas="00000";
                                circlehectaress="00000";
                                circleKilometers="00000";
                                circleMiless="00000";
                                circleCenterLats="00000";
                                circleCenterLngs="00000";
                                polygonPaths="00000";
                                polygonAreas="00000";
                                polygonhectaress="00000";
                                polygonKilometers="00000";
                                polygonMiless="00000";
                                rectanglebonds="00000";
                                rectangleareas="00000";
                                rectanglehectaress="00000";
                                rectanglekilometers="00000";
                                rectanglemiless="00000";
                                _drawCircle(circleRadius!,tappedPoint);
                           _addMarker(tappedPoint);
                                _mapController?.animateCamera(CameraUpdate.newCameraPosition(
                                    CameraPosition(
                                        target: tappedPoint,
                                        zoom: 15)));
                                //_calculateCircleInfo(tappedPoint, circleRadius!);
                              }
                              else if(rectangleClicked==true){
                                circleBoundss="00000";
                                circlerRdiuss="00000";
                                circleAreas="00000";
                                circlehectaress="00000";
                                circleKilometers="00000";
                                circleMiless="00000";
                                circleCenterLats="00000";
                                circleCenterLngs="00000";
                                polygonPaths="00000";
                                polygonAreas="00000";
                                polygonhectaress="00000";
                                polygonKilometers="00000";
                                polygonMiless="00000";
                                rectanglebonds="00000";
                                rectangleareas="00000";
                                rectanglehectaress="00000";
                                rectanglekilometers="00000";
                                rectanglemiless="00000";
                                _drawRectangle(rectangleRadius!,tappedPoint );
                                _mapController?.animateCamera(CameraUpdate.newCameraPosition(
                                    CameraPosition(
                                        target: tappedPoint,
                                        zoom: 15)));
                              }
                              else if(polylineClicked==true){
                                circleBoundss="00000";
                                circlerRdiuss="00000";
                                circleAreas="00000";
                                circlehectaress="00000";
                                circleKilometers="00000";
                                circleMiless="00000";
                                circleCenterLats="00000";
                                circleCenterLngs="00000";
                                polygonPaths="00000";
                                polygonAreas="00000";
                                polygonhectaress="00000";
                                polygonKilometers="00000";
                                polygonMiless="00000";
                                rectanglebonds="00000";
                                rectangleareas="00000";
                                rectanglehectaress="00000";
                                rectanglekilometers="00000";
                                rectanglemiless="00000";
                                //_onTap(tappedPoint);
                                /*   if(tappedPoints.isNotEmpty){
                  if(tappedPoint==tappedPoints.first){
                    //print("ifffffff");
                    _calculatePolygonProperties();
                  }
                  else{
                    //print("inside elseeeeeeeeee");

                    _addPoint(tappedPoint);
                      addMarker(tappedPoint);
                  }
                }
                else{
                  //print(" elseeeeeeeeee");

                  _addPoint(tappedPoint);
                  addMarker(tappedPoint);

                }*/
                                if(tappedPoints.isNotEmpty)
                                {
                                  //print("ifff");
                                  _addPoint(tappedPoint);
                                  addMarkerr(tappedPoint);


                                }
                                else{
                                  //print("elseeee");

                                  addMarker(tappedPoint);
                                  _addPoint(tappedPoint);

                                }



                              }
                            },
                            markers: _markers,
                            polygons: _polygons,
                            circles: _circles,
                            polylines: _polylines,
                            // polylines: Set<Polyline>.of([]),
                            initialCameraPosition: CameraPosition(
                              target: LatLng(18.6002020045, 73.7369930528),
                              zoom: 12,
                            ),
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.only(top: 30.0, left: 15, right: 15),
                      child: TextField(
                        controller: searchController,

                        onChanged: (value) => _onSearchTextChanged(value),
                        enabled: true,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(
                              RegExp("[0-9a-zA-Z]")),
                        ], // to trigger disabledBorder
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: MyColors.whiteColorCode,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide: BorderSide(
                                width: 1, color: MyColors.buttonColorCode),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide:
                                BorderSide(width: 1, color: Colors.orange),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide: BorderSide(
                                width: 1, color: MyColors.textColorCode),
                          ),
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide(
                                width: 1,
                              )),
                          errorBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide(
                                  width: 1,
                                  color: MyColors.textBoxBorderColorCode)),
                          focusedErrorBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide(
                                  width: 2, color: MyColors.buttonColorCode)),
                          hintText: "Search Location",
                          prefixIcon  : Icon(
                            Icons.search,
                            size: 24,
                            color: MyColors.dateIconColorCode,
                          ),
                         /* hintStyle:
                              TextStyle(fontSize: 18, color: Colors.black),*/
                          errorText: "",
                        ),
                        obscureText: false,
                      ),
                    ),
                    onseaerchtextn
                        ? Container(
                            margin: EdgeInsets.only(
                                top: 115.0, left: 20.0, right: 20.0),
                            height: 150.0,
                            width: double.infinity,
                            decoration: BoxDecoration(color: Colors.white),
                            child: ListView.builder(
                              itemCount: _predictions.length,
                              itemBuilder: (context, index) {
                                return ListTile(
                                  onTap: () {
                                    location = _predictions[index]
                                        .description
                                        .toString();
                                    searchController.text = _predictions[index]
                                        .description
                                        .toString();
                                    onseaerchtextn = false;
                                    addresslocation = location
                                        .replaceAll(",", "")
                                        .replaceAll(" ", "");
                                    _onPredictionSelected(_predictions[index]);
                                    setState(() {});
                                  },
                                  title: Text(_predictions[index]
                                      .description
                                      .toString()),
                                );
                              },
                            ),
                          )
                        : SizedBox(),
                    Positioned(
                      bottom: 16,
                   //  right: 5,
                   left: 10,
                  width: MediaQuery.of(context).size.width,
                    //  double.infinity


                      child:
                      SingleChildScrollView(
                    //    mainAxisAlignment: MainAxisAlignment.spaceAround,
                      //  crossAxisAlignment: CrossAxisAlignment.center,
                        scrollDirection: Axis.horizontal,
                        child:
                        Padding(
                            padding: const EdgeInsets.only(
                                top: 20.0, left: 15, right: 90, bottom: 10),
                        child:
                          Row(children: [
                            ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _circles.clear();
                                    _polygons.clear();
                                    _markers.clear();
                                    tappedPoints.clear();
                                    circleBoundss="00000";
                                    circlerRdiuss="00000";
                                    circleAreas="00000";
                                    circlehectaress="00000";
                                    circleKilometers="00000";
                                    circleMiless="00000";
                                    circleCenterLats="00000";
                                    circleCenterLngs="00000";
                                    polygonPaths="00000";
                                    polygonAreas="00000";
                                    polygonhectaress="00000";
                                    polygonKilometers="00000";
                                    polygonMiless="00000";
                                    rectanglebonds="00000";
                                    rectangleareas="00000";
                                    rectanglehectaress="00000";
                                    rectanglekilometers="00000";
                                    rectanglemiless="00000";
                                  });
                                  _showRadiusDialog(context, 'rectangle');
                                },
                                child: Text('Draw Rectangle'),
                                style:  ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),


                                    ),
                                    //fixedSize:Size(MediaQuery.of(context).size.width/2.1, 3)



                                )
                            ),

                            SizedBox(height: 5),
                            ElevatedButton(

                              onPressed: () {
                                setState(() {
                                  _circles.clear();
                                  _polygons.clear();
                                  tappedPoints.clear();
                                  _markers.clear();
                                  circleBoundss="00000";
                                  circlerRdiuss="00000";
                                  circleAreas="00000";
                                  circlehectaress="00000";
                                  circleKilometers="00000";
                                  circleMiless="00000";
                                  circleCenterLats="00000";
                                  circleCenterLngs="00000";
                                  polygonPaths="00000";
                                  polygonAreas="00000";
                                  polygonhectaress="00000";
                                  polygonKilometers="00000";
                                  polygonMiless="00000";
                                  rectanglebonds="00000";
                                  rectangleareas="00000";
                                  rectanglehectaress="00000";
                                  rectanglekilometers="00000";
                                  rectanglemiless="00000";
                                });

                                _showRadiusDialog(context, 'circle');
                              },

                              child:
                             // Expanded(child:
                              Text('Draw Circle',

                              ),
                            //  ),
                              style:  ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),),

                              ),
                            ),
                            SizedBox(height: 5),
                            ElevatedButton(
                              style:  ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),),
                              ),
                              onPressed: () {
                                setState(() {
                                  _circles.clear();
                                  _polygons.clear();
                                  _markers.clear();
                                  tappedPoints.clear();
                                  rectangleClicked=false;
                                  circleClicked=false;
                                  polylineClicked=true;
                                  polygonClicked=true;
                                  //print ("polylineClicked--------"+polylineClicked.toString());
                                  circleBoundss="00000";
                                  circlerRdiuss="00000";
                                  circleAreas="00000";
                                  circlehectaress="00000";
                                  circleKilometers="00000";
                                  circleMiless="00000";
                                  circleCenterLats="00000";
                                  circleCenterLngs="00000";
                                  polygonPaths="00000";
                                  polygonAreas="00000";
                                  polygonhectaress="00000";
                                  polygonKilometers="00000";
                                  polygonMiless="00000";
                                  rectanglebonds="00000";
                                  rectangleareas="00000";
                                  rectanglehectaress="00000";
                                  rectanglekilometers="00000";
                                  rectanglemiless="00000";
                                });
                                if (tappedPoints.length > 2) {
                                  // Create a polygon with tapped points
                                  setState(() {
                                    _polygons.add(
                                      Polygon(
                                        polygonId: PolygonId('polygon'),
                                        points: tappedPoints,
                                        strokeWidth: 2,
                                        strokeColor: Colors.blue,
                                        fillColor: Colors.blue.withOpacity(0.3),
                                      ),
                                    );
                                    tappedPoints.clear(); // Clear tapped points for next polygon
                                  });
                                }
                                // _showRadiusDialog(context, 'circle');
                              },
                              child: Text('Draw Any Shape'),

                            ),
                          ],
                          )


                      ),),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
  double _toRadians(double degree) {
    return degree * pi / 180;
  }
  double _calculateArea() {
    double total = 0.0;

    for (var i = 0; i < tappedPoints.length - 1; i++) {
      LatLng point1 = tappedPoints[i];
      LatLng point2 = tappedPoints[i + 1];

      total += _toRadians(point2.longitude - point1.longitude) *
          (2 +
              sin(_toRadians(point1.latitude)) +
              sin(_toRadians(point2.latitude)));
    }

    return total * 6378137 * 6378137 / 2;
  }
  Future<String> getCompanylist() async {
    setState(() {
      _isLoading = true;
    });
   /* String url = Constant.getLiveTrackingCompanyUrl;

    //print(url);
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );
    //print(response.body);*/


    final url = Uri.parse(Constant.getLiveTrackingCompanyUrl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    // vendorList=vendorResponseFromJson(response.body);
    if(superUser=="Y") {
      setState(() {
        vendorList = vendorResponseFromJson(responseBody).data!;
        isInsideOneCompany=false;
      });


    }
    else{
      //print("vendorList.vendorid ---"+vendorid.toString());
      //print("vendorList.vendorName ---"+vendorName.toString());
setState(() {
  VendorDatum v=new VendorDatum(vendorId: vendorid,vendorName: vendorName);
  vendorList.add(v);
  isInsideOneCompany=true;
});


      //print("vendorList.length---"+vendorList.length.toString());
      //print("vendorList.length---"+vendorList.first.vendorName.toString());

      //print("Else---");
    }

    setState(() {
      _isLoading = false;
    });

    return "Success";
  }

  void _calculatePolygonProperties() {
    if (tappedPoints.length < 3) {
      return;
    }
    /*circleBoundss="00000";
    circlerRdiuss="00000";
    circleAreas="00000";
    circlehectaress="00000";
    circleKilometers="00000";
    circleMiless="040000";
    circleCenterLats="00000";
    circleCenterLngs="00000";
    rectanglebonds="00000";
    rectangleareas="000000";
    rectanglehectaress="00000";
    rectanglekilometers="00000";
    rectanglemiless="00000";
    polygonAreas="00000";
    polygonhectaress="00000";
    polygonKilometers="00000";
    polygonMiless="00000";*/
    double area = _calculateArea();
    double hectares = area / 10000;
    double kilometers = sqrt(area) / 1000;
    double miles = kilometers / 1.60934;

    //print('Polygon Area: $area square meters');
    //print('Polygon Hectares: $hectares hectares');
    //print('Polygon Kilometers: $kilometers km');
    //print('Polygon Miles: $miles miles');
    for(int i=0;i<tappedPoints.length;i++)
      {
     // polygonPaths=tappedPoints.elementAt(i).latitude.toString()+ " ,"+tappedPoints.elementAt(i).longitude.toString();

      }
    polygonPaths=tappedPoints.toString();
    //print('polygonPaths ========================: $polygonPaths');

    polygonAreas=area.toString();
    polygonhectaress=hectares.toString();
    polygonKilometers=kilometers.toString();
    polygonMiless=polygonMiless.toString();
    if(polygonAreas.length>20)
    {
      polygonAreas=area.toString().substring(0,18);
    }
    if(polygonhectaress.length>20)
    {
      polygonhectaress=hectares.toString().substring(0,18);
    }
    if(polygonKilometers.length>20)
    {
      polygonKilometers=kilometers.toString().substring(0,18);
    }  if(polygonMiless.length>20)
    {
      polygonMiless=polygonMiless.toString().substring(0,18);
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('                 Polygon  Information      '),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text('Circle Bounds: ${_circles.first.toString()}'),
                Text('Area (Square Meters):: $area sq.m'),
                Text('Area (Hectares):: $hectares ha'),
                Text('Area (Square Kilometers): $kilometers sq.km'),
                Text('Area (Square Miles): $miles sq.mi'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> addMarker(LatLng position) async {
    final MarkerId markerId = MarkerId(position.toString());
    final Marker marker = Marker(
      onTap: (){
        _addPoint(position);

        _calculatePolygonProperties();
        polylineClicked=false;
      }


      ,
      markerId: markerId,
      position: position,
      icon: await BitmapDescriptor.fromAssetImage(
          const ImageConfiguration(
              devicePixelRatio: 1.0, size: Size(20, 20)),

          'assets/icons8-filled-circle-24.png'),
      /*onTap: () {
        // Handle marker tap
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              content: CustomInfoWindow(
                title: 'Custom Info Window',
                snippet: 'This is a custom info window for the marker.',
              ),
            );
          },
        );
      }*/
    );
    setState(() {
      _markers.add(marker);
    });
  }

  Future<void> addMarkerr(LatLng position) async {
    final MarkerId markerId = MarkerId(position.toString());
    final Marker marker = Marker(
      markerId: markerId,
      position: position,
      icon: await BitmapDescriptor.fromAssetImage(
          const ImageConfiguration(
              devicePixelRatio: 1.0, size: Size(20, 20)),

          'assets/icons8-filled-circle-24.png'),
      /*onTap: () {
        // Handle marker tap
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              content: CustomInfoWindow(
                title: 'Custom Info Window',
                snippet: 'This is a custom info window for the marker.',
              ),
            );
          },
        );
      }*/
    );
    setState(() {
      _markers.add(marker);
    });
  }
  void _addPoint(LatLng point) {
    //print("Addpoint called----");
    setState(() {
      if (tappedPoints.isEmpty || (tappedPoints.length >= 2 && tappedPoints.last == tappedPoints.first)) {
        //print("addpointiffffffffff");
        // If no points or the shape is already closed, start a new polyline
        tappedPoints = [];
        _polylines.clear();
      }

      tappedPoints.add(point);

      if (tappedPoints.length >= 2) {
        //print("addpoint second iffffffffff");

        _polylines.add(
          Polyline(
            polylineId: PolylineId('polyline'),
            points: tappedPoints,
            color: Colors.red,
            width: 3,
          ),
        );

      }

      if (tappedPoints.length >= 3 && tappedPoints.last == tappedPoints.first) {
        //print("addpoint third  iffffffffff");

        // Complete the shape if the first point is tapped again
        _polylines.clear();
        _polylines.add(
          Polyline(
            polylineId: PolylineId('polyline'),
            points: tappedPoints,
            color: Colors.red,
            width: 3,
          ),
        );
      }
    });
  }
  void _addMarker(LatLng latLng)async {

      _markers.clear();
      _markers.add(Marker(
        markerId: MarkerId('Tapped Location'),
        position: latLng,
        // onTap: _calculateCircleInfo(tappedPoint, circleRadius!)
        //,
        infoWindow:

        InfoWindow(
            title: "",
            snippet:_calculateCircleInfo(tappedPoint, circleRadius!)
          /*"${circleAcre} Acres ( ${circlehecter} Hectarse) \b\n "
              " ${circlemiles} Miles ( ${circleKm} Kms)"*/
        )
        ,icon: await BitmapDescriptor.fromAssetImage(
          const ImageConfiguration(
              devicePixelRatio: 1.0, size: Size(20, 20)),

          'assets/icons8-filled-circle-24.png'),

      ));
      setState(() {

      });

  }

  void _showRadiusDialog(BuildContext context, String shapeType) {
    double? radius;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Enter Radius'),
          content: TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Radius (in meters)'),
            onChanged: (value) {
              radius = double.tryParse(value);
            },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (radius != null) {
                  if (shapeType == 'rectangle') {
                    rectangleClicked=true;
                    circleClicked=false;
                    polylineClicked=false;
                    polygonClicked=false;

                    _circles.clear();
                    _polygons.clear();
                    rectangleRadius=radius;

                    //  _drawRectangle(radius!,tappedPoint );
//_markers.first.position
                  } else if (shapeType == 'circle') {
                    _polygons.clear();
                    _circles.clear();
                    rectangleClicked=false;
                    circleClicked=true;
                    polylineClicked=false;
                    polygonClicked=false;
                    circleRadius=radius;
                    //  _drawCircle(radius!,tappedPoint);
                    //   _markers.first.position);
                  }
                }
              },
              child: Text('Draw'),
            ),
          ],
        );
      },
    );
  }

  void _drawRectangle(double radius, LatLng center) {
    double lat = center.latitude;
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
    });

    double width = rectangleBounds!.northeast.longitude - rectangleBounds!.southwest.longitude;
    double height = rectangleBounds!.northeast.latitude - rectangleBounds!.southwest.latitude;
    double areaSquareMeters = width * height;

    // Convert square meters to hectares, square kilometers, and square miles
    double areaHectares = areaSquareMeters / 10000; // 1 hectare = 10,000 square meters
    double areaSquareKm = areaSquareMeters / 1000000; // 1 square kilometer = 1,000,000 square meters
    double areaSquareMiles = areaSquareMeters * 3.861e-7; // 1 square mile = 2.59e+6 square meters

    //print('Rectangle Bounds: $tappedPoint');
    //print('Area (Square Meters): $areaSquareMeters sq.m');
    //print('Area (Hectares): $areaHectares ha');
    //print('Area (Square Kilometers): $areaSquareKm sq.km');
    //print('Area (Square Miles): $areaSquareMiles sq.mi');
    rectanglebonds=center.toString()+"/"+radius.toString();
    rectangleareas=areaSquareMeters.toString();
    rectanglehectaress=areaHectares.toString();
    rectanglekilometers=areaSquareKm.toString();
    rectanglemiless=areaSquareMiles.toString();

  /*  circleBoundss="00000";
     circlerRdiuss="00000";
    circleAreas="00000";
     circlehectaress="00000";
    circleKilometers="00000";
    circleMiless="00000";
    circleCenterLats="00000";
    circleCenterLngs="00000";
     polygonPaths="00000";
     polygonAreas="00000";
    polygonhectaress="00000";
    polygonKilometers="00000";
    polygonMiless="00000";
    */
    //rectanglebonds=rectanglebonds.toString().substring(0,19);
    if(rectangleareas.length>19){
      rectangleareas=areaSquareMeters.toString().substring(0,17);

    }
    if(rectanglehectaress.length>19){
      rectanglehectaress=areaHectares.toString().substring(0,18);

    }
    if(rectanglekilometers.length>19){
      rectanglekilometers=areaSquareKm.toString().substring(0,18);

    }
    if(rectanglemiless.length>19){
      rectanglemiless=areaSquareMiles.toString().substring(0,18);

    }



    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('                 Rectangle Information      '),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text('Circle Bounds: ${_circles.first.toString()}'),
                Text('Area (Square Meters):: $areaSquareMeters sq.m'),
                Text('Area (Hectares):: $areaHectares ha'),
                Text('Area (Square Kilometers): $areaSquareKm sq.km'),
                Text('Area (Square Miles): $areaSquareMiles sq.mi'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
          ],
        );
      },
    );

  }
  void _drawCircle(double radius, LatLng center) {
    setState(() {
      _circles.clear();
      _circles.add(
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

  _calculateCircleInfo(LatLng center, double radius) {

    double circleArea = radius * radius * 3.14159;
    double circleAcres = circleArea * 0.000247105;
    double circleHectares = circleArea / 10000;
    double circleKilometer = radius / 1000;
    double circleMiles = radius * 0.000621371;
    double circleCenterLat = center.latitude;
    double circleCenterLng = center.longitude;


    circleAreas=circleArea.toString();
    circleBoundss=_circles.first.toString();
    circlerRdiuss=radius.toString();

    circlehectaress=circleHectares.toString();
    circleKilometers=circleKilometer.toString();
    circleMiless=circleMiles.toString();

    circleCenterLats=center.latitude.toString();
    circleCenterLngs=center.longitude.toString();

    if(circleAreas.length>19)
      {
        circleAreas=circleArea.toString().substring(0,18);

      }
    if(circleBoundss.length>19)
    {
      circleBoundss=_circles.first.toString().substring(0,18);

    }

    if(circlehectaress.length>19)
    {
      circlehectaress=circleHectares.toString().substring(0,18);

    }
    if(circleKilometers.length>19)
    {
      circleKilometers=circleKilometer.toString().substring(0,18);

    }
    if(circleMiless.length>19)
    {
      circleMiless=circleMiles.toString().substring(0,18);

    }





    //print('Circle Bounds: ${_circles.first.toString()}');
    //print('Circle Radius: $radius meters');
    //print('Circle Acres: $circleAcres acres');

    //print('Circle Area: $circleArea square meters');
    //print('Circle Hectares: $circleHectares hectares');
    //print('Circle Kilometers: $circleKilometer kilometers');
    //print('Circle Miles: $circleMiles miles');
    //print('Circle Center Latitude: $circleCenterLat');
    //print('Circle Center Longitude: $circleCenterLng');
    //print('Circle Acres: $circleAcres acres');

    //_addMarker(center,circleAcres,circleHectares,circleMiles,circleKilometer);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('                   Circle Information'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text('Circle Bounds: ${_circles.first.toString()}'),
                Text('Circle Radius: $radius meters'),
                Text('Circle Area: $circleArea square meters'),
                Text('Circle Acres: $circleAcres acres'),
                Text('Circle Hectares: $circleHectares hectares'),
                Text('Circle Kilometer: $circleKilometer km'),
                Text('Circle Miles: $circleMiles miles'),
                Text('Circle Center Latitude: ${center.latitude}'),
                Text('Circle Center Longitude: ${center.longitude}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
          ],
        );
      },
    );


  }

  validation() {
    if (_geofenceNamecontroller.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please Enter Geofence Name..!!!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    if (_geofenceNamecontroller.text.length < 3) {
      Fluttertoast.showToast(
        msg: "Geofence Name must be 3 digit..!!!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else if (categorydropdown == '') {
      Fluttertoast.showToast(
        msg: "Please select geofence category name...!!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else if (_descriptiCncontroller.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Please Enter Description..!!!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else if (_descriptiCncontroller.text.length < 3) {
      Fluttertoast.showToast(
        msg: "Description must be 3 digit..!!!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    if (selectedvehicleSrNoDetailslist.length == 0) {
      Fluttertoast.showToast(
        msg: "Please select vehicles..!!!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    } else {
      Fluttertoast.showToast(
        msg: "success...!!",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
  }

  Future<String> getCategorylist() async {
    setState(() {
      _isLoading = true;
    });
    //print(Constant.geofenceCategoryUrl);

    var response = await http.get(
      Uri.parse(Constant.geofenceCategoryUrl),
      headers: <String, String>{
        'Authorization': "Bearer $token",
      },
    );
    if (response.statusCode == 200) {
      var resBody = json.decode(response.body);
      setState(() {
        _isLoading = false;
        categoryDataList = resBody;
        // }
      });
      //print(resBody);
      return "Success";
    } else {
      setState(() {
        _isLoading = false;
      });
      throw Exception('Failed to load data.');
    }
  }
  Future<String> getBranchList(int selectedvendoid) async {
    setState(() {
      _isLoading = true;
    });
   /* String url =
        Constant.getLiveTrackingBranchUrl + "" + selectedvendoid.toString();

    //print(url);
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );

    var resBody = json.decode(response.body);

    */

    final url = Uri.parse(Constant.getLiveTrackingBranchUrl + "" + selectedvendoid.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    //print(responseBody);
    if (response.statusCode == 404) {
      setState(() {
        _isLoading = false;
      });
     // //print("Succeed value : ${responseBody["succeeded"].toString()}");
    /*  if (responseBody["succeeded"] == false) {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: responseBody['message'],
        );
      }*/
    } else {
      setState(() {
        _isLoading = false;
      });
      branchList = branchResponseFromJson(responseBody).data!;
      if(superUser=="Y")
      {
        //print("ifffff");
        isBranchListOneItem=false;

      }
      else{
        //print("ELSE_______________");

        isBranchListOneItem=true;

      }
    }

    return "Success";
  }

  Future<String> getvehiclelist() async {
    setState(() {
      _isLoading = true;
    });
    String url = Constant.vehicleFillSrnoUrl +
        "" +
        vendorid.toString() +
        "/" +
        branchid.toString();

    //print(url);
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );
    //print(response.body);
    var resBody = json.decode(response.body);
    vehicleSrNolist = vehicleFillSrNoResponseFromJson(response.body).data!;
    setState(() {
      _isLoading = false;
    });
    for (int i = 0; i < vehicleSrNolist.length; i++) {
      list.add(vehicleSrNolist[i].vehicleRegNo!);
      vehicleSrNoDetailslist.add(VehiclesDetail(
          vsrNo: vehicleSrNolist[i].vsrNo,
          vehicleRegNo: vehicleSrNolist[i].vehicleRegNo!));
    }

    return "Success";
  }

  void _showMultiSelect() async {
    vehicleresult = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return MultiVehicleSelect(
          items: list,
          vehiclelist: vehicleSrNoDetailslist,
          selectedvehicleSrNoDetailslist: selectedvehicleSrNoDetailslist,
        );
      },
    );

    if (vehicleresult != null && vehicleresult.containsKey('VehicleList')) {
      setState(() {
        //print("vehicle list : ${vehicleresult["VehicleList"]}");
      });
    }
    if (vehicleresult != null && vehicleresult.containsKey('VehicleListDemo')) {
      setState(() {
        selectedvehicleSrNoDetailslist = vehicleresult["VehicleListDemo"];
      });
    }
  }
}

class MultiVehicleSelect extends StatefulWidget {
  List<String> items;
  // List<VehicleFillResponse> vehiclelist=[];
  List<VehiclesDetail> vehiclelist = [];
  List<VehiclesDetail> selectedvehicleSrNoDetailslist = [];

  MultiVehicleSelect(
      {Key? key,
      required this.items,
      required this.vehiclelist,
      required this.selectedvehicleSrNoDetailslist})
      : super(key: key);

  @override
  State<StatefulWidget> createState() => _MultiVehicleSelectState();
}

class _MultiVehicleSelectState extends State<MultiVehicleSelect> {
  // this variable holds the selected items
  final List<String> _selectedItems = [];
  // final List<VehicleFillResponse> _selectedItemslist = [];
  List<VehiclesDetail> _selectedItemslist = [];

  List<bool> _isChecked = [];
  List<VehicleList> vehiclelist = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    for (int i = 0; i < widget.selectedvehicleSrNoDetailslist.length; i++) {
      _selectedItems
          .add(widget.selectedvehicleSrNoDetailslist[i].vehicleRegNo!);
      _selectedItemslist.add(VehiclesDetail(
          vsrNo: widget.selectedvehicleSrNoDetailslist[i].vsrNo,
          vehicleRegNo: widget.selectedvehicleSrNoDetailslist[i].vehicleRegNo));
    }

    for (int i = 0; i < widget.items.length; i++) {
      vehiclelist
          .add(VehicleList(vehicleno: widget.items[i], vehicleselected: false));
    }

    for (int i = 0; i < widget.items.length; i++) {
      for (int j = 0; j < widget.selectedvehicleSrNoDetailslist.length; j++) {
        if (widget.items[i] ==
            widget.selectedvehicleSrNoDetailslist[j].vehicleRegNo) {
          vehiclelist[i].vehicleselected = true;
        } else {}
      }
    }

    for (int i = 0; i < vehiclelist.length; i++) {
      //print("Selected vehicle list :${vehiclelist[i].vehicleselected}");
    }
  }

// This function is triggered when a checkbox is checked or unchecked
  void _itemChange(String itemValue, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedItems.add(itemValue);
        for (int i = 0; i < widget.vehiclelist.length; i++) {
          if (widget.vehiclelist[i].vehicleRegNo == itemValue) {
            _selectedItemslist.add(VehiclesDetail(
                vsrNo: widget.vehiclelist[i].vsrNo,
                vehicleRegNo: widget.vehiclelist[i].vehicleRegNo));
          }
        }
      } else {
        _selectedItems.remove(itemValue);
        _selectedItemslist
            .removeWhere((item) => item.vehicleRegNo == itemValue);
      }
    });
  }

  // this function is called when the Cancel button is pressed
  void _cancel() {
    Navigator.pop(context);
  }

  void _submit() {
    //print(_selectedItems);
    for (int i = 0; i < _selectedItemslist.length; i++) {
      //print("selected list : ${_selectedItemslist[i].vehicleRegNo}");
    }

    Navigator.pop(context, {
      "VehicleList": _selectedItems,
      "VehicleListDemo": _selectedItemslist,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Vehicle'),
      content: SingleChildScrollView(
        child: ListBody(
          children: vehiclelist
              .map((item) => CheckboxListTile(
                    value: _selectedItems.contains(item.vehicleno),
                    title: Text(item.vehicleno),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (isChecked) {
                      _itemChange(item.vehicleno, isChecked!);
                    },
                  ))
              .toList(),
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Cancel'),
          onPressed: _cancel,
        ),
        ElevatedButton(
          child: const Text('Submit'),
          onPressed: _submit,
        ),
      ],
    );
  }
}

class VehicleList {
  late String vehicleno;
  late bool vehicleselected;

  VehicleList({required this.vehicleno, required this.vehicleselected});
}


