import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/screen/InactivityManager.dart';
import 'package:flutter_vts/screen/notification/notification_screen.dart';
import 'package:flutter_vts/screen/profile/profile_detail/profile_detail_screen.dart';
import 'package:flutter_vts/screen/vehicle_history_status/help.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import  'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

//import '../help.dart';
import '../master/alert/alert_master_screen.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  _SettingScreenState createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  bool isSwitched = false;
  bool isvehicleswitche=false;
  bool isLabel = false;
// static late SharedPreferences sharedPreferences;

  final storage = FlutterSecureStorage();


  @override
  void initState(){

    setdata();

  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      // drawer: MenuDrawer().getMenuDrawer(context),
      // endDrawer: MenuDrawer().getMenuDrawer(context) ,
      appBar: CustomAppBar().getCustomAppBar("Settings",_scaffoldKey,0,context),
      body: _profile(),
    );
  }
  setdata() async {


    /*sharedPreferences = await SharedPreferences.getInstance();
    //if(await sharedPreferences.setBool("isSwitched", isSwitched)!);
    if (sharedPreferences.getBool("DashBoard") != null) {
      setState(() {
        isLabel = sharedPreferences.getBool("DashBoard")!;
      });
      //print("Setting Screen dashboard-----------"+isLabel.toString());

    }*/
    String? dashboardd = await storage.read(key: 'DashBoard');

    if(dashboardd=="true")
      {
        isLabel=true;
      }
    else if(dashboardd=="false")
      {
        isLabel=false;

      }
    //print("Setting Screen dashboard-----------"+isLabel.toString());
    String? liveTracking = await storage.read(key: 'LiveTracking');

    if(liveTracking=="true")
    {
      isSwitched=true;
    }
    else if(liveTracking=="false")
    {
      isSwitched=false;

    }
    //print("Setting Screen LiveTracling-----------"+isSwitched.toString());
    String? vehicleStatus = await storage.read(key: 'VehicleStatus');

    if(vehicleStatus=="true")
    {
      isvehicleswitche=true;
    }
    else if(vehicleStatus=="false")
    {
      isvehicleswitche=false;

    }
    //print("Setting Screen vehicleStatus-----------"+isvehicleswitche.toString());

 /*   if (sharedPreferences.getBool("LiveTracking") != null) {
      setState(() {
        isSwitched = sharedPreferences.getBool("LiveTracking")!;
      });

      //print("Setting Screen LiveTracling-----------"+isSwitched.toString());
    }

    if (sharedPreferences.getBool("VehicleStatus") != null) {
      setState(() {
        isvehicleswitche = sharedPreferences.getBool("VehicleStatus")!;
      });
      //print("Setting Screen vehicleStatus-----------"+isvehicleswitche.toString());

    }*/






  }
  _profile(){
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Padding(
            //   padding: const EdgeInsets.only(top: 20.0,bottom: 10),
            //   child: Image.asset("assets/profile.png",width: 116,height: 116,),
            // ),
            // Padding(
            //   padding: const EdgeInsets.only(bottom: 20.0),
            //   child: Text("Techno",style: TextStyle(fontSize: 25,fontWeight: FontWeight.bold),),
            // ),
            GestureDetector(
              onTap: (){
                // Navigator.push(
                //     context,
                //     MaterialPageRoute(
                //         builder: (_) => BlocProvider(
                //             create: (context) {
                //               return MainBloc(webService: WebService());
                //             },
                //             child: ProfileDetailScreen()))
                // );
              },
              child:_profileDetail("Start Up Screen",1) ,
            ),
            _profileDetail("Alerts",2),
        //    _profileDetail("Map Setting",3),
            _profileDetail("Support/Help",4),
            _profileDetail(" Inactivity TimeOut ",5),
          ],
        ),
      ),
    );
  }

  _profileDetail(String title,int flag){
    return GestureDetector(
      onTap: (){
        if(flag==1){
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return

                StatefulBuilder(builder: (context,setState){
                  return SimpleDialog(
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(20.0)),
                    title:const Text('Start Up Screen'),
                    children: <Widget>[
                      Column(
                        children: [
                          Row(
                            children: [
                              Expanded(

                                  child: Text(
                                    " DashBoard",
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                                  )),
                              Switch(
                                value: isLabel,
                                onChanged: (value) async {
                                  setState(() {
                                    isLabel = value;
                                    isSwitched=false;
                                    isvehicleswitche=false;


                                  });
                                  await storage.write(key: 'DashBoard', value:isLabel.toString());
                                  await storage.write(key: 'LiveTracking', value:isSwitched.toString());
                                  await storage.write(key: 'VehicleStatus', value:isvehicleswitche.toString());

                                 /* sharedPreferences.setBool("DashBoard", isLabel);
                                  sharedPreferences.setBool("LiveTracking", isSwitched);
                                  sharedPreferences.setBool("VehicleStatus", isvehicleswitche);*/
                                  //print("DashBoard-------"+isLabel.toString());
                                  //print("LiveTracking-------"+isSwitched.toString());
                                  //print("vehiclestatus-------"+isvehicleswitche.toString());
                                },
                                activeTrackColor: MyColors.skyblueColorCode,
                                activeColor: MyColors.blueColorCode,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                  child: Text(
                                    " Live Tracking",
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                                  )),
                              Switch(
                                value: isSwitched,
                                onChanged: (value) async {
                                  setState(()  {
                                    isSwitched = value;
                                    //print(" Live Tracking"+isSwitched.toString());
                                    isLabel=false;
                                    isvehicleswitche=false;
                                 /*   sharedPreferences.setBool("DashBoard", isLabel);
                                    sharedPreferences.setBool("LiveTracking", isSwitched);
                                    sharedPreferences.setBool("VehicleStatus", isvehicleswitche);
                                    //print("DashBoard-------"+isLabel.toString());
                                    //print("LiveTracking-------"+isSwitched.toString());
                                    //print("vehiclestatus-------"+isvehicleswitche.toString());*/
                                  });

                                  await storage.write(key: 'DashBoard', value:isLabel.toString());
                                  await storage.write(key: 'LiveTracking', value:isSwitched.toString());
                                  await storage.write(key: 'VehicleStatus', value:isvehicleswitche.toString());

                                  /* sharedPreferences.setBool("DashBoard", isLabel);
                                  sharedPreferences.setBool("LiveTracking", isSwitched);
                                  sharedPreferences.setBool("VehicleStatus", isvehicleswitche);*/
                                  //print("DashBoard-------"+isLabel.toString());
                                  //print("LiveTracking-------"+isSwitched.toString());
                                  //print("vehiclestatus-------"+isvehicleswitche.toString());

                                },
                                activeTrackColor: MyColors.skyblueColorCode,
                                activeColor: MyColors.blueColorCode,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                  child: Text(
                                    " Vehicle Status",
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
                                  )),
                              Switch(
                                value: isvehicleswitche,
                                onChanged: (value) async {
                                  setState(() {
                                    isvehicleswitche = value;
                                    //print(isvehicleswitche);
                                    isLabel=false;
                                    isSwitched=false;
                                 /*   sharedPreferences.setBool("DashBoard", isLabel);
                                    sharedPreferences.setBool("LiveTracking", isSwitched);
                                    sharedPreferences.setBool("VehicleStatus", isvehicleswitche);
                                    //print("DashBoard-------"+isLabel.toString());
                                    //print("LiveTracking-------"+isSwitched.toString());
                                    //print("vehiclestatus-------"+isvehicleswitche.toString());*/
                                  });

                                  await storage.write(key: 'DashBoard', value:isLabel.toString());
                                  await storage.write(key: 'LiveTracking', value:isSwitched.toString());
                                  await storage.write(key: 'VehicleStatus', value:isvehicleswitche.toString());

                                  /* sharedPreferences.setBool("DashBoard", isLabel);
                                  sharedPreferences.setBool("LiveTracking", isSwitched);
                                  sharedPreferences.setBool("VehicleStatus", isvehicleswitche);*/
                                  //print("DashBoard-------"+isLabel.toString());
                                  //print("LiveTracking-------"+isSwitched.toString());
                                  //print("vehiclestatus-------"+isvehicleswitche.toString());
                                },
                                activeTrackColor: MyColors.skyblueColorCode,
                                activeColor: MyColors.blueColorCode,
                              ),
                            ],
                          ),
                          /*Row(
                          children: [
                            Expanded(
                                child: Text(
                                  "Dashboard",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                )),
                            Switch(
                              value: isSwitched,
                              onChanged: (value) {
                                setState(() {
                                  isSwitched = value;
                                  //print(isSwitched);
                                });


                              },
                              activeTrackColor: MyColors.skyblueColorCode,
                              activeColor: MyColors.blueColorCode,
                            ),
                          ],
                        ),*/
                          /* Row(
                          children: [

                            Expanded(
                                child: Text(
                                  "Live tracking",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                )),
                            Switch(

                              value: isLiveSwitched,
                              onChanged: (value) {
                                setState(() {
                                  isLiveSwitched = value;
                                  //print(isLiveSwitched);
                                });
                              },
                              activeTrackColor: Colors.lightGreenAccent,
                              activeColor: Colors.green,
                            ),
                          ],
                        ),
                        Row(
                          children: [

                            Expanded(
                                child: Text(
                                  "Vehicle Status",
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                )),
                            Switch(

                              value: isvehicleswitche,
                              onChanged: (value) {
                                setState(() {
                                  isvehicleswitche = value;
                                  //print(isvehicleswitche);
                                });
                              },
                              activeTrackColor: Colors.lightGreenAccent,
                              activeColor: Colors.green,
                            ),
                          ],
                        ),*/
                        ],
                      )



                    ],
                  );
                });


            },
          );
          // Navigator.push(
          //     context,
          //     MaterialPageRoute(
          //         builder: (_) => BlocProvider(
          //             create: (context) {
          //               return MainBloc(webService: WebService());
          //             },
          //             child: ProfileDetailScreen()))
          // );
        }
        else
        if(flag==4){
          //print("help tapped");

         // Navigator.pop(context);
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => BlocProvider(
                      create: (context) {
                        return MainBloc(webService: WebService());
                      },
                      child: help())));
        }
        else
        if(flag==2){
          Navigator.pop(context);
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => BlocProvider(
                      create: (context) {
                        return MainBloc(webService: WebService());
                      },
                      child: NotificationScreen(isappbar: true))));
        }
        else
        if(flag==5){
          showInactivityTimeoutDialog3(context);
        }


        // Navigator.pushReplacement(context,
        //     MaterialPageRoute(builder: (context) => ProfileDetailScreen()));
      },
      child: Card(
        margin: EdgeInsets.only(top:15),
        shape: RoundedRectangleBorder(
          side: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Container(
            padding: EdgeInsets.only(top:15,left:14,right:14,bottom: 15),
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,style: TextStyle(fontSize: 16),),
                Icon(Icons.arrow_forward_ios_sharp,color: MyColors.textColorCode,)
              ],
            )
        ),
      ),
    );
  }



  void showInactivityTimeoutDialog3(BuildContext context) {
    int selectedValue = 1;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Text(
            ' Please Select Inactivity Timeout In Minutes ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Container with fixed width for DropdownButton
                  Container(
                    width: 150, // Set a fixed width here
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.blueAccent, width: 1.5),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: selectedValue,
                        onChanged: (int? newValue) {
                          setState(() {
                            selectedValue = newValue!;
                          });
                        },
                        items: List.generate(
                          20,
                              (index) => DropdownMenuItem<int>(
                            value: index + 1,
                            child: Text('${index + 1}'),
                          ),
                        ),
                        icon: Icon(Icons.arrow_drop_down, color: Colors.blueAccent),
                        isExpanded: true, // Make DropdownButton expand to fit its container
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          actions: <Widget>[
            // Centered Row with Cancel and OK buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // OK Button
                TextButton(
                  onPressed: () async {
                    // Print or use the selected value
                    //print('Selected timeout: $selectedValue');

                     // sharedPreferences.setInt("InactivityTimeOut", selectedValue*60);

                      await storage.write(key: 'InactivityTimeOut', value:selectedValue.toString());





                    InactivityManager().getData();

                    Navigator.of(context).pop(); // Close the dialog
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.blue,
                   // primary: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 16),
                // Cancel Button
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close the dialog
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.blue,
                   // primary: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
               // Space between Cancel and OK buttons

              ],
            ),
          ],
        );
      },
    );
  }

}
