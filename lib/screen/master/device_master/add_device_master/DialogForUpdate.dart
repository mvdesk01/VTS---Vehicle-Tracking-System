import 'package:flutter/material.dart';
import 'package:flutter_vts/screen/master/branch_master/branch_master_screen.dart';
import 'package:flutter_vts/screen/master/device_master/device_master_screen.dart';
import 'package:flutter_vts/screen/master/driver_master/driver_master_screen.dart';
import 'package:flutter_vts/screen/master/subscription_master/subscription_master_screen.dart';
import 'package:flutter_vts/screen/master/vehicle_entry_master_screen.dart';
import 'package:flutter_vts/screen/master/vehicle_master/vehicle_master_screen.dart';
import 'package:flutter_vts/screen/master/vendor_master/vendor_master_screen.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_vts/service/web_service.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../alert/alert_master_screen.dart';


class DialogForUpdate{

  popUp(BuildContext context,String title,String id){
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(20.0)), //this right here
            child: Container(
              height: 250,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Lottie.network(
                        'https://assets7.lottiefiles.com/packages/lf20_dp4jvfth.json',width: 115,height: 115),
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0,bottom: 10),
                      child: Text(title,textAlign:TextAlign.center ,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18),),
                    ),
                    MaterialButton(
                      onPressed: () {
                        //print(("exist");
                        if(id=="3"){
                          Navigator.of(context).pop();
                          Navigator.pop(context, true);
                          int count = 1;
                          Navigator.of(context).popUntil((_) => count-- <= 0);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BlocProvider(
                                      create: (context) {
                                        return MainBloc(webService: WebService());
                                      },
                                      child: DeviceMasterScreen())));
                        }
                        else if(id=="1"){
                          //print(("id==1");
                          Navigator.of(context).pop();
                          Navigator.pop(context, true);
                          int count = 2;

                          Navigator.of(context).popUntil((_) => count-- <= 0);

                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BlocProvider(
                                      create: (context) {
                                        return MainBloc(webService: WebService());
                                      },
                                      child: VendorMasterScreen())));

                        }
                        else if(id=="2"){
                          //print(("id==2");
                          Navigator.of(context).pop();
                          Navigator.pop(context, true);
                          int count = 1;

                          Navigator.of(context).popUntil((_) => count-- <= 0);

                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BlocProvider(
                                      create: (context) {
                                        return MainBloc(webService: WebService());
                                      },
                                      child: BranchMasterScreen())));
                        }
                        else if(id=="4"){
                          //print(("id==4");
                          Navigator.of(context).pop();
                          Navigator.pop(context, true);
                          int count = 1;

                          Navigator.of(context).popUntil((_) => count-- <= 0);

                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BlocProvider(
                                      create: (context) {
                                        return MainBloc(webService: WebService());
                                      },
                                      child: DriverMasterScreen())));
                        }

                        else if(id=="5"){
                          //print(("id==5");
                          Navigator.of(context).pop();
                          Navigator.pop(context, true);
                          int count = 1;

                          Navigator.of(context).popUntil((_) => count-- <= 0);

                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BlocProvider(
                                      create: (context) {
                                        return MainBloc(webService: WebService());
                                      },
                                      child: VehicleMasterScreen())));
                        }
                        else if(id=="6"){
                          //print(("id==6");
                          Navigator.of(context).pop();
                          Navigator.pop(context, true);
                          int count = 1;

                          Navigator.of(context).popUntil((_) => count-- <= 0);

                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BlocProvider(
                                      create: (context) {
                                        return MainBloc(webService: WebService());
                                      },
                                      child: SubscriptionMasterScreen())));
                        }
                        else if(id=="7"){
                          //print(("id==7");
                          Navigator.of(context).pop();
                          Navigator.pop(context, true);
                          int count = 1;

                          Navigator.of(context).popUntil((_) => count-- <= 0);

                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BlocProvider(
                                      create: (context) {
                                        return MainBloc(webService: WebService());
                                      },
                                      child: AlertMasterScreen())));
                        }
                        else{

                        }

                      },
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10))
                      ),
                      child: Text(
                        "Done",
                        style: TextStyle(fontSize:18,color: MyColors.whiteColorCode),
                      ),
                      color:MyColors.blueColorCode,
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }
}
