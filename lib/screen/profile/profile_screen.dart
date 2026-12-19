import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/model/login/login_response.dart';
import 'package:flutter_vts/screen/Settings%20screen/setting_screen.dart';
import 'package:flutter_vts/screen/change_password/change_old_password.dart';
import 'package:flutter_vts/screen/login/login_screen.dart';
import 'package:flutter_vts/screen/profile/profile_detail/profile_detail_screen.dart';
import 'package:flutter_vts/screen/vehicle_history_status/help.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
 // late  SharedPreferences sharedPreferences;


  //sharedPreferences=SharedPreferences.getInstance();
  late String Name=" ";
  late String Name1="";
  late String token = "";
  //late SharedPreferences sharedPreferences;
  late String userName = "";
  late String vendorName = "", branchName = "", userType = "";
  late int branchid = 0, vendorid = 0,userId=0;
//  getData();
  final storage = FlutterSecureStorage();


  @override
  void initState() {
     getData();

  }
  getData()async {
  /*  sharedPreferences = await SharedPreferences.getInstance();

    if(sharedPreferences.getString("Username")!=null){
      Name=sharedPreferences.getString("Username")!;
    }*/

    String? userNamee = await storage.read(key: 'Username');
    Name=userNamee!;
    setState(() {
      Name1= Name;
    });

    Name1=Name;


    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print(("token--**********---- ${token}");


    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? userIdd = await storage.read(key: 'UserID');
    userId=int.parse(userIdd!);

    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);


    String? vendorNamee = await storage.read(key: 'VendorName');
    vendorName=vendorNamee!;


    String? branchNamee = await storage.read(key: 'BranchName');
    branchName=branchNamee!;


    String? userTypee = await storage.read(key: 'UserType');
    userType=userTypee!;


    ////print(("getdata Called... ProfileScreen");
    // //print(("getdata Called... ProfileScreen Name1"+Name1);

    // //print(("getdata Called... ProfileScreen userName"+Name);
  }
  @override
  Widget build(BuildContext context) {
   // getData();
    return Scaffold(
      key: _scaffoldKey,
      // drawer: MenuDrawer().getMenuDrawer(context),
      // endDrawer: MenuDrawer().getMenuDrawer(context) ,
      appBar: CustomAppBar().getCustomAppBar("VTSGPS",_scaffoldKey,0,context),
      body: _profile(),
    );
  }
  Future<LoginResponse> updateLogout(
      BuildContext context,
      String menuCaption,
      int vendorSrNo,
      int branchsrno,
      int userId,
      String sessionId,
      String token) async {
    //print((Constant.updatelogoutUrl);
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
    //print((response.body);

    if (response.statusCode == 200) {
      _removedata(context);
    } else {
      Fluttertoast.showToast(
        msg: "logout failed",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
    }
    return LoginResponse.fromJson(jsonDecode(response.body));
  }

  _removedata(BuildContext context) async {

    await storage.deleteAll();

   /* SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences.remove("auth_token");
    sharedPreferences.remove("Username");
    sharedPreferences.remove("VendorId");
    sharedPreferences.remove("BranchId");
    sharedPreferences.remove("VendorName");
    sharedPreferences.remove("BranchName");
    sharedPreferences.remove("UserType");
    sharedPreferences.remove("userId");

    sharedPreferences.remove("LastLoginDateTime");*/


    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    //print(("After Remove--------->>>>>>>>> ${token}");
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
                print("--------------${value.message}--------------")
              //  print("--------------${value.message}--------------")

            );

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
  _profile(){
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 20.0,bottom: 10),
                child: Image.asset("assets/profile.png",width: 116,height: 116,),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Text("${Name1}"
                  ,
                  style: TextStyle(fontSize: 25,fontWeight: FontWeight.bold),),
              ),
              GestureDetector(
                onTap: (){
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BlocProvider(
                              create: (context) {
                                return MainBloc(webService: WebService());
                              },
                              child: ProfileDetailScreen()))
                  );
                },
                child:_profileDetail("View Profile Details",1) ,
              ),
              _profileDetail("Change Password",2),
              _profileDetail("Help Center",3),
              _profileDetail("Logout",4),
            ],
          ),
        ),
      ),
    );
  }

  _profileDetail(String title,int flag){
    return GestureDetector(
      onTap: () async {
        if(flag==1){
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => BlocProvider(
                      create: (context) {
                        return MainBloc(webService: WebService());
                      },
                      child: ProfileDetailScreen()))
          );
        }

        if(flag==2){
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => BlocProvider(
                      create: (context) {
                        return MainBloc(webService: WebService());
                      },
                      child: ChangeOldPasswordScreen()))
          );
        }
        if(flag==4){
       //   print("logout clicked");
          //GestureDetector(
          //onTap: () async {
          // _removedata(context);
          // Navigator.of(context).pop();
      //    print("logout clicked...........");

          //     Future<SharedPreferences> sharedPreferences =
          //     SharedPreferences.getInstance();
         // sharedPreferences = await SharedPreferences.getInstance() ;
          // print(sharedPreferences.getInt("UserID")!);
          showDialog(
              context: context,
              builder: (BuildContext context) =>
                  _buildPopupDialogforLogout(
                      context));
          //  }
          //  );



        }

        if(flag==3){
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => BlocProvider(
                      create: (context) {
                        return MainBloc(webService: WebService());
                      },
                      child: help()))
          );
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
}
//WK+0PZxDRt6uTs2VeQaBcA==
//WK+0PZxDRt6uTs2VeQaBcA==