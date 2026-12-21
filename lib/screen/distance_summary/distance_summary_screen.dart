import 'package:flutter/material.dart';
import 'package:flutter_vts/screen/distance_summary/distance_summary_Details_Screen.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../bloc/main_bloc.dart';
import '../../bloc/main_event.dart';
import '../../bloc/main_state.dart';
import '../../model/distanceSummary/distance_summary_filter.dart';
import '../../model/distanceSummary/distance_summary_search.dart';
import '../../model/distanceSummary/distancesummary_entity.dart';
import 'package:loading_overlay/loading_overlay.dart';
import '../../model/searchString.dart';
import '../../util/search_bar_field.dart';
import 'package:jiffy/jiffy.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DistanceSummaryScreen extends StatefulWidget {
  @override
  _DistanceSummaryScreenState createState() => _DistanceSummaryScreenState();
}

class _DistanceSummaryScreenState extends State<DistanceSummaryScreen> {
  ScrollController notificationController = new ScrollController();
  TextEditingController searchController = new TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  List<String> items = ["aaa", "bb", "cc", "dd", "ee"];

  bool isSelected = false;

  String radiolist = "radio";
  late int value = 0;
  String dropdownValue = 'today';

  final controller = ScrollController();
  late String token = "";
  late MainBloc _mainBloc;
 // late SharedPreferences sharedPreferences;
  bool isvalue = false;
  late bool _isLoading = false;
  late String date = '', todate = '', fromTime = '00:01', toTime = '23:59';

  var fromDateController,
      toDateController,
      fromTimeController,
      toTimeController;
  int vendorid = 1;
 int branchid = 1;
  int pagenumber = 1;
  int pagenumberforFilter = 1;
  int pagenumberforSearch = 1;
  int pagenumberforfilterSearch = 1;

  DateTime currentdate = DateTime.now();

  int pagesize = 200;
 // String fromdate = "08-jan-2023";
  String arainonari = "arai";
  //String todate = "08-jan-2023";
//  String fromtime = "06:30";
 // String vehiclelist = '86,76';
  String summaryrange = "months";
  String totime = "23:59";
  String IMEINO = "ALL";
  late bool isSearch = false;
  SearchStringClass searchClass = SearchStringClass(searchStr: '');
  List<DistanceSummary>? dist = [];
  List<DistanceFilter>? distancefilter = [];
  List<DistanceSummarySearch>? distancesearchList=[];
  List<DistanceSummarySearch>? distanceFiltersearchList=[];
  final storage = FlutterSecureStorage();

  int foo=0;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getdata();
    setState(() {
      isvalue = false;
    });
    setState(() {
      // todate = Jiffy(currentdate).format('d-MMMM-yyyy');
      // date = Jiffy(currentdate).format('d-MMMM-yyyy');
      todate = Jiffy.parseFromDateTime(currentdate)
          .format(pattern: 'd-MMMM-yyyy');

      date = Jiffy.parseFromDateTime(currentdate)
          .format(pattern: 'd-MMMM-yyyy');
      /*fromTime = currentdate.hour.toString() +
          ":" +
          currentdate.minute.toString() +
          ":" +
          currentdate.second.toString();
      toTime = currentdate.hour.toString() +
          ":" +
          currentdate.minute.toString() +
          ":" +
          currentdate.second.toString();*/
    });
    controller.addListener(() {
      if (controller.position.maxScrollExtent == controller.offset) {
        setState(() {


          if(foo==1){
           // print("Scroll ${pagenumber}");

            _mainBloc.add(DistanceSummaryEvent(
                token: token,
                arainonarai: arainonari,
                branchid: branchid,
                fromdata:  date,
                fromtime:  fromTime,
                pagenumber: pagenumber,
                pagesize: pagesize,
                todate: todate,
                totime:  toTime,
                vendorid: vendorid,
                IMEINO: IMEINO));
          }
          else if(foo==2){
          //  print("Scroll ${pagenumberforFilter}");

            _mainBloc.add(DistanceSummaryFilterEvent(
                token: token,
                vendorid: vendorid,
                branchid: branchid,
                arainonarai: arainonari,
                summaryrange: dropdownValue,
                vehiclelist: "ALL",
                pagesize: pagesize,
                pagenumber: pagenumberforFilter));
          }



          else{
            _mainBloc.add(DistanceSummarySearchEvent(
              token: token,
              vendorid: vendorid,
              branchid: branchid,
              arainonarai: arainonari,
              fromdate:
              fromDateController ??  date ,
              fromtime: fromTimeController ?? fromTime,
              todate: toDateController ?? todate,
              totime: toTimeController ?? totime,
              searchtext: searchClass.searchStr,
              pagenumber: pagenumberforSearch,
              pagesize: pagesize,
            ));
          }
         // getallbranch();
        });
      }
    });
    _mainBloc = BlocProvider.of(context);
  }

  getdata() async {
  /*  sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
    }
    if (sharedPreferences.getInt("VendorId") != null) {
      vendorid = sharedPreferences.getInt("VendorId")!;
    }
    if (sharedPreferences.getInt("BranchId") != null) {
      branchid = sharedPreferences.getInt("BranchId")!;
    }
*/

    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
   // print("token--**********---- ${token}");


    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);




    if (token != "" || vendorid != 0 || branchid != 0) {
    //  print(token);
      getallbranch();
      setState(() {});
    } else {
    //  print("null");
    }
  }
  getallbranch() {
    _mainBloc.add(DistanceSummaryEvent(
        token: token,
        arainonarai: arainonari,
        branchid: branchid,
        fromdata:  date,
        fromtime:  fromTime,
        pagenumber: pagenumber,
        pagesize: pagesize,
        todate: todate,
        totime:  toTime,
        vendorid: vendorid,
        IMEINO: IMEINO));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuDrawer(),
      appBar: CustomAppBar()
          .getCustomAppBar("DISTANCE SUMMARY", _scaffoldKey, 8, context),
      body: _vehicleStatus(),
    );
  }

  _vehicleStatus() {
    return  LoadingOverlay(
      isLoading: _isLoading,
     // opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: Color(0xFFCE4A6F),
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context, state) {
           if (state is DistanceSummarySearchLoadingState) {
                setState(() {
                  _isLoading = true;
                });
              } 
              else if (state is DistanceSummarySearchLoadedState) {
         
                setState(() {
                  _isLoading = false;
                  //distancesearchList!.clear();
                });
                if (state.distancesummarysearch.data != null && state.distancesummarysearch.succeeded==true) {
                  distancesearchList!.addAll(state.distancesummarysearch.data!);
                  foo=3;
                  pagenumberforSearch++;
                }else{
                  Fluttertoast.showToast(
                    toastLength: Toast.LENGTH_SHORT,
                    timeInSecForIosWeb: 1,
                    msg:state.distancesummarysearch.message.toString(),
                  );
                }
              } 
              else if (state is DistanceSummarySearchErrorState) {
                setState(() {
                  _isLoading = false;
                });
                Fluttertoast.showToast(
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                  msg: "Something went wrong",
                );
              }
          //! Distance summary Filter Fetching-----------------------
    
          if (state is DistanceSummaryFilterLoadingState) {
            const Center(child: CircularProgressIndicator());
            setState(() {
              _isLoading = true;
            });
          } else if (state is DistanceSummaryFilterLoadedState) {
            setState(() {
              if (state.DistanceSummaryFilterResponse.dist != null && state.DistanceSummaryFilterResponse.succeeded==true)
              {
               // print("Distance Summary filter data is printed!!");
                distancefilter!.addAll(state.DistanceSummaryFilterResponse.dist!);
                setState(() {
                  _isLoading = false;
                });

                pagenumberforFilter++;
                foo=2;
              } else {
             //   print("Something is going wrong in Distance Filter");
                Fluttertoast.showToast(
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                  msg:state.DistanceSummaryFilterResponse.message.toString(),
                );
              }
            });
          } else if (state is DistanceSummaryErrorState) {
          //  print("Something went Wrong in Distance Filter");
          }
          //! Distance summary All data is Fetching-------------------
          if (state is DistanceSummaryLoadingState) {
            const Center(child: CircularProgressIndicator());
            setState(() {
              _isLoading = true;
            });

          } else if (state is DistanceSummaryLoadedState) {
            setState(() {
              if (state.DistanceSummaryResponse.dist != null && state.DistanceSummaryResponse.succeeded==true) {
             //   print("loaded");
                dist!.addAll(state.DistanceSummaryResponse.dist!);
             //   print("loaded"+dist!.length.toString());
                setState(() {
                  _isLoading = false;
                  pagenumber++;
                   foo=1;
                });

              } else {
                Fluttertoast.showToast(
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                  msg:state.DistanceSummaryResponse.message.toString(),
                );
              //  print("Something is going wrong");
              }
            });
          } else if (state is DistanceSummaryErrorState) {
           // print("Something went Wrong");
          }
           if (state is DistanceSummaryFilterSearchLoadingState) {
             setState(() {
               _isLoading = true;
             });
           }
           else if (state is DistanceSummaryFilterSearchLoadedState) {

             setState(() {
               _isLoading = false;
               //distancesearchList!.clear();
             });
             if (state.DistanceSummaryFilterResponse.data != null && state.DistanceSummaryFilterResponse.succeeded==true) {
               distanceFiltersearchList!.addAll(state.DistanceSummaryFilterResponse.data!);
               foo=4;
               pagenumberforSearch++;
             }else{
               Fluttertoast.showToast(
                 toastLength: Toast.LENGTH_SHORT,
                 timeInSecForIosWeb: 1,
                 msg:state.DistanceSummaryFilterResponse.message.toString(),
               );
             }
           }
           else if (state is DistanceSummaryFilterSearchErrorState) {
             setState(() {
               _isLoading = false;
             });
             Fluttertoast.showToast(
               toastLength: Toast.LENGTH_SHORT,
               timeInSecForIosWeb: 1,
               msg: "Something went wrong",
             );
           }
        },
        child: SingleChildScrollView(
          controller: controller,
          child: Column(
            children: [
              Container(
                padding:
                    EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 10),
                decoration:
                    BoxDecoration(color: MyColors.lightgreyColorCode, boxShadow: [
                  BoxShadow(blurRadius: 2, color: MyColors.shadowGreyColorCode)
                ]),
                // width: MediaQuery.of(context).size.width,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Set Summary Range",
                      style: TextStyle(fontSize: 18),
                    ),
                    Container(
                      color: MyColors.greyColorCode,
                      width: 120,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: DropdownButton<String>(
                          isExpanded: true,
                          isDense: true,
                          value: dropdownValue,
                          icon: const Icon(
                            Icons.arrow_drop_down,
                            color: MyColors.text4ColorCode,
                          ),
                          elevation: 16,
                          style: const TextStyle(color: MyColors.text4ColorCode),
                          underline: Container(
                            height: 0,
                            color: MyColors.text4ColorCode,
                            // color: MyColors.blueColorCode,
                          ),
                          onChanged: (String? newValue) {
                            setState(() {
                              dropdownValue = newValue!;
                              isvalue = true;
                          //    print("dropdownValue"+dropdownValue);
                              searchClass.searchStr="";
                              searchController.text="";
                            });
                            _mainBloc.add(DistanceSummaryFilterEvent(
                                token: token,
                                vendorid: vendorid,
                                branchid: branchid,
                                arainonarai: arainonari,
                                summaryrange: dropdownValue,
                                vehiclelist: "ALL",
                                pagesize: pagesize,
                                pagenumber: pagenumberforFilter));
                          },
                          items: <String>['today', 'week', 'months']
                              .map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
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
                                controller: searchController,
                                onChanged: onSearchTextChanged),
                                isvalue&&isSearch
                                ?distanceFiltersearchList!.isEmpty?
                                Center(child: Text(""),) :
                                BlocBuilder<MainBloc, MainState>(
                                  builder: (context, state) {

                                    return ListView.builder(
                                        controller: notificationController,
                                        shrinkWrap: true,
                                        itemCount:
                                        distanceFiltersearchList!.length,
                                        itemBuilder: (context, index) {

                                         return GestureDetector(
                                           onTap: (){
                                             Navigator.push(
                                                 context,
                                                 MaterialPageRoute(
                                                     builder: (_) => BlocProvider(
                                                         create: (context) {
                                                           return MainBloc(webService: WebService());
                                                         },
                                                         child: DistanceSummaryDetailsScreen(
                                                             vehicleName :  distanceFiltersearchList![index]
                                                                 .vehicleregNo
                                                                 .toString(),
                                                           fromdate: distanceFiltersearchList![index]
                                                               .tDate
                                                               .toString(),
                                                           fromTime: distanceFiltersearchList![index]
                                                               .previousTime
                                                               .toString(),
                                                           todate: distanceFiltersearchList![index]
                                                               .tDate
                                                               .toString(),
                                                           toTime:distanceFiltersearchList![index]
                                                               .nextTime
                                                               .toString(),
                                                           imei:distanceFiltersearchList![index]
                                                               .imei
                                                               .toString(),
                                                         )

                                                     )));
                                           },
                                           child: Card(
                                             shape: RoundedRectangleBorder(
                                               side: BorderSide(
                                                   width: 1,
                                                   color: MyColors.textBoxBorderColorCode),
                                               borderRadius: BorderRadius.circular(10.0),
                                             ),
                                             child: Container(
                                               padding: EdgeInsets.only(
                                                   top: 10, left: 14, right: 14, bottom: 10),
                                               width: MediaQuery.of(context).size.width,
                                               decoration: BoxDecoration(
                                                 borderRadius:
                                                 BorderRadius.all(Radius.circular(10)),
                                               ),
                                               child: Column(
                                                 mainAxisAlignment: MainAxisAlignment.start,
                                                 crossAxisAlignment: CrossAxisAlignment.start,
                                                 children: [
                                                   Row(
                                                     mainAxisAlignment:
                                                     MainAxisAlignment.start,
                                                     crossAxisAlignment:
                                                     CrossAxisAlignment.start,
                                                     // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                     children: [
                                                       Container(
                                                         padding: EdgeInsets.all(10),
                                                         decoration: BoxDecoration(
                                                           color: MyColors.whiteColorCode,
                                                           border: Border.all(
                                                               color: MyColors
                                                                   .boxBackgroundColorCode),
                                                           borderRadius: BorderRadius.all(
                                                               Radius.circular(10)),
                                                         ),
                                                         child: Image.asset(
                                                           "assets/driving_pin.png",
                                                           width: 40,
                                                           height: 40,
                                                         ),
                                                       ),
                                                       Expanded(
                                                         child: Padding(
                                                           padding: const EdgeInsets.only(
                                                               left: 10.0),
                                                           child: Column(
                                                             mainAxisAlignment:
                                                             MainAxisAlignment.start,
                                                             crossAxisAlignment:
                                                             CrossAxisAlignment.start,
                                                             children: [
                                                               Text(
                                                                 distanceFiltersearchList![index]
                                                                     .vehicleregNo
                                                                     .toString(),
                                                                 style: const TextStyle(
                                                                     fontWeight:
                                                                     FontWeight.bold,
                                                                     fontSize: 20),
                                                               ),
                                                               Text(
                                                                 distanceFiltersearchList![index]
                                                                     .driverName
                                                                     .toString(),
                                                                 style: const TextStyle(
                                                                     fontSize: 16,
                                                                     color: MyColors
                                                                         .analyticGreenColorCode),
                                                               ),
                                                               Row(
                                                                 children: [
                                                                   Icon(
                                                                     Icons.circle,
                                                                     color: MyColors
                                                                         .analyticGreenColorCode,
                                                                     size: 7,
                                                                   ),
                                                                   Padding(
                                                                     padding:
                                                                     const EdgeInsets.only(
                                                                         left: 4.0,
                                                                         top: 6,
                                                                         bottom: 6),
                                                                     child: Text(
                                                                       distanceFiltersearchList![index]
                                                                           .vehicleStatus
                                                                           .toString(),
                                                                       style: TextStyle(
                                                                           color: MyColors
                                                                               .analyticGreenColorCode,
                                                                           fontSize: 16),
                                                                     ),
                                                                   ),
                                                                 ],
                                                               ),
                                                               Row(
                                                                 children: [
                                                                   Container(
                                                                       padding:
                                                                       const EdgeInsets
                                                                           .only(
                                                                           left: 8.0,
                                                                           right: 8,
                                                                           top: 8,
                                                                           bottom: 8),
                                                                       decoration:
                                                                       const BoxDecoration(
                                                                         color: MyColors
                                                                             .textBoxColorCode,
                                                                         borderRadius:
                                                                         BorderRadius.all(
                                                                             Radius
                                                                                 .circular(
                                                                                 8)),
                                                                       ),
                                                                       child: Text(distanceFiltersearchList![index]
                                                                           .tDate
                                                                           .toString())),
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
                                           ),
                                         ) ;

                                         /* return Card(
                                            shape: RoundedRectangleBorder(
                                              side: BorderSide(
                                                  width: 1,
                                                  color: MyColors.textBoxBorderColorCode),
                                              borderRadius: BorderRadius.circular(10.0),
                                            ),
                                            child: Container(
                                              padding: EdgeInsets.only(
                                                  top: 10, left: 14, right: 14, bottom: 10),
                                              width: MediaQuery.of(context).size.width,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                BorderRadius.all(Radius.circular(10)),
                                              ),
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Container(
                                                        padding: EdgeInsets.all(10),
                                                        decoration: BoxDecoration(
                                                          color: MyColors.whiteColorCode,
                                                          border: Border.all(
                                                              color: MyColors
                                                                  .boxBackgroundColorCode),
                                                          borderRadius: BorderRadius.all(
                                                              Radius.circular(10)),
                                                        ),
                                                        child: Image.asset(
                                                          "assets/driving_pin.png",
                                                          width: 40,
                                                          height: 40,
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Padding(
                                                          padding: const EdgeInsets.only(
                                                              left: 10.0),
                                                          child: Column(
                                                            mainAxisAlignment:
                                                            MainAxisAlignment.start,
                                                            crossAxisAlignment:
                                                            CrossAxisAlignment.start,
                                                            children: [
                                                              Text(
                                                                distanceFiltersearchList![index]
                                                                    .vehicleregNo
                                                                    .toString(),
                                                                style: const TextStyle(
                                                                    fontWeight:
                                                                    FontWeight.bold,
                                                                    fontSize: 20),
                                                              ),
                                                              Text(
                                                                distanceFiltersearchList![index]
                                                                    .driverName
                                                                    .toString(),
                                                                style: const TextStyle(
                                                                    fontSize: 16,
                                                                    color: MyColors
                                                                        .analyticGreenColorCode),
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Icon(
                                                                    Icons.circle,
                                                                    color: MyColors
                                                                        .analyticGreenColorCode,
                                                                    size: 7,
                                                                  ),
                                                                  Padding(
                                                                    padding:
                                                                    const EdgeInsets.only(
                                                                        left: 4.0,
                                                                        top: 6,
                                                                        bottom: 6),
                                                                    child: Text(
                                                                      distanceFiltersearchList![index]
                                                                          .vehicleStatus
                                                                          .toString(),
                                                                      style: TextStyle(
                                                                          color: MyColors
                                                                              .analyticGreenColorCode,
                                                                          fontSize: 16),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Container(
                                                                      padding:
                                                                      const EdgeInsets
                                                                          .only(
                                                                          left: 8.0,
                                                                          right: 8,
                                                                          top: 8,
                                                                          bottom: 8),
                                                                      decoration:
                                                                      const BoxDecoration(
                                                                        color: MyColors
                                                                            .textBoxColorCode,
                                                                        borderRadius:
                                                                        BorderRadius.all(
                                                                            Radius
                                                                                .circular(
                                                                                8)),
                                                                      ),
                                                                      child: Text(distanceFiltersearchList![index]
                                                                          .tDate
                                                                          .toString())),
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
                                          );*/
                                        });
                                  },
                                )
                                :isSearch ?  distancesearchList!.isEmpty ?
                                Center(child: Text(""),) :
                    BlocBuilder<MainBloc, MainState>(
                      builder: (context, state) { 
                        return ListView.builder(
                            controller: notificationController,
                            shrinkWrap: true,
                            itemCount:
                               distancesearchList!.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                  onTap: (){
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => BlocProvider(
                                                create: (context) {
                                                  return MainBloc(webService: WebService());
                                                },
                                                child: DistanceSummaryDetailsScreen(

                                                  vehicleName :  distancesearchList![index]
                                                      .vehicleregNo
                                                      .toString(),
                                                  fromdate: distancesearchList![index]
                                                      .tDate
                                                      .toString(),
                                                  fromTime: distancesearchList![index]
                                                      .previousTime
                                                      .toString(),
                                                  todate: distancesearchList![index]
                                                      .tDate
                                                      .toString(),
                                                  toTime:distancesearchList![index]
                                                      .nextTime
                                                      .toString(),
                                                  imei: distancesearchList![index]
                                                    .imei
                                                    .toString(),

                                                ))));
                                  },
                                  child:
                            Card(
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                      width: 1,
                                      color: MyColors.textBoxBorderColorCode),
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                                child: Container(
                                  padding: EdgeInsets.only(
                                      top: 10, left: 14, right: 14, bottom: 10),
                                  width: MediaQuery.of(context).size.width,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: MyColors.whiteColorCode,
                                              border: Border.all(
                                                  color: MyColors
                                                      .boxBackgroundColorCode),
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(10)),
                                            ),
                                            child: Image.asset(
                                              "assets/driving_pin.png",
                                              width: 40,
                                              height: 40,
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 10.0),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    distancesearchList![index]
                                                            .vehicleregNo
                                                            .toString(),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 20),
                                                  ),
                                                  Text(
                                                    distancesearchList![index]
                                                            .driverName
                                                            .toString(),
                                                    style: const TextStyle(
                                                        fontSize: 16,
                                                        color: MyColors
                                                            .analyticGreenColorCode),
                                                  ),
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        Icons.circle,
                                                        color: MyColors
                                                            .analyticGreenColorCode,
                                                        size: 7,
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                                left: 4.0,
                                                                top: 6,
                                                                bottom: 6),
                                                        child: Text(
                                                         distancesearchList![index]
                                                                  .vehicleStatus
                                                                  .toString(),
                                                          style: TextStyle(
                                                              color: MyColors
                                                                  .analyticGreenColorCode,
                                                              fontSize: 16),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Container(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 8.0,
                                                                  right: 8,
                                                                  top: 8,
                                                                  bottom: 8),
                                                          decoration:
                                                              const BoxDecoration(
                                                            color: MyColors
                                                                .textBoxColorCode,
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                    Radius
                                                                        .circular(
                                                                            8)),
                                                          ),
                                                          child: Text(distancesearchList![index]
                                                                  .tDate
                                                                  .toString())),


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
                              ),);
                            });
                      },
                    ):
                                  dist!.isEmpty ?  Center(child: Text(""),) :
                    BlocBuilder<MainBloc, MainState>(
                      builder: (context, state) { 
                        return ListView.builder(
                            controller: notificationController,
                            shrinkWrap: true,
                            itemCount:
                                isvalue ? distancefilter!.length : dist!.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                  onTap: (){
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => BlocProvider(
                                                create: (context) {
                                                  return MainBloc(webService: WebService());
                                                },
                                                child: DistanceSummaryDetailsScreen(
                                                  vehicleName :   isvalue
                                                      ? distancefilter![index]
                                                      .vehicleregNo
                                                      .toString()
                                                      : dist![index]
                                                      .vehicleregNo
                                                      .toString(),
                                                  fromdate:  isvalue
                                                      ? distancefilter![index]
                                                      .tDate
                                                      .toString()
                                                      : dist![index]
                                                      .tDate
                                                      .toString(),
                                                  fromTime: isvalue
                                                      ? distancefilter![index]
                                                      .previousTime
                                                      .toString()
                                                      : dist![index]
                                                      .previousTime
                                                      .toString(),
                                                  todate: isvalue
                                                      ? distancefilter![index]
                                                      .tDate
                                                      .toString()
                                                      : dist![index]
                                                      .tDate
                                                      .toString(),
                                                  toTime:isvalue
                                                      ? distancefilter![index]
                                                      .nextTime
                                                      .toString()
                                                      : dist![index]
                                                      .nextTime
                                                      .toString(),
                                                  imei: isvalue
                                                      ? distancefilter![index]
                                                      .imei
                                                      .toString()
                                                      : dist![index]
                                                      .imei
                                                      .toString(),

                                                ))));
                                  },
                                  child:
                               Card(
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                      width: 1,
                                      color: MyColors.textBoxBorderColorCode),
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                                child: Container(
                                  padding: EdgeInsets.only(
                                      top: 10, left: 14, right: 14, bottom: 10),
                                  width: MediaQuery.of(context).size.width,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: MyColors.whiteColorCode,
                                              border: Border.all(
                                                  color: MyColors
                                                      .boxBackgroundColorCode),
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(10)),
                                            ),
                                            child: Image.asset(
                                              "assets/driving_pin.png",
                                              width: 40,
                                              height: 40,
                                            ),
                                          ),
                                          Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 10.0),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    isvalue
                                                        ? distancefilter![index]
                                                            .vehicleregNo
                                                            .toString()
                                                        : dist![index]
                                                            .vehicleregNo
                                                            .toString(),
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 20),
                                                  ),
                                                  Text(
                                                    isvalue
                                                        ? distancefilter![index]
                                                            .driverName
                                                            .toString()
                                                        : dist![index]
                                                            .driverName
                                                            .toString(),
                                                    style: const TextStyle(
                                                        fontSize: 16,
                                                        color: MyColors
                                                            .analyticGreenColorCode),
                                                  ),
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        Icons.circle,
                                                        color: MyColors
                                                            .analyticGreenColorCode,
                                                        size: 7,
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                                left: 4.0,
                                                                top: 6,
                                                                bottom: 6),
                                                        child: Text(
                                                          isvalue
                                                              ? distancefilter![
                                                                      index]
                                                                  .vehicleStatus
                                                                  .toString()
                                                              : dist![index]
                                                                  .vehicleStatus
                                                                  .toString(),
                                                          style: TextStyle(
                                                              color: MyColors
                                                                  .analyticGreenColorCode,
                                                              fontSize: 16),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Container(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 8.0,
                                                                  right: 8,
                                                                  top: 8,
                                                                  bottom: 8),
                                                          decoration:
                                                              const BoxDecoration(
                                                            color: MyColors
                                                                .textBoxColorCode,
                                                            borderRadius:
                                                                BorderRadius.all(
                                                                    Radius
                                                                        .circular(
                                                                            8)),
                                                          ),
                                                          child: Text(isvalue
                                                              ? distancefilter![
                                                                      index]
                                                                  .tDate
                                                                  .toString()
                                                              : dist![index]
                                                                  .tDate
                                                                  .toString())),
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
                               ),);
                            });
                      },
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0, bottom: 10),
                      child: Text(
                        "From Date/Time",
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
                            enabled: true, // to trigger disabledBorder
                            decoration: InputDecoration(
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
                              enabled: true, // to trigger disabledBorder
                              decoration: InputDecoration(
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
                              // controller: _passwordController,
                              // onChanged: _authenticationFormBloc.onPasswordChanged,
                              obscureText: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0, bottom: 10),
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
                            enabled: true, // to trigger disabledBorder
                            decoration: InputDecoration(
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
                              enabled: true, // to trigger disabledBorder
                              decoration: InputDecoration(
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
                              // controller: _passwordController,
                              // onChanged: _authenticationFormBloc.onPasswordChanged,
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
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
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
                        Expanded(
                          flex: 1,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.close,
                                color: MyColors.text4ColorCode,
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
                              Navigator.of(context).pop();
                            },
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10))),
                            child: Padding(
                              padding: const EdgeInsets.only(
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
  
  onSearchTextChanged(String text) async {
    if (text.isEmpty) {
      setState(() {
        isSearch = false;
      });
      return;
    } else {
      setState(() {
        isSearch = true;
        searchClass.searchStr = text;
      });
     // print("ISValue-----------"+isvalue.toString());
      isvalue?
      _mainBloc.add(DistanceSummaryFilterSearchEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        arainonarai: arainonari,
        summaryrange:summaryrange,
        vehiclelist: "ALL",

        searchtext: searchClass.searchStr,
        pagenumber: pagenumberforSearch,
        pagesize: pagesize,

      ))
     : _mainBloc.add(DistanceSummarySearchEvent(
        token: token,
        vendorid: vendorid,
        branchid: branchid,
        arainonarai: arainonari,
        fromdate:
            fromDateController ?? date ,
        fromtime: fromTimeController ?? fromTime,
        todate: toDateController ?? todate,
        totime: toTimeController ?? totime,
        searchtext: searchClass.searchStr,
        pagenumber: pagenumberforSearch,
        pagesize: pagesize,
      ));
    }
  }
}
