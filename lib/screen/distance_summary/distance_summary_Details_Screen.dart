import 'package:flutter/material.dart';
import 'package:flutter_vts/util/custom_app_bar.dart';
import 'package:flutter_vts/util/menu_drawer.dart';
class DistanceSummaryDetailsScreen extends StatefulWidget {
  String vehicleName;
  String fromTime;
  String todate;
  String toTime;
  String fromdate;
  String imei;

  DistanceSummaryDetailsScreen(
  {
      required this.vehicleName,
      required this.fromTime,
      required  this.todate,
      required  this.toTime,
      required this.fromdate,
     required  this.imei}
  );

  @override
  _DistanceSummaryDetailsScreenState createState() => _DistanceSummaryDetailsScreenState();
}
class _DistanceSummaryDetailsScreenState extends State<DistanceSummaryDetailsScreen> {


  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  late String vehicleName=widget.vehicleName;
  late String fromTime=widget.fromTime;
  late String todate=widget.todate;
  late String toTime=widget.toTime;
  late String fromdate=widget.fromdate;
  late String imei=widget.imei;



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //drawer: MenuDrawer(),
      appBar: CustomAppBar()
          .getCustomAppBar("${vehicleName}", _scaffoldKey, 8, context),
      body: _vehicleStatus(),
    );
  }

  _vehicleStatus() {

 // print("fromTime---"+fromTime.toString());
//  print("todate---"+todate.toString());
//  print("toTime---"+toTime.toString());
//  print("fromdate---"+fromdate.toString());
//  print("imei---"+imei.toString());

  }

}