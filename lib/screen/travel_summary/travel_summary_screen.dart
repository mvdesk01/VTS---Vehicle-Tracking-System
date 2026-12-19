import 'package:flutter/material.dart' hide Key;
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/model/searchString.dart';
import 'package:flutter_vts/model/travel_summary/travel_summary.dart';
import 'package:flutter_vts/model/travel_summary/travel_summary_search.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../bloc/main_bloc.dart';
import '../../model/travel_summary/Travelsummaryfiltersearch.dart';
import '../../model/travel_summary/travel_summary_filter.dart';
import 'package:loading_overlay/loading_overlay.dart';
import '../../model/searchString.dart';
import '../../util/search_bar_field.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TravelSummaryScreen extends StatefulWidget {
  @override
  _TravelSummaryScreenState createState() => _TravelSummaryScreenState();
}

class _TravelSummaryScreenState extends State<TravelSummaryScreen> {
  ScrollController notificationController = new ScrollController();
  ScrollController vendorRecordController = new ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  bool isSelected = false;
  bool isSearch = false;
  bool isvalue = false;
  bool isData = false;
  bool applyclicked = false;
  late bool _isLoading = false;
  final controller = ScrollController();
  late String token = "";
  late MainBloc _mainBloc;
  var  usedid;
  //late SharedPreferences sharedPreferences;
  TextEditingController searhcontroller = new TextEditingController();
  late int value = 0;
  late int searchvalue = 0;
  var fromDateController,
      toDateController,
      fromTimeController,
      toTimeController,
      vehiclenumber;
  int vendorid = 1;
  int branchid = 1;
  int pagenumber = 1;
  int pagesize = 10;
  TextEditingController fromdateInput = TextEditingController();
  TextEditingController todateInput = TextEditingController();
  TextEditingController fromTimeInput = TextEditingController();
  TextEditingController toTimrInput = TextEditingController();
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  String fromdate = "01-August-2025";
  String arainonari = "ARAI";
  String todate = "27-August-2025";
  String searchtext = "MH12";
  String fromtime = "00:01";
  String totime = "23:59";
  String imeiNo="865006042732090";
  String searchtotime = "18:30";
  String vehiclelist = "ALL";
  String searchfromtime = "10:30";
  String actualDate="";
  var foo=0;
  int currentdatapagenumber=1;
  int searchpagenumber=1;
  int filterpagenumber=1;
  int filtersearchpagenumber=1;
  List<DatewiseStatusWiseTravelSummaryData>? traveldata = [];
  List<DatewiseStatusWiseTravelSearch>? searchdata = [];
  List<DatewiseStatusWiseTravelFilter>? filterdata = [];
  List<searchDatewiseStatusWiseTravelSummaryData>? filtersearchdata = [];
  final storage = FlutterSecureStorage();


  @override
  void initState() {
    super.initState();

    getdata();
    currentdatetime();
    setState(() {
      isvalue = false;
    });
    notificationController.addListener(() {


      if (notificationController.position.maxScrollExtent ==
          notificationController.offset) {

        if(foo==1){
          //print("scroll called");
          _mainBloc.add(TravelSummaryReportEvent(
            token: token,
            vendorid: vendorid,
            branchid: branchid,
            arainonarai: arainonari,
            fromdata: actualDate,
            fromtime: fromtime,
            todate: actualDate,
            totime: totime,
            imeino: imeiNo,
            pagenumber: currentdatapagenumber,
            pagesize: 200,

          ));
        }else
        if(foo==2){
          _mainBloc.add(TravelSummarySearchEvent(
            token: token,
            vendorid: vendorid,
            branchid: branchid,
            arainonarai: arainonari,
            searchtext: searhcontroller.text,
            fromdata: fromDateController ?? actualDate,
            fromtime: fromTimeController ?? fromtime,
            todate: toDateController ?? actualDate,
            totime: toTimeController ?? searchtotime,
            pagenumber: searchpagenumber,
            pagesize: 200,
          ));
        }else
        if(foo==3){
          _mainBloc.add(TravelSummaryFilterEvent(
            token: token,
            vendorid: vendorid,
            branchid: branchid,
            arainonarai: arainonari,
            fromdata: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist: vehiclelist,
            pagenumber: filterpagenumber,
            pagesize: 200,
          ));
        }
        if(foo==4){
          _mainBloc.add(TravelSummaryFiltersearchEvent(
            token: token,
            vendorid: vendorid,
            branchid: branchid,
            arainonarai: arainonari,
            fromdata: fromDateController,
            fromtime: fromTimeController,
            todate: toDateController,
            totime: toTimeController,
            vehiclelist: vehiclelist,
            searchtext: searhcontroller.text,
            pagenumber: filtersearchpagenumber,
            pagesize: 200,
          ));
        }
        else{
          //print("no output");
        }
      }
    });
    _mainBloc = BlocProvider.of(context);
  }

  /*getdata() async {
    sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;

    }
    if(sharedPreferences.getInt("VendorId")!=null)
    if (token != "" || vendorid != 0 || branchid != 0) {
      //print(token);
      getallbranch();
      setState(() {});
    } else {
      //print("null");
    }
  }*/
  getdata() async {
    // sharedPreferences = await SharedPreferences.getInstance();
    // if (sharedPreferences.getString("auth_token") != null) {
    //   token = sharedPreferences.getString("auth_token")!;
    //   //print("token ${token}");
    // }
    // vendorid = sharedPreferences.getInt("VendorId")!;
    // branchid = sharedPreferences.getInt("BranchId")!;


    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");


    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);






    //print("branchid ${branchid}   Vendor id   ${vendorid}");

    ////print(""+vendorid.toString()+" "+branchid.toString()+" "+userName+" "+vendorName+" "+branchName+" "+userType);
    getallbranch();




  }
  // currentdatetime(){
  //   var now = DateTime.now();
  //   var formatterDate = DateFormat('dd-MMM-yyyy',
  //       'en_US');
  //   var formatterTime = DateFormat('H:mm');
  //
  //   actualDate = formatterDate.format(now);
  //   print("actualdate"+actualDate);
  //
  //   //actualTime = formatterTime.format(now);
  //   //print("actual date"+actualDate);
  //   //  //print ("actual time" +actualTime);
  // }

  void currentdatetime() {
    var now = DateTime.now();
    var formatterDate = DateFormat('dd-MMMM-yyyy', 'en_US');
    actualDate = formatterDate.format(now);
    print("actualDate: $actualDate"); // → 27-August-2025
  }
  getallbranch() {
    _mainBloc.add(TravelSummaryReportEvent(
      token: token,
      vendorid: vendorid,
      branchid: branchid,
      arainonarai: arainonari,
      fromdata: actualDate,
      fromtime: fromtime,
      todate: actualDate,
      totime: totime,
      imeino: imeiNo,
      pagenumber: 1,
      pagesize: 200,

    ));
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer(),
      appBar: CustomAppBar()
          .getCustomAppBar("TRAVEL SUMMARY", _scaffoldKey, 5, context),
      body: _vehicleStatus(),
    );
  }

  _vehicleStatus() {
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
          if (state is TravelSummaryFiltersearchLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is TravelSummaryFiltersearchLoadedState) {
            if(state.travelSummaryFilterResponse.data==null){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found");
              });
            }
            else

            if (state.travelSummaryFilterResponse.data!.first.datewiseStatusWiseTravelSummaryData != null) {
              //print("Filter data is //printed!!");
              setState(() {

                _isLoading = false;
                //filterdata!.clear();
                filtersearchdata!.addAll(state.travelSummaryFilterResponse.data!.first.datewiseStatusWiseTravelSummaryData!);

                if(filtersearchdata!.length==1)
                  {
                    Fluttertoast.showToast(msg: "   Record not found...!  ",
                    timeInSecForIosWeb: 1,
                    toastLength: Toast.LENGTH_SHORT);
                  }
                foo=4;
                filtersearchpagenumber++;
              });
            }
            else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is TravelSummaryFiltersearchErrorState) {
            setState(() {
              _isLoading = false;
            });
            //print("Something went Wrong Filter data");
            setState(() {
              _isLoading = false;
            });
          }
          //! FilterEvent TravelSummarydata fetching Start from here----------------
          if (state is TravelSummaryFilterLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }
          else if (state is TravelSummaryFilterLoadedState) {
            if (state.travelSummaryFilterResponse.datewise != null) {
              //print("Filter data is //printed!!");
              searhcontroller.text="";

              setState(() {
                _isLoading = false;
                //filterdata!.clear();
                filterdata!.addAll(state.travelSummaryFilterResponse.datewise!);
                if(filterdata!.length==1)
                {
                  Fluttertoast.showToast(msg: "   Record not found...!  ",
                      timeInSecForIosWeb: 1,
                      toastLength: Toast.LENGTH_SHORT);
                }
                foo=3;
                filterpagenumber++;
              });
            } else
            if(state.travelSummaryFilterResponse.datewise==null){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found");
              });
            }

            else {
              setState(() {
                _isLoading = false;
              });
            }
          }
          else if (state is TravelSummaryFilterErrorState) {
            setState(() {
              _isLoading = false;
            });
            //print("Something went Wrong Filter data");
            setState(() {
              _isLoading = false;
            });
          }
          //! SearchEvent TravelSummarydata fetching Start from here----------------
          if (state is TravelSummarySearchLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is TravelSummarySearchLoadedState) {
            if (state.travelSummaryResponse.datewise != null) {
              //print("Search data is //printed!!");
              setState(() {
                // traveldata!.clear();
                _isLoading = false;
                value = state.travelSummaryResponse.totalRecords!;
                searchdata!.addAll(state.travelSummaryResponse.datewise!);
                foo=2;
                searchpagenumber++;
              });

            }else
            if(state.travelSummaryResponse.datewise==null){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else{
              _isLoading=false;
            }

          } else if (state is TravelSummarySearchErrorState) {
            //print("Something went Wrong search data");
            setState(() {
              _isLoading = false;
            });
          }
          //! All TravelSummarydata fetching Start from here----------------
          if (state is TravelSummaryReportLoadingState) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is TravelSummaryReportLoadedState) {
            // setState(() {
            if (state.TravelSummaryResponse.datewise != null) {
              //print("All travel Summary data is //printed!!");
              setState(() {
                _isLoading = false;
                value = state.TravelSummaryResponse.totalRecords!;
                traveldata!.addAll(state.TravelSummaryResponse.datewise!);
                //print("Length-----"+traveldata!.length.toString());
                if(traveldata!.length==1)
                  {
                    Fluttertoast.showToast(msg: "Record Not Found....!",
                        timeInSecForIosWeb: 1,
                        toastLength: Toast.LENGTH_SHORT );


                  }
                else
                  {

                  }

                foo=1;
                currentdatapagenumber++;
              });

            }else
            if(state.TravelSummaryResponse.datewise==null){
              setState(() {
                _isLoading=false;
                Fluttertoast.showToast(msg: "No Records found",
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1);
              });
            }else{
              _isLoading=false;
            }

            // });
          } else if (state is TravelSummaryErrorState) {
            //print("Something went Wrong");
            setState(() {
              _isLoading = false;
            });
          }
        },
        child: SingleChildScrollView(
          controller: notificationController,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.only(
                    left: 10, right: 10, top: 10, bottom: 10),
                decoration: const BoxDecoration(
                    color: MyColors.lightgreyColorCode,
                    boxShadow: [
                      BoxShadow(
                          blurRadius: 2, color: MyColors.shadowGreyColorCode)
                    ]),
                // width: MediaQuery.of(context).size.width,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Text(
                            isvalue ? fromDateController.toString() :actualDate),
                        Text(
                            isvalue ? fromTimeController.toString() : fromtime),
                      ],
                    ),
                    const Text("-"),
                    Column(
                      children: [
                        Text(isvalue ? toDateController.toString() : actualDate),
                        Text(isvalue ? toTimeController.toString() : totime),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        /*  toTimeController = "";
                        fromTimeController = "";
                        fromTimeInput.text = "";
                        todateInput.text = "";
                        toTimrInput.text = "";
                        fromdateInput.text = "";
                        fromDateController = "";
                        toDateController = "";*/
                        changeDatepopUp(context);

                      },
                      child: Container(
                        padding: const EdgeInsets.only(
                            left: 20, right: 20, top: 10, bottom: 10),
                        decoration: const BoxDecoration(
                            color: MyColors.greyColorCode,
                            borderRadius:
                            BorderRadius.all(Radius.circular(20))),
                        child: const Text(
                          "Change",
                          style: TextStyle(
                              color: MyColors.text4ColorCode, fontSize: 18),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                    top: 10.0, left: 15, right: 15, bottom: 10),
                child: Column(
                  children: [
                    SearchBarScreen(
                        searchStrClass: searchClass,
                        controller: searhcontroller,
                        onChanged: onSearchTextChanged),
                    applyclicked && isSearch
                        ?filtersearchdata!.isEmpty
                        ? Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w500),
                        ))

                        : BlocBuilder<MainBloc, MainState>(
                      builder: (context, state) {
                        return ListView.builder(
                            controller: vendorRecordController,
                            shrinkWrap: true,
                            itemCount: filtersearchdata!.length-1,
                            itemBuilder: (context, index) {
                              return Card(
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      width: 1,
                                      color: MyColors
                                          .textBoxBorderColorCode),
                                  borderRadius:
                                  BorderRadius.circular(10.0),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.only(
                                      top: 10,
                                      left: 14,
                                      right: 14,
                                      bottom: 10),
                                  width: MediaQuery.of(context)
                                      .size
                                      .width,
                                  decoration: const BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(10)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.start,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.start,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding:
                                            const EdgeInsets.all(
                                                10),
                                            decoration: BoxDecoration(
                                              color: MyColors
                                                  .whiteColorCode,
                                              border: Border.all(
                                                  color: MyColors
                                                      .boxBackgroundColorCode),
                                              borderRadius:
                                              const BorderRadius
                                                  .all(
                                                  Radius.circular(
                                                      10)),
                                            ),
                                            child: filtersearchdata![index]
                                                .vehicleStatus ==
                                                "Idle"
                                                ? Image.asset(
                                              "assets/idle_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : filtersearchdata![index]
                                                .vehicleStatus ==
                                                "Inactive"
                                                ? Image.asset(
                                              "assets/inactive_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : filtersearchdata![index]
                                                .vehicleStatus ==
                                                "Stop"
                                                ? Image.asset(
                                              "assets/stopped_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : filtersearchdata![index]
                                                .vehicleStatus ==
                                                "Overspeed"
                                                ? Image.asset(
                                              "assets/overspeed_truck.png",
                                              height:
                                              45.0,
                                              width: 45.0,
                                            )
                                                : Image.asset(
                                              "assets/running_truck.png",
                                              height:
                                              45.0,
                                              width: 45.0,
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  left: 10.0),
                                              child: Column(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .start,
                                                crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,
                                                children: [
                                                  Text(
                                                    filtersearchdata![index]
                                                        .vehicleregNo
                                                        .toString(),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                        FontWeight
                                                            .bold,
                                                        fontSize: 20),
                                                  ),
                                                  Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.circle,
                                                        color: MyColors
                                                            .analyticGreenColorCode,
                                                        size: 7,
                                                      ),
                                                      Padding(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left: 4.0,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        child: Text(
                                                          filtersearchdata![
                                                          index]
                                                              .vehicleStatus
                                                              .toString(),
                                                          style: TextStyle(
                                                            // color: Colors.green,
                                                              color: filtersearchdata![
                                                              index].vehicleStatus == "Running"
                                                                  ? Color.fromARGB(255, 74, 172, 79)
                                                                  : filtersearchdata![
                                                              index].vehicleStatus == "Idle"
                                                                  ? Color.fromARGB(255, 233, 215, 60)
                                                                  : filtersearchdata![
                                                              index].vehicleStatus == "Inactive"
                                                                  ? Colors.blue
                                                                  : filtersearchdata![
                                                              index].vehicleStatus == "Stop"
                                                                  ? Colors.red
                                                                  : filtersearchdata![
                                                              index].vehicleStatus == "Overspeed"
                                                                  ? Colors.orange
                                                                  : Colors.grey,
                                                              fontSize: 16),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left: 6.0,
                                                            right: 6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                          filtersearchdata![
                                                          index]
                                                              .tDate
                                                              .toString(),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                  Row(

                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),

                                                        child: Text("Alerts "+
                                                            filtersearchdata![index]
                                                                .alertCount
                                                                .toString(),
                                                          style: TextStyle(
                                                              color: Colors.red
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Container(
                                                    margin:
                                                    const EdgeInsets
                                                        .only(
                                                        top: 6),
                                                    padding:
                                                    const EdgeInsets
                                                        .only(
                                                        left: 4.0,
                                                        right: 4,
                                                        top: 4,
                                                        bottom:
                                                        4),
                                                    decoration:
                                                    const BoxDecoration(
                                                      color: MyColors
                                                          .lightblueColorCode,
                                                      borderRadius: BorderRadius
                                                          .all(Radius
                                                          .circular(
                                                          4)),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Expanded(
                                                          child:
                                                          Column(
                                                            children: [
                                                              const Text(
                                                                  "Arrival Time"),
                                                              Text(
                                                                  filtersearchdata![index].vehicleStatusTime!,
                                                                  style:
                                                                  const TextStyle(fontWeight: FontWeight.bold)),
                                                            ],
                                                          ),
                                                        ),
                                                        const Icon(Icons
                                                            .compare_arrows),
                                                        Expanded(
                                                          child:
                                                          Column(
                                                            children: [
                                                              const Text(
                                                                  "Depature Time"),
                                                              Text(
                                                                  filtersearchdata![index+1].vehicleStatusTime!,
                                                                  style:
                                                                  const TextStyle(fontWeight: FontWeight.bold)),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Padding(
                                        padding:
                                        EdgeInsets.only(top: 8.0),
                                        child: Divider(
                                          height: 5,
                                          color:
                                          MyColors.greyColorCode,
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                        const EdgeInsets.only(
                                            top: 10.0, right: 10),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child:
                                              Column(children: [
                                                Container(
                                                  padding:
                                                  const EdgeInsets
                                                      .only(
                                                      bottom: 6),
                                                  child: Text(
                                                      "Distance"),
                                                ),
                                                Text(
                                                    filtersearchdata![index]
                                                        .distanceTravel
                                                        .toString(),
                                                    style: const TextStyle(
                                                        color: MyColors
                                                            .analyticGreenColorCode))
                                              ]),
                                            ),
                                            Expanded(
                                              child:
                                              Column(children: [
                                                Container(
                                                  padding:
                                                  const EdgeInsets
                                                      .only(
                                                      bottom: 6),
                                                  child: const Text(
                                                      "Avg Speed",
                                                      style: TextStyle(
                                                          color: MyColors
                                                              .analyticActiveColorCode)),
                                                ),
                                                Text(
                                                    filtersearchdata![index]
                                                        .avgSpeed
                                                        .toString(),
                                                    style: const TextStyle(
                                                        color: MyColors
                                                            .analyticActiveColorCode))
                                              ]),
                                            ),
                                            Expanded(
                                              child:
                                              Column(children: [
                                                Container(
                                                  padding:
                                                  const EdgeInsets
                                                      .only(
                                                      bottom: 6),
                                                  child: const Text(
                                                      "Max Speed",
                                                      style: TextStyle(
                                                          color: MyColors
                                                              .maxspeedcolorCode)),
                                                ),
                                                Text(
                                                    filtersearchdata![index]
                                                        .maxSpeed
                                                        .toString(),
                                                    style: const TextStyle(
                                                        color: MyColors
                                                            .analyticGreenColorCode))
                                              ]),
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            });
                        /*  return ListView.builder(
                          controller: vendorRecordController,
                          shrinkWrap: true,
                          itemCount: filtersearchdata!.length,
                          itemBuilder: (context, index) {
                            // //print("Filter data is //printed");
                            return
                              Card(
                              shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1,
                                    color: MyColors
                                        .textBoxBorderColorCode),
                                borderRadius:
                                BorderRadius.circular(10.0),
                              ),
                              child: Container(
                                padding: const EdgeInsets.only(
                                    top: 10,
                                    left: 14,
                                    right: 14,
                                    bottom: 10),
                                width: MediaQuery.of(context)
                                    .size
                                    .width,
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.all(
                                      Radius.circular(10)),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                  MainAxisAlignment.start,
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.start,
                                      crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding:
                                          EdgeInsets.all(10),
                                          decoration:
                                          BoxDecoration(
                                            color: MyColors
                                                .whiteColorCode,
                                            border: Border.all(
                                                color: MyColors
                                                    .boxBackgroundColorCode),
                                            borderRadius:
                                            const BorderRadius
                                                .all(
                                                Radius
                                                    .circular(
                                                    10)),
                                          ),
                                          child: filtersearchdata![
                                          index]
                                              .vehicleStatus ==
                                              "Idle"
                                              ? Image.asset(
                                            "assets/idle_truck.png",
                                            height: 45.0,
                                            width: 45.0,
                                          )
                                              : filtersearchdata![index]
                                              .vehicleStatus ==
                                              "Inactive"
                                              ? Image.asset(
                                            "assets/inactive_truck.png",
                                            height:
                                            45.0,
                                            width: 45.0,
                                          )
                                              : filtersearchdata![index]
                                              .vehicleStatus ==
                                              "Stop"
                                              ? Image
                                              .asset(
                                            "assets/stopped_truck.png",
                                            height:
                                            45.0,
                                            width:
                                            45.0,
                                          )
                                              : filtersearchdata![index].vehicleStatus ==
                                              "Overspeed"
                                              ? Image
                                              .asset(
                                            "assets/overspeed_truck.png",
                                            height:
                                            45.0,
                                            width:
                                            45.0,
                                          )
                                              : Image
                                              .asset(
                                            "assets/running_truck.png",
                                            height:
                                            45.0,
                                            width:
                                            45.0,
                                          ),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding:
                                            const EdgeInsets
                                                .only(
                                                left: 10.0),
                                            child: Column(
                                              mainAxisAlignment:
                                              MainAxisAlignment
                                                  .start,
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                Text(
                                                  filtersearchdata![
                                                  index]
                                                      .vehicleregNo
                                                      .toString(),
                                                  style: const TextStyle(
                                                      fontWeight:
                                                      FontWeight
                                                          .bold,
                                                      fontSize:
                                                      20),
                                                ),
                                                Text(
                                                  filtersearchdata![
                                                  index]
                                                      .imei
                                                      .toString(),
                                                  style: const TextStyle(
                                                      fontSize:
                                                      16,
                                                      color: MyColors
                                                          .analyticGreenColorCode),
                                                ),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .circle,
                                                      color: MyColors
                                                          .analyticGreenColorCode,
                                                      size: 7,
                                                    ),
                                                    Padding(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          left:
                                                          4.0,
                                                          top: 6,
                                                          bottom:
                                                          6),
                                                      child: Text(
                                                        filtersearchdata![
                                                        index]
                                                            .vehicleStatus
                                                            .toString(),
                                                        style: TextStyle(
                                                            color: filtersearchdata![index].vehicleStatus == "Running"
                                                                ? Colors.green
                                                                : filtersearchdata![index].vehicleStatus == "Idle"
                                                                ? Colors.orange
                                                                :filtersearchdata![index].vehicleStatus == "Inactive"
                                                                ? Colors.blue : filtersearchdata![index].vehicleStatus == "Stop"
                                                                ? Colors.red
                                                                : Colors.orange,
                                                            fontSize: 16),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          left:
                                                          8.0,
                                                          right:
                                                          8,
                                                          top: 8,
                                                          bottom:
                                                          8),
                                                      decoration:
                                                      const BoxDecoration(
                                                        color: MyColors
                                                            .textBoxColorCode,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(8)),
                                                      ),
                                                      child: Text(filtersearchdata![
                                                      index]
                                                          .tDate
                                                          .toString()),
                                                    ),
                                                    const SizedBox(
                                                      width: 2.0,
                                                    ),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          left:
                                                          8.0,
                                                          right:
                                                          8,
                                                          top: 8,
                                                          bottom:
                                                          8),
                                                      decoration:
                                                      const BoxDecoration(
                                                        color: MyColors
                                                            .textBoxColorCode,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(8)),
                                                      ),
                                                      child: Text(filtersearchdata![
                                                      index]
                                                          .vehicleStatusTime
                                                          .toString()),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );*/
                      },
                    )
                        :applyclicked
                        ? filterdata!.isEmpty
                        ? Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w500),
                        ))

                        : BlocBuilder<MainBloc, MainState>(
                      builder: (context, state) {
                        return ListView.builder(
                            controller: vendorRecordController,
                            shrinkWrap: true,
                            itemCount:  filterdata!.length-1,
                            itemBuilder: (context, index) {
                              //print("filter records"+filterdata!.length.toString());
                              return Card(
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      width: 1,
                                      color: MyColors
                                          .textBoxBorderColorCode),
                                  borderRadius:
                                  BorderRadius.circular(10.0),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.only(
                                      top: 10,
                                      left: 14,
                                      right: 14,
                                      bottom: 10),
                                  width: MediaQuery.of(context)
                                      .size
                                      .width,
                                  decoration: const BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(10)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.start,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.start,
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding:
                                            const EdgeInsets
                                                .all(10),
                                            decoration:
                                            BoxDecoration(
                                              color: MyColors
                                                  .whiteColorCode,
                                              border: Border.all(
                                                  color: MyColors
                                                      .boxBackgroundColorCode),
                                              borderRadius:
                                              const BorderRadius
                                                  .all(
                                                  Radius
                                                      .circular(
                                                      10)),
                                            ),
                                            child: filterdata![index]
                                                .vehicleStatus ==
                                                "Idle"
                                                ? Image.asset(
                                              "assets/idle_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : filterdata![index]
                                                .vehicleStatus ==
                                                "Inactive"
                                                ? Image.asset(
                                              "assets/inactive_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : filterdata![index]
                                                .vehicleStatus ==
                                                "Stop"
                                                ? Image.asset(
                                              "assets/stopped_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : filterdata![index]
                                                .vehicleStatus ==
                                                "Overspeed"
                                                ? Image.asset(
                                              "assets/overspeed_truck.png",
                                              height:
                                              45.0,
                                              width: 45.0,
                                            )
                                                : Image.asset(
                                              "assets/running_truck.png",
                                              height:
                                              45.0,
                                              width: 45.0,
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  left: 10.0),
                                              child: Column(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .start,
                                                crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,
                                                children: [
                                                  Text(
                                                    filterdata![
                                                    index]
                                                        .vehicleregNo
                                                        .toString(),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                        FontWeight
                                                            .bold,
                                                        fontSize:
                                                        20),
                                                  ),
                                                  Row(
                                                    children: [
                                                      // const Icon(
                                                      //   Icons
                                                      //       .circle,
                                                      //   color: Colors.black,
                                                      //   size: 7,
                                                      // ),
                                                      Padding(
                                                          padding: const EdgeInsets
                                                              .only(
                                                              left:
                                                              4.0,
                                                              top:
                                                              6,
                                                              bottom:
                                                              6),
                                                          child:  Text(
                                                            filterdata![index].vehicleStatus.toString(),
                                                            style: TextStyle(
                                                                color: filterdata![index].vehicleStatus.toString() == "Running"
                                                                    ? Color.fromARGB(255, 74, 172, 79)
                                                                    : filterdata![index].vehicleStatus.toString() == "Idle"
                                                                    ? Color.fromARGB(255, 233, 215, 60)
                                                                    : filterdata![index].vehicleStatus.toString() == "Inactive"
                                                                    ? Colors.blue
                                                                    : filterdata![index].vehicleStatus.toString() == "Stop"
                                                                    ? Colors.red
                                                                    : filterdata![index].vehicleStatus.toString() == "Overspeed"
                                                                    ? Colors.orange
                                                                    : Colors.grey,
                                                                fontSize: 16),
                                                          )
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                          filterdata![index]
                                                              .tDate
                                                              .toString(),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(

                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),

                                                        child: Text("Alerts "+
                                                            filterdata![index]
                                                                .alertCount
                                                                .toString(),
                                                          style: TextStyle(
                                                              color: Colors.red
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Container(
                                                    margin:
                                                    const EdgeInsets
                                                        .only(
                                                        top: 6),
                                                    padding:
                                                    const EdgeInsets
                                                        .only(
                                                        left:
                                                        4.0,
                                                        right:
                                                        4,
                                                        top: 4,
                                                        bottom:
                                                        4),
                                                    decoration:
                                                    const BoxDecoration(
                                                      color: MyColors
                                                          .lightblueColorCode,
                                                      borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(
                                                              4)),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Expanded(
                                                          child:
                                                          Column(
                                                            children: [
                                                              const Text(
                                                                  "Arrival Time"),
                                                              Text(
                                                                  filterdata![index].vehicleStatusTime.toString(),
                                                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                                                            ],
                                                          ),
                                                        ),
                                                        const Icon(Icons
                                                            .compare_arrows),
                                                        Expanded(
                                                          child:
                                                          Column(
                                                            children: [
                                                              const Text(
                                                                  "Depature Time"),
                                                              Text(
                                                                  filterdata![index+1].vehicleStatusTime.toString() ,
                                                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.only(
                                            top: 8.0),
                                        child: Divider(
                                          height: 5,
                                          color: MyColors
                                              .greyColorCode,
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                        const EdgeInsets.only(
                                            top: 10.0,
                                            right: 10),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          bottom:
                                                          6),
                                                      child: Text(
                                                          "Distance"),
                                                    ),
                                                    Text(
                                                        filterdata![index]
                                                            .distanceTravel
                                                            .toString(),
                                                        style: const TextStyle(
                                                            color: MyColors
                                                                .analyticGreenColorCode))
                                                  ]),
                                            ),
                                            Expanded(
                                              child: Column(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          bottom:
                                                          6),
                                                      child: const Text(
                                                          "Avg Speed",
                                                          style: TextStyle(
                                                              color:
                                                              MyColors.analyticActiveColorCode)),
                                                    ),
                                                    Text(
                                                        filterdata![index]
                                                            .avgSpeed
                                                            .toString(),
                                                        style: const TextStyle(
                                                            color: MyColors
                                                                .analyticActiveColorCode))
                                                  ]),
                                            ),
                                            Expanded(
                                              child: Column(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          bottom:
                                                          6),
                                                      child: const Text(
                                                          "Max Speed",
                                                          style: TextStyle(
                                                              color:
                                                              MyColors.maxspeedcolorCode)),
                                                    ),
                                                    Text(
                                                        filterdata![index]
                                                            .maxSpeed
                                                            .toString(),
                                                        style: const TextStyle(
                                                            color: MyColors
                                                                .analyticGreenColorCode))
                                                  ]),
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            });
                        /*    return ListView.builder(
                                        controller: vendorRecordController,
                                        shrinkWrap: true,

                                        itemCount: filterdata!.length,

                                        itemBuilder: (context, index) {
                                          // //print("Filter data is //printed");
                                          return

                                            Card(

                                            shape: RoundedRectangleBorder(
                                              side: const BorderSide(
                                                  width: 1,
                                                  color: MyColors
                                                      .textBoxBorderColorCode),
                                              borderRadius:
                                                  BorderRadius.circular(10.0),
                                            ),
                                            child: Container(
                                              padding: const EdgeInsets.only(
                                                  top: 10,
                                                  left: 14,
                                                  right: 14,
                                                  bottom: 10),
                                              width: MediaQuery.of(context)
                                                  .size
                                                  .width,
                                              decoration: const BoxDecoration(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(10)),
                                              ),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Container(
                                                        padding:
                                                            EdgeInsets.all(10),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: MyColors
                                                              .whiteColorCode,
                                                          border: Border.all(
                                                              color: MyColors
                                                                  .boxBackgroundColorCode),
                                                          borderRadius:
                                                              const BorderRadius
                                                                      .all(
                                                                  Radius
                                                                      .circular(
                                                                          10)),
                                                        ),
                                                        child: filterdata![
                                                                        index]
                                                                    .vehicleStatus ==
                                                                "Idle"
                                                            ? Image.asset(
                                                                "assets/idle_truck.png",
                                                                height: 45.0,
                                                                width: 45.0,
                                                              )
                                                            : filterdata![index]
                                                                        .vehicleStatus ==
                                                                    "Inactive"
                                                                ? Image.asset(
                                                                    "assets/inactive_truck.png",
                                                                    height:
                                                                        45.0,
                                                                    width: 45.0,
                                                                  )
                                                                : filterdata![index]
                                                                            .vehicleStatus ==
                                                                        "Stop"
                                                                    ? Image
                                                                        .asset(
                                                                        "assets/stopped_truck.png",
                                                                        height:
                                                                            45.0,
                                                                        width:
                                                                            45.0,
                                                                      )
                                                                    : filterdata![index].vehicleStatus ==
                                                                            "Overspeed"
                                                                        ? Image
                                                                            .asset(
                                                                            "assets/overspeed_truck.png",
                                                                            height:
                                                                                45.0,
                                                                            width:
                                                                                45.0,
                                                                          )
                                                                        : Image
                                                                            .asset(
                                                                            "assets/running_truck.png",
                                                                            height:
                                                                                45.0,
                                                                            width:
                                                                                45.0,
                                                                          ),
                                                      ),
                                                      Expanded(
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 10.0),
                                                          child: Column(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text(
                                                                filterdata![
                                                                        index]
                                                                    .vehicleregNo
                                                                    .toString(),
                                                                style: const TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    fontSize:
                                                                        20),
                                                              ),
                                                              Text(
                                                                filterdata![
                                                                        index]
                                                                    .imei
                                                                    .toString(),
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        16,
                                                                    color: MyColors
                                                                        .analyticGreenColorCode),
                                                              ),
                                                              Row(
                                                                children: [
                                                                  const Icon(
                                                                    Icons
                                                                        .circle,
                                                                    color: MyColors
                                                                        .analyticGreenColorCode,
                                                                    size: 7,
                                                                  ),
                                                                  Padding(
                                                                    padding: const EdgeInsets
                                                                            .only(
                                                                        left:
                                                                            4.0,
                                                                        top: 6,
                                                                        bottom:
                                                                            6),
                                                                    child: Text(
                                                                      filterdata![
                                                                              index]
                                                                          .vehicleStatus
                                                                          .toString(),
                                                                      style: TextStyle(
                                                                          color: filterdata![index].vehicleStatus == "Running"
                                                                              ? Colors.green
                                                                              : filterdata![index].vehicleStatus == "Idle"
                                                                                  ? Colors.orange
                                                                                  :filterdata![index].vehicleStatus == "Inactive"
                                                                                      ? Colors.blue : filterdata![index].vehicleStatus == "Stop"
                                                                                      ? Colors.red
                                                                                      : Colors.orange,
                                                                          fontSize: 16),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Container(
                                                                    padding: const EdgeInsets
                                                                            .only(
                                                                        left:
                                                                            8.0,
                                                                        right:
                                                                            8,
                                                                        top: 8,
                                                                        bottom:
                                                                            8),
                                                                    decoration:
                                                                        const BoxDecoration(
                                                                      color: MyColors
                                                                          .textBoxColorCode,
                                                                      borderRadius:
                                                                          BorderRadius.all(
                                                                              Radius.circular(8)),
                                                                    ),
                                                                    child: Text(filterdata![
                                                                            index]
                                                                        .tDate
                                                                        .toString()),
                                                                  ),
                                                                  const SizedBox(
                                                                    width: 2.0,
                                                                  ),
                                                                  Container(
                                                                    padding: const EdgeInsets
                                                                            .only(
                                                                        left:
                                                                            8.0,
                                                                        right:
                                                                            8,
                                                                        top: 8,
                                                                        bottom:
                                                                            8),
                                                                    decoration:
                                                                        const BoxDecoration(
                                                                      color: MyColors
                                                                          .textBoxColorCode,
                                                                      borderRadius:
                                                                          BorderRadius.all(
                                                                              Radius.circular(8)),
                                                                    ),
                                                                    child: Text(filterdata![
                                                                            index]
                                                                        .vehicleStatusTime
                                                                        .toString()),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      );*/
                      },
                    )
                        : !isSearch
                        ? traveldata!.isEmpty
                        ? Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))

                        : BlocBuilder<MainBloc, MainState>(
                      builder: (context, state) {
                        return ListView.builder(
                            controller: vendorRecordController,
                            shrinkWrap: true,
                            itemCount:  traveldata!.length-1,
                            itemBuilder: (context, index) {
                              return Card(
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      width: 1,
                                      color: MyColors
                                          .textBoxBorderColorCode),
                                  borderRadius:
                                  BorderRadius.circular(10.0),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.only(
                                      top: 10,
                                      left: 14,
                                      right: 14,
                                      bottom: 10),
                                  width: MediaQuery.of(context)
                                      .size
                                      .width,
                                  decoration: const BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(10)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.start,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.start,
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding:
                                            const EdgeInsets
                                                .all(10),
                                            decoration:
                                            BoxDecoration(
                                              color: MyColors
                                                  .whiteColorCode,
                                              border: Border.all(
                                                  color: MyColors
                                                      .boxBackgroundColorCode),
                                              borderRadius:
                                              const BorderRadius
                                                  .all(
                                                  Radius
                                                      .circular(
                                                      10)),
                                            ),
                                            child: traveldata![index]
                                                .vehicleStatus ==
                                                "Idle"
                                                ? Image.asset(
                                              "assets/idle_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : traveldata![index]
                                                .vehicleStatus ==
                                                "Inactive"
                                                ? Image.asset(
                                              "assets/inactive_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : traveldata![index]
                                                .vehicleStatus ==
                                                "Stop"
                                                ? Image.asset(
                                              "assets/stopped_truck.png",
                                              height: 45.0,
                                              width: 45.0,
                                            )
                                                : traveldata![index]
                                                .vehicleStatus ==
                                                "Overspeed"
                                                ? Image.asset(
                                              "assets/overspeed_truck.png",
                                              height:
                                              45.0,
                                              width: 45.0,
                                            )
                                                : Image.asset(
                                              "assets/running_truck.png",
                                              height:
                                              45.0,
                                              width: 45.0,
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets
                                                  .only(
                                                  left: 10.0),
                                              child: Column(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .start,
                                                crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,
                                                children: [
                                                  Text(
                                                    traveldata![
                                                    index]
                                                        .vehicleregNo
                                                        .toString(),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                        FontWeight
                                                            .bold,
                                                        fontSize:
                                                        20),
                                                  ),
                                                  Row(
                                                    children: [
                                                      // const Icon(
                                                      //   Icons
                                                      //       .circle,
                                                      //   color: Colors.black,
                                                      //   size: 7,
                                                      // ),
                                                      Padding(
                                                          padding: const EdgeInsets
                                                              .only(
                                                              left:
                                                              4.0,
                                                              top:
                                                              6,
                                                              bottom:
                                                              6),
                                                          child:  Text(
                                                            traveldata![index].vehicleStatus.toString(),
                                                            style: TextStyle(
                                                                color: traveldata![index].vehicleStatus.toString() == "Running"
                                                                    ? Color.fromARGB(255, 74, 172, 79)
                                                                    : traveldata![index].vehicleStatus.toString() == "Idle"
                                                                    ? Color.fromARGB(255, 233, 215, 60)
                                                                    : traveldata![index].vehicleStatus.toString() == "Inactive"
                                                                    ? Colors.blue
                                                                    : traveldata![index].vehicleStatus.toString() == "Stop"
                                                                    ? Colors.red
                                                                    : traveldata![index].vehicleStatus.toString() == "Overspeed"
                                                                    ? Colors.orange
                                                                    : Colors.grey,
                                                                fontSize: 16),
                                                          )
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),
                                                        decoration:
                                                        const BoxDecoration(
                                                          color: MyColors
                                                              .textBoxColorCode,
                                                          borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Text(
                                                          traveldata![index]
                                                              .tDate
                                                              .toString(),
                                                        ),
                                                      ),
                                                    ],
                                                  ),

                                                  Row(

                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            left:
                                                            6.0,
                                                            right:
                                                            6,
                                                            top: 6,
                                                            bottom:
                                                            6),

                                                        child: Text("Alerts "+
                                                            traveldata![index]
                                                                .alertCount
                                                                .toString(),
                                                          style: TextStyle(
                                                              color: Colors.red
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Container(
                                                    margin:
                                                    const EdgeInsets
                                                        .only(
                                                        top: 6),
                                                    padding:
                                                    const EdgeInsets
                                                        .only(
                                                        left:
                                                        4.0,
                                                        right:
                                                        4,
                                                        top: 4,
                                                        bottom:
                                                        4),
                                                    decoration:
                                                    const BoxDecoration(
                                                      color: MyColors
                                                          .lightblueColorCode,
                                                      borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(
                                                              4)),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Expanded(
                                                          child:
                                                          Column(
                                                            children: [
                                                              const Text(
                                                                  "Arrival Time"),
                                                              Text(
                                                                  traveldata![index].vehicleStatusTime.toString(),
                                                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                                                            ],
                                                          ),
                                                        ),
                                                        const Icon(Icons
                                                            .compare_arrows),
                                                        Expanded(
                                                          child:
                                                          Column(
                                                            children: [
                                                              const Text(
                                                                  "Depature Time"),
                                                              Text(
                                                                  traveldata![index+1].vehicleStatusTime.toString() ,
                                                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const Padding(
                                        padding: EdgeInsets.only(
                                            top: 8.0),
                                        child: Divider(
                                          height: 5,
                                          color: MyColors
                                              .greyColorCode,
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                        const EdgeInsets.only(
                                            top: 10.0,
                                            right: 10),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          bottom:
                                                          6),
                                                      child: Text(
                                                          "Distance"),
                                                    ),
                                                    Text(
                                                        traveldata![index]
                                                            .distanceTravel
                                                            .toString(),
                                                        style: const TextStyle(
                                                            color: MyColors
                                                                .analyticGreenColorCode))
                                                  ]),
                                            ),
                                            Expanded(
                                              child: Column(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          bottom:
                                                          6),
                                                      child: const Text(
                                                          "Avg Speed",
                                                          style: TextStyle(
                                                              color:
                                                              MyColors.analyticActiveColorCode)),
                                                    ),
                                                    Text(
                                                        traveldata![index]
                                                            .avgSpeed
                                                            .toString(),
                                                        style: const TextStyle(
                                                            color: MyColors
                                                                .analyticActiveColorCode))
                                                  ]),
                                            ),
                                            Expanded(
                                              child: Column(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .only(
                                                          bottom:
                                                          6),
                                                      child: const Text(
                                                          "Max Speed",
                                                          style: TextStyle(
                                                              color:
                                                              MyColors.maxspeedcolorCode)),
                                                    ),
                                                    Text(
                                                        traveldata![index]
                                                            .maxSpeed
                                                            .toString(),
                                                        style: const TextStyle(
                                                            color: MyColors
                                                                .analyticGreenColorCode))
                                                  ]),
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            });
                        /*  return ListView.builder(
                                            controller: vendorRecordController,
                                            shrinkWrap: true,
                                            itemCount: traveldata!.length,
                                            itemBuilder: (context, index) {
                                            //  //print("Get data is //printed");

                                              return
                                             *//* InkWell(
                                                  onTap: () {

                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (context) => TravelSummaryDetailScreen(traveldata![index].vehicleregNo!)),
                                                    );
                                                  } ,*//*
                                                Card(
                                                  shape: RoundedRectangleBorder(
                                                    side: const BorderSide(
                                                        width: 1,
                                                        color: MyColors
                                                            .textBoxBorderColorCode),
                                                    borderRadius:
                                                    BorderRadius.circular(
                                                        10.0),
                                                  ),
                                                  child: Container(
                                                    padding:
                                                    const EdgeInsets.only(
                                                        top: 10,
                                                        left: 14,
                                                        right: 14,
                                                        bottom: 10),
                                                    width: MediaQuery.of(context)
                                                        .size
                                                        .width,
                                                    decoration:
                                                    const BoxDecoration(
                                                      borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(
                                                              10)),
                                                    ),
                                                    child: Column(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                      crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                          crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                          children: [
                                                            Container(
                                                              padding:
                                                              EdgeInsets.all(
                                                                  10),
                                                              decoration:
                                                              BoxDecoration(
                                                                color: MyColors
                                                                    .whiteColorCode,
                                                                border: Border.all(
                                                                    color: MyColors
                                                                        .boxBackgroundColorCode),
                                                                borderRadius:
                                                                const BorderRadius
                                                                    .all(
                                                                    Radius.circular(
                                                                        10)),
                                                              ),
                                                              child: traveldata![
                                                              index]
                                                                  .vehicleStatus ==
                                                                  "Idle"
                                                                  ? Image.asset(
                                                                "assets/idle_truck.png",
                                                                height:
                                                                45.0,
                                                                width: 45.0,
                                                              )
                                                                  : traveldata![index]
                                                                  .vehicleStatus ==
                                                                  "Inactive"
                                                                  ? Image
                                                                  .asset(
                                                                "assets/inactive_truck.png",
                                                                height:
                                                                45.0,
                                                                width:
                                                                45.0,
                                                              )
                                                                  : traveldata![index].vehicleStatus ==
                                                                  "Stop"
                                                                  ? Image
                                                                  .asset(
                                                                "assets/stopped_truck.png",
                                                                height:
                                                                45.0,
                                                                width:
                                                                45.0,
                                                              )
                                                                  : traveldata![index].vehicleStatus ==
                                                                  "Overspeed"
                                                                  ? Image.asset(
                                                                "assets/overspeed_truck.png",
                                                                height: 45.0,
                                                                width: 45.0,
                                                              )
                                                                  : Image.asset(
                                                                "assets/running_truck.png",
                                                                height: 45.0,
                                                                width: 45.0,
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Padding(
                                                                padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    left:
                                                                    10.0),
                                                                child: Column(
                                                                  mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                                  crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                                  children: [
                                                                    Text(
                                                                      traveldata![
                                                                      index]
                                                                          .vehicleregNo
                                                                          .toString(),
                                                                      style: const TextStyle(
                                                                          fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                          fontSize:
                                                                          20),
                                                                    ),
                                                                    Text(
                                                                      traveldata![
                                                                      index]
                                                                          .imei
                                                                          .toString(),
                                                                      style: const TextStyle(
                                                                          fontSize:
                                                                          16,
                                                                          color: MyColors
                                                                              .analyticGreenColorCode),
                                                                    ),
                                                                    Row(
                                                                      children: [
                                                                        const Icon(
                                                                          Icons
                                                                              .circle,
                                                                          color: MyColors
                                                                              .analyticGreenColorCode,
                                                                          size: 7,
                                                                        ),
                                                                        Padding(
                                                                          padding: const EdgeInsets.only(
                                                                              left:
                                                                              4.0,
                                                                              top:
                                                                              6,
                                                                              bottom:
                                                                              6),
                                                                          child:
                                                                          Text(
                                                                            traveldata![index]
                                                                                .vehicleStatus
                                                                                .toString(),
                                                                            style: TextStyle(
                                                                                color: traveldata![index].vehicleStatus == "Running"
                                                                                    ? Colors.green
                                                                                    : traveldata![index].vehicleStatus == "Idle"
                                                                                    ? Colors.amber
                                                                                    : traveldata![index].vehicleStatus == "Stop"
                                                                                    ? Colors.red
                                                                                    : traveldata![index].vehicleStatus == "Inactive"
                                                                                    ? Colors.blue
                                                                                    : Colors.amber,
                                                                                fontSize: 16),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      children: [
                                                                        Container(
                                                                          padding: const EdgeInsets.only(
                                                                              left:
                                                                              8.0,
                                                                              right:
                                                                              8,
                                                                              top:
                                                                              8,
                                                                              bottom:
                                                                              8),
                                                                          decoration:
                                                                          const BoxDecoration(
                                                                            color:
                                                                            MyColors.textBoxColorCode,
                                                                            borderRadius:
                                                                            BorderRadius.all(Radius.circular(8)),
                                                                          ),
                                                                          child: Text(traveldata![index]
                                                                              .tDate
                                                                              .toString()),
                                                                        ),
                                                                        const SizedBox(
                                                                          width:
                                                                          2.0,
                                                                        ),
                                                                        Container(
                                                                          padding: const EdgeInsets.only(
                                                                              left:
                                                                              8.0,
                                                                              right:
                                                                              8,
                                                                              top:
                                                                              8,
                                                                              bottom:
                                                                              8),
                                                                          decoration:
                                                                          const BoxDecoration(
                                                                            color:
                                                                            MyColors.textBoxColorCode,
                                                                            borderRadius:
                                                                            BorderRadius.all(Radius.circular(8)),
                                                                          ),
                                                                          child: Text(traveldata![index]
                                                                              .vehicleStatusTime
                                                                              .toString()),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );


                                            },
                                          );*/
                      },
                    )
                        : searchdata!.isEmpty
                        ? Center(
                        child: Text(
                          "",
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500),
                        ))

                        : BlocBuilder<MainBloc, MainState>(
                        builder: (context, state) {
                          return   ListView.builder(
                              controller: vendorRecordController,
                              shrinkWrap: true,
                              itemCount:  searchdata!.length-1,
                              itemBuilder: (context, index) {
                                return Card(
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(
                                        width: 1,
                                        color: MyColors
                                            .textBoxBorderColorCode),
                                    borderRadius:
                                    BorderRadius.circular(10.0),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.only(
                                        top: 10,
                                        left: 14,
                                        right: 14,
                                        bottom: 10),
                                    width: MediaQuery.of(context)
                                        .size
                                        .width,
                                    decoration: const BoxDecoration(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(10)),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                      MainAxisAlignment.start,
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.start,
                                          crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding:
                                              const EdgeInsets
                                                  .all(10),
                                              decoration:
                                              BoxDecoration(
                                                color: MyColors
                                                    .whiteColorCode,
                                                border: Border.all(
                                                    color: MyColors
                                                        .boxBackgroundColorCode),
                                                borderRadius:
                                                const BorderRadius
                                                    .all(
                                                    Radius
                                                        .circular(
                                                        10)),
                                              ),
                                              child: searchdata![index]
                                                  .vehicleStatus ==
                                                  "Idle"
                                                  ? Image.asset(
                                                "assets/idle_truck.png",
                                                height: 45.0,
                                                width: 45.0,
                                              )
                                                  : searchdata![index]
                                                  .vehicleStatus ==
                                                  "Inactive"
                                                  ? Image.asset(
                                                "assets/inactive_truck.png",
                                                height: 45.0,
                                                width: 45.0,
                                              )
                                                  : searchdata![index]
                                                  .vehicleStatus ==
                                                  "Stop"
                                                  ? Image.asset(
                                                "assets/stopped_truck.png",
                                                height: 45.0,
                                                width: 45.0,
                                              )
                                                  : searchdata![index]
                                                  .vehicleStatus ==
                                                  "Overspeed"
                                                  ? Image.asset(
                                                "assets/overspeed_truck.png",
                                                height:
                                                45.0,
                                                width: 45.0,
                                              )
                                                  : Image.asset(
                                                "assets/running_truck.png",
                                                height:
                                                45.0,
                                                width: 45.0,
                                              ),
                                            ),
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                const EdgeInsets
                                                    .only(
                                                    left: 10.0),
                                                child: Column(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .start,
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment
                                                      .start,
                                                  children: [
                                                    Text(
                                                      searchdata![
                                                      index]
                                                          .vehicleregNo
                                                          .toString(),
                                                      style: const TextStyle(
                                                          fontWeight:
                                                          FontWeight
                                                              .bold,
                                                          fontSize:
                                                          20),
                                                    ),
                                                    Row(
                                                      children: [
                                                        // const Icon(
                                                        //   Icons
                                                        //       .circle,
                                                        //   color: Colors.black,
                                                        //   size: 7,
                                                        // ),
                                                        Padding(
                                                            padding: const EdgeInsets
                                                                .only(
                                                                left:
                                                                4.0,
                                                                top:
                                                                6,
                                                                bottom:
                                                                6),
                                                            child:  Text(
                                                              searchdata![index].vehicleStatus.toString(),
                                                              style: TextStyle(
                                                                  color: searchdata![index].vehicleStatus.toString() == "Running"
                                                                      ? Color.fromARGB(255, 74, 172, 79)
                                                                      : searchdata![index].vehicleStatus.toString() == "Idle"
                                                                      ? Color.fromARGB(255, 233, 215, 60)
                                                                      : searchdata![index].vehicleStatus.toString() == "Inactive"
                                                                      ? Colors.blue
                                                                      : searchdata![index].vehicleStatus.toString() == "Stop"
                                                                      ? Colors.red
                                                                      : searchdata![index].vehicleStatus.toString() == "Overspeed"
                                                                      ? Colors.orange
                                                                      : Colors.grey,
                                                                  fontSize: 16),
                                                            )
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      children: [
                                                        Container(
                                                          padding: const EdgeInsets
                                                              .only(
                                                              left:
                                                              6.0,
                                                              right:
                                                              6,
                                                              top: 6,
                                                              bottom:
                                                              6),
                                                          decoration:
                                                          const BoxDecoration(
                                                            color: MyColors
                                                                .textBoxColorCode,
                                                            borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(10)),
                                                          ),
                                                          child: Text(
                                                            searchdata![index]
                                                                .tDate
                                                                .toString(),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Row(

                                                      children: [
                                                        Container(
                                                          padding: const EdgeInsets
                                                              .only(
                                                              left:
                                                              6.0,
                                                              right:
                                                              6,
                                                              top: 6,
                                                              bottom:
                                                              6),

                                                          child: Text("Alerts "+
                                                              searchdata![index]
                                                                  .alertCount
                                                                  .toString(),
                                                            style: TextStyle(
                                                                color: Colors.red
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Container(
                                                      margin:
                                                      const EdgeInsets
                                                          .only(
                                                          top: 6),
                                                      padding:
                                                      const EdgeInsets
                                                          .only(
                                                          left:
                                                          4.0,
                                                          right:
                                                          4,
                                                          top: 4,
                                                          bottom:
                                                          4),
                                                      decoration:
                                                      const BoxDecoration(
                                                        color: MyColors
                                                            .lightblueColorCode,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                4)),
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          Expanded(
                                                            child:
                                                            Column(
                                                              children: [
                                                                const Text(
                                                                    "Arrival Time"),
                                                                Text(
                                                                    searchdata![index].vehicleStatusTime.toString(),
                                                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                                              ],
                                                            ),
                                                          ),
                                                          const Icon(Icons
                                                              .compare_arrows),
                                                          Expanded(
                                                            child:
                                                            Column(
                                                              children: [
                                                                const Text(
                                                                    "Depature Time"),
                                                                Text(
                                                                    searchdata![index+1].vehicleStatusTime.toString() ,
                                                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.only(
                                              top: 8.0),
                                          child: Divider(
                                            height: 5,
                                            color: MyColors
                                                .greyColorCode,
                                          ),
                                        ),
                                        Padding(
                                          padding:
                                          const EdgeInsets.only(
                                              top: 10.0,
                                              right: 10),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            bottom:
                                                            6),
                                                        child: Text(
                                                            "Distance"),
                                                      ),
                                                      Text(
                                                          searchdata![index]
                                                              .distanceTravel
                                                              .toString(),
                                                          style: const TextStyle(
                                                              color: MyColors
                                                                  .analyticGreenColorCode))
                                                    ]),
                                              ),
                                              Expanded(
                                                child: Column(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            bottom:
                                                            6),
                                                        child: const Text(
                                                            "Avg Speed",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.analyticActiveColorCode)),
                                                      ),
                                                      Text(
                                                          searchdata![index]
                                                              .avgSpeed
                                                              .toString(),
                                                          style: const TextStyle(
                                                              color: MyColors
                                                                  .analyticActiveColorCode))
                                                    ]),
                                              ),
                                              Expanded(
                                                child: Column(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets
                                                            .only(
                                                            bottom:
                                                            6),
                                                        child: const Text(
                                                            "Max Speed",
                                                            style: TextStyle(
                                                                color:
                                                                MyColors.maxspeedcolorCode)),
                                                      ),
                                                      Text(
                                                          searchdata![index]
                                                              .maxSpeed
                                                              .toString(),
                                                          style: const TextStyle(
                                                              color: MyColors
                                                                  .analyticGreenColorCode))
                                                    ]),
                                              ),
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                );
                              });
                          /* return ListView.builder(
                                          controller: vendorRecordController,
                                          itemCount: searchdata!.length-1,
                                          shrinkWrap: true,
                                          physics: const ScrollPhysics(),
                                          itemBuilder: (BuildContext context,
                                              int index) {
                                            //print(
                                                "This is search list ------------------>");
                                            var article = searchdata![index];
                                            return Card(
                                              shape: RoundedRectangleBorder(
                                                side: const BorderSide(
                                                    width: 1,
                                                    color: MyColors
                                                        .textBoxBorderColorCode),
                                                borderRadius:
                                                    BorderRadius.circular(10.0),
                                              ),
                                              child: Container(
                                                padding: const EdgeInsets.only(
                                                    top: 10,
                                                    left: 14,
                                                    right: 14,
                                                    bottom: 10),
                                                width: MediaQuery.of(context)
                                                    .size
                                                    .width,
                                                decoration: const BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.all(
                                                          Radius.circular(10)),
                                                ),
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                                        Container(
                                                          padding:
                                                              EdgeInsets.all(
                                                                  10),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: MyColors
                                                                .whiteColorCode,
                                                            border: Border.all(
                                                                color: MyColors
                                                                    .boxBackgroundColorCode),
                                                            borderRadius:
                                                                const BorderRadius
                                                                        .all(
                                                                    Radius
                                                                        .circular(
                                                                            10)),
                                                          ),
                                                          child: article
                                                                      .vehicleStatus ==
                                                                  "Idle"
                                                              ? Image.asset(
                                                                  "assets/idle_truck.png",
                                                                  height: 45.0,
                                                                  width: 45.0,
                                                                )
                                                              : article.vehicleStatus ==
                                                                      "Inactive"
                                                                  ? Image.asset(
                                                                      "assets/inactive_truck.png",
                                                                      height:
                                                                          45.0,
                                                                      width:
                                                                          45.0,
                                                                    )
                                                                  : article.vehicleStatus ==
                                                                          "Stop"
                                                                      ? Image
                                                                          .asset(
                                                                          "assets/stopped_truck.png",
                                                                          height:
                                                                              45.0,
                                                                          width:
                                                                              45.0,
                                                                        )
                                                                      : article.vehicleStatus ==
                                                                              "Overspeed"
                                                                          ? Image
                                                                              .asset(
                                                                              "assets/overspeed_truck.png",
                                                                              height: 45.0,
                                                                              width: 45.0,
                                                                            )
                                                                          : Image
                                                                              .asset(
                                                                              "assets/running_truck.png",
                                                                              height: 45.0,
                                                                              width: 45.0,
                                                                            ),
                                                        ),
                                                        Expanded(
                                                          child: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                        .only(
                                                                    left: 10.0),
                                                            child: Column(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Text(
                                                                  article
                                                                      .vehicleregNo
                                                                      .toString(),
                                                                  style: const TextStyle(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                      fontSize:
                                                                          20),
                                                                ),
                                                                Text(
                                                                  article.imei
                                                                      .toString(),
                                                                  style: const TextStyle(
                                                                      fontSize:
                                                                          16,
                                                                      color: MyColors
                                                                          .analyticGreenColorCode),
                                                                ),
                                                                Row(
                                                                  children: [
                                                                    const Icon(
                                                                      Icons
                                                                          .circle,
                                                                      color: MyColors
                                                                          .analyticGreenColorCode,
                                                                      size: 7,
                                                                    ),
                                                                    Padding(
                                                                      padding: const EdgeInsets
                                                                              .only(
                                                                          left:
                                                                              4.0,
                                                                          top:
                                                                              6,
                                                                          bottom:
                                                                              6),
                                                                      child:
                                                                          Text(
                                                                        article
                                                                            .vehicleStatus
                                                                            .toString(),
                                                                        style: TextStyle(
                                                                            // color: Colors.green,
                                                                            color: article.vehicleStatus == "Running"
                                                                                ? Color.fromARGB(255, 74, 172, 79)
                                                                                : article.vehicleStatus == "Idle"
                                                                                    ? Color.fromARGB(255, 233, 215, 60)
                                                                                    : article.vehicleStatus == "Inactive"
                                                                                        ? Colors.blue
                                                                                        : article.vehicleStatus == "Stop"
                                                                                            ? Colors.red
                                                                                            : article.vehicleStatus == "Overspeed"
                                                                                                ? Colors.orange
                                                                                                : Colors.grey,
                                                                            fontSize: 16),
                                                                      ),
                                                                    )
                                                                  ],
                                                                ),
                                                                Row(
                                                                  children: [
                                                                    Container(
                                                                      padding: const EdgeInsets
                                                                              .only(
                                                                          left:
                                                                              8.0,
                                                                          right:
                                                                              8,
                                                                          top:
                                                                              8,
                                                                          bottom:
                                                                              8),
                                                                      decoration:
                                                                          const BoxDecoration(
                                                                        color: MyColors
                                                                            .textBoxColorCode,
                                                                        borderRadius:
                                                                            BorderRadius.all(Radius.circular(8)),
                                                                      ),
                                                                      child: Text(article
                                                                          .tDate
                                                                          .toString()),
                                                                    ),
                                                                    const SizedBox(
                                                                      width:
                                                                          2.0,
                                                                    ),
                                                                    Container(
                                                                      padding: const EdgeInsets
                                                                              .only(
                                                                          left:
                                                                              8.0,
                                                                          right:
                                                                              8,
                                                                          top:
                                                                              8,
                                                                          bottom:
                                                                              8),
                                                                      decoration:
                                                                          const BoxDecoration(
                                                                        color: MyColors
                                                                            .textBoxColorCode,
                                                                        borderRadius:
                                                                            BorderRadius.all(Radius.circular(8)),
                                                                      ),
                                                                      child: Text(article
                                                                          .vehicleStatusTime
                                                                          .toString()),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );*/
                        })
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // onSearchTextChanged(value) async {
  //   if (searhcontroller.text.isEmpty) {
  //     setState(() {
  //       isSelected = false;
  //     });
  //   } else {
  //     setState(() {
  //       isSelected = true;
  //     });
  //     _mainBloc.add(TravelSummarySearchEvent(
  //         token: token,
  //         vendorid: vendorid,
  //         branchid: branchid,
  //         arainonarai: arainonari,
  //         searchtext: searhcontroller.text,
  //         fromdata: fromDateController ?? fromdate,
  //         fromtime: fromTimeController ?? fromtime,
  //         todate: toDateController ?? todate,
  //         totime: toTimeController ?? searchtotime,
  //         pagesize: pagesize,
  //         pagenumber: pagenumber));
  //   }
  //   // traveldata!.forEach((userDetail) {
  //   //   if (userDetail.vehicleregNo!.contains(text)) searchdata!.add(userDetail);
  //   // });
  // }

  onSearchTextChanged(String? text) async {
    if (text!.isEmpty || text.length < 0) {
      setState(() {
        isSearch = false;
      });
      return;
    } else {
      setState(() {
        isSearch = true;
        searchdata!.clear();
        filtersearchdata!.clear();
        filtersearchpagenumber=1;
        searchpagenumber=1;
      });
      if(applyclicked&&isSearch){
        _mainBloc.add(TravelSummaryFiltersearchEvent(
          token: token,
          vendorid: vendorid,
          branchid: branchid,
          arainonarai: arainonari,
          fromdata: fromDateController,
          fromtime: fromTimeController,
          todate: toDateController,
          totime: toTimeController,
          vehiclelist: vehiclelist,
          searchtext: searhcontroller.text,
          pagenumber: 1,
          pagesize: 200,
        ));
      }else
      if(isSearch){
        _mainBloc.add(TravelSummarySearchEvent(
          token: token,
          vendorid: vendorid,
          branchid: branchid,
          arainonarai: arainonari,
          searchtext: searhcontroller.text,
          fromdata: fromDateController ?? actualDate,
          fromtime: fromTimeController ?? fromtime,
          todate: toDateController ?? actualDate,
          totime: toTimeController ?? totime,
          pagenumber: 1,
          pagesize: 200,
        ));
      }else{
        //print("...");
      }

    }
    // traveldata!.forEach((userDetail) {
    //   if (userDetail.vehicleregNo!.contains(text)) searchdata!.add(userDetail);
    // });
  }

  changeDatepopUp(BuildContext context) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0)), //this right here
            child: Container(
              height: 310,
              width: MediaQuery.of(context).size.width - 20,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: const EdgeInsets.only(top: 2.0, bottom: 10),
                      child: Text(
                        "From Date/Time",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    Row(
                      // ignore: prefer_const_literals_to_create_immutables
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            // onChanged: (value) {
                            //   fromDateController = value;
                            // },
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1950),
                                  lastDate: DateTime(2100));

                              if (pickedDate != null) {
                                //print(pickedDate);
                                String formattedDate =
                                DateFormat('dd-MMM-yyyy', 'en_US')
                                    .format(pickedDate);
                                formattedDate = formattedDate.replaceRange(
                                    3,
                                    6,
                                    formattedDate
                                        .substring(3, 6)
                                        .toLowerCase());
                                //print("FormatDate is Set-----------");
                                //print(formattedDate);
                                fromDateController = formattedDate;
                                setState(() {
                                  fromdateInput.text = fromDateController;
                                });
                              } else {}
                            },
                            controller: fromdateInput,
                            enabled: true,
                            readOnly: true,
                            decoration: const InputDecoration(
                              filled: true,
                              fillColor: MyColors.whiteColorCode,
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1, color: MyColors.buttonColorCode),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide:
                                BorderSide(width: 1, color: Colors.orange),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1, color: MyColors.textColorCode),
                              ),
                              border: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                    width: 1,
                                  )),
                              errorBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors.textBoxBorderColorCode)),
                              focusedErrorBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 2,
                                      color: MyColors.buttonColorCode)),
                              hintText: "DD/MM/YY",
                              suffixIcon: Icon(
                                Icons.calendar_today_outlined,
                                size: 24,
                                color: MyColors.dateIconColorCode,
                              ),
                              hintStyle: TextStyle(
                                  fontSize: 18,
                                  color: MyColors.searchTextColorCode),
                              errorText: "",
                            ),
                            // controller: _passwordController,
                            // onChanged: _authenticationFormBloc.onPasswordChanged,
                            obscureText: false,
                          ),
                        ),
                        // ignore: prefer_const_constructors
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 4.0),
                            child: TextField(
                              // onChanged: (value) {
                              //   fromTimeController = value;
                              // },
                              onTap: () async {
                                final DateFormat formatter = DateFormat(
                                    'H:mm',
                                    Localizations.localeOf(context)
                                        .toLanguageTag());
                                final TimeOfDay? picked = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now());
                                builder:
                                    (BuildContext context, Widget? child) {
                                  return MediaQuery(
                                      data: MediaQuery.of(context).copyWith(
                                          alwaysUse24HourFormat: true),
                                      child: child!);
                                };
                                if (picked != null) {
                                  final String fromTime = formatter.format(
                                      DateTime(
                                          0, 1, 1, picked.hour, picked.minute));
                                  fromTimeController = fromTime;
                                  setState(() {
                                    fromTimeInput.text = fromTimeController;
                                  });
                                }
                              },
                              readOnly: true,
                              enabled: true, // to trigger disabledBorder
                              decoration: const InputDecoration(
                                filled: true,
                                fillColor: MyColors.whiteColorCode,
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors.buttonColorCode),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1, color: Colors.orange),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1, color: MyColors.textColorCode),
                                ),
                                border: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
                                    borderSide: BorderSide(
                                      width: 1,
                                    )),
                                errorBorder: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
                                    borderSide: BorderSide(
                                        width: 1,
                                        color:
                                        MyColors.textBoxBorderColorCode)),
                                focusedErrorBorder: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
                                    borderSide: BorderSide(
                                        width: 2,
                                        color: MyColors.buttonColorCode)),
                                hintText: "hh:mm:AM",
                                suffixIcon: Icon(
                                  Icons.watch_later_outlined,
                                  size: 24,
                                  color: MyColors.dateIconColorCode,
                                ),
                                hintStyle: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.searchTextColorCode),
                                errorText: "",
                              ),
                              controller: fromTimeInput,
                              // controller: _passwordController,
                              // onChanged: _authenticationFormBloc.onPasswordChanged,
                              obscureText: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 2.0, bottom: 10),
                      child: Text(
                        "To Date/Time",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            // onChanged: (value) {
                            //   toDateController = value;
                            // },
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1950),
                                  lastDate: DateTime(2100));

                              if (pickedDate != null) {
                                //print(pickedDate);
                                String toDate =
                                DateFormat('dd-MMM-yyyy', 'en_US')
                                    .format(pickedDate);
                                toDate = toDate.replaceRange(
                                    3, 6, toDate.substring(3, 6).toLowerCase());
                                //print("toDate is Set-----------");
                                toDateController = toDate;
                                setState(() {
                                  todateInput.text = toDateController;
                                });
                              } else {}
                            },
                            enabled: true,
                            readOnly: true,
                            controller:
                            todateInput, // to trigger disabledBorder
                            decoration: const InputDecoration(
                              filled: true,
                              fillColor: MyColors.whiteColorCode,
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1, color: MyColors.buttonColorCode),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide:
                                BorderSide(width: 1, color: Colors.orange),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(4)),
                                borderSide: BorderSide(
                                    width: 1, color: MyColors.textColorCode),
                              ),
                              border: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                    width: 1,
                                  )),
                              errorBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors.textBoxBorderColorCode)),
                              focusedErrorBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 2,
                                      color: MyColors.buttonColorCode)),
                              hintText: "DD/MM/YY",
                              suffixIcon: Icon(
                                Icons.calendar_today_outlined,
                                size: 24,
                                color: MyColors.dateIconColorCode,
                              ),
                              hintStyle: TextStyle(
                                  fontSize: 18,
                                  color: MyColors.searchTextColorCode),
                              errorText: "",
                            ),
                            // controller: _passwordController,
                            // onChanged: _authenticationFormBloc.onPasswordChanged,
                            obscureText: false,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 4.0),
                            child: TextField(
                              onTap: () async {
                                final DateFormat formatter = DateFormat(
                                    'H:mm',
                                    Localizations.localeOf(context)
                                        .toLanguageTag());
                                final TimeOfDay? picked = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay.now());
                                builder:
                                    (BuildContext context, Widget? child) {
                                  return MediaQuery(
                                      data: MediaQuery.of(context).copyWith(
                                          alwaysUse24HourFormat: true),
                                      child: child!);
                                };
                                if (picked != null) {
                                  final String toTime = formatter.format(
                                      DateTime(
                                          0, 1, 1, picked.hour, picked.minute));
                                  toTimeController = toTime;
                                  setState(() {
                                    toTimrInput.text = toTimeController;
                                  });
                                }
                              },
                              readOnly: true,
                              enabled: true, // to trigger disabledBorder
                              decoration: const InputDecoration(
                                filled: true,
                                fillColor: MyColors.whiteColorCode,
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1,
                                      color: MyColors.buttonColorCode),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1, color: Colors.orange),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.all(Radius.circular(4)),
                                  borderSide: BorderSide(
                                      width: 1, color: MyColors.textColorCode),
                                ),
                                border: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
                                    borderSide: BorderSide(
                                      width: 1,
                                    )),
                                errorBorder: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
                                    borderSide: BorderSide(
                                        width: 1,
                                        color:
                                        MyColors.textBoxBorderColorCode)),
                                focusedErrorBorder: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.all(Radius.circular(4)),
                                    borderSide: BorderSide(
                                        width: 2,
                                        color: MyColors.buttonColorCode)),
                                hintText: "hh:mm:AM",
                                suffixIcon: Icon(
                                  Icons.watch_later_outlined,
                                  size: 24,
                                  color: MyColors.dateIconColorCode,
                                ),
                                hintStyle: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.searchTextColorCode),
                                errorText: "",
                              ),
                              controller: toTimrInput,
                              obscureText: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: GestureDetector(
                            onTap: () {
                              toTimrInput.text = "";
                              todateInput.text = "";
                              fromTimeInput.text = "";
                              fromdateInput.text = "";
                              setState(() {});
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.phonelink_erase_rounded,
                                  color: MyColors.text4ColorCode,
                                ),
                                Text("Clear",
                                    style: TextStyle(
                                        color: MyColors.text4ColorCode,
                                        decoration: TextDecoration.underline,
                                        fontSize: 20)),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: Icon(
                                  Icons.close,
                                  color: MyColors.text4ColorCode,
                                ),
                              ),
                              Text("Close",
                                  style: TextStyle(
                                      color: MyColors.text4ColorCode,
                                      decoration: TextDecoration.underline,
                                      fontSize: 20)),
                            ],
                          ),
                        ),
                        // IconButton(
                        //     onPressed: (){
                        //
                        //     },
                        //     icon: Icon(Icons.)),
                        Expanded(
                          flex: 2,
                          child: MaterialButton(
                            onPressed: () {
                              filterdata!.clear();
                              if (toDateController != null &&
                                  fromDateController != null &&
                                  toTimeController != null &&
                                  fromTimeController != null &&
                                  fromdateInput.text.isNotEmpty &&
                                  todateInput.text.isNotEmpty) {
                                _mainBloc.add(TravelSummaryFilterEvent(
                                  token: token,
                                  vendorid: vendorid,
                                  branchid: branchid,
                                  arainonarai: arainonari,
                                  fromdata: fromDateController,
                                  fromtime: fromTimeController,
                                  todate: toDateController,
                                  totime: toTimeController,
                                  vehiclelist: vehiclelist,
                                  pagenumber: 1,
                                  pagesize: 200,
                                ));
                                setState(() {
                                  isvalue = true;
                                  isData = true;
                                  applyclicked = true;
                                });
                                Navigator.of(context).pop();
                              } else {
                                Fluttertoast.showToast(
                                  msg: "Enter required fields..!",
                                  toastLength: Toast.LENGTH_SHORT,
                                  timeInSecForIosWeb: 1,
                                );
                              }
                            },
                            shape: const RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                            child: const Padding(
                              padding: EdgeInsets.only(
                                  left: 8.0, right: 8, top: 8, bottom: 8),
                              child: Text(
                                "Apply",
                                style: TextStyle(
                                    fontSize: 18,
                                    color: MyColors.whiteColorCode),
                              ),
                            ),
                            color: MyColors.buttonColorCode,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }
}
