import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/alert/add_alert_master_requesy.dart';
import 'package:flutter_vts/model/alert_notification/fill_alert_notification_vehicle_response.dart';
import 'package:flutter_vts/model/filter/branch_response.dart';
import 'package:flutter_vts/screen/transctions/point_of_interest/save_poi_dialog.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:http/http.dart' as http;
import 'package:rflutter_alert/rflutter_alert.dart';
import 'package:flutter_vts/util/custome_dialog.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../model/filter/Vendor_response.dart';
import '../../../model/point_of_interest/dropdown_point_of_interest.dart';
import '../../../model/point_of_interest/poi_post.dart';

import '../../../model/point_of_interest/poi_type.dart';
import '../../../model/report/vehicle_vsrno.dart';
import '../../../model/route_define/custom_textfield.dart';
import '../../../model/vehicle/all_vehicle_detail_response.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart' as loc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../HttpClientManager.dart';

class CreatePointOfInterestScreen extends StatefulWidget {
  const CreatePointOfInterestScreen({Key? key}) : super(key: key);

  @override
  _CreatePointOfInterestScreenState createState() =>
      _CreatePointOfInterestScreenState();
}

class _CreatePointOfInterestScreenState
    extends State<CreatePointOfInterestScreen> {
  final storage = FlutterSecureStorage();
  late int branchid = 0, vendorid = 0;
  late String token = "";
  late MainBloc _mainBloc;
  bool poitypeselected = false;
  bool vehicleselect = false;
  bool alertbox = false;
  List<VehicleVSrNoData>? osvfdata = [];
  var poitypetext, vehiclelisttext, vehicleselectbyid;
  bool containerselected = false;
  TextEditingController _selectcontroller = TextEditingController();
  TextEditingController _poinamecontroller = TextEditingController();

  TextEditingController _descriptioncontroller = TextEditingController();

  TextEditingController _tolerancecontroller = TextEditingController();
  List<VehicleDatum>  vehicleSrNolist=[];
  List<bool> _isvehicleChecked=[];
  late bool _isLoading = false;
  Set<Circle> _circles = Set<Circle>();
  Completer<GoogleMapController> _controller = Completer();
  bool searchToggle = false;
  bool radiusSlider = false;
  bool cardTapped = false;
  bool pressedNear = false;
  bool getDirections = false;
  Set<Marker> markers = Set();
  String dropdownvalue = 'Y';
  // List of items in our dropdown menu
  var items = ['Y', 'N'];
  List<VechileDetailsbyID>? vehiclelistbyid = [];
  List<AddPOIPostdata>? poipostdata = [];
  String? _currentAddress;
  Position? _currentPosition;
  bool onseaerchtextn = false;
  GoogleMapController? mapController;
  loc.Location gps = loc.Location();
  String location = "";
  String addresslocation = "";
  var poiname, description, tolerance, address, numinded, latitude, longitude;
  bool iscontainerselected = false;
  bool isVendorcontainerselected = false;
  bool isBranchcontainerselected = false;
  var vehiclename, VendorName, BranchName;
  late Map<String,int> vehicleid ={};
  late List<Map<String,int>> vvehicleid=[] ;
  RegExp regex = new  RegExp(r'^[a-zA-Z ]+$');
  List<VendorDatum> vendorList = [];
  late int selectedVendorid = 0, selectedbranchid = 0;
  List<BranchDatum> branchList = [];
  late String vendorName = "", branchName = "", userType = "";
  List<VehiclesDetail> selectedvehicleSrNoDetailslist = [];
  String superUser="";

  bool isInsideOneCompany=false;

  bool isBranchListOneItem=false;
  late BuildContext dialogcontext;

  bool poistatus=false;
  var status;

  // late String googleMapApiKey;
  String googleMapApiKey = '';

  final Geocoding geocoding = Geocoding();

  int _searchRequestId = 0;

  final HttpClient customClient = HttpClientManager().client;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getdata();
    _getCurrentPosition();
    dialogcontext=context;
    _mainBloc = BlocProvider.of(context);
    setState(() {});
    _selectcontroller.addListener(() {
      setState(() {
        location = _selectcontroller.text;
      });
    });
  }
  getdata() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");
    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);
    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);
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
    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;
    /*haredPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
    }
    if (sharedPreferences.getInt("VendorId") != null) {
      vendorid = sharedPreferences.getInt("VendorId")!;
    }
    if (sharedPreferences.getInt("BranchId") != null) {
      branchid = sharedPreferences.getInt("BranchId")!;
    }
    if (sharedPreferences.getString("GoogleMapApiKey") != null) {
      googleMapApiKey = sharedPreferences.getString("GoogleMapApiKey")!;
    }
    //print("googleMapApiKey----"+googleMapApiKey.toString());

    branchName = sharedPreferences.getString("BranchName")!;
    userType = sharedPreferences.getString("UserType")!;

    vendorName = sharedPreferences.getString("VendorName")!;
    superUser = sharedPreferences.getString("superUser")!;*/
    //print("superUser----"+superUser.toString());
    VendorName=vendorName;
    BranchName=branchName;
    selectedVendorid=vendorid;
    selectedbranchid=branchid;
    if (token != "") {
      //print(token);
    getallbranch();
      setState(() {});
      //getvehiclelist();
      getCompanylist();
      getBranchList(vendorid);
      getVehicleList(vendorid, branchid);
    } else {
      //print("null");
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

  getallbranch() {
    _mainBloc.add(Poitype(
      token: token,
    ));
  //  _mainBloc.add(VehicleVSrNoEvent(token: token, vendorId: 1, branchId: 1));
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

//! For Address----------------------


  List<Prediction> _predictions = [];

  // void _onSearchTextChanged(String value) async {
  //   if (value.isNotEmpty) {
  //     onseaerchtextn = true;
  //     setState(() {});
  //     final _placesApiClient =
  //     GoogleMapsPlaces(apiKey: googleMapApiKey);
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

/*  void _onPredictionSelected(Prediction prediction) async {
    if(tolerance==null)
    {
      setState(() {});

      Alert(
        context: context,
     //   type: AlertType.error,
       // title: "RFLUTTER ALERT",
        desc: "Must Enter Tolerence..!!",
        buttons: [
          DialogButton(
            child: Text(
              "OK",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
            onPressed: () => Navigator.pop(context),
            width: 120,
          )
        ],
      ).show();
    }
    else{
      final _placesApiClient =
      GoogleMapsPlaces(apiKey: googleMapApiKey);
    PlacesDetailsResponse details =
        await _placesApiClient.getDetailsByPlaceId(prediction.placeId!);

    LatLng latLng = LatLng(details.result.geometry!.location.lat,
        details.result.geometry!.location.lng);
    mapController?.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: latLng, zoom: 17)));
    markers.add(Marker(
      markerId: MarkerId("Selected Address"),
      position: latLng,
      icon: BitmapDescriptor.defaultMarker,
    ));
    latitude = details.result.geometry!.location.lat;
    longitude = details.result.geometry!.location.lng;
    setState(() {
      _predictions = [];
    });
 _setCircle(latLng);
   setState(() {
      //print("-circles called..");
      _circles.add(Circle(
          circleId: CircleId('poi'),
          center: latLng,
          fillColor: Colors.red.withOpacity(0.3),
          radius: double.parse(tolerance),
          strokeColor: Colors.red,
          strokeWidth: 2));
      getDirections = false;
      searchToggle = false;
      radiusSlider = true;
    });
    }
  }*/
  void _onPredictionSelected(Prediction prediction) async {
    if (tolerance == null) {
      setState(() {});

      Alert(
        context: context,
        desc: "Must Enter Tolerence..!!",
        buttons: [
          DialogButton(
            child: Text(
              "OK",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
              ),
            ),
            onPressed: () => Navigator.pop(context),
            width: 120,
          )
        ],
      ).show();
    } else {
      try {
        if (prediction.placeId == null ||
            prediction.placeId!.isEmpty) {
          return;
        }

        ++_searchRequestId;

        final details = await _fetchGooglePlaces(
          'details',
          {
            'place_id': prediction.placeId!,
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

        mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: latLng,
              zoom: 17,
            ),
          ),
        );

        markers.add(
          Marker(
            markerId: MarkerId("Selected Address"),
            position: latLng,
            icon: BitmapDescriptor.defaultMarker,
          ),
        );

        latitude = selectedLatitude;
        longitude = selectedLongitude;

        setState(() {
          _predictions = [];
        });

        _setCircle(latLng);

        setState(() {
          _circles.add(
            Circle(
              circleId: CircleId('poi'),
              center: latLng,
              fillColor: Colors.red.withOpacity(0.3),
              radius: double.parse(tolerance),
              strokeColor: Colors.red,
              strokeWidth: 2,
            ),
          );

          getDirections = false;
          searchToggle = false;
          radiusSlider = true;
        });
      } catch (e) {
        debugPrint('Unable to retrieve place details');
      }
    }
  }

  //
  void _setCircle(LatLng point) async {
    //print("_setCircle${point} called..");
    final GoogleMapController controller = await _controller.future;

   controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: point, zoom: 12)));
    setState(() {
      _circles.add(Circle(
          circleId: CircleId('poi'),
          center: point,
          fillColor: Colors.red.withOpacity(0.3),
          radius: double.parse(tolerance),
          strokeColor: Colors.red,
          strokeWidth: 3));
      getDirections = false;
      searchToggle = false;
      radiusSlider = true;
    });
  }
  //! fetching current location----------------------
  Future<void> _getCurrentPosition() async {
    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) return;
    await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high)
        .then((Position position) {
      setState(() => _currentPosition = position);
      getAddressFromLatLng(
          _currentPosition!.latitude, _currentPosition!.longitude);
      setState(() {});
    }).catchError((e) {
      debugPrint(e);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("CREATE POI"),
      ),
      body: _pointofinterest(),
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
                      _poinamecontroller.text = "";
                      poitypetext = "--select--";
                      _descriptioncontroller.text = "";
                      _tolerancecontroller.text = "";
                      vehiclelisttext = "--select--";
                      _selectcontroller.text = "";
                      status = '--select--';

                      vehiclename = "--select--";
                      VendorName=vendorName;
                      location = "";
                      BranchName=branchName;
                      vehicleSrNolist.clear();
                      osvfdata?.clear();
                      getBranchList(vendorid);
                      setState(() {

                        getVehicleList(vendorid, branchid);
                      });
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
                onTap: () {
                  if (_poinamecontroller.text.isNotEmpty &&
                      _descriptioncontroller.text.isNotEmpty &&
                      _tolerancecontroller.text.isNotEmpty &&
                      _selectcontroller.text.isNotEmpty) {
                      //print("show poi status---"+status.toString());
                      //print("numinded---"+numinded.toString());

                      if(status==null)
                          {
                            Fluttertoast.showToast(msg: "Please Select Show POi Status...!",

                            timeInSecForIosWeb: 1,
                            toastLength: Toast.LENGTH_SHORT);
                          }
                        else if(vvehicleid.length==0)
                        {
                          Fluttertoast.showToast(
                            msg: "Please Select Vehicle From List..!!!",
                            toastLength: Toast.LENGTH_SHORT,
                            timeInSecForIosWeb: 1,
                          );
                        }

                        else if(numinded==null)
                        {
                          Fluttertoast.showToast(
                            msg: "Please Select POI Type..!!!",
                            toastLength: Toast.LENGTH_SHORT,
                            timeInSecForIosWeb: 1,
                          );
                        }
                      else if (!regex.hasMatch(_poinamecontroller.text)) {
                        Fluttertoast.showToast(
                          msg: "Only Alphabets value allow in Poiname field",
                          toastLength: Toast.LENGTH_SHORT,
                          timeInSecForIosWeb: 1,
                        );

                      }
                      else if (!regex.hasMatch(_descriptioncontroller.text)) {
                        Fluttertoast.showToast(
                          msg: "Only Alphabets value allow in Description field",
                          toastLength: Toast.LENGTH_SHORT,
                          timeInSecForIosWeb: 1,
                        );

                      }
                    else{
                          _mainBloc.add(PoiPostdata(
                              token: token,
                              vendorid: selectedVendorid,
                              branchid: selectedbranchid,
                              poiname: poiname.toString(),
                              poitypeID: numinded,
                              description: description.toString(),
                              tolerance: int.parse(tolerance),
                              locationlatitude: latitude.toString() ??
                                  _currentPosition!.latitude.toString(),
                              locationlongitude: longitude.toString() ??
                                  _currentPosition!.longitude.toString(),
                              showpoi: status.toString(),
                              address:
                              addresslocation.toString() ?? address.toString(),
                              vehicleid:  vvehicleid));
                        }


                   // alertbox = true;
                    setState(() {});
                  } else {
                    final snackBar = SnackBar(
                      content: const Text("Fill Required Detail"),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(snackBar);
                  }

                  /*alertbox
                      ? SavepoiDialog().popUp(
                          context, "Well done! Record Save Successfully....!!")
                      : SizedBox();*/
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
                  child: const Text(
                    "Save POI",
                    style:
                        TextStyle(color: MyColors.whiteColorCode, fontSize: 20),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  _pointofinterest() {
    return BlocListener<MainBloc, MainState>(
      listener: (context, state) {
        //! POI Post data to serever------------
        if (state is POIPostLoadingState) {
          //print("poi enter in the loading state");
        } else if (state is POIPostLoadedState) {
          if(state.poipost.succeeded==true)
          {
            if (state.poipost.data != null)
            {
              SavepoiDialog().popUp(
                  context, "Well done! Record Save Successfully....!!");
                 // : SizedBox();
              poipostdata!.addAll(state.poipost.data!);
            }
          }
          else{

            Fluttertoast.showToast(
              msg: "Record Allready exist...!",
              toastLength: Toast.LENGTH_SHORT,
              timeInSecForIosWeb: 1,
            );
          }


        } else if (state is POIPostErrorState) {
          //print(state.msg.toString());
          //print("Enter in the error state");
        }
        //! VechileId and vechile number in flutter---------------------
        if (state is VehicleVSrNoLoadingState) {
          //print("Over speed enter in the loading sate");
          const Center(
            child: CircularProgressIndicator(),
          );
        }
        else if (state is VehicleVSrNoLoadedState) {


          if (state.vehiclevsrnoresponse.data != null) {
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
              }
            }
            else{
              iscontainerselected=false;
            }
          }
        }
        else if (state is VehicleVSrNoErorrState) {
          //print("Something went Wrong  data VehicleVSrNoErorrState");
          Fluttertoast.showToast(
            msg: state.msg,
            toastLength: Toast.LENGTH_SHORT,
            timeInSecForIosWeb: 1,
          );
        }
//! poitypelist------------------------------------
        if (state is POITypeLoadingState) {
        } else if (state is POITypeLoadedState) {
          //print(
          //    "POIType list enter in the loaded state------------------------");

          poitypelist;
        } else if (state is POITypeErrorState) {}
        if (state is PointofInterestDropdownLoadingState) {
          const Center(
            child: CircularProgressIndicator(),
          );
        } else if (state is PointofInterestDropdownLoadedState) {
          if (state.dropdownPointOfInterest != null) {
            //print("Filter data is //printed!!");
          } else {
            //print("Something went worong in Filter data");
          }
        } else if (state is TravelSummaryFilterErrorState) {
          //print("Something went Wrong Filter data");
        }
      },
      child: SingleChildScrollView(
        child: Padding(
          padding:
              const EdgeInsets.only(top: 20.0, left: 15, right: 15, bottom: 20),
          child: Column(
            children: [
              Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Text(
                          "Vendor Name",
                          style: TextStyle(
                              fontSize: 18, color: MyColors.blackColorCode),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 3.0),
                          child: Text("*",
                              style: TextStyle(
                                  fontSize: 18, color: MyColors.redColorCode)),
                        )
                      ],
                    ),
                  )),
         /*     Container(
                margin: EdgeInsets.only(left: 5.0, right: 5.0),
                height: 50.0,
                width: double.infinity,
                decoration: BoxDecoration(
                    border:
                        Border.all(color: Color.fromARGB(255, 198, 197, 197)),
                    color: Colors.white),
                child: const Padding(
                  padding: EdgeInsets.only(left: 8.0, top: 15.0),
                  child: Text(
                    "M-Tech",
                    style: TextStyle(color: Colors.black, fontSize: 17.0),
                  ),
                ),
              ),*/
              /*GestureDetector(
                onTap: () {
                  isVendorcontainerselected = true;
                  setState(() {});
                },
                child: Container(
                  margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                  height: 50.0,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(width: 1.0, color: Colors.grey),

                  ),
                 *//* height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*//*
                  child: ListTile(
                    leading: Text(VendorName ?? "--select--"),
                    trailing: Icon(Icons.keyboard_arrow_down),
                  ),
                ),
              ),*/

              GestureDetector(
                onTap: () {
                  if(isInsideOneCompany){
                    isVendorcontainerselected = false;
                  }
                  else{
                    isVendorcontainerselected = true;
                  }
                  setState(() {});
                },
                child:

                /*  Container(
                      margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                      height: 50.0,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(width: 1.0, color: Colors.grey),

                      ),
                      *//* height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*//*
                      child: ListTile(
                        leading: Text(VendorName==null? "--Select--":VendorName.toString()),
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
                        isVendorcontainerselected = true;
                        poitypeselected=false;
                        isBranchcontainerselected=false;
                        iscontainerselected=false;
                        setState(() {});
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
                              isBranchcontainerselected=false;
                              iscontainerselected=false;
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
                              vehicleSrNolist.clear();
                              osvfdata!.clear();
                              getBranchList(
                                  vendorList[index].vendorId!);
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
              Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 17, bottom: 8),
                    child: Row(
                      children: const [
                        Text(
                          "Branch Name",
                          style: TextStyle(fontSize: 18),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 3.0),
                          child: Text("*",
                              style: TextStyle(
                                  fontSize: 18, color: MyColors.redColorCode)),
                        )
                      ],
                    ),
                  )),
             /* Container(
                margin: EdgeInsets.only(left: 5.0, right: 5.0),
                height: 50.0,
                width: double.infinity,
                decoration: BoxDecoration(
                    border:
                        Border.all(color: Color.fromARGB(255, 198, 197, 197)),
                    color: Colors.white),
                child: const Padding(
                  padding: EdgeInsets.only(left: 8.0, top: 15.0),
                  child: Text(
                    "Hinjawadi",
                    style: TextStyle(color: Colors.black, fontSize: 17.0),
                  ),
                ),
              ),*/
             /* GestureDetector(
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
                    isBranchcontainerselected = true;

                  }                  setState(() {});
                },
                child: Container(

                  margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                  height: 50.0,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(width: 1.0, color: Colors.grey),

                  ),

               *//*   height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*//*
                  child: ListTile(
                    leading: Text(BranchName ?? "--select--"),
                    trailing: Icon(Icons.keyboard_arrow_down),
                  ),
                ),
              ),*/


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
                    //isBranchcontainerselected = true;

                  }                  setState(() {});
                },
                child:

                /*  Container(

                      margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                      height: 50.0,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(width: 1.0, color: Colors.grey),

                      ),

                      *//*   height: 40.0,
                  width: double.infinity,
                  margin: EdgeInsets.only(left: 20.0, right: 20.0),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),*//*
                      child: ListTile(
                        leading: Text(BranchName==null? "--select--":BranchName.toString()),
                        trailing: Icon(Icons.keyboard_arrow_down),
                      ),
                    ),*/



                isBranchListOneItem?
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
                        poitypeselected=false;

                        isVendorcontainerselected=false;

                        iscontainerselected=false;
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
                      children: const [
                        Text(
                          "POI Name",
                          style: TextStyle(fontSize: 18),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 3.0),
                          child: Text("*",
                              style: TextStyle(
                                  fontSize: 18, color: MyColors.redColorCode)),
                        )
                      ],
                    ),
                  )),
              TextFormField(
                onChanged: (value) {
                  poiname = value;
                  setState(() {});
                },
                controller: _poinamecontroller,
                validator: (value) {
                  value!.isEmpty ? "Enter the poiname" : null;
                },
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp("[0-9a-zA-Z]")),
                ],
                enabled: true, // to trigger disabledBorder
                decoration: const InputDecoration(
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
                          "POI Type",
                          style: TextStyle(fontSize: 18),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 3.0),
                          child: Text("*",
                              style: TextStyle(
                                  fontSize: 18, color: MyColors.redColorCode)),
                        )
                      ],
                    ),
                  )),
              GestureDetector(
                child: Container(
                  margin: EdgeInsets.only(top: 10.0, right: 3.0, left: 3.0),
                  height: 50.0,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(width: 1.0, color: Colors.grey),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      poitypeselected = true;
                      setState(() {});
                    },
                    child: ListTile(
                      leading: Text(poitypetext ?? "--select--"),
                      trailing: Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child:
                        poitypeselected?
                        IconButton(
                          icon: Icon(
                            Icons.keyboard_arrow_up,
                          ),
                          onPressed: () {
                            poitypeselected = false;
                            setState(() {});
                          },
                        )
                            :

                        IconButton(
                          icon: Icon(
                              Icons.keyboard_arrow_down),

                          onPressed: () {
                            poitypeselected = true;

                            isVendorcontainerselected=false;
                            isBranchcontainerselected=false;
                            iscontainerselected=false;
                            setState(() {});
                          },
                        ),

                        // Icon(Icons.keyboard_arrow_down),
                      ),
                    ),
                  ),
                ),
              ),
              poitypeselected
                  ? Container(
                      margin: EdgeInsets.only(left: 10.0, right: 10.0),
                      height: 200.0,
                      width: double.infinity,
                      decoration: BoxDecoration(
                          border: Border.all(
                              color: Color.fromARGB(255, 198, 197, 197)),
                          color: Colors.white),
                      child: Padding(
                          padding: EdgeInsets.only(left: 8.0, top: 15.0),
                          child: ListView.builder(
                            itemCount: poitypelist.length,
                            itemBuilder: (BuildContext context, int index) {
                              var article = poitypelist[index];

                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: GestureDetector(
                                  onTap: () {
                                    poitypetext = poitypelist[index];

                                    poitypeselected = false;
                                    numinded = index + 1;
                                    //print("numinded---"+numinded.toString());
                                    setState(() {});
                                  },
                                  child: Text(
                                    article.toString(),
                                    style: TextStyle(
                                        color: Colors.black, fontSize: 15.0),
                                  ),
                                ),
                              );
                            },
                          )),
                    )
                  : SizedBox(),
              Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 17, bottom: 8.0),
                    child: Row(
                      children: const [
                        Text(
                          "Description",
                          style: TextStyle(fontSize: 18),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 3.0),
                          child: Text("*",
                              style: TextStyle(
                                  fontSize: 18, color: MyColors.redColorCode)),
                        )
                      ],
                    ),
                  )),
              TextFormField(
                onChanged: (value) {
                  description = value;
                  setState(() {});
                },
                validator: (value) {
                  value!.isEmpty ? "Enter the description" : null;
                },
                controller: _descriptioncontroller,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp("[0-9a-zA-Z]")),
                ],
                enabled: true, // to trigger disabledBorder
                decoration: const InputDecoration(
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
                                  fontSize: 18, color: MyColors.redColorCode)),
                        )
                      ],
                    ),
                  )),
              TextFormField(
                onChanged: (value) {
                  setState(() {
                    tolerance = value;
                    _selectcontroller.text="";
                    location="";
                  });


                },
                validator: (value) {
                  value!.isEmpty ? "Enter the tolerance" : null;
                },
                controller: _tolerancecontroller,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly
                ],
                enabled: true, // to trigger disabledBorder
                decoration: const InputDecoration(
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
                    errorText: ""),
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
                                  fontSize: 18, color: MyColors.redColorCode)),
                        )
                      ],
                    ),
                  )),
             /* GestureDetector(
                onTap: () {
                  containerselected = true;
                  setState(() {});
                },
                child: Container(
                  height: 50.0,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(width: 1.0, color: Colors.grey),
                  ),
                  child: ListTile(
                    title: Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Text(vehiclelisttext ?? "--select--"),
                    ),
                    trailing: Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Icon(Icons.keyboard_arrow_down),
                    ),
                  ),
                ),
              ),
              containerselected
                  ? Container(
                      height: 200.0,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(width: 1.0, color: Colors.grey),
                      ),
                      margin: EdgeInsets.only(left: 3.0, right: 3.0),
                      child: ListView.builder(
                        itemCount: vehicleSrNolist!.length,
                        itemBuilder: (BuildContext context, int index) {
                          return GestureDetector(
                            onTap: () {
                              vehiclelisttext = vehicleSrNolist![index].vehicleRegNo;
                              vehicleselectbyid =
                                  vehicleSrNolist![index].vsrNo.toString();
                              //print(vehicleselectbyid);

                              containerselected = false;
                              setState(() {});
                            },
                            child: SizedBox(
                                height: 40.0,
                                width: 50.0,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: Text(
                                      vehicleSrNolist![index].vehicleRegNo.toString()),
                                )),
                          );
                        },
                      ),
                    )
                  : SizedBox(),*/
              GestureDetector(
                onTap: () {
                  //print("BranchName"+BranchName.toString());
                  if(BranchName==null || BranchName== "--Select--")
                  {
                    Fluttertoast.showToast(
                      msg: "Please Select Branch Name..!!!",
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1,
                    );
                  }
                /*  else if( iscontainerselected==false)
                  {
                    // iscontainerselected = true;
                    Fluttertoast.showToast(
                      msg: "Vehicle record not found for provided Vendor ",
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1,
                    );
                  }*/
                  else{
                    iscontainerselected=true;

                  }                 setState(() {});
                },

                child: Container(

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



                  child:

                ListTile(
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
              poitypeselected=false;

              setState(() {});
            },
          ),

                ),
                ),
              ),
              iscontainerselected
                  ?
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
                              vvehicleid.clear();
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
                            BorderRadius.all(Radius.circular(2))),



                        child: Row(
                          children: [
                            Expanded(
                                child: Text(
                                  selectedvehicleSrNoDetailslist[index]
                                      .vehicleRegNo!,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      color: MyColors.whiteColorCode,
                                      fontSize: 16),
                                )),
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
                    padding: const EdgeInsets.only(top: 17, bottom: 8),
                    child: Row(
                      children: [
                        Text(
                          "Show POI",
                          style: TextStyle(fontSize: 18),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 3.0),
                          child: Text("*",
                              style: TextStyle(
                                  fontSize: 18, color: MyColors.redColorCode)),
                        )
                      ],
                    ),
                  )),
            /*  Container(
                height: 50.0,
                width: double.infinity,
                margin: EdgeInsets.only(left: 10.0, right: 10.0),
                child: DropdownButton(
                  // Initial Value
                  value: dropdownvalue,

                  // Down Arrow Icon

                  // Array list of items
                  items: items.map((String items) {
                    return DropdownMenuItem(
                      value: items,
                      child: Text(items),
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
              ),*/

              GestureDetector(
                onTap: () {
                  poistatus = true;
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
                    poistatus?
                    IconButton(
                      icon: Icon(
                        Icons.keyboard_arrow_up,
                      ),
                      onPressed: () {
                        poistatus = false;
                        setState(() {});
                      },
                    )
                        :

                    IconButton(
                      icon: Icon(
                          Icons.keyboard_arrow_down),

                      onPressed: () {
                        poistatus = true;
                        isBranchcontainerselected=false;
                        isVendorcontainerselected=false;
                        iscontainerselected=false;
                        setState(() {});
                      },
                    ),                      //Icon(Icons.keyboard_arrow_down),
                  ),
                ),
              ),
              poistatus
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
                            poistatus = false;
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
                        height: 394,
                        child: GoogleMap(

                          zoomGesturesEnabled: true,
                          myLocationEnabled: true, //enable Zoom in, out on map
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
                          markers: markers,
                          circles: _circles,
                          onMapCreated: (controller) {
                            //method called when map is created
                            setState(() {
                              mapController = controller;
                            });
                          },
                        ),
                      );
                    },
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 50.0, left: 15, right: 15),
                    child: TextFormField(
                      onChanged: (value) => _onSearchTextChanged(value),
                      enabled: true,

                      // onChanged: (value) {
                      //   final plist = GoogleMapsPlaces(
                      //     apiKey: "AIzaSyBnJPusnfAjrL9xofBjC_R5heU4uPZXgDY",

                      //     //from google_api_headers package
                      //   );
                      //   final response = plist.autocomplete(value);
                      //   //print(response.);
                      // },
                      // onTap: () async {
                      // var place = await PlacesAutocomplete.show(
                      //     context: context,
                      //     apiKey: "AIzaSyBnJPusnfAjrL9xofBjC_R5heU4uPZXgDY",
                      //     mode: Mode.overlay,
                      //     types: [],
                      //     strictbounds: false,
                      //     components: [Component(Component.country, 'ind')],
                      //     //google_map_webservice package
                      //     onError: (err) {
                      //       //print("this is error=----------");
                      //       //print(err.errorMessage);
                      //     });

                      // if (place != null) {
                      //   setState(()mnjnkjkhjmnmm {
                      //     location = place.description.toString();
                      //     addresslocation = location
                      //         .replaceAll(",", "")
                      //         .replaceAll(" ", "");
                      //     //print("Location of the map------------" +
                      //         addresslocation.toString());
                      //   });

                      //   //form google_maps_webservice package
                      //   final plist = GoogleMapsPlaces(
                      //     apiKey: "AIzaSyBnJPusnfAjrL9xofBjC_R5heU4uPZXgDY",

                      //     //from google_api_headers package
                      //   );

                      //   String placeid = place.placeId ?? "0";
                      //   final detail =
                      //       await plist.getDetailsByPlaceId(placeid);
                      //   final geometry = detail.result.geometry!;
                      //   final lat = geometry.location.lat;
                      //   final lang = geometry.location.lng;
                      //   var newlatlang = LatLng(lat, lang);
                      //   markers.add(Marker(
                      //       markerId: MarkerId(location),
                      //       position: newlatlang));
                      //   latitude = lat;
                      //   longitude = lang;
                      //   setState(() {});
                      //   //move map camera to selected place with animation
                      //   mapController?.animateCamera(
                      //       CameraUpdate.newCameraPosition(CameraPosition(
                      //           target: newlatlang, zoom: 17)));
                      // } else {
                      //   //print("Something went wrong on the textfield");
                      // }
                      // },
                      controller: _selectcontroller,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(
                            RegExp("[0-9a-zA-Z]")),
                      ],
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
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide: BorderSide(
                              width: 1,
                            )),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide: BorderSide(
                                width: 1,
                                color: MyColors.textBoxBorderColorCode)),
                        focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            borderSide: BorderSide(
                                width: 2, color: MyColors.buttonColorCode)),
                        hintText: "Search Location",
                        prefixIcon  : Icon(
                          Icons.search,
                          size: 24,
                          color: MyColors.dateIconColorCode,
                        ),
                        errorText: "",
                      ),
                      // controller: _passwordController,
                      // onChanged: _authenticationFormBloc.onPasswordChanged,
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
                                  _selectcontroller.text = _predictions[index]
                                      .description
                                      .toString();
                                  onseaerchtextn = false;
                                  //print("tolarance:----------------"+tolerance.toString());

                                  if(tolerance==null || tolerance.toString().isEmpty ||tolerance.toString()==" ")
                                  {
                                    setState(() {});

                                    Alert(
                                      context: context,
                                      //   type: AlertType.error,
                                      // title: "RFLUTTER ALERT",
                                      desc: "Must Enter Tolerence..!!!",
                                      buttons: [
                                        DialogButton(
                                          child: Text(
                                            "OK",
                                            style: TextStyle(color: Colors.white, fontSize: 20),
                                          ),
                                          onPressed: () => Navigator.pop(dialogcontext),
                                          width: 120,
                                        )
                                      ],
                                    ).show();
                                  }
                                  else{
                                  addresslocation = location
                                      .replaceAll(",", "")
                                      .replaceAll(" ", "");
                                  _onPredictionSelected(_predictions[index]);
                                  setState(() {});}
                                },
                                title: Text(
                                    _predictions[index].description.toString()),
                              );
                            },
                          ),
                        )
                      : SizedBox()
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
  Future<String> getvehiclelist() async {

    try{
      setState(() {
        vehicleSrNolist.clear();
        _isLoading=true;
      });
      String url=Constant.alertFilterVehiclesrnoUrl+""+vendorid.toString()+"/"+branchid.toString();

      //print(url);
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{
          'Authorization': "Bearer ${token}",
        },
      );
      //print(response.body);
      var resBody = json.decode(response.body);
      if(response.statusCode==404){
        setState(() {
          _isLoading=false;
        });
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: resBody['message'],
        );
      }else{
        setState(() {
          _isLoading=false;
          vehicleSrNolist=fillAlertNotificationVehicleResponseFromJson(response.body).data!;
          _isvehicleChecked = List<bool>.filled(vehicleSrNolist.length, false);
          //print("vehicleSrNolist"+vehicleSrNolist.toString());

        });
      }
    }catch(error){
      setState(() {
        _isLoading=false;
      });
    }
    return "Success";
  }
  getVehicleList(vendorid,branchid)
  {
    _mainBloc.add(VehicleVSrNoEvent(token: token, vendorId: vendorid, branchId: branchid));

  }
  Future<String> getCompanylist() async {
    setState(() {
      _isLoading = true;
    });
   // String url = Constant.getLiveTrackingCompanyUrl;

   /* //print(url);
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
      vendorList = vendorResponseFromJson(responseBody).data!;
      isInsideOneCompany=false;

    }
    else{
      //print("vendorList.vendorid ---"+vendorid.toString());
      //print("vendorList.vendorName ---"+vendorName.toString());

      VendorDatum v=new VendorDatum(vendorId: vendorid,vendorName: vendorName);
      vendorList.add(v);
      //print("vendorList.length---"+vendorList.length.toString());
      //print("vendorList.length---"+vendorList.first.vendorName.toString());
      isInsideOneCompany=true;

      //print("Else---");
    }
    setState(() {
      _isLoading = false;
    });
    return "Success";
  }

  Future<String> getBranchList(int selectedvendoid) async {
    setState(() {
      _isLoading = true;
    });
   /* String url =
        Constant.getLiveTrackingBranchUrl + "" + selectedvendoid.toString();*/

  /*  //print(url);
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );*/

 //   var resBody = json.decode(response.body);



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
    /*  //print("Succeed value : ${resBody["succeeded"].toString()}");
      if (resBody["succeeded"] == false) {*/
     /*   Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: resBody['message'],
        );*/
     // }
    } else {
      setState(() {
        _isLoading = false;
      });
      branchList = branchResponseFromJson(responseBody).data!;
      if(superUser=="Y")
      {
        isBranchListOneItem=false;
      }
      else{
        isBranchListOneItem=true;

      }
    }

    return "Success";
  }

  //! GetAddressfromLarling-------------------------------------------------
  // Future<String> getAddressFromLatLng(double latitude, double longitude) async {
  //   try {
  //     List<Placemark> placemarks =
  //         await placemarkFromCoordinates(latitude, longitude);
  //     Placemark place = placemarks[0];
  //     address = "${place.locality}${place.country}";
  //     setState(() {});
  //     return "${place.name}${place.locality}${place.postalCode}${place.country}";
  //   } catch (e) {
  //     return "Unable to get address for this location.";
  //   }
  // }
  Future<String> getAddressFromLatLng(
      double latitude,
      double longitude,
      ) async {
    try {
      List<Placemark> placemarks =
      await geocoding.placemarkFromCoordinates(
        latitude,
        longitude,
      );

      Placemark place = placemarks[0];

      address = "${place.locality}${place.country}";

      setState(() {});

      return "${place.name}"
          "${place.locality}"
          "${place.postalCode}"
          "${place.country}";
    } catch (e) {
      return "Unable to get address for this location.";
    }
  }
}
