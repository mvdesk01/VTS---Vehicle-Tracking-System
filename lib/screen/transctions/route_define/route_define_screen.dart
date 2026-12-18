import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_state.dart';
//import 'package:flutter_vts/screen/transctions/route_define/route_define_map.dart';
import 'package:flutter_vts/screen/transctions/vts_get_geofence/geofence_map.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/custome_dialog.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:google_maps_webservice/places.dart' as wp;
import 'package:flutter_google_places/flutter_google_places.dart';
import 'package:location/location.dart' as loc;
import 'package:fluttertoast/fluttertoast.dart';

import '../../../bloc/main_event.dart';
import '../../../model/route_define/custom_textfield.dart';
import '../../../model/route_define/route_define_post.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:math';
import 'package:label_marker/label_marker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RouteDefineScreen extends StatefulWidget {
  const RouteDefineScreen({Key? key}) : super(key: key);

  @override
  _RouteDefineScreenState createState() => _RouteDefineScreenState();
}

class _RouteDefineScreenState extends State<RouteDefineScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  ScrollController vendorRecordController = new ScrollController();
  bool isaddwaypoint = false;
  bool onseaerchtextn = false;
  bool onendpointchanged = false;
  String _allText = '';
  List<String> text=[];
  String _deleteTextallText='';
  //! For Starting Point address---------------


  double distance = 0.0;
  var textselected;
  var time;

  List<wp.Prediction> _startingpredictions = [];
  List<wp.Prediction> _endpredictions = [];
  List<wp.Prediction> _waypredictions = [];
  List<wp.Prediction> _waypredictions2 = [];
  late MainBloc _mainBloc;
  final storage = FlutterSecureStorage();
  late String token = "";
  int vendorid=1,branchid=1;
  List<RoutePost>? _routepost = [];
  double? fromlatitude;
  double? fromlongitude;
  bool _isloading = false;
  double? tolatitude;
  double? tolongitude;
  bool startpoint = false;
  bool midwaypoint = false;
  bool midwaypoint2 = false;
  TextEditingController _startcontroller = TextEditingController();
  TextEditingController _endcontroller = TextEditingController();
  TextEditingController _waypointcontrollers = TextEditingController();
  TextEditingController _waypointcontrollers2 = TextEditingController();
  TextEditingController _routernamecontrollers = TextEditingController();

  List<Map<String, double>>? coordinatesList = [];
  List<LatLng>? latlonglist=[];
  List<TextEditingController> _controllers = [];
  List<CustomTextformfield> _textFields = [];
  List<TextEditingController> _controllersforicon = [];

  GoogleMapController? mapController; //contrller for Google map
  PolylinePoints polylinePoints = PolylinePoints();

  Set<Marker> markers = Set(); //markers for google map
  Map<PolylineId, Polyline> polylines = {};

  List<Map<String, double>> midpointlist1 = [];


  bool endpoint = false;
  List<String> mergeString = [];
  var textchanged1, textchanges2;
  int i = 0;
  var address, startaddress, endaddress, waypoint;

  String startAddress="";
  late String googleMapApiKey;

  List<String> listOfAddress=[];
  void _onSearchTextChanged(String value) async {
    if (value.isNotEmpty) {
      onseaerchtextn = true;
      setState(() {});
      final _placesApiClient =  wp.GoogleMapsPlaces(apiKey:googleMapApiKey);
      wp.PlacesAutocompleteResponse response =
      await _placesApiClient.autocomplete(
        value,
        language: "en",
        types: [],
        components: [wp.Component(wp.Component.country, "IND")],
      );
      setState(() {
        //print("response:"+response.status.toString());
        _startingpredictions = response.predictions;

      });
    } else {
      //print("not able to get the response:");

      setState(() {
        _startingpredictions = [];
      });
    }
  }

  //! Add new feild----------------------->
  void _addNewTextField() {}

//! End point location --------------------------------.
  void _onEndpointChanged(String value) async {
    if (value.isNotEmpty) {
      // onendpointchanged = true;
      setState(() {});
      final _placesApiClient =  wp.GoogleMapsPlaces(apiKey:googleMapApiKey);

      wp.PlacesAutocompleteResponse response =
      await _placesApiClient.autocomplete(
        value,
        language: "en",
        types: [],
        components: [wp.Component(wp.Component.country, "IND")],
      );
      setState(() {
        _endpredictions = response.predictions;
      });
    } else {
      setState(() {
        _endpredictions = [];
      });
    }
  }

//! Mid Way point Addresss(1)------------------------------------>
  void _onwaypoin1(String value) async {
    if (value.isNotEmpty) {
      setState(() {});
      final _placesApiClient =  wp.GoogleMapsPlaces(apiKey:googleMapApiKey);

      wp.PlacesAutocompleteResponse response =
      await _placesApiClient.autocomplete(
        value,
        language: "en",
        types: [],
        components: [wp.Component(wp.Component.country, "IND")],
      );
      setState(() {
        _waypredictions = response.predictions;
      });
    } else {
      _waypredictions = [];
    }
  }

  //! Mid Way Point Address(2)
  void _onwaypoin2(String value) async {
    if (value.isNotEmpty) {
      setState(() {});
      final _placesApiClient =  wp.GoogleMapsPlaces(apiKey:googleMapApiKey);

      wp.PlacesAutocompleteResponse response =
      await _placesApiClient.autocomplete(
        value,
        language: "en",
        types: [],
        components: [wp.Component(wp.Component.country, "IND")],
      );
      setState(() {
        _waypredictions2 = response.predictions;
      });
    } else {
      _waypredictions2 = [];
    }
  }

  @override
  void initState() {
    super.initState();
    getdata();
    setState(() {});
    _mainBloc = BlocProvider.of(context);
    _controllers.forEach((controller) {
      controller.addListener(() {
        _updateAllText();
      });
    });
  }

  void _updateAllText() {
    setState(() {
      _allText = _controllers.map((controller) => controller.text).join('\$');
    });
    //print("All Text------------"+_allText.toString());
  }
  void _deleteText(String a) {
    //print("a---------"+a.toString());
    /* String finalS=a;
    if(a.contains("\$"))
      {
        //print("contains \$");
        setState(()
        {
          finalS = finalS.replaceAll('\$', '').trim();
          //print("_finalsssssss-----------"+finalS.toString());

        });

      }*/
    if(a=="")
      {setState(() {
        _deleteTextallText=_allText;
        //print("_allText All Text------------"+_allText.toString()+a.toString());

        //print("_delete All Text------------"+_deleteTextallText.toString()+a.toString()
      //  );
      });
      }
    else{
      setState(() {
        _deleteTextallText = _allText.replaceAll(a, '').trim();
        _allText = _allText.replaceAll(a, '').trim();

        //print("_allText All Text------------"+_allText.toString()+a.toString());

        //print("_delete All Text------------"+_deleteTextallText.toString()+a.toString());
        ////print('Street name: $streetName');
      });
    }


  }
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

   /* sharedPreferences = await SharedPreferences.getInstance();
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
    }*/
    //print("googleMapApiKey----"+googleMapApiKey.toString());
    if (token != "") {
      //print(token);

      setState(() {});
    } else {
      //print("null");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // drawer: MenuDrawer().getMenuDrawer(context),
      appBar: CustomAppBar()
          .getCustomAppBar("VTS ROUTE DEFINE", _scaffoldKey, 0, context),
      body: _routeDefine(),
    );
  }

  _routeDefine() {
    //! Bloc Listener is present here---------------->
    return LoadingOverlay(
      isLoading: _isloading,
      opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: MyColors.appDefaultColorCode,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context, state) {
          if (state is RouteDefinePostLoadingState) {
            setState(() {
              _isloading=true;
            });
          } else if (state is RouteDefinePostLoadedState) {
            if (state.routedefinepost.data != null) {
              setState(() {
                _isloading=false;
              });
              // _routepost!.addAll(state.routedefinepost.data!.);
            }
            if (state.routedefinepost.succeeded == false) {
              setState(() {
                _isloading=false;
              });
              // _routepost!.addAll(state.routedefinepost.data!.);
              Fluttertoast.showToast(
                msg: state.routedefinepost.message!,
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );
            }else{
              setState(() {
                _isloading=false;
              });

           CustomDialog().popUp(
          context, "Well done! Record Save Successfully");

            }



          } else if (state is RouteDefinePostErrorState) {}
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
                      padding: const EdgeInsets.only(top: 17.0, bottom: 8),
                      child: Row(
                        children: const [
                          Text(
                            "Route Name",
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
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp("[0-9a-zA-Z]")),
                  ],
                  controller: _routernamecontrollers,
                  enabled: true,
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
                    hintText: "Enter Route Name",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textFieldHintColorCode),
                    errorText: "",
                    suffixIcon: IconButton(
                      onPressed: _routernamecontrollers.clear,
                      icon: Icon(Icons.clear),
                    ),
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Divider(
                  height: 2,
                  color: MyColors.text3greyColorCode,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 8),
                      child: Row(
                        children: const [
                          Text(
                            "Start Location",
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
                    if (value.isEmpty) {
                      startpoint = false;
                      setState(() {});
                    } else {
                      startpoint = true;
                      setState(() {});
                    }
                    _onSearchTextChanged(value);
                  },
                  // inputFormatters: <TextInputFormatter>[
                  //   FilteringTextInputFormatter.allow(RegExp("[0-9a-zA-Z]")),
                  // ],
                  controller: _startcontroller,
                  enabled: true, // to trigger disabledBorder
                  decoration:  InputDecoration(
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
                    hintText: "Searchable Dropdown",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textFieldHintColorCode),
                    errorText: "",
                    suffixIcon: IconButton(
                      onPressed: _startcontroller.clear,
                      icon: Icon(Icons.clear),
                    ),
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                startpoint
                    ? Container(
                  height: 130.0,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),
                  margin: const EdgeInsets.only(left: 10.0, right: 10.0),
                  child: ListView.builder(
                    itemCount: _startingpredictions.length,
                    itemBuilder: (BuildContext context, int index) {
                      return ListTile(
                        onTap: () {
                          startaddress = _startingpredictions[index]
                              .description
                              .toString();
                          _startcontroller.text =
                              _startingpredictions[index]
                                  .description
                                  .toString();
                          // startpoint = false;
                          _onPredictionSelected(
                              _startingpredictions[index]
                                  .description
                                  .toString());
                          /*_onPredictionSelected(
                                    _startcontroller.text.toString());*/
                          startpoint = false;
                          setState(() {});
                        },
                        title: Text(_startingpredictions[index]
                            .description
                            .toString()),
                      );
                    },
                  ),
                )
                    : SizedBox(

                ),
                Container(
                  width: MediaQuery.of(context).size.width,
                  height: 450,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    border: Border.all(
                        width: 2, color: MyColors.textBoxBorderColorCode),
                    color: MyColors.whiteColorCode,
                  ),
                  child: Column(
                    children: [
                      Divider(
                        color: MyColors.text3greyColorCode,
                        height: 1,
                      ),
                      Container(
                        height: 50.0,
                        width: 200,
                        margin: EdgeInsets.only(left: 20, right: 20.0),
                        child: Center(
                            child: GestureDetector(
                              onTap: () {
                                TextEditingController controller =
                                TextEditingController();

                                CustomTextformfield textField = CustomTextformfield(
                                  controller: controller,
                                  onTextChanged: (response) {},
                                );

                                setState(() {
                                  _controllers.add(controller);
                                  _textFields.add(textField);
                                });
                                controller.addListener(() {
                                  _updateAllText();
                                  _deleteText("");
                                });
                              },
                              child: Text(
                                "+ Add Way Point",
                                style: TextStyle(
                                    color: Color.fromARGB(255, 5, 49, 124),
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.w500),
                              ),
                            )),
                      ),
                      Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(
                                top: 10, left: 8.0, bottom: 10),
                            child: Text(
                              "Way Point",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          )),
                      Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 300.0,
                                width:
                                MediaQuery.of(context).size.width/1.2,
                                margin: const EdgeInsets.only(left:5 ,top: 1,right: 5),

                                child: ListView.builder(

                                  itemCount: _textFields.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    //print("index---"+index.toString());
                                    var personfield =
                                    _controllers[index].text.toString();
                                    //print("delete text-----"+personfield);
                                    return
                                      Row(
                                        //crossAxisAlignment: CrossAxisAlignment,
                                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                                        children: [

                                          Expanded(
                                              flex: 10,
                                              child: _textFields[index]
                                          )
                                          ,
                                          Expanded(
                                            child:  GestureDetector(
                                              onTap: (){
                                                //print("---------------"+index.toString());

                                                //_controllers[index].dispose();
                                                // _controllers[index].dispose() ;
                                                //   _textFields[index].controller.dispose();
                                                setState(() {
                                                  _textFields.removeAt(index);
                                                  //print("finallllll=========="+_controllers[index].text.toString());
                                                  String  deletedField=_controllers[index].text.toString();//+"\$";
                                                  _deleteText(deletedField);

                                                });



                                                _controllers.forEach((controller) {
                                                  controller.addListener(() {
                                                    _updateAllText();
                                                  });
                                                });

                                                // _controllers.removeAt(index);

                                              },
                                              /*  child:IconButton(
                                          icon: Icon(Icons.clear),
                                          onPressed: _controllers.removeAt(index),
                                        ),*/
                                              /* child: Icon(
                                              Icons.cancel,
                                              color: MyColors.blackColorCode,

                                            ),*/

                                              child:  Container(

                                                margin: const EdgeInsets.only(left:5,top: 1,bottom: 25),
                                                width:5,
                                                padding: EdgeInsets.only(
                                                    left: 1, right: 1, top: 5, bottom: 5),
                                              /*  decoration: BoxDecoration(
                                                  border: Border.all(
                                                      color: MyColors.textBoxBorderColorCode,
                                                      width: 2),
                                                  borderRadius:
                                                  BorderRadius.all(Radius.circular(20)),
                                                  color: MyColors.greyDividerColorCode,
                                                ),*/
                                                child: Icon(
                                                  Icons.cancel,
                                                  color: MyColors.blackColorCode,
                                                  size: 35,
                                                ),
                                              ),
                                            ),
                                          ),

                                        ],
                                      );

                                  },

                                ),

                              ),

                              /*      GestureDetector(
                  onTap: (){
                    //print("---------------");
                    _controllers.clear();

                  },

                  child: Container(
                                margin: const EdgeInsets.only(left:1 ,top: 1,right: 20),

                                padding: EdgeInsets.only(
                                    left: 5, right: 5, top: 5, bottom: 5),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: MyColors.textBoxBorderColorCode,
                                      width: 2),
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(10)),
                                  //color: MyColors.appDefaultColorCode,
                                ),
                                child: Icon(
                                  Icons.cancel,
                                  color: MyColors.blackColorCode,

                                ),
                              ),
                ),*/
/*
                              Column(
                                children: [
                                  GestureDetector(
                                    onTap: (){
                                      //print("---------------");

                                    },

                                    child: Container(
                                      margin: const EdgeInsets.only(left:1 ,top: 1,right: 20),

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
                                        Icons.send,
                                        color: MyColors.blackColorCode,
                                      ),
                                    ),),
                                ],
                              ),*/



                            ],
                          ),


                        ],

                      ),
                    ],
                  ),
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 8),
                      child: Row(
                        children: [
                          Text(
                            "Destination Location",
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
                  // inputFormatters: <TextInputFormatter>[
                  //   FilteringTextInputFormatter.allow(RegExp("[0-9a-zA-Z]")),
                  // ],
                  onChanged: (value) {
                    if (value.isEmpty) {
                      endpoint = false;
                      setState(() {});
                    } else {
                      endpoint = true;
                      setState(() {});
                    }
                    _onEndpointChanged(value);
                  },
                  controller: _endcontroller,
                  enabled: true, // to trigger disabledBorder
                  decoration:  InputDecoration(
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
                    hintText: "Searchable Dropdown",
                    hintStyle: TextStyle(
                        fontSize: 16, color: MyColors.textFieldHintColorCode),
                    errorText: "",
                    suffixIcon: IconButton(
                      onPressed: _endcontroller.clear,
                      icon: Icon(Icons.clear),
                    ),
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,

                ),

                endpoint
                    ? Container(
                  height: 100.0,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.grey)),
                  margin: EdgeInsets.only(left: 10.0, right: 10.0),
                  child: ListView.builder(
                    itemCount: _endpredictions.length,
                    itemBuilder: (BuildContext context, int index) {
                      return ListTile(
                        onTap: () {
                          endaddress = _endpredictions[index]
                              .description
                              .toString();
                          _endcontroller.text = _endpredictions[index]
                              .description
                              .toString();
                          endpoint = false;
                          _onPredictionendpoint(_endpredictions[index]
                              .description
                              .toString());
                          setState(() {});
                        },
                        title: Text(_endpredictions[index]
                            .description
                            .toString()),
                      );
                    },
                  ),
                )
                    : SizedBox(),
                SizedBox(
                  height: 48,
                  child: MaterialButton(
                    onPressed: () {
                      _isloading = true;
                      setState(() {});
                      if (_routernamecontrollers.text.isEmpty &&
                          fromlatitude == null &&
                          fromlongitude == null &&
                          tolatitude == null &&
                          tolongitude == null) {
                        _isloading = false;
                        setState(() {});
                        final snackBar = SnackBar(
                          content: const Text("Fill Required Detail"),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(snackBar);
                      } else if(_routernamecontrollers.text.length<5)
                        {
                          _isloading = false;
                          Fluttertoast.showToast(
                            msg: "Route Name field minimum 5 character allow",
                            toastLength: Toast.LENGTH_SHORT,
                            timeInSecForIosWeb: 1,
                          );
                        }
                          else if (_deleteTextallText.isEmpty) {
                        Future.delayed(Duration(seconds: 6), () {
                          //_isloading = false;

                          setState(() {});
                        /*  _mainBloc.add(RouteDefinePostEvents(
                              token: token,
                              vendorid: vendorid,
                              branchid: branchid,
                              routefrom: _startcontroller.text,
                              routeto: _endcontroller.text,
                              routename: _routernamecontrollers.text,
                              midwaypoint: "Not there"));*/
                        });

                      } else {
                        Future.delayed(Duration(seconds: 6), () {
                          //_isloading = false;
                          coordinatesList!.clear();
                          if(_deleteTextallText==""){
                          //  _midaddress(_deleteTextallText.toString());
                            _midaddress();

                            //print("if======================");
                          }
                          else{
                           //_midaddress(_deleteTextallText.toString());
                            _midaddress();

                            //print("else======================");

                          }
                          setState(() {});
                          _mainBloc.add(RouteDefinePostEvents(
                              token: token,
                              vendorid: vendorid,
                              branchid: branchid,
                              routefrom: _startcontroller.text,
                              routeto: _endcontroller.text,
                              routename: _routernamecontrollers.text,
                              midwaypoint: _deleteTextallText.toString()));
                        });
                            //.whenComplete(() => CustomDialog().popUp(
                           // context, "Well done! Record Save Successfully"));
                      }
                    },
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10))),
                    child: Text(
                      "Save Route Details",
                      style: TextStyle(
                          fontSize: 18, color: MyColors.whiteColorCode),
                    ),
                    color: MyColors.buttonColorCode,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 25.0),

                  child: GestureDetector(
                    onTap: () {
                      _isloading = true;
                      setState(() {});
                      if (_routernamecontrollers.text.isEmpty &&
                          fromlatitude == null &&
                          fromlongitude == null &&
                          tolatitude == null &&
                          tolongitude == null) {
                        _isloading = false;
                        setState(() {});
                        final snackBar = SnackBar(
                          content: const Text("Fill Required Detail"),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(snackBar);
                      } else {



                        //print("_textFields.length----------"+_textFields.length.toString());

                        //print("_textFields.first.toString()-----"+_textFields.first.controller.text.toString());
                        coordinatesList!.clear();
                        /*   setState(() {
                          _updateAllText();
                            //print("_updateAllText called 1");
                        });*/

                        if(_deleteTextallText==""){
                         // _midaddress(_deleteTextallText.toString());
                          _midaddress();

                          //print("if======================");
                        }
                        else{
                        //  _midaddress(_deleteTextallText.toString());
                          _midaddress();

                          //print("else======================");

                        }
                        //  _midaddress(_allText.toString());

                        Future.delayed(Duration(seconds: 5), () async {
                          _isloading = false;
                          setState(() { });
                          markers.clear();


                          /* List<stepdirection.Waypoint> waypoints = coordinatesList!
                              .map((point) => stepdirection.Waypoint(
                            value: "${point['latitude']},${point['longitude']}",
                          ))
                              .toList();
                          final googledirections = stepdirection.GoogleMapsDirections(

                              ;
                          final response = await googledirections.directionsWithLocation(
                              stepdirection.Location(lat: fromlatitude!,
                                  lng: fromlongitude!),
                              stepdirection.Location(lat: tolatitude!,
                                  lng: tolongitude!),
                              travelMode: stepdirection.TravelMode.driving,
                          waypoints: waypoints
                          );

                          if (response.isOkay) {
                            final steps = response.routes.first.legs.expand((
                                leg) => leg.steps);
//double totalDistance = response.routes.first.legs.fold(0, (sum, leg) => sum! + (leg.distance.value as int).toInt()) / 1000;
                            double totalDistance = response.routes.first.legs
                                .fold<double>(
                                0, (sum, leg) =>
                            sum + (leg.distance.value ?? 0) / 1000);
                            int totalTimeInSeconds = response.routes.first.legs
                                .fold(0, (sum, leg) => sum +
                                (leg.duration.value as int));

                            setState(() {
                              distance =
                                  totalDistance ; // convert to kilometers
                              time = totalTimeInSeconds ~/ 60;
                              hour = time ~/ 60;
                              min = time % 60;
                              //print("------distance:---------->" +
                                  distance.toString()
                              );
                              //print("------Time:---------->" +
                                  hour.toString()+" : "+min.toString()+" : "+time.toString()
                              );


                            });
                          }*/
                          /*Navigator.push(context,
                              MaterialPageRoute(builder: (_) {
                            return VTSRouteDefineMap(
                                routename: _routernamecontrollers.text,
                                fromlatitude: fromlatitude!,
                                fromlongitude: fromlongitude!,
                                tolatitude: tolatitude!,
                                tolongitude: tolongitude!,
                                coordinatesList: coordinatesList!);
                          }));*/

                          LatLng latLng = LatLng(fromlatitude!,
                              fromlongitude!);
                          /* mapController?.animateCamera(CameraUpdate.newCameraPosition(
                              CameraPosition(target: latLng, zoom: 14)));*/
                          latlonglist!.add(latLng);


                          /*         markers.addLabelMarker(LabelMarker(
                            label: "A",
                            markerId: MarkerId("startingpoint.toString()"),
                            position: latLng,
                            backgroundColor: Colors.red,
                            infoWindow: const InfoWindow(
                              //popup info
                              title: 'Starting Point ',
                              snippet: 'Start Marker',
                            ),
                            icon:
                            BitmapDescriptor.defaultMarker,
                          )).then((value) {
                            setState(() {});
                          },
                          );
*/
                        //  var add=getAddressFromLatLng(fromlatitude!, fromlongitude!);
                        //  String startAdd=add as String;

                          markers.add(Marker(
                            //add first marker
                              markerId:
                              MarkerId("toLocation"),
                              position: latLng,//position of marker
                              //  infoWindow: InfoWindow(title: "${i}"),
                              icon: //BitmapDescriptor.defaultMarker
                              await BitmapDescriptor.fromAssetImage(
                                  const ImageConfiguration(
                                      devicePixelRatio: 1.0, size: Size(20, 20)),

                                  'assets/letter_finala.png'),
                              infoWindow:
                              InfoWindow(
                                title: "${startAddress} ",
                            //    snippet:"Address: "+startAdd.toString()
                                )
                          ));

                            setState(() {
                              mapController?.animateCamera(CameraUpdate.newCameraPosition(
                                  CameraPosition(target: latLng, zoom: 14)));

                            });


                          //   midpointlist1.clear();
                          midpointlist1=coordinatesList!;
                          //print("midpointlist1 length#####"+midpointlist1.length.toString());
                          Map<String, double> destationpointcoordinates = {
                            "latitude": tolatitude!,
                            "longitude": tolongitude!
                          };
                          coordinatesList!.add(destationpointcoordinates);
                          setState(() {

                          });
                          int aa=coordinatesList!.length;
                          //print("aa"+aa.toString());
                          String Str="BCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ";
                          latlonglist!.clear();
                          for (int i = 0; i < coordinatesList!.length; i++) {
                            latlonglist!.add(LatLng(
                                coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!));

                            //print("latlonglist length"+latlonglist!.length.toString());

                            String firstChar=Str.characters.elementAt(i);
                            //print ("firstChar = "+firstChar);

                            int j = i + 1;
                            /* mapController?.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(
            coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!), zoom: 14)));*/

                            /*        setState(() {
                              markers.addLabelMarker(LabelMarker(
                                label: firstChar,
                                markerId: MarkerId(i.toString()),
                                position: LatLng(
                                    coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),
                                backgroundColor: Colors.red,
                                infoWindow: const InfoWindow(
                                  //   title: "MidPoint ${j}"
                                ),
                                icon:
                                BitmapDescriptor.defaultMarker,
                              )).then((value) {
                                setState(() {});
                              },
                              );
                            });*/
                            if(firstChar=="B"){
                              //print("B------------------");
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  //  infoWindow: InfoWindow(title: "${i}"),
                                  icon:// BitmapDescriptor.defaultMarker
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),

                                      'assets/letter_fina_b.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "${listOfAddress.elementAt(i)}"
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="C"){
                              //print("c------------------");

                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_c.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "${listOfAddress.elementAt(i)}"
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="D"){
                              //print("D------------------");

                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_d.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "${listOfAddress.elementAt(i)}"
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="E"){
                              //print("E------------------");

                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_e.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "${listOfAddress.elementAt(i)} "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="F"){
                              //print("F------------------");

                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_f.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "${listOfAddress.elementAt(i)}"
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="G"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_g.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="H"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_h.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="I"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_i.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="J"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_j.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="K"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_k.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="L"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_l.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="M"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_m.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="N"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_n.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="O"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_o.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="P"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_p.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="Q"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_q.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="R"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_r.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="S"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_s.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="T"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_t.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="U"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_u.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="V"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_v.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="W"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_w.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="X"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_x.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="Y"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_y.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else if(firstChar=="Z"){
                              markers.add(Marker(
                                  markerId:
                                  MarkerId("${i}.toString()"),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  icon:
                                  await BitmapDescriptor.fromAssetImage(
                                      const ImageConfiguration(
                                          devicePixelRatio: 1.0, size: Size(20, 20)),
                                      'assets/letter_final_z.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));
                            }
                            else{
                              //print("Else part");

                            }

                            /* markers.add(Marker(
                                //add first marker
                                  markerId:
                                  MarkerId(i.toString()),
                                  position: LatLng(
                                      coordinatesList![i]["latitude"]!, coordinatesList![i]["longitude"]!),//position of marker
                                  //  infoWindow: InfoWindow(title: "${i}"),
                                  icon:// BitmapDescriptor.defaultMarker
                                   await BitmapDescriptor.fromAssetImage(
                                  const ImageConfiguration(
                                      devicePixelRatio: 1.0, size: Size(20, 20)),

                                  'assets/EndMarker.png'),
                                  infoWindow:
                                  InfoWindow(
                                    title: "      Location      "
                                    //snippet:"Address: "+addressToLatLong.toString()
                                    ,)
                              ));*/
















                          }

                          //     doCalculationForMarker(fromlatitude!, fromlongitude!, tolatitude!, tolongitude!,
                          //   coordinatesList!);
                          setState(() {});

                          //print("coordinatesList length"+coordinatesList!.length.toString());
                          setState(() {

                          });
                          /*--------------------------------------------------------------*/


                          List<LatLng> polylineCoordinates = [];
                          List<PolylineWayPoint> polylineWayPoints = midpointlist1
                              .map((point) => PolylineWayPoint(
                              location: "${point['latitude']},${point['longitude']}"))
                              .toList();

                          PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
                            googleMapApiKey,
                            PointLatLng(fromlatitude!, fromlongitude!),
                            PointLatLng(tolatitude!, tolongitude!),
                            travelMode: TravelMode.driving,
                            wayPoints: polylineWayPoints,
                          );

                          if (result.points.isNotEmpty) {
                            result.points.forEach((PointLatLng point) {
                              polylineCoordinates.add(LatLng(point.latitude, point.longitude));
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

                            totalDistance += calculateDistance(
                                polylineCoordinates[i].latitude,
                                polylineCoordinates[i].longitude,
                                polylineCoordinates[i + 1].latitude,
                                polylineCoordinates[i + 1].longitude);
                          }
                          //print(totalDistance);

                          setState(() {
                            distance = totalDistance;
                            time = distance ~/ 80;
                          });
                          //print("Distance-------------------********"+distance.toString());
                          addPolyLine(polylineCoordinates);
                          /*  getDirections();

                          setState(() {});*/
                        });

                      }
                    },
                    child: Text(
                      "View ON Map",
                      style: TextStyle(
                          fontSize: 20,
                          color: MyColors.appDefaultColorCode,
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.bold

                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    SizedBox(
                      height: 50.0,
                      child: Center(
                        child: Text(
                            "     Distance: " +
                                distance.toStringAsFixed(2) +
                                " km" +
                                " "
                                /*    "       Duration:- " +
                                hour.toString() +
                                " hrs" +
                                " " +
                                min.toString() +
                                "min"+" "+time.toString()+" secs"*/,

                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w400)),
                      ),
                    ),

                  ],


                ),
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    BlocBuilder<MainBloc, MainState>(
                      builder: (context, state) {
                        return Container(
                          margin: const EdgeInsets.only(top: 17, bottom: 8),
                          height: 500,
                          child: GoogleMap(
                            zoomControlsEnabled: true,
                            zoomGesturesEnabled: true,
                            myLocationEnabled: true, //enable Zoom in, out on map
                            myLocationButtonEnabled: true,
                            gestureRecognizers: {
                              Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer())
                            },
                            initialCameraPosition: CameraPosition(
                              //innital position in map
                              target: LatLng(
                                  18.4508394178, 73.8528091326), //initial position
                              zoom: 13.0,
                              //initial zoom level
                            ),
                            markers: markers,
                            polylines: Set<Polyline>.of(polylines.values), //polylines
                            mapType: MapType.normal,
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
                    ),

                  ],
                )

              ],
            ),
          ),
        ),
      ),
    );
  }
  Future<String> getAddressFromLatLng(double latitude, double longitude) async {
    try {
      //print("getAddressFromLatLng called--------------------->");

      List<Placemark> placemarks =
      await placemarkFromCoordinates(latitude, longitude);
      Placemark place = placemarks[0];
      //${place.street}"+"-"+"${place.name}"+","+
      var address = "${place.locality}"+","+"${place.subAdministrativeArea}"+","+"${place.administrativeArea}"+","+"${place.postalCode}"+","+"${place.country}";
      //print("Address--------------------->"+address);
      setState(() {});

      return address;
      //"${place.name}${place.locality}${place.postalCode}${place.country}";
    } catch (e) {
      return "Unable to get address for this location.";
    }
  }
  doCalculationForMarker(double fromlatitude, double fromlongitude,double tolatitude,double tolongitude,List<Map<String, double>> midpointlist)
  {
    //print("fromlatitude:-------------"+fromlatitude.toString() + fromlongitude.toString());
    // LatLng midpoint = LatLng(midlatitude!, midlongitude!);
    midpointlist1 = midpointlist;

    //markers.clear();

    LatLng startingpoint = LatLng(fromlatitude!, fromlongitude!);
    LatLng destationpoint = LatLng(tolatitude!, tolongitude!);

    //print("Here is your starting point" + startingpoint.toString());
    // midpointlist.forEach((element) {
    //   midlatitude = element['latitude'];
    //   midlongitude = element['longitude'];
    // });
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

    if(a==true)
    {
      //print("midpointlist contains destationpointcoordinates");
    }
    else {
      midpointlist.add(destationpointcoordinates);
    }
    //print("midpointlist length :"+midpointlist.length.toString());
    //! Markers are addeddd----------------
    int aa=midpointlist.length;
    //print("aa"+aa.toString());
    String Str="BCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ";

    for (int i = 0; i < midpointlist.length; i++) {

      String firstChar=Str.characters.elementAt(i);
      //print ("firstChar = "+firstChar);

      int j = i + 1;
      /*  mapController?.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(
            midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!), zoom: 14)));*/

      setState(() {
        markers.addLabelMarker(LabelMarker(
          label: firstChar,
          markerId: MarkerId(i.toString()),
          position: LatLng(
              midpointlist[i]["latitude"]!, midpointlist[i]["longitude"]!),
          backgroundColor: Colors.red,
          infoWindow: const InfoWindow(
            //   title: "MidPoint ${j}"
          ),
          icon:
          BitmapDescriptor.defaultMarker,
        )).then((value) {
          setState(() {});
        },
        );
      });

    }
    /*   markers.add(Marker(
      //add start location marker
      markerId: MarkerId(startingpoint.toString()),
      position: LatLng(fromlatitude!, fromlongitude!), //position of marker
      infoWindow: const InfoWindow(
        //popup info
        title: 'Starting Point ',
        snippet: 'Start Marker',
      ),
      icon:
      BitmapDescriptor.defaultMarker, //Icon for Marker
    ));
*/
    /* mapController?.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: LatLng(fromlatitude!, fromlongitude!), zoom: 14)));*/
    setState(() {
      markers.addLabelMarker(LabelMarker(
        label: "A",
        markerId: MarkerId(startingpoint.toString()),
        position: LatLng(fromlatitude!, fromlongitude!),
        backgroundColor: Colors.red,
        infoWindow: const InfoWindow(
          //popup info
          title: 'Starting Point ',
          snippet: 'Start Marker',
        ),
        icon:
        BitmapDescriptor.defaultMarker,
      )).then((value) {
        setState(() {});
      },
      );
    });


    /* markers.add(Marker(
      //add distination location marker
      markerId: MarkerId(destationpoint.toString()),
      position: LatLng(tolatitude!, tolongitude!), //position of marker
      infoWindow: const InfoWindow(
        //popup info
        title: 'Destination Point ',
        snippet: 'Destination Marker',
      ),
      icon: BitmapDescriptor.defaultMarker, //Icon for Marker

    ));
*/
    getDirections();

    setState(() {});
  }

  //! GetDirection for Polyline---------------------
  getDirections() async {
    //print("getDirection called"+midpointlist1.length.toString());
    List<LatLng> polylineCoordinates = [];
    List<PolylineWayPoint> polylineWayPoints = midpointlist1
        .map((point) => PolylineWayPoint(
        location: "${point['latitude']},${point['longitude']}"))
        .toList();

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleMapApiKey,
      PointLatLng(fromlatitude!, fromlongitude!),
      PointLatLng(tolatitude!, tolongitude!),
      travelMode: TravelMode.driving,
      wayPoints: polylineWayPoints,
    );

    if (result.points.isNotEmpty) {
      result.points.forEach((PointLatLng point) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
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

      totalDistance += calculateDistance(
          polylineCoordinates[i].latitude,
          polylineCoordinates[i].longitude,
          polylineCoordinates[i + 1].latitude,
          polylineCoordinates[i + 1].longitude);
    }
    //print(totalDistance);

    setState(() {
      distance = totalDistance;
      time = distance ~/ 80;
    });

    addPolyLine(polylineCoordinates);
    /*setState(() {

    });*/
  }

//! Adding Polyline--------------------------------
  addPolyLine(List<LatLng> polylineCoordinates) {
    PolylineId id = PolylineId("poly");
    Polyline polyline = Polyline(
      polylineId: id,
      color: Colors.redAccent,
      points: polylineCoordinates,
      width: 5,
    );
    polylines[id] = polyline;
    //   setState(() {});
  }




//! Starting Point Prediction---------------------
  void _onPredictionSelected(String address) async {
    try {

      startAddress=address;
      //print("start Address:"+address);
      List<Location> locations = await locationFromAddress(address.toString());
      // locations.clear();
      Location location = locations[0];
      fromlatitude = 0.0;
      fromlongitude = 0.0;
      fromlatitude = location.latitude;
      fromlongitude = location.longitude;
      setState(() {});
      //print("Latitude: $fromlatitude, Longitude: $fromlongitude");
      //print("Route From Address----------------" + address.toString());
    } catch (e) {
      //print(e);
    }
  }

  //! End Point Prediction ---------------------------
  void _onPredictionendpoint(String address) async {
    List<Location> tolocations = await locationFromAddress(address.toString() ??
        "Dange Chowk Rd, Hinjawadi Village, Hinjawadi, Pimpri-Chinchwad, Maharashtra 411057, India");
    // tolocations.clear();

    Location tolocation = tolocations[0];

    tolatitude = tolocation.latitude;
    tolongitude = tolocation.longitude;
    setState(() {});

    //print("ToLatitude: $tolatitude, ToLongitude: $tolongitude");
  }

  //! Mid way point address------------>
  Future<void> _midaddress() async {
    midpointlist1.clear();
    coordinatesList!.clear();
    listOfAddress.clear();
    List<String> addressList=[];
     listOfAddress=[];
    try {
      ////print("midaddress"+midaddress);

      for(int i=0;i<_textFields.length;i++)
        {
          addressList.add(_textFields.elementAt(i).controller.text.toString());
        }
      listOfAddress.addAll(addressList);
    //  List<String> addressList = midaddress.split('\$');
      //print("addressList-------------------"+addressList.length.toString());
      //print("listOfAddress-------------------"+listOfAddress.length.toString());

      //print("addressList------------"+addressList.toString());
      for (String address in addressList) {
        List<Location> locations = await locationFromAddress(address);
        Location location = locations.first;
        double latitude = location.latitude;
        double longitude = location.longitude;
        Map<String, double> coordinates = {
          "latitude": latitude,
          "longitude": longitude
        };

        coordinatesList!.add(coordinates);
        setState(() {});

        //print("Here is your coordinates list" + coordinatesList.toString());
      }
    } catch (e) {
      //print("Data not found");
    }
  }
}
