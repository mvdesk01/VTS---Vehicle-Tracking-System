import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/model/login/login_response.dart';
import 'package:flutter_vts/screen/Settings%20screen/setting_screen.dart';
import 'package:flutter_vts/screen/change_password/change_old_password.dart';
import 'package:flutter_vts/screen/distance_summary/distance_summary_screen.dart';
import 'package:flutter_vts/screen/home/home_screen.dart';
import 'package:flutter_vts/screen/live_tracking_screen.dart';
import 'package:flutter_vts/screen/login/login_screen.dart';
import 'package:flutter_vts/screen/main/main_screen.dart';
import 'package:flutter_vts/screen/master/alert/alert_master_screen.dart';
import 'package:flutter_vts/screen/master/branch_master/branch_master_screen.dart';
import 'package:flutter_vts/screen/master/device_master/device_master_screen.dart';
import 'package:flutter_vts/screen/master/driver_master/driver_master_screen.dart';
import 'package:flutter_vts/screen/master/subscription_master/subscription_master_screen.dart';
import 'package:flutter_vts/screen/master/vehicle_master/vehicle_master_screen.dart';
import 'package:flutter_vts/screen/master/vendor_master/vendor_master_screen.dart';
import 'package:flutter_vts/screen/notification/notification_screen.dart';
import 'package:flutter_vts/screen/profile/profile_screen.dart';
import 'package:flutter_vts/screen/report/over_speed_report_screen.dart';
import 'package:flutter_vts/screen/report/vehicle_status_summary.dart';
import 'package:flutter_vts/screen/reset_password/reset_password_screen.dart';
import 'package:flutter_vts/screen/storage_summary/storage_summary_screen.dart';
import 'package:flutter_vts/screen/transctions/create_geofence/geofence_create_screen.dart';
import 'package:flutter_vts/screen/transctions/point_of_interest/point_of_interest_screen.dart';
import 'package:flutter_vts/screen/transctions/route_define/route_define_screen.dart';
import 'package:flutter_vts/screen/transctions/vts_get_geofence/getting_routedetail.dart';
import 'package:flutter_vts/screen/travel_details/travel_details_screen.dart';
import 'package:flutter_vts/screen/travel_summary/travel_summary_screen.dart';
import 'package:flutter_vts/screen/utility/assignMenu/assign_menu_right_screen.dart';
import 'package:flutter_vts/screen/vehicle_expiry/vehicle_expiry_screen.dart';
import 'package:flutter_vts/screen/vehicle_expiry_screen.dart';
import 'package:flutter_vts/screen/vehicle_history_status/help.dart';
import 'package:flutter_vts/screen/vehicle_history_status/vehicle_status_screen.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/login/CheckAssignMenuRights.dart';
import '../screen/report/date_and_timewise_distance.dart';
import '../screen/report/date_wise_travel_history.dart';
import '../screen/report/device_master_report1.dart';
import '../screen/report/device_master_report1.dart';
import '../screen/report/driver_master_report_screen.dart';
import '../screen/report/driver_wise_vehicle_assign.dart';
import '../screen/report/frame_packet.dart';
import '../screen/report/frame_packet_grid.dart';
import '../screen/report/vehicle_report_screen.dart';
import '../screen/report/vehicle_status_group.dart';
import '../screen/report/vehicle_status_report.dart';
import '../screen/report/vehicle_wise_timewise_travel.dart';
import '../screen/report/vehicle_wise_travel_history.dart';
import '../screen/utility/create/create_user_screen.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class MenuDrawer extends StatefulWidget {

 const MenuDrawer({Key? key}) : super(key: key);


  @override
  _MenuDrawerState createState() => _MenuDrawerState();
}

class _MenuDrawerState extends State<MenuDrawer> {
  late String userName="";
  late String userName1="";
  late String token = "";


  late int branchid = 0, vendorid = 0;
// late  SharedPreferences sharedPreferences;
  late MainBloc mainBloc;
  late Timer timer;
   bool dashboard=false;

   bool vehicleStatus=false;

   bool liveTracking=false;

  bool dashboardOn=false;
  bool VendorMaster=false;
  bool AlertMaster=false;
  bool BranchMaster=false;
  bool ChangePassword=false;
  bool CommandMaster=false;
  bool CreateUser=false;
  bool DataPacketGridViewReport=false;
  bool DateWiseTravelHistoryReport=false;
  bool DateWiseTravelHistorySummary=false;
  bool DeviceConfigurationMaster=false;
  bool DeviceMasterReport=false;
  bool DriverEntryMaster=false;
  bool DriverReport=false;
  bool DriverWiseVehicleAssign=false;
  bool FramePacketGridViewReport=false;
  bool FramePacketReport=false;
  bool GeofenceCreate=false;
  bool LoginAuditHistoryReport=false;
  bool MailConfigurationSetting=false;
  bool MenuRights=false;
  bool OTACommandSetting=false;
  bool PointofInterest=false;
  bool PointofInterestCreate=false;
  bool ResetPasswordCheck=false;
  bool SubscriptionSetting=false,TimeWiseDistanceTravelReport=false,VehicleDistanceTravelReport=false,
      VehicleEntryMaster=false,VehicleExpiryReport=false,VehicleReport=false,
      VehicleStatusGroupByReport=false,VehicleStatusReportCheck=false,VehicleStatusSummaryReport=false,
      VehicleTimeWiseDistanceTravelReport=false,
      VehicleWiseOverSpeedReport=false,
      VTSGetDirection=false,VTSGetGeofencing=false,VTSGetMultipalRoutes=false,
      VTSHistory=false,VTSLive=true,VTSRouteDefine=false;
  //----------------
  bool travelSummary=true;
  bool alerts=true;
  bool settings=true;
  bool vehicleExpiry=true;
  bool master=true;
  bool transaction=true;
  bool Utility=true;
  bool reports=true;
  bool StreetViewSidebySide=false;
 late int userId;
  final storage = FlutterSecureStorage();

  String superUser="";
  Set<int> assignedMenuIds = {};

  @override
  Widget build(BuildContext context) {
    //print("build Called...");
 //   getData();
    return getMenuDrawer(context);
  }

  @override
  void initState() {
    //print("initState Called...");
    super.initState();
  //  mainBloc = BlocProvider.of(context);
    getData();

    //sessionManager.init();
// getData();
 // timer = Timer.periodic(Duration(seconds: 3), (Timer t) =>   getData());


   // mainBloc = BlocProvider.of(context);



  }

  getData() async {
    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print("token--**********---- ${token}");


    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);

    String? userNamee = await storage.read(key: 'Username');
    userName=userNamee!;


    String? superUserr = await storage.read(key: 'superUser');
    superUser=superUserr!;


    String? userIdd = await storage.read(key: 'UserID');
    userId=int.parse(userIdd!);

    Set<int> menuIds = {};

    if (superUser != "Y") {

      final savedResponse = await storage.read(key: "MenuRights");

      if (savedResponse != null && savedResponse.isNotEmpty) {
        try {
          final Map<String, dynamic> decodedResponse =
          jsonDecode(savedResponse) as Map<String, dynamic>;

          final data = decodedResponse['data'];

          if (data is Map<String, dynamic>) {
            final List<dynamic> menuList =
                data['menuList'] as List<dynamic>? ?? [];

            menuIds = menuList
                .map((item) => int.tryParse(
              item['menuId'].toString(),
            ))
                .whereType<int>()
                .toSet();
          }

          debugPrint("Assigned Menu IDs: $menuIds");

        } catch (e) {
          debugPrint("Error reading saved menu rights: $e");
        }
      }
    }

    if (!mounted) return;

    setState(() {
      assignedMenuIds = menuIds;
      userName1 = userName;
    });


    String? dashboardd = await storage.read(key: 'DashBoard');

    if(dashboardd=="true")
    {
      dashboard=true;
    }
    else if(dashboardd=="false")
    {
      dashboard=false;

    }
    //print("menu drawer dashboard-----------"+dashboard.toString());
    String? liveTrackingg = await storage.read(key: 'LiveTracking');

    if(liveTrackingg=="true")
    {
      liveTracking=true;
    }
    else if(liveTrackingg=="false")
    {
      liveTracking=false;

    }
    //print("menu drawer LiveTracling-----------"+liveTracking.toString());
    String? vehicleStatuss = await storage.read(key: 'VehicleStatus');

    if(vehicleStatuss=="true")
    {
      vehicleStatus=true;
    }
    else if(vehicleStatuss=="false")
    {
      vehicleStatus=false;

    }
    //print("menu drawer vehicleStatus-----------"+vehicleStatus.toString());

/*    sharedPreferences = await SharedPreferences.getInstance() ;

    if(sharedPreferences.getString("Username")!=null){
      userName=sharedPreferences.getString("Username")!;
      //print("getdata Called...");

      //print("getdata Called...userName"+userName);
    }
    if(sharedPreferences.getString("superUser")!=null){
      superUser=sharedPreferences.getString("superUser")!;
      //print("getdata Called...");

      //print("getdata Called...superUser"+superUser);
    }
    if(sharedPreferences.getInt("UserID")!=null){
      userId=sharedPreferences.getInt("UserID")!;

      //print("getdata Called...userId"+userId.toString());
    }

    if (sharedPreferences.getBool("DashBoard") != null) {
      setState(() {
        dashboard = sharedPreferences.getBool("DashBoard")!;
      });
      //print("dashboard-----------"+dashboard.toString());

    }

    if (sharedPreferences.getBool("LiveTracking") != null) {
      setState(() {
        liveTracking = sharedPreferences.getBool("LiveTracking")!;
      });

      //print("LiveTracling-----------"+liveTracking.toString());
    }

    if (sharedPreferences.getBool("VehicleStatus") != null) {
      setState(() {
        vehicleStatus = sharedPreferences.getBool("VehicleStatus")!;
      });
      //print("vehicleStatus-----------"+vehicleStatus.toString());

    }*/
    setState(() {
      userName1= userName;
    });
    if(superUser=="Y")    {
     dashboardOn=true;
       VendorMaster=true;
       AlertMaster=true;
       BranchMaster=true;
       ChangePassword=true;
       CommandMaster=true;
       CreateUser=true;
       DataPacketGridViewReport=true;
       DateWiseTravelHistoryReport=true;
       DateWiseTravelHistorySummary=true;
       DeviceConfigurationMaster=true;
       DeviceMasterReport=true;
       DriverEntryMaster=true;
       DriverReport=true;
       DriverWiseVehicleAssign=true;
       FramePacketGridViewReport=true;
       FramePacketReport=true;
       GeofenceCreate=true;
       LoginAuditHistoryReport=true;
       MailConfigurationSetting=true;
       MenuRights=true;
       OTACommandSetting=true;
       PointofInterest=true;
       PointofInterestCreate=true;
       ResetPasswordCheck=true;
       SubscriptionSetting=true;
       TimeWiseDistanceTravelReport=true;
       VehicleDistanceTravelReport=true;
       VehicleEntryMaster=true;
       VehicleExpiryReport=true;
       VehicleReport=true;
       VehicleStatusGroupByReport=true;
       VehicleStatusReportCheck=true;
       VehicleStatusSummaryReport=true;
       VehicleTimeWiseDistanceTravelReport=true;
       VehicleWiseOverSpeedReport=true;
       VTSGetDirection=true;
       VTSGetGeofencing=true;
       VTSGetMultipalRoutes=true;
       VTSHistory=true;
       VTSLive=true;
       VTSRouteDefine=true;
    }
    else
    {
      dashboardOn=true;
      VendorMaster=hasMenuAccess(2);
      AlertMaster=hasMenuAccess(10);
      BranchMaster=hasMenuAccess(3);
      ChangePassword=hasMenuAccess(25);
      CommandMaster=hasMenuAccess(9);
      CreateUser=hasMenuAccess(24);
      DataPacketGridViewReport=hasMenuAccess(45);
      DateWiseTravelHistoryReport=hasMenuAccess(35);
      DateWiseTravelHistorySummary=hasMenuAccess(47);
      DeviceConfigurationMaster=hasMenuAccess(4);
      DeviceMasterReport=hasMenuAccess(30);
      DriverEntryMaster=hasMenuAccess(5);
      DriverReport=hasMenuAccess(31);
      DriverWiseVehicleAssign=false;
      FramePacketGridViewReport=hasMenuAccess(40);
      FramePacketReport=hasMenuAccess(39);
      GeofenceCreate=hasMenuAccess(21);
      LoginAuditHistoryReport=hasMenuAccess(41);
      MailConfigurationSetting=hasMenuAccess(28);
      MenuRights=hasMenuAccess(27);
      OTACommandSetting=false;
      PointofInterest=hasMenuAccess(7);
      PointofInterestCreate=hasMenuAccess(22);
      ResetPasswordCheck=hasMenuAccess(26);
      SubscriptionSetting=hasMenuAccess(8);
      TimeWiseDistanceTravelReport=hasMenuAccess(36);
      VehicleDistanceTravelReport=hasMenuAccess(37);
      VehicleEntryMaster=hasMenuAccess(6);
      VehicleExpiryReport=hasMenuAccess(48);
      VehicleReport=hasMenuAccess(32);
      VehicleStatusGroupByReport=hasMenuAccess(43);
      VehicleStatusReportCheck=hasMenuAccess(42);
      VehicleStatusSummaryReport=hasMenuAccess(44);
      VehicleTimeWiseDistanceTravelReport=hasMenuAccess(38);
      VehicleWiseOverSpeedReport=hasMenuAccess(34);
      VTSGetDirection=hasMenuAccess(14);
      VTSGetGeofencing=hasMenuAccess(17);
      VTSGetMultipalRoutes=hasMenuAccess(15);
      VTSHistory=hasMenuAccess(13);
      VTSLive=hasMenuAccess(12);
      VTSRouteDefine=hasMenuAccess(16 );
      master=false;
      transaction=false;


////////HERE IS PROBLEMMMMMMMMMMMMMMMMMM
 //     List<String> menuList= readList() as List<String>;

     // List<String>? menuList=sharedPreferences.getStringList("assignMenuList");

     // //print("menuList---------------------------"+menuList!.length.toString());



    /*  if(menuList.contains("Alert Master"))
      {
        AlertMaster=true;
      }
      if(menuList.contains("Branch Master"))
      {
        BranchMaster=true;
      }
      if(menuList.contains("Change Password"))
      {
        ChangePassword=true;
      }
      if(menuList.contains("Create User"))
      {
        CreateUser=true;
      }
      if(menuList.contains("Dashboard"))
      {
        dashboardOn=true;
      }if(menuList.contains("Data Packet GridView Report"))
      {
        DataPacketGridViewReport=true;
      }
      if(menuList.contains("Date Wise Travel History Report"))
      {
        DateWiseTravelHistoryReport=true;
      }if(menuList.contains("Date Wise Travel History Summary"))
      {
        DateWiseTravelHistorySummary=true;
      }
      if(menuList.contains("Device Configuration Master"))
      {
        DeviceConfigurationMaster=true;
      }

      if(menuList.contains("Device Master Report"))
      {
        DeviceMasterReport=true;
      }
      if(menuList.contains("Driver Entry Master"))
      {
        DriverEntryMaster=true;
      }
      if(menuList.contains("Driver Report"))
      {
        DriverReport=true;
      }if(menuList.contains("Driver Wise Vehicle Assign"))
      {
        DriverWiseVehicleAssign=true;
      }
      if(menuList.contains("Frame Packet GridView Report"))
      {
        FramePacketGridViewReport=true;
      }if(menuList.contains("Frame Packet Report"))
      {
        FramePacketReport=true;
      }
      if(menuList.contains("Geofence Create"))
      {
        GeofenceCreate=true;
      }if(menuList.contains("Login Audit History Report"))
      {
        LoginAuditHistoryReport=true;
      }
      if(menuList.contains("Mail Configuration Setting"))
      {
        MailConfigurationSetting=true;
      }
      if(menuList.contains("Menu Rights"))
      {
        MenuRights=true;
      }
      if(menuList.contains("OTA Command Setting"))
      {
        OTACommandSetting=true;
      } if(menuList.contains("Point of Interest"))
      {
        PointofInterest=true;
      }
      if(menuList.contains("Point of Interest Create"))
      {
        PointofInterestCreate=true;
      }
      if(menuList.contains("Reset Password"))
      {
        ResetPasswordCheck=true;
      }
      if(menuList.contains("Street View Side by Side"))
      {
        StreetViewSidebySide=true;
      }
      if(menuList.contains("Subscription Setting"))
      {
        SubscriptionSetting=true;
      } if(menuList.contains("Time Wise Distance Travel Report"))
      {
        TimeWiseDistanceTravelReport=true;
      }
      if(menuList.contains("Vehicle Distance Travel Report"))
      {
        VehicleDistanceTravelReport=true;
      }
      if(menuList.contains("Vehicle Entry Master"))
      {
        VehicleEntryMaster=true;
      }
      if(menuList.contains("Vehicle Expiry Report"))
      {
        VehicleExpiryReport=true;
      }
      if(menuList.contains("Vehicle Report"))
      {
        VehicleReport=true;
      }
      if(menuList.contains("Vehicle Status Group By Report"))
      {
        VehicleStatusGroupByReport=true;
      }
      if(menuList.contains("Vehicle Status Report"))
      {
        VehicleStatusReportCheck=true;
      }
      if(menuList.contains("Vehicle Status Summary Report"))
      {
        VehicleStatusSummaryReport=true;
      }
      if(menuList.contains("Vehicle Time Wise Distance Travel Report"))
      {
        VehicleTimeWiseDistanceTravelReport=true;
      }
      if(menuList.contains("Vehicle Wise Over Speed Report"))
      {
        VehicleWiseOverSpeedReport=true;
      }
      if(menuList.contains("Vendor Master"))
      {
        VendorMaster=true;
      }
      if(menuList.contains("VTS Get Direction"))
      {
        VTSGetDirection=true;
      }
      if(menuList.contains("VTS Get Geofencing"))
      {
        VTSGetGeofencing=true;
      }
      if(menuList.contains("VTS Get Multipal Routes"))
      {
        VTSGetMultipalRoutes=true;
      }
      if(menuList.contains("VTS History"))
      {
        VTSHistory=true;
      }
      if(menuList.contains("VTS Live"))
      {
        VTSLive=true;
      }
      if(menuList.contains("VTS Route Define"))
      {
        VTSRouteDefine=true;
      }
    }
*/
  }
  }

  bool hasMenuAccess(int menuId) {

    if (superUser == "Y") {
      return true;
    }

    return assignedMenuIds.contains(menuId);
  }

  Future<List<String>?> readList() async {
    // Read JSON string from secure storage
    String? jsonString = await storage.read(key: 'assignmenuList');
    if (jsonString != null) {
      // Convert JSON string back to list
      List<dynamic> jsonList = jsonDecode(jsonString);
      // Cast to List<String>
      return jsonList.map((item) => item as String).toList();
    }
    return null;
  }
  Future<LoginResponse> updateLogout(
      BuildContext context,
      String menuCaption,
      int vendorSrNo,
      int branchsrno,
      int userId,
      String sessionId,
      String token) async {
    //print(Constant.updatelogoutUrl);
    final response = await http.post(
      Uri.parse(Constant.updatelogoutUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(<String, String>{
        'menuCaption': menuCaption,
        'vendorSrNo': vendorSrNo.toString(),
        'branchSrNo': branchsrno.toString(),
        'userId': userId.toString(),
        'sessionId': sessionId.toString(),
      }),
    );
    //print(response.body);

    if (response.statusCode == 200) {
      storage.deleteAll();
    } else {
      Fluttertoast.showToast(
        msg: "logout failed",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    return LoginResponse.fromJson(jsonDecode(response.body));
  }

  getMenuDrawer(BuildContext context) {
    return Drawer(
      child: SingleChildScrollView(
        child: Container(
          color: Colors.white,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  // image: DecorationImage(
                  //     image: AssetImage("assets/menu1.png"),
                  //     fit: BoxFit.cover
                  // )
                  color: MyColors.blueColorCode,
                ),
                child: Center(
                    child: Row(
                  children: [
                    Image.asset(
                      "assets/profile.png",
                      width: 64,
                      height: 63,
                    ),
                    Expanded(
                        child: Padding(
                      padding: const EdgeInsets.only(left: 10.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                           Text(
                      "${userName1}",
                         // ${userName}
                            style: TextStyle(
                                color: MyColors.whiteColorCode, fontSize: 20),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => ProfileScreen()));
                                },
                                child: const Text(
                                  "View Profile",
                                  style: TextStyle(
                                      decoration: TextDecoration.underline,
                                      color: MyColors
                                          .linearGradientGrey2ColorCode),
                                )),
                          ),
                        ],
                      ),
                    )),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();

                      },
                      child:
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          shape: BoxShape.circle,
                        ),

                        child: const Icon(

                          Icons.close,
                          size: 17,
                          color: MyColors.whiteColorCode,
                        ),
                      ),
                    )
                  ],
                )),
              ),
              dashboardOn?
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child:
                              //HomeScreen(),

                            MainScreen(dashBoard: true,
                                liveTracking: false,
                                vehicleStatus: false)
                          )));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/dashboard_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Dashboard",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),

              )
          //   const Divider(height: 0.5),
                  : const Divider(height: 0.01,color: Colors.white70,),//Text(""),
              dashboardOn?
              const Divider(height: 0.5)
              :const Divider(height: 0.01,color: Colors.white70,),
              //Text(""),
              VTSLive?
              GestureDetector(
                onTap: () {
                  //print("click");
                  Navigator.of(context).pop();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child:  //LiveTrackingScreen()

                              MainScreen(dashBoard: false,
                                  liveTracking: true,
                                  vehicleStatus: false)

                          )));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/live_tracking_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Live Tracking",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),
              )
                  :const Divider(height: 0.01,color: Colors.white70,),

              VTSLive?
              const Divider(height: 0.5)
                  :const Divider(height: 0.01,color: Colors.white70,),
              VTSHistory?

              GestureDetector(
                onTap: () {
                  // Navigator.of(context).pop();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child:
                              //VehicleStatusScreen()
                              MainScreen(dashBoard: false,
                                  liveTracking: false,
                                  vehicleStatus: true)

                          )));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/vehicle_status_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Vehicle Status",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),
              ):
              const Divider(height: 0.01,color: Colors.white70,),
              VTSHistory ?
              const Divider(height: 0.5)
                  :const Divider(height: 0.01,color: Colors.white70,),
              travelSummary?


              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child: TravelSummaryScreen())));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/travel_summary_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Travel Summary",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),
              ):const Divider(height: 0.01,color: Colors.white70,),
              travelSummary?
              const Divider(height: 0.5):const Divider(height: 0.01,color: Colors.white70,),
              alerts?
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child: NotificationScreen(
                                isappbar: true,
                              ))));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/alerts_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Alerts",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),
              ):const Divider(height: 0.01,color: Colors.white70,),
             /* const Divider(height: 0.5),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child: DistanceSummaryScreen())));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/distance_summary_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Distance Summary Details",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),
              ),*/
              /* Container(
                     height: 2,
                     color: MyColors.driverColorCode,
                   ),
                   GestureDetector(
                     onTap: (){
                       Navigator.of(context).pop();
                     },
                     child: Padding(
                       padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                       child: Text("Notification",style: TextStyle(fontSize: 20),),
                     ),
                   ),*/
              alerts?
              const Divider(height: 0.5)
                  :
              const Divider(height: 0.01,color: Colors.white70,),
              settings?
             GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child: SettingScreen())));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/settings_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Settings",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),
              ):
              const Divider(height: 0.01,color: Colors.white70,),
              settings?
             /* const Divider(height: 0.5),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child: StorageSummaryScreen())));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/storage_summary_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Storage Summary",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),
              ),*/
              const Divider(height: 0.5)
                  :
              const Divider(height: 0.01,color: Colors.white70,),
              vehicleExpiry?
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child:VehicleExpiryScreen2())));
                              //VehicleExpiryScreen2())));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/vehicle_expiry_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Vehicle Expiry (Deactive)",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),
              ):const Divider(height: 0.01,color: Colors.white70,),
             /* const Divider(height: 0.5),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child: TravelDetailsScreen())));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/travel_details_daily_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Travel Details (Daily)",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),
              ),*/vehicleExpiry?
              const Divider(height: 0.5)

                  :
              const Divider(height: 0.01,color: Colors.white70,),
              master?
              ExpansionTile(
                leading: Image.asset(
                  'assets/master_icon.png',
                  height: 24,
                  width: 24,
                ),
                title: const Text(
                  "Master",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                ),
                children: <Widget>
                [

                  VendorMaster?
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: VendorMasterScreen())));
                    },
                    child: _masterMenuText(
                        "Vendor Master", "assets/vendor_master.png"),
                  ):const Divider(height: 0.01,color: Colors.white70,),
                  BranchMaster?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: BranchMasterScreen())));
                    },
                    child: _masterMenuText(
                        "Branch Master", "assets/branch_master.png"),
                  ):const Divider(height: 0.01,color: Colors.white70,),
                  DeviceConfigurationMaster?
                  GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => BlocProvider(
                                    create: (context) {
                                      return MainBloc(webService: WebService());
                                    },
                                    child: DeviceMasterScreen())));
                      },
                      child: _masterMenuText(
                          "Device Config Master", "assets/device_master.png"))
                      :const Divider(height: 0.01,color: Colors.white70,),
                  DriverEntryMaster?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: DriverMasterScreen())));
                    },
                    child: _masterMenuText(
                        "Driver Entry Master", "assets/driver_master.png"),
                  )
                      :const Divider(height: 0.01,color: Colors.white70,),
                  VehicleEntryMaster?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: VehicleMasterScreen())));
                    },
                    child: _masterMenuText(
                        "Vehicle Entry Master", "assets/vehicle_master.png"),
                  )
                  :const Divider(height: 0.01,color: Colors.white70,),
                  SubscriptionSetting?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: SubscriptionMasterScreen())));
                    },
                    child: _masterMenuText("Subscription Setting",
                        "assets/subscription_master.png"),
                  )
                      :const Divider(height: 0.01,color: Colors.white70,),
                  AlertMaster?
                  // _masterMenuText("Command Master"),

                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: AlertMasterScreen())));
                    },
                    child: _masterMenuText(
                        "Alert Master", "assets/alert_master.png"),
                  ):
                      //************************************************************
                  Text("")
                ],
              )
                  :
              const Divider(height: 0.01,color: Colors.white70,),
              master?
              const Divider(height: 0.5)
                  :const Divider(height: 0.01,color: Colors.white70,),

              transaction?
              ExpansionTile(
                leading: Image.asset(
                  'assets/transaction_icon.png',
                  height: 24,
                  width: 24,
                ),
                title: const Text(
                  "Transaction",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                ),
                children: <Widget>[

                  GeofenceCreate?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: GeofenceCreateScreen())));
                    },
                    child: _masterMenuText(
                        "Geofence Create", "assets/transactions.png"),
                  )
                      :  const Divider(height: 0.01,color: Colors.white70,),
                  PointofInterestCreate?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: PointOfInterestScreen())));
                    },
                    child: _masterMenuText(
                        "Point of Interest", "assets/transactions.png"),
                  ):const Divider(height: 0.01,color: Colors.white70,),

                  VTSRouteDefine?

                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: RouteDefineScreen())));
                    },
                    child: _masterMenuText(
                        "Route Define", "assets/transactions.png"),
                  )
                  :const Divider(height: 0.01,color: Colors.white70,),
                  VTSGetGeofencing?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: GettingRouteDetail())));
                    },
                    child: _masterMenuText(
                        "VTS Get Geofencing", "assets/transactions.png"),
                  ):
                  const Divider(height: 0.01,color: Colors.white70,),
                  /*_masterMenuText("VTS Live"),
                  _masterMenuText("VTS History"),
                  _masterMenuText("VTS Master"),
                  _masterMenuText("VTS Get Direction"),
                  _masterMenuText("VTS Get Multiple Routes"),
                  _masterMenuText("VTS Route Define"),
                  _masterMenuText("Street View Side By Side"),
                  _masterMenuText("OTA Command Setting"),
                  _masterMenuText("Geofence Create"),
                  _masterMenuText("Point Of Interest Create"),*/
                ],
              )
                  :const Divider(height: 0.01,color: Colors.white70,),
              transaction?
              const Divider(height: 0.5)
              :  const Divider(height: 0.01,color: Colors.white70,),

              Utility?
              ExpansionTile(
                leading: Image.asset(
                  'assets/utility_icon.png',
                  height: 24,
                  width: 24,
                ),
                title: const Text(
                  "Utility",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                ),
                children: <Widget>[

                  CreateUser?
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: const CreateUserScreen())));
                    },
                    child: _masterMenuText(
                        "Create User", "assets/create_user.png"),
                  )
                      :const Divider(height: 0.01,color: Colors.white70,),

                  ChangePassword?
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: ChangeOldPasswordScreen())));
                    },
                    child: _masterMenuText(
                        "Change Password", "assets/change_password.png"),
                  )
                      :
                  const Divider(height: 0.01,color: Colors.white70,),
/*
                  ResetPasswordCheck?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);

                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: ResetPassword())));
                    },
                    child: _masterMenuText(
                        "Reset Password", "assets/reset_password.png"),
                  )*/
                     // :
                  const Divider(height: 0.01,color: Colors.white70,),
                  MenuRights?

                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: AssignMenuRightScreen())));
                    },
                    child: _masterMenuText("Menu Rights", "assets/menu1.png"),
                  )
                      :
                  const Divider(height: 0.01,color: Colors.white70,),

                ],
              )
                  : const Divider(height: 0.01,color: Colors.white70,),
              Utility?
              const Divider(height: 0.5)
                  : const Divider(height: 0.01,color: Colors.white70,),
              reports?

              ExpansionTile(
                leading: Image.asset(
                  'assets/reportmain.png',
                  height: 24,
                  width: 24,
                ),
                title: const Text(
                  "Reports",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                ),
                children: <Widget>[
                  VehicleWiseOverSpeedReport?

                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: OverSpeedReportScreen()
                                  //  child:  DeviceMasterReportScreen()
                                  )));
                    },
                    child: _masterMenuText(
                        "Overspeed Report", "assets/small_report.png"),
                  )
                      :const Divider(height: 0.01,color: Colors.white70,),
                  DriverReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: DriverMasterReportScreen())));
                    },
                    child: _masterMenuText(
                        "Driver Master Report", "assets/small_report.png"),
                  )
                  :
                  const Divider(height: 0.01,color: Colors.white70,),
                  VehicleReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: VehicleReportScreen())));
                    },
                    child: _masterMenuText(
                        "Vehicle Report", "assets/small_report.png"),
                  ):
                  const Divider(height: 0.01,color: Colors.white70,),
//**************************
                  TimeWiseDistanceTravelReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: DateAndTimeWiseDistanceScreen())));
                    },
                    child: _masterMenuText(
                        "Date and Time Wise Distance Travel Report",
                        "assets/small_report.png"),
                  ):
                  const Divider(height: 0.01,color: Colors.white70,),

                  DeviceMasterReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: DeviceMasterReportScreen())));
                    },
                    child: _masterMenuText(
                        "Device Master Report", "assets/small_report.png"),
                  )
                  :
                  const Divider(height: 0.01,color: Colors.white70,),
                  DriverWiseVehicleAssign?

                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: DriverWiseVehicleAssignScreen())));
                    },
                    child: _masterMenuText("Driver Wise Vehicle Assign",
                        "assets/small_report.png"),
                  ):
                  const Divider(height: 0.01,color: Colors.white70,),
                  DateWiseTravelHistoryReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: DateWiseTravelHistory())));
                    },
                    child: _masterMenuText(
                        "Date Wise Travel History Report Screen",
                        "assets/small_report.png"),
                  ):
                  const Divider(height: 0.01,color: Colors.white70,),
                  VehicleDistanceTravelReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: VehicleWiseTravel())));
                    },
                    child: _masterMenuText("Vehicle Distance Travel Report",
                        "assets/small_report.png"),
                  )
                      :
                  const Divider(height: 0.01,color: Colors.white70,),
                  VehicleTimeWiseDistanceTravelReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: VehicleWiseTimeWiseTravel())));
                    },
                    child: _masterMenuText(
                        "Vehicle Time Wise Distance Travel Report",
                        "assets/small_report.png"),
                  ):
                  const Divider(height: 0.01,color: Colors.white70,),

                  FramePacketReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: FramePacket())));
                    },
                    child: _masterMenuText(
                        "Frame Packet Report", "assets/small_report.png"),
                  ):
                  const Divider(height: 0.01,color: Colors.white70,),

                  //FramePacketReportScreen
                  FramePacketGridViewReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: FramePacketGrid()
                   )));
                    },
                    child: _masterMenuText("Frame Packet Grid View Report",
                        "assets/small_report.png"),
                  ):
                  const Divider(height: 0.01,color: Colors.white70,),

                  VehicleStatusReportCheck?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: VehicleStatusReport())));
                    },
                    child: _masterMenuText(
                        "Vehicle Status Report", "assets/small_report.png"),
                  ):
                  const Divider(height: 0.01,color: Colors.white70,),
                  VehicleStatusGroupByReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: VehicleStatusGroup())));
                    },
                    child: _masterMenuText("Vehicle Status Group By Report",
                        "assets/small_report.png"),
                  ):
                  const Divider(height: 0.01,color: Colors.white70,),
                  VehicleStatusSummaryReport?
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                  create: (context) {
                                    return MainBloc(webService: WebService());
                                  },
                                  child: VehicleStatusSummary())));
                    },
                    child: _masterMenuText(
                        "Vehicle Status Summary Report Screen",
                        "assets/small_report.png"),
                  )
                      :
                  const Divider(height: 0.01,color: Colors.white70,),

                  //  _masterMenuText("Driver Wise Vehicle Assign","assets/report.png"),
                  //  _masterMenuText("Vehicle Wise Over Speed Report","assets/report.png"),
                  //  _masterMenuText("Date Wise Travel History Report","assets/report.png"),
                  //  _masterMenuText("Time Wise Distance Travel Report","assets/report.png"),
                  //  _masterMenuText("Vehicle Distance Travel Report","assets/report.png"),
                  // // _masterMenuText("Vehicle Time Wise Distance Report","assets/report.png"),
                  //  //_masterMenuText("Frame Packet Report","assets/report.png"),
                  //  _masterMenuText("Frame Packet Grid View Report","assets/report.png"),
                  //  _masterMenuText("Data Packet Grid View Report","assets/report.png"),
                  //  _masterMenuText("Login Audio History Report","assets/report.png"),
                  //  _masterMenuText("Vehicle Status Report","assets/report.png"),
                  //  _masterMenuText("Vehicle Status Group By Report","assets/report.png"),
                  //  _masterMenuText("Vehicle Status Summary Report","assets/report.png"),
                ],
              )
              :const Divider(height: 0.01,color: Colors.white70,),
              reports?
              const Divider(height: 0.5)
                  :
               const Divider(height: 0.01,color: Colors.white70,),

              GestureDetector(
                onTap: () {
                  //print("help tapped");

                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child: help())));

                  // Navigator.of(context).pop();
                  //   var url = 'https://vtsnew.m-techinnovations.com/UserManual/VTS_UserManual.pdf';
                  //  launch(url, forceWebView: true);

                  /* PdfView(
                    controller: pdfController,
                  );*/
                  /* PDFView(
                    filePath: 'assets/pdf-test.pdf',
                  );
*/
                },
                child: ListTile(
                  leading:/* Image.asset(
                    'assets/help_icon.png',
                    height: 24,
                    width: 24,
                  ),*/


                  Icon(Icons.help_outline,size: 21,color:Colors.black45),
                  //MyColors.blackColorCode.withOpacity(),),

                  title: const Text(
                    "Help",
                    style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                ),
              ),
              const Divider(height: 0.5),
              GestureDetector(
                onTap: () async {
                  // _removedata(context);
                  Navigator.of(context).pop();

                 /* SharedPreferences sharedPreferences =
                      await SharedPreferences.getInstance();*/
                  // //print(sharedPreferences.getInt("UserID")!);
                  showDialog(
                      context: context,
                      builder: (BuildContext context) =>
                          _buildPopupDialogforLogout(
                              context));
                },
                child: ListTile(
                  leading: Image.asset(
                    'assets/logout_icon.png',
                    height: 24,
                    width: 24,
                  ),
                  title: const Text(
                    "Logout",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        color: MyColors.redColorCode),
                  ),
                ),
              ),
              const SizedBox(
                height: 48,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopupDialogforLogout(
      BuildContext context) {
    return new AlertDialog(
      // title: const Text('Popup example'),
      content: new Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            "Logout",
            style: TextStyle(
                fontSize: 20,
                color: MyColors.appDefaultColorCode,
                fontWeight: FontWeight.bold),
          ),
          SizedBox(
            height: 20,
          ),
          Text(
            "Are you sure you want to Logout VTS App?",
            style: TextStyle(fontSize: 18),
          ),
        ],
      ),
      actions: <Widget>[
        new TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          // textColor: Theme.of(context).primaryColor,
          child: const Text(
            'CANCEL',
            style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.normal,
            ),
          ),
        ),
        new TextButton(
          onPressed: () {
            Navigator.pop(context);
            updateLogout(
                    context,
                    "application",
                   vendorid,
                    branchid,
                    userId,
                    "123456789123456",
                    token)
                .then((value) =>
                    print("--------------${value.message}--------------"));

            Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => BlocProvider(
                      create: (context) {
                        return MainBloc(webService: WebService());
                      },
                      child: LoginScreen()),
                ),
                (Route<dynamic> route) => false);
          },
          // textColor: Theme.of(context).primaryColor,
          child: const Text(
            'CONFIRM',
            style: TextStyle(
              fontSize: 14.0,
              color: MyColors.orangeColorCode,
              fontWeight: FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  _masterMenuText(String title, String icon)
  {
    return Padding(
      padding: const EdgeInsets.only(left: 35.0, bottom: 12),
      child: Row(
        children: [
          icon == "assets/report.png"
              ? Icon(
                  Icons.insert_drive_file_outlined,
                  color: MyColors.text3greyColorCode,
                )
              : Image.asset(
                  icon,
                  height: 24,
                  width: 24,
                ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: const TextStyle(
                    fontWeight: FontWeight.normal, fontSize: 18),
              ),
            ),
          )
        ],
      ),
    );
    /*ListTile(
      leading: Image.asset(
        icon,
        height: 24,
        width: 24,
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.normal),
      ),
    );*/
  }

  _dividerLine() {
    return Container(
      height: 2,
      color: MyColors.driverColorCode,
    );
  }

  _removedata(BuildContext context) async {

    await storage.deleteAll();



    /*SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.remove("auth_token");
    sharedPreferences.remove("Username");
    sharedPreferences.remove("VendorId");
    sharedPreferences.remove("BranchId");
    sharedPreferences.remove("VendorName");
    sharedPreferences.remove("BranchName");
    sharedPreferences.remove("UserType");
    sharedPreferences.remove("userId");

    sharedPreferences.remove("LastLoginDateTime");*/
    // Navigator.pushAndRemoveUntil(
    //     context,
    //     MaterialPageRoute(
    //       builder: (context) =>
    //           BlocProvider(
    //               create: (context){
    //                 return MainBloc(webService: WebService());
    //               },
    //               child:LoginScreen()
    //           ),
    //
    //     ),
    //         (Route<dynamic> route) => false);

    /*Navigator.pushAndRemoveUntil(
         context,
         MaterialPageRoute(
           builder: (context) =>
               BlocProvider(
                 create: (context){
                   return MainBloc(webService: WebService());
                 },
                 child:LoginScreen(),
               ),
         ),
         ModalRoute.withName("/UserHome")
     );*/
  }
}

//
// class MenuDrawer {
//
//
//
//
//
// }







/*
import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/screen/home/home_screen.dart';
import 'package:flutter_vts/screen/master/alert/alert_master_screen.dart';
import 'package:flutter_vts/screen/master/branch_master/branch_master_screen.dart';
import 'package:flutter_vts/screen/master/device_master/device_master_screen.dart';
import 'package:flutter_vts/screen/master/driver_master/driver_master_screen.dart';
import 'package:flutter_vts/screen/master/subscription_master/subscription_master_screen.dart';
import 'package:flutter_vts/screen/master/vehicle_master/vehicle_master_screen.dart';
import 'package:flutter_vts/screen/master/vendor_master/vendor_master_screen.dart';
import 'package:flutter_vts/screen/profile/profile_screen.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
class MenuDrawer{

     getMenuDrawer(BuildContext context){
       return Drawer(
         // backgroundColor: MyColors.appDefaultColorCode,
         child: ListView(
           children: [
             DrawerHeader(
               decoration: BoxDecoration(
                 color: MyColors.blueColorCode,
               ),
               child: Center(
                   child: Row(
                     // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       Image.asset("assets/profile.png",width: 64,height: 63,),
                       Expanded(
                           child: Padding(
                             padding: const EdgeInsets.only(left: 10.0),
                             child: Column(
                               mainAxisAlignment: MainAxisAlignment.center,
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 Text('Techno',style: TextStyle(color: MyColors.whiteColorCode,fontSize: 20),),
                                 Padding(
                                   padding: const EdgeInsets.only(top:6.0),
                                   child: GestureDetector(
                                     onTap: (){
                                       */
/*Navigator.push(context,
                                           MaterialPageRoute(builder: (_) =>
                                               ProfileScreen()
                                           ));*//*

                                     },
                                       child: Text("View Profile",style: TextStyle(decoration: TextDecoration.underline,color: MyColors.linearGradientGrey2ColorCode),)),
                                 ),

                               ],
                             ),
                           )
                       ),
                       Container(
                         width: 46,
                         height: 46,
                         decoration: BoxDecoration(
                           color:Colors.grey[400],
                           shape: BoxShape.circle,
                         ),
                         child: Icon(Icons.close,size: 17,color: MyColors.whiteColorCode,),
                       ),
                     ],
                   )
               ),
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
                 Navigator.push(context,
                     MaterialPageRoute(builder: (_) =>
                         BlocProvider(
                             create: (context) {
                               return MainBloc(webService: WebService());
                             },
                             child: HomeScreen()
                         )
                     ));
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Dashbord",style: TextStyle(fontSize: 20,),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Live Tracking",style: TextStyle(fontSize: 20,),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Vehicle Status",style: TextStyle(fontSize: 20,),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Travel Summary",style: TextStyle(fontSize: 20,),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Alerts",style: TextStyle(fontSize: 20,),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Distance Summary Details",style: TextStyle(fontSize: 20,),),
               ),
             ),
            */
/* Container(
                    height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Notification",style: TextStyle(fontSize: 20),),
               ),
             ),*//*

             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Settings",style: TextStyle(fontSize: 20,),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Storage Summary",style: TextStyle(fontSize: 20,),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Vehicle Expiry (Deactive)",style: TextStyle(fontSize: 20),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Travel Details (Dolly)",style: TextStyle(fontSize: 20,),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             ExpansionTile(
               title: Text("Master",style: TextStyle(fontSize: 20),),
               children: <Widget>[
                 GestureDetector(
                   onTap: (){
                     Navigator.push(context,
                         MaterialPageRoute(builder: (_) =>
                             BlocProvider(
                                 create: (context) {
                                   return MainBloc(webService: WebService());
                                 },
                                 child: VendorMasterScreen()
                             )
                         ));
                   },
                   child:_masterMenuText("Vendor Master"),

                 ),
                 GestureDetector(
                   onTap: (){
                     Navigator.pop(context);
                     Navigator.push(context,
                         MaterialPageRoute(builder: (_) =>
                             BlocProvider(
                                 create: (context) {
                                   return MainBloc(webService: WebService());
                                 },
                                 child: BranchMasterScreen()
                             )
                         ));
                   },
                   child: _masterMenuText("Branch Master"),
                 ),
                 GestureDetector(
                   onTap: (){
                     Navigator.pop(context);
                     Navigator.push(context,
                         MaterialPageRoute(builder: (_) =>
                             BlocProvider(
                                 create: (context) {
                                   return MainBloc(webService: WebService());
                                 },
                                 child: DeviceMasterScreen()
                             )
                         ));
                   },
                   child:_masterMenuText("Device Master")
                 ),
                 GestureDetector(
                   onTap: (){
                     Navigator.pop(context);
                     Navigator.push(context,
                         MaterialPageRoute(builder: (_) =>
                             BlocProvider(
                                 create: (context) {
                                   return MainBloc(webService: WebService());
                                 },
                                 child: DriverMasterScreen()
                             )
                         ));
                   },
                   child:   _masterMenuText("Driver Entry Master"),
                 ),
                 GestureDetector(
                   onTap: (){
                     Navigator.pop(context);
                     Navigator.push(context,
                         MaterialPageRoute(builder: (_) =>
                             BlocProvider(
                                 create: (context) {
                                   return MainBloc(webService: WebService());
                                 },
                                 child: VehicleMasterScreen()
                             )
                         ));
                   },
                   child: _masterMenuText("Vehicle Entry Master"),
                 ),
                 GestureDetector(
                   onTap: (){
                     Navigator.pop(context);
                     Navigator.push(context,
                         MaterialPageRoute(builder: (_) =>
                             BlocProvider(
                                 create: (context) {
                                   return MainBloc(webService: WebService());
                                 },
                                 child: SubscriptionMasterScreen()
                             )
                         ));
                   },
                   child: _masterMenuText("Subscription Settings"),
                 ),
                 // _masterMenuText("Command Master"),
                 GestureDetector(
                   onTap: (){
                     Navigator.pop(context);
                     Navigator.push(context,
                         MaterialPageRoute(builder: (_) =>
                             BlocProvider(
                                 create: (context) {
                                   return MainBloc(webService: WebService());
                                 },
                                 child: AlertMasterScreen()
                             )
                         ));
                   },
                   child:_masterMenuText("Alert Master"),

                 )
               ],
             ),
             _dividerLine(),
             ExpansionTile(
               title: Text("Transaction",style: TextStyle(fontSize: 20),),
               children: <Widget>[
                 _masterMenuText("VTS Live"),
                 _masterMenuText("VTS History"),
                 _masterMenuText("VTS Master"),
                 _masterMenuText("VTS Get Direction"),
                 _masterMenuText("VTS Get Multiple Routes"),
                 _masterMenuText("VTS Route Define"),
                 _masterMenuText("Street View Side By Side"),
                 _masterMenuText("OTA Command Setting"),
                 _masterMenuText("Geofence Create"),
                 _masterMenuText("Point Of Interest Create"),
               ],
             ),
             _dividerLine(),
             ExpansionTile(
               title: Text("Utility",style: TextStyle(fontSize: 20),),
               children: <Widget>[
                 _masterMenuText("Create USer"),
                 _masterMenuText("Change Password"),
                 _masterMenuText("Reset Password"),
                 _masterMenuText("Menu Rights"),

               ],
             ),
             _dividerLine(),
             ExpansionTile(
               title: Text("Report",style: TextStyle(fontSize: 20),),
               children: <Widget>[
                 _masterMenuText("Device Master Report"),
                 _masterMenuText("Driver Report"),
                 _masterMenuText("Vehicle Report"),
                 _masterMenuText("Driver Wise Vehicle Assign"),
                 _masterMenuText("Vehicle Wise Over Speed Report"),
                 _masterMenuText("Data Wise Travel History Report"),
                 _masterMenuText("Time Wise Distance Travel Report"),
                 _masterMenuText("Vehicle Distance Travel Report"),
                 _masterMenuText("Vehicle Time Wise Distance Report"),
                 _masterMenuText("Frame Packet Report"),
                 _masterMenuText("Frame Packet Grid View Report"),
                 _masterMenuText("Data Packet Grid View Report"),
                 _masterMenuText("Login Audio History Report"),
                 _masterMenuText("Vehicle Status Report"),
                 _masterMenuText("Vehicle Status GRoup By Report"),
                 _masterMenuText("Vehicle Status Summary Report"),
               ],
             ),
             _dividerLine(),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Help",style: TextStyle(fontSize: 20),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),
             GestureDetector(
               onTap: (){
                 Navigator.of(context).pop();
               },
               child: Padding(
                 padding: const EdgeInsets.only(left: 20.0,top: 10,bottom: 10),
                 child: Text("Logout",style: TextStyle(fontSize: 20,),),
               ),
             ),
             Container(
               height: 2,
               color: MyColors.driverColorCode,
             ),

           ],
         ),
       );
     }


     _masterMenuText(String title){
       return Column(
         children: [
           Padding(
             padding: const EdgeInsets.only(top: 10.0,bottom: 10),
             child: Row(
               children: [
                 Padding(
                   padding: const EdgeInsets.only(left: 10.0,right: 8),
                   child: Icon(Icons.account_circle_outlined),
                 ),
                 Expanded(
                     child: Text(title,maxLines: 1,overflow:TextOverflow.ellipsis,style: TextStyle(fontSize: 20),)
                 ),
               ],
             ),
           ),
           _dividerLine()
         ],
       );
     }

     _dividerLine(){
       return Container(
         height: 2,
         color: MyColors.driverColorCode,
       );
     }

}*/
