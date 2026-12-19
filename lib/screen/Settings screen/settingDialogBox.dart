import 'package:flutter/material.dart';
import 'package:flutter_vts/screen/transctions/point_of_interest/create_point_of_interest_screen.dart';
import 'package:flutter_vts/screen/transctions/point_of_interest/point_of_interest_screen.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:lottie/lottie.dart';

import '../../../bloc/main_bloc.dart';
import '../../../service/web_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
class SettingDialogBox{

  popUp(BuildContext context,String title){
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(20.0)), //this right here
            child: Container(
              height: 300,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    /*Lottie.network(
                        'https://assets7.lottiefiles.com/packages/lf20_dp4jvfth.json',width: 115,height: 115),*/
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0,bottom: 10),
                      child: Text(title,textAlign:TextAlign.center ,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18),),
                    ),
                   /* ElevatedButton(
                      onPressed: () {
                        //print("exist");
                         Navigator.of(context).pop();

                      },

                      child: Text(
                        "Close",
                        style: TextStyle(fontSize:18,color: MyColors.whiteColorCode),
                      ),
                     // color:MyColors.blueColorCode,
                    )*/

                    GestureDetector(
                      onTap: (){

                      },
                      child: Text(
                      "Close",
                      style: TextStyle(fontSize:18,color: MyColors.blackColorCode),
                        textAlign: TextAlign.right,
                    ),
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }
}
