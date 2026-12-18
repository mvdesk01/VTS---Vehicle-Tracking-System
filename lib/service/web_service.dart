import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/main.dart';
import 'package:flutter_vts/model/Forgotpassword/Updatepassword_request.dart';
import 'package:flutter_vts/model/alert/add_alert_master_requesy.dart';
import 'package:flutter_vts/model/alert/add_alert_master_response.dart';
import 'package:flutter_vts/model/alert/all_alert_master_response.dart';
import 'package:flutter_vts/model/device/Errors.dart';
import 'package:flutter_vts/model/mapkey/GoogleMapKey.dart';
import 'package:flutter_vts/screen/HttpClientManager.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_vts/model/alert/search_alert_master_screen.dart';
import 'package:flutter_vts/model/alert_notification/alert_notification_response.dart';
import 'package:flutter_vts/model/alert_notification/date_wise_search_alert_notification_response.dart';
import 'package:flutter_vts/model/alert_notification/fill_alert_notification_vehicle_response.dart';
import 'package:flutter_vts/model/alert_notification/filter_alert_notification_response.dart';
import 'package:flutter_vts/model/alert_notification/search_alert_notification_response.dart';
import 'package:flutter_vts/model/analytic_report/analytic_report_by_id_detail_response.dart';
import 'package:flutter_vts/model/analytic_report/analytic_report_click_response.dart';
import 'package:flutter_vts/model/analytic_report/search_analytic_report_status_click_response.dart';
import 'package:flutter_vts/model/assign_menu_rights_request.dart';
import 'package:flutter_vts/model/branch/add_branch_request.dart';
import 'package:flutter_vts/model/branch/add_branch_response.dart';
import 'package:flutter_vts/model/branch/all_branch_master_response.dart';
import 'package:flutter_vts/model/branch/branch_name_response.dart';
import 'package:flutter_vts/model/branch/edit_branch_response.dart';
import 'package:flutter_vts/model/branch/search_branch_response.dart';
import 'package:flutter_vts/model/changePassword/changepassword_request.dart';
import 'package:flutter_vts/model/changePassword/changepassword_response.dart';
import 'package:flutter_vts/model/dashbord/dashboard_response.dart';
import 'package:flutter_vts/model/date_wise_travel_history/date_wise_drivercode.dart';
import 'package:flutter_vts/model/device/add_device_request.dart';
import 'package:flutter_vts/model/device/add_device_response.dart';
import 'package:flutter_vts/model/device/device_master_response.dart';
import 'package:flutter_vts/model/device/edit_device_response.dart';
import 'package:flutter_vts/model/device/search_device_response.dart';
import 'package:flutter_vts/model/device_master/filtersearch.dart';
import 'package:flutter_vts/model/distanceSummary/distance_summary_filter.dart';
import 'package:flutter_vts/model/driver/add_driver_master_request.dart';
import 'package:flutter_vts/model/driver/add_driver_master_response.dart';
import 'package:flutter_vts/model/driver/all_driver_master_response.dart';
import 'package:flutter_vts/model/driver/search_driver_master_response.dart';
import 'package:flutter_vts/model/geofence/get_geofence_create_details_response.dart';
import 'package:flutter_vts/model/geofence/search_geofence_create_response.dart';
import 'package:flutter_vts/model/live/AlertNotification.dart';
import 'package:flutter_vts/model/live/VtsLivePoi.dart';
import 'package:flutter_vts/model/live/live_tracking_filter_response.dart';
import 'package:flutter_vts/model/live/live_tracking_response.dart';
import 'package:flutter_vts/model/live/start_location_response.dart';
import 'package:flutter_vts/model/live/vehicle_status_with_count_response.dart';
import 'package:flutter_vts/model/live/vts_live_geo_response.dart';
import 'package:flutter_vts/model/login/CheckAssignMenuRights.dart';
import 'package:flutter_vts/model/login/check_forget_password_user_response.dart';
import 'package:flutter_vts/model/login/forget_password_request.dart';
import 'package:flutter_vts/model/report/SearchFramepacketgrid.dart';
import 'package:flutter_vts/model/report/date_and_timewise_travel.dart';
import 'package:flutter_vts/model/report/frame_filter.dart';
import 'package:flutter_vts/model/report/vehicle_status_group.dart';
import 'package:flutter_vts/model/report/vehicle_summary_filter.dart';
import 'package:flutter_vts/model/serial_number/serial_number_response.dart';
import 'package:flutter_vts/model/subscription/add_subscription_request.dart';
import 'package:flutter_vts/model/subscription/edit_subscription_resquest.dart';
import 'package:flutter_vts/model/subscription/subscription_master_response.dart';
import 'package:flutter_vts/model/travel_summary/Travelsummaryfiltersearch.dart';
import 'package:flutter_vts/model/travel_summary/travel_summary_filter.dart';
import 'package:flutter_vts/model/travel_summary/travel_summary_search.dart';
import 'package:flutter_vts/model/user/create_user/add_created_user_response.dart';
import 'package:flutter_vts/model/user/create_user/add_user_request.dart';
import 'package:flutter_vts/model/user/create_user/get_all_create_user_response.dart';
import 'package:flutter_vts/model/user/create_user/search_created_user_response.dart';
import 'package:flutter_vts/model/vehicle/add_vehicle_request.dart';
import 'package:flutter_vts/model/vehicle/all_vehicle_detail_response.dart';
import 'package:flutter_vts/model/login/login_response.dart';
import 'package:flutter_vts/model/vehicle/edit_vehicle_request.dart';
import 'package:flutter_vts/model/vehicle/search_vehicle_response.dart';
import 'package:flutter_vts/model/vehicle/vehicle_fill_response.dart';
import 'package:flutter_vts/model/vehicle_history/vehicle_history_filter_response.dart';
import 'package:flutter_vts/model/vehicle_master/Vehiclemaster.dart';
import 'package:flutter_vts/model/vendor/add_new_vendor_response.dart';
import 'package:flutter_vts/model/vendor/all_vendor_detail_response.dart';
import 'package:flutter_vts/model/vendor/edit_vendor_response.dart';
import 'package:flutter_vts/model/vendor/request/add_new_vendor_request.dart';
import 'package:flutter_vts/model/vendor/request/edit_vendor_request.dart';
import 'package:flutter_vts/model/vendor/search_vendor_response.dart';
import 'package:flutter_vts/screen/live_tracking_screen.dart';
import 'package:flutter_vts/screen/master/vendor_master/vendor_name_response.dart';
import 'package:flutter_vts/screen/profile/profile_detail/profile_detail_screen.dart';
import 'package:flutter_vts/screen/report/driver_wise_vehicle_assign.dart';
import 'package:flutter_vts/screen/travel_summary/travel_summary_screen.dart';
import 'package:flutter_vts/util/constant.dart';
import 'package:http/http.dart' as http;
import '../model/Driver_Master/driver_master.dart';
import '../model/Driver_Master/driver_master_drivercode.dart';
import '../model/Driver_Master/drivermasterfiltersearch.dart';
import '../model/Driver_Master/search_driver_master_report_response.dart';
import '../model/Forgotpassword/Forgotpassword.dart';
import '../model/Timewisetravelhistory.dart';
import '../model/VehicleExpiry/Getallvehicleexpiry.dart';
import '../model/VehicleExpiry/Searchvehicleexpiry.dart';
import '../model/VehicleExpiry/filtersearchvehicleexpiry.dart';
import '../model/VehicleExpiry/filtervehicleExpiry.dart';
import '../model/alert/BranchResponse.dart';
import '../model/alert_notification/AlertFiltersearchmodel.dart';
import '../model/date_wise_travel_history/date_wise_travel_filter.dart';
import '../model/date_wise_travel_history/date_wise_travel_history.dart';
import '../model/date_wise_travel_history/date_wise_travelfiltersearch.dart';
import '../model/date_wise_travel_history/search_datewise_travel_history_response.dart';
import '../model/device_master/get_device_master_report.dart';
import '../model/device_master/search_device_master_report.dart';
import '../model/distanceSummary/distance_summary_search.dart';
import '../model/distanceSummary/distancesummary_entity.dart';
import '../model/driver_wise_vehicle_assign/driver_wise_drivercode.dart';
import '../model/driver_wise_vehicle_assign/driver_wise_vehicle_assign.dart';
import '../model/driver_wise_vehicle_assign/driver_wise_vehicle_filter.dart';
import '../model/driver_wise_vehicle_assign/driverwisevafiltersearch.dart';
import '../model/driver_wise_vehicle_assign/search_driver_vehicle_assign.dart';
import '../model/getgeofence/getroute_name_list.dart';
import '../model/getgeofence/routes_detail_routename.dart';
import '../model/live/nextlocation_imei.dart';
import '../model/live/startlocation_imei.dart';
import '../model/point_of_interest/create_point_of_interest.dart';
import '../model/point_of_interest/dropdown_point_of_interest.dart';
import '../model/point_of_interest/poi_post.dart';
import '../model/point_of_interest/poi_type.dart';
import '../model/point_of_interest/search_point_of_interest.dart';
import '../model/report/FramePacketFilterdatapacketModel.dart';
import '../model/report/FramepackethealthModel.dart';
import '../model/report/FramepacketotaModel.dart';
import '../model/report/FrampacketemrModel.dart';
import '../model/report/Frampacketfiltersearchemrpacket.dart';
import '../model/report/Frampacketfiltersearchhealthpacket.dart';
import '../model/report/Frampacketfiltersearchloginpacket.dart';
import '../model/report/Frampacketfiltersearchotapacket.dart';
import '../model/report/date_and_timewise_filter.dart';
import '../model/report/date_and_timewise_filtersearch.dart';
import '../model/report/date_and_timewise_search.dart';
import '../model/report/dateandtimewisedrivercode.dart';
import '../model/report/device_master_filter.dart';
import '../model/report/device_master_filter_drivercode.dart';
import '../model/report/device_master_report.dart';
import '../model/Driver_Master/driver_master_filter.dart';
import '../model/report/emrfiltersearchgridview.dart';
import '../model/report/emrpacketgridviewModel.dart';
import '../model/report/frame_filtersearch.dart';
import '../model/report/frame_grid_filter.dart';
import '../model/report/frame_packet_drivercode.dart';
import '../model/report/frame_packet_report_response.dart';
import '../model/report/frame_packetgrid_drivercode.dart';
import '../model/report/frame_packetoption_grid.dart';
import '../model/report/framegrid_filtersearch.dart';
import '../model/report/framepacketgrid.dart';
import '../model/report/healthfiltersearchgridview.dart';
import '../model/report/healthpacketgridviewModel.dart';
import '../model/report/loginfiltersearchgridview.dart';
import '../model/report/loginpacketgridviewModel.dart';
import '../model/report/otafiltersearchgridview.dart';
import '../model/report/otapacketgridviewModel.dart';
import '../model/report/over_speed_report_response.dart';
import '../model/report/overspeed_filter.dart';
import '../model/report/overspeed_filtersearch.dart';
import '../model/report/overspeed_vehicle_filter.dart';
import '../model/report/search_driverwise_veh_rpt.dart';
import '../model/report/search_frame_packet_report_response.dart';
//import '../model/report/search_frame_pckt_grid_response.dart';
import '../model/report/search_frame_pckt_report.dart';
import '../model/report/search_overspeed_response.dart';
import '../model/report/search_vehicle_status_group_response.dart';
import '../model/report/search_vehicle_status_response.dart';
import '../model/report/search_vehicle_status_summary.dart';
import '../model/report/vehicle_group_filter.dart';
import '../model/report/vehicle_group_filtersearch.dart';
import '../model/report/vehicle_status_filter_report.dart';
import '../model/report/vehicle_status_filtersearch.dart';
import '../model/report/vehicle_status_group_drivercode.dart';
import '../model/report/vehicle_status_report.dart';
import '../model/report/vehicle_status_report_drivercode.dart';
import '../model/report/vehicle_status_summary.dart';
import '../model/report/vehicle_status_summary_drivercode.dart';
import '../model/report/vehicle_summary_filtersearch.dart';
import '../model/report/vehicle_vsrno.dart';
import '../model/report/vehicle_wise_drivercode.dart';
import '../model/report/vehicle_wise_search.dart';
import '../model/report/vehicle_wise_timewise_filter.dart';
import '../model/report/vehicle_wise_timewise_search.dart';
import '../model/report/vehicle_wise_timewise_travel.dart';
import '../model/report/vehicle_wise_travel.dart';
import '../model/report/vehicle_wise_travel_filter.dart';
import '../model/report/vehicle_wise_twise_drivercode.dart';
import '../model/report/vehiclewise_filtersearch.dart';
import '../model/report/vehiclewise_twise_filtersearch.dart';
import '../model/route_define/route_define_post.dart';
import '../model/searchString.dart';
import '../model/travel_summary/travel_summary.dart';
import '../model/vehicle_history/get_veh_speed_response.dart';
import '../model/vehicle_history/vts_history_speed_parameter.dart';
import '../model/vehicle_master/search_vehicle_report_data_response.dart';
import '../model/vehicle_master/vehicle_master_filter.dart';
import '../model/vehicle_master/vehicle_report_detail.dart';
import '../model/vehicle_master/vehicle_report_vsrno.dart';
import '../screen/report/frame_packet_grid.dart';
import 'package:flutter/services.dart' show rootBundle;

class WebService {
  // late final customClient ;
  bool calledOneTime=false;
  final HttpClient customClient = HttpClientManager().client;

  SearchStringClass searchStrClass = SearchStringClass(searchStr: '');

  Future<LoginResponse> userLogin(String username, String password, String dataTag) async {

    final url = Uri.parse(Constant.loginUrl);
    // final url = Uri.parse("https://vtsapitesting.m-techinnovations.com:444/api/Users/AuthenticateNew");
    final requestData = {
      'username': username,
      'password': password,
      'dbpara': dataTag
    };

    print('userid - password: $username - $password');
    print('login url: $url');

    // Create a POST requesthttp.
    final request = await customClient.postUrl(url);

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();
    print('Response data: $responseBody'+"Statuscode--"+response.statusCode.toString());

    if (response.statusCode == HttpStatus.ok) {
     print('Response data: $responseBody');
    } else  if(response.statusCode == HttpStatus.badRequest) {
      Fluttertoast.showToast(
        msg: " Please Enter Correct Username and Password...!",
        toastLength: Toast.LENGTH_LONG,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red, // Set the background color
        textColor: Colors.white, // Set the text color
      );
      print('Request failed with status: ${response.statusCode}');
    }
    else{

    }


    if(response.statusCode==200){
      return LoginResponse.fromJson(jsonDecode(responseBody));

    }else if(response.statusCode==401){
      Fluttertoast.showToast(
        msg: "  " +responseBody+"...!",
        toastLength: Toast.LENGTH_LONG,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red, // Set the background color
        textColor: Colors.white, // Set the text color
      );
      return LoginResponse.fromJson(jsonDecode(responseBody));

    }
    //   return LoginResponse.fromJson(jsonDecode(responseBody));



    /*} catch (e) {
      print('Error making POST request: $e');

    }*/




    return LoginResponse.fromJson(jsonDecode(responseBody));





    /* print(Constant.loginUrl);
    final response = await http.post(
      Uri.parse(Constant.loginUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        // 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(<String, String>{
        'username': username,
        'password': password,
      }),
    );
    print("userLogin response---->" + response.body);
    print("userLogin response status code---->" + response.statusCode.toString());

    print(response.body);

    if(response.statusCode==200){
      return LoginResponse.fromJson(jsonDecode(response.body));

    }else if(response.statusCode==401){
      Fluttertoast.showToast(
        msg: "  " +response.body+"...!",
        toastLength: Toast.LENGTH_LONG,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red, // Set the background color
        textColor: Colors.white, // Set the text color
      );
      return LoginResponse.fromJson(jsonDecode(response.body));

    }
    return LoginResponse.fromJson(jsonDecode(response.body));*/

  }

  Future<LoginResponse> updateLogin(String menuCaption, int vendorSrNo,
      int branchsrno, int userId, String sessionId, String token) async {
  /*  print(Constant.updateloginUrl +menuCaption
        +"vendor--"+vendorSrNo.toString()
        +"branchsrno--"+branchsrno.toString()
        +"userId--"+userId.toString()
        +"sessionId--"+sessionId.toString()*/



    //);


    //   final customClient = await setupHttpClient();

    // Define the URL and the data to send
    final url = Uri.parse(Constant.updateloginUrl);
    final requestData = {
      'menuCaption': menuCaption,
      'vendorSrNo': vendorSrNo.toString(),
      'branchSrNo': branchsrno.toString(),
      'userId': userId.toString(),
      'sessionId': sessionId.toString(),
    };


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();
    if (response.statusCode == HttpStatus.ok) {
    print('Response data: $responseBody');
    } else {
      print('Request failed with status: ${response.statusCode}');
    }


    /*final response = await http.post(
      Uri.parse(Constant.updateloginUrl),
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
    );*/
    // print(response.body);
    return LoginResponse.fromJson(jsonDecode(responseBody));



  }

  //get Google map key

  Future<GoogleMapKeyResponse> getMapKey(String token) async {
    print(Constant.getGoogleMapApiKey+token);
    /*   final response = await http.get(
      Uri.parse(Constant.getGoogleMapApiKey),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },

    );
    print("response.............."+response.body.toString());
    print("response.............."+response.statusCode.toString());*/

    // return GoogleMapKeyResponse.fromJson(jsonDecode(response.body));




    final url = Uri.parse(Constant.getGoogleMapApiKey);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    print("getmapkey hareeeee------"+responseBody);

    return GoogleMapKeyResponse.fromJson(jsonDecode(responseBody));

    print("responseBody here-------------"+responseBody +"response"+response.statusCode.toString());



  }

  /* Future<SerialNumberResponse> getserialnumber(
      String token,
      String api,
      ) async {
    print(Constant.baseUrl + "" + api);


    final response = await http.get(
      Uri.parse(Constant.baseUrl + "" + api),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);
    return SerialNumberResponse.fromJson(jsonDecode(response.body));
  }*/







//@Check Assign Menu Rights-------------

  Future<AssignMenuRights> checkAssignMenuRights(
      int vendorId,
      int branchid,
      int userId,
      String token) async {
  /*  print("******Check Menu Rights Url************"+Constant.checkAssignMenuRights +
        "" +
        vendorId.toString() +
        "/" +
        branchid.toString() +
        "/" +
        userId.toString()+token);*/

       final response = await http.get(
      Uri.parse(Constant.checkAssignMenuRights +
          "/" +
          vendorId.toString() +
          "/" +
          branchid.toString() +
          "/" +
          userId.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );


  /*  final url =  Uri.parse(Constant.checkAssignMenuRights +
        "/" +
        vendorId.toString() +
        "/" +
        branchid.toString() +
        "/" +
        userId.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json; charset=UTF-8');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();*/


    print("Check Menu Rights Response--------------------"+response.statusCode.toString());

    print("Check Menu Rights Response--------------------"+response.body);
    if(response.statusCode==200){
      print("Response is Ok=====");
      return AssignMenuRights.fromJson(jsonDecode(response.body));

    }
    else if(response.statusCode==404){
      print("Response is 404----"+response.body);
      //  return AssignMenuRights.fromJson(jsonDecode(response.body));
      Fluttertoast.showToast(
        msg: "Record not found with Userid ",
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
      );
      return AssignMenuRights.fromJson(jsonDecode(response.body));

    }
    else{
      throw Exception("Failed to load data");
    }
  }
/*  Future<LoginResponse> updateLogout(String menuCaption, int vendorSrNo,
      int branchsrno, int userId, String sessionId, String token) async {
    print(Constant.updateloginUrl);
    final response = await http.post(
      Uri.parse(Constant.updateloginUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        // 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(<String, String>{
        'menuCaption': menuCaption,
        'vendorSrNo': vendorSrNo.toString(),
        'branchSrNo': branchsrno.toString(),
        'userId': userId.toString(),
        'sessionId': sessionId.toString(),
      }),
    );
    print(response.body);



    final url = Uri.parse(Constant.updateloginUrl);
    final requestData = {
      'menuCaption': menuCaption,
      'vendorSrNo': vendorSrNo.toString(),
      'branchSrNo': branchsrno.toString(),
      'userId': userId.toString(),
      'sessionId': sessionId.toString(),
    };


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();
    if (response.statusCode == HttpStatus.ok) {
      print('Response data: $responseBody');
    } else {
      print('Request failed with status: ${response.statusCode}');
    }







    return LoginResponse.fromJson(jsonDecode(response.body));




  }*/
  Future<CheckForgetPasswordUserResponse> checkUser(
      String searchEmail, String token) async {
    print("checkUser--->"+Constant.checkuserUrl + "" + searchEmail);
    /*final response = await http.post(
      Uri.parse(Constant.checkuserUrl + "" + searchEmail),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        // 'Authorization': 'Bearer $token',
      },
    );
    print(response.body);*/
    final url = Uri.parse(Constant.checkuserUrl + "" + searchEmail);


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');

    // Write the request data


    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();

    print("checkUser---> responseBody--"+responseBody);

    return CheckForgetPasswordUserResponse.fromJson(jsonDecode(responseBody));
  }

  // optionClicked - Divtotal_count(all), Running_count(running)...etc
  // aRAI_NONARAI(App run Device setting ) - ARAI or NONARAI

  Future<DashbordResponse> getdashboard(
      int vendorId,
      int branchid,
      String optionClicked,
      String aRAI_NONARAI,
      String username,
      int PageNumber,
      int PageSize,
      String token) async {

    print("custom client=====problemmmmmmmm");

    /*  final response = await http.get(
      Uri.parse(Constant.dashboardUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchid.toString() +
          "&OptionClicked=" +
          optionClicked +
          "&ARAI_NONARAI=" +
          aRAI_NONARAI +
          "&UserName=" +
          username +
          "&PageNumber=" +
          PageNumber.toString() +
          "&PageSize=" +
          PageSize.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/

    // print("Dashboard url====="+Constant.dashboardUrl);
    // final customClient = await setupHttpClient();

 //   print("custom client====="+customClient);

    final url =Uri.parse(Constant.dashboardUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&OptionClicked=" +
        optionClicked +
        "&ARAI_NONARAI=" +
        aRAI_NONARAI +
        "&UserName=" +
        username +
        "&PageNumber=" +
        PageNumber.toString() +
        "&PageSize=" +
        PageSize.toString());
    //   try{
    print("Dashboard url====="+url.toString());

    // Open the request with the custom HttpClient
    final request =  await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("Dashboard Response====="+responseBody);
    /*  return DashbordResponse.fromJson(jsonDecode(responseBody));
    }
        catch(e){
      print("Exception dashboard: "+e.toString());
        }*/
    return DashbordResponse.fromJson(jsonDecode(responseBody));

  }

  Future<EditDeviceResponse> forgetPassword(
      ForgetPasswordRequest forgetPasswordRequest, String token) async {

    //PENDING

    print(Constant.forgetPasswordUrl);
    String forgetPasswordurl = Constant.forgetPasswordUrl +
        forgetPasswordRequest.userId.toString() +
        "/" +
        forgetPasswordRequest.newPassword.toString() +
        "/" +
        forgetPasswordRequest.confirmPassword.toString() ;
    print(forgetPasswordurl);

    final response = await http.post(
      Uri.parse(Constant.forgetPasswordUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        // 'Authorization': 'Bearer eyJhbGciOiJodHRwOi8vd3d3LnczLm9yZy8yMDAxLzA0L3htbGRzaWctbW9yZSNobWFjLXNoYTI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJWVFNTRVJWSUNFQUNDRVNTVE9LRU4iLCJqdGkiOiIyZGRhNDM5MS1iNTZjLTQ4MGItODI1YS02ZWZmNDQwOWZlZmUiLCJpYXQiOiIwOS8wNS8yMDIyIDQ6NTc6MzUgQU0iLCJVc2VyTmFtZSI6IjE2IiwiRmlyc3ROYW1lIjoiVGVjaG5vIiwiTGFzdE5hbWUiOiJNb3dvdklIbEhRbTdTLzFlelRNc0tRPT0iLCJTdXBlclVzZXIiOiJOIiwiRW1haWwiOiJUZWNobm9AZ21haWwuY29tIiwiZXhwIjoxNjUyMTU4NjU1LCJpc3MiOiJNVEVDSElOTk9WQVRJT05MVEQiLCJhdWQiOiJBTllDTElFTlQifQ.DhL10DHFbNWot7tSXmnlsHLN9S3FgpDMoNt-fnnbOxk',
      },
      body: jsonEncode(forgetPasswordRequest),
    );

    print(response.body);
    return EditDeviceResponse.fromJson(jsonDecode(response.body));
  }

  //forgotpassword
  Future<Forgotpassword>forgotpassword( String token,String email)
  async
  {
    var forgotpass=Constant.forgotpassword + email.toString();
    print("forgotpass url..."+forgotpass);
    final response = await http.post(
      Uri.parse(forgotpass),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },

    );
    print("forgotpass response..."+response.body);

    if(response.statusCode.toString() == "200"){
      Fluttertoast.showToast(msg: "OTP Send Successfully",
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 3);
    } else {
      Fluttertoast.showToast(msg: "Invailid Email ID",
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 3 );
    }

   print("forgotpass response..."+response.body);
    print("forgotpass status code"+response.statusCode.toString());
    return Forgotpassword.fromJson(jsonDecode(response.body));
  }

  Future<EditDeviceResponse> resetPassword(
      ResetPasswordRequest resetPasswordRequest, String token) async {
    print(Constant.resetPasswordUrl);

    final response = await http.post(
      Uri.parse(Constant.resetPasswordUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(resetPasswordRequest),
    );

    print(response.body);
    return EditDeviceResponse.fromJson(jsonDecode(response.body));
  }

  Future<String> otpVerification(int userId, String otp, String token) async
  {
    print(Constant.forgetPasswordOtpVerification+
        userId.toString() + "?" +"OTPCode="+ otp.toString());
    //  https://vtsapitesting.m-techinnovations.com:444/api/ForgetPassword/VerifyOTP/145?OTPCode=246213

    final response = await http.post(
      Uri.parse(Constant.forgetPasswordOtpVerification+
          userId.toString() + "?" +"OTPCode="+ otp.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print("response.body"+response.body.toString());
    print("response.body"+response.statusCode.toString());

    String otpResponse = jsonEncode(response.body);
    print("otpResponse"+otpResponse.toString());

    if (response.statusCode == 200){
      return otpResponse;
    }else{
      return "";
    }
    //return otpResponse;
  }


  Future<Changepassword_Response> changeOldPassword(
      Changepassword_request  changeOldPasswordRequest, String token)
  async {
    print(Constant.changeOldPasswordUrl);
    String changeOldPasswordUrl = Constant.changeOldPasswordUrl +"/"+
        changeOldPasswordRequest.userId.toString() +
        "/" +
        changeOldPasswordRequest.vendorSrNo.toString() +
        "/"+
        changeOldPasswordRequest.branchSrNo.toString() +
        "/" +
        changeOldPasswordRequest.acUser.toString() +
        "/" +
        changeOldPasswordRequest.oldPassword.toString()
        + "/"+
        changeOldPasswordRequest.newPassword.toString() +
        "/" +
        changeOldPasswordRequest.confirmPassword.toString() ;
    print(changeOldPasswordUrl);
    print(token);
/*
    final response = await http.post(
      Uri.parse(Constant.changeOldPasswordUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token'
        // 'Authorization': 'Bearer eyJhbGciOiJodHRwOi8vd3d3LnczLm9yZy8yMDAxLzA0L3htbGRzaWctbW9yZSNobWFjLXNoYTI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJWVFNTRVJWSUNFQUNDRVNTVE9LRU4iLCJqdGkiOiIyZGRhNDM5MS1iNTZjLTQ4MGItODI1YS02ZWZmNDQwOWZlZmUiLCJpYXQiOiIwOS8wNS8yMDIyIDQ6NTc6MzUgQU0iLCJVc2VyTmFtZSI6IjE2IiwiRmlyc3ROYW1lIjoiVGVjaG5vIiwiTGFzdE5hbWUiOiJNb3dvdklIbEhRbTdTLzFlelRNc0tRPT0iLCJTdXBlclVzZXIiOiJOIiwiRW1haWwiOiJUZWNobm9AZ21haWwuY29tIiwiZXhwIjoxNjUyMTU4NjU1LCJpc3MiOiJNVEVDSElOTk9WQVRJT05MVEQiLCJhdWQiOiJBTllDTElFTlQifQ.DhL10DHFbNWot7tSXmnlsHLN9S3FgpDMoNt-fnnbOxk',
      },
      body: jsonEncode(changeOldPasswordRequest),
    );
*/


    final url = Uri.parse(Constant.changeOldPasswordUrl);
    // Create request data
    final requestData = {
      'userId': changeOldPasswordRequest.userId,
      'vendorSrNo': changeOldPasswordRequest.vendorSrNo,
      'branchSrNo': changeOldPasswordRequest.branchSrNo,
      'acUser': changeOldPasswordRequest.acUser,
      'oldPassword': changeOldPasswordRequest.oldPassword,
      'newPassword': changeOldPasswordRequest.newPassword,
      'confirmPassword': changeOldPasswordRequest.confirmPassword,
    };


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();

    print("changeOldPasswordUrl---"+responseBody);
    return Changepassword_Response.fromJson(jsonDecode(responseBody));
  }



  Future<Changepassword_Response> UpdatePassword(
      Updatepassword_request  updatePasswordRequest, String token)
  async {
    print(Constant.UpdatePasswordUrl);
    String changeOldPasswordUrl = Constant.UpdatePasswordUrl +"/"+
        updatePasswordRequest.userId.toString() +
        "/"+
        updatePasswordRequest.newPassword.toString() +
        "/" +
        updatePasswordRequest.confirmPassword.toString() ;
    print(changeOldPasswordUrl);
    print(token);
    final response = await http.post(
      Uri.parse(Constant.UpdatePasswordUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token'
        // 'Authorization': 'Bearer eyJhbGciOiJodHRwOi8vd3d3LnczLm9yZy8yMDAxLzA0L3htbGRzaWctbW9yZSNobWFjLXNoYTI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJWVFNTRVJWSUNFQUNDRVNTVE9LRU4iLCJqdGkiOiIyZGRhNDM5MS1iNTZjLTQ4MGItODI1YS02ZWZmNDQwOWZlZmUiLCJpYXQiOiIwOS8wNS8yMDIyIDQ6NTc6MzUgQU0iLCJVc2VyTmFtZSI6IjE2IiwiRmlyc3ROYW1lIjoiVGVjaG5vIiwiTGFzdE5hbWUiOiJNb3dvdklIbEhRbTdTLzFlelRNc0tRPT0iLCJTdXBlclVzZXIiOiJOIiwiRW1haWwiOiJUZWNobm9AZ21haWwuY29tIiwiZXhwIjoxNjUyMTU4NjU1LCJpc3MiOiJNVEVDSElOTk9WQVRJT05MVEQiLCJhdWQiOiJBTllDTElFTlQifQ.DhL10DHFbNWot7tSXmnlsHLN9S3FgpDMoNt-fnnbOxk',
      },
      body: jsonEncode(updatePasswordRequest),
    );

    print(response.body);
    return Changepassword_Response.fromJson(jsonDecode(response.body));
  }


  Future<GetProfileResponse> getProfileDetails(
      int vendorId, int branchId, int profileId, String token) async {
    String allprofiledetailurl = Constant.getprofileDetailsUrl +
        vendorId.toString() +
        "/" +
        branchId.toString() +
        "/" +
        profileId.toString();
    print(allprofiledetailurl);

   /* final response = await http.get(
      Uri.parse(allprofiledetailurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/

    final url = Uri.parse(allprofiledetailurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print(responseBody);
    return GetProfileResponse.fromJson(jsonDecode(responseBody));
  }

  Future<EditDeviceResponse> updateProfile(int userId,
      ProfileUpdateRequest profileUpdateRequest, String token) async {
    String updateprofileurl =
        Constant.updateprofileUrl + "" + userId.toString();
    print(updateprofileurl);

 /*   final response = await http.put(
      Uri.parse(updateprofileurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
      body: jsonEncode(profileUpdateRequest),
    );
*/
    final url = Uri.parse(updateprofileurl);
    final requestData = {
      profileUpdateRequest
    };


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();




    print(responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

  Future<AllVehicleDetailResponse> getallvehicledetail(int vendorId,
      int branchId, int pageNumber, int pageSize, String token) async {
    String allvehicledetailurl = Constant.getAllVehicleDetailUrl +
        vendorId.toString() +
        "&Branchid=" +
        branchId.toString() +
        "&pageNumber=" +
        pageNumber.toString() +
        "&pageSize=" +
        pageSize.toString();
    print(allvehicledetailurl);

    // Create a POST request
    final request = await customClient.getUrl( Uri.parse(allvehicledetailurl));

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("getVehicle Details----"+responseBody);
    print(" response.statusCode===="+response.statusCode.toString());
    if(response.statusCode==200)
    {
      return AllVehicleDetailResponse.fromJson(jsonDecode(responseBody));

    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(responseBody));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());

      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return AllVehicleDetailResponse.fromJson(jsonDecode(responseBody));
    }
    else{
      return AllVehicleDetailResponse.fromJson(jsonDecode(responseBody));
    }
  }

  Future<SearchVehicleResponse> searchvehicle(
      int vendorid, int branchid, String searchText, String token) async {
    String searchvehicleurl = Constant.getSearchVehicleUrl +
        vendorid.toString() +
        "/" +
        branchid.toString() +
        "/" +
        searchText;
    print(searchvehicleurl);

    final response = await http.get(
      Uri.parse(searchvehicleurl),
      headers: <String, String>{
        'Authorization': "Bearer $token",
      },
    );
    print(response.body);

    print(" response.statusCode====>>>>>>>>>"+response.statusCode.toString());


    if(response.statusCode==200)
    {
      print("IFFFFFFFFFFF");
      return SearchVehicleResponse.fromJson(jsonDecode(response.body));

    }
    else if(response.statusCode==400){
      print("ElSE-----------");


      if(searchText=="0")
      {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: "The field id must be between 1 and 999999",);
      }
      return SearchVehicleResponse.fromJson(jsonDecode(response.body));

    }
    else{
      /*Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Search record not found",);
      return SearchDeviceResponse.fromJson(jsonDecode(response.body));*/

      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return SearchVehicleResponse.fromJson(jsonDecode(response.body));
    }
  }

  Future<AddVehicleResponse> addnewvehicle(
      AddVehicleRequest addVehicleRequest, String token) async {
    print("ADD Vehicle Master--------"+Constant.addNewVehicleUrl+

       addVehicleRequest.vendorSrNo.toString()+"/"+
        addVehicleRequest.branchSrNo.toString()+"/"+
        addVehicleRequest.vehicleRegNo.toString()+"/"+
        addVehicleRequest.vehicleName.toString()+"/"+
        addVehicleRequest.fuelType.toString()+"/"+
        addVehicleRequest.speedLimit.toString()+"/"+
        addVehicleRequest.vehicleType.toString()+"/"+
        addVehicleRequest.driverSrNo.toString()+"/"+
        addVehicleRequest.deviceSrNo.toString()+"/"+
        addVehicleRequest.currentOdometer.toString()+"/"+
        addVehicleRequest.vehicleRc.toString()+"/"+
        addVehicleRequest.vehicleInsurance.toString()+"/"+
        addVehicleRequest.vehiclePuc.toString()+"/"+
        addVehicleRequest.vehicleOther.toString()+"/"+
        addVehicleRequest.acUser.toString()+"/"+
        addVehicleRequest.acStatus.toString()+"/"+
        addVehicleRequest.vehicleExpireDate.toString()
    );

    // String addNewVendorRequest=addNewVendorRequestToJson(addNewVendorRequest);
    final response = await http.post(
      Uri.parse(Constant.addNewVehicleUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(addVehicleRequest),
    );
    print(response.statusCode.toString());
    print(response.body);

    if(response.statusCode==200)
    {
      return AddVehicleResponse.fromJson(jsonDecode(response.body));

    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return AddVehicleResponse.fromJson(jsonDecode(response.body));

    }
    else{
      return AddVehicleResponse.fromJson(jsonDecode(response.body));

    }
  }

  Future<EditDeviceResponse> editvehicle(EditVehicleRequest editVehicleRequest,
      int vehicleid, String token) async {
    print(Constant.editVehicleUrl + vehicleid.toString());
    print("vsrNo============"+editVehicleRequest.vsrNo.toString());
    print("vendorSrNo============"+editVehicleRequest.vendorSrNo.toString());
    print("branchSrNo============"+editVehicleRequest.branchSrNo.toString());
    print("vehicleRegNo============"+editVehicleRequest.vehicleRegNo.toString());
    print("vehicleName============"+editVehicleRequest.vehicleName.toString());
    print("fuelType============"+editVehicleRequest.fuelType.toString());
    print("speedLimit============"+editVehicleRequest.speedLimit.toString());
    print("vehicleType============"+editVehicleRequest.vehicleType.toString());

    print("driverSrNo============"+editVehicleRequest.driverSrNo.toString());
    print("deviceSrNo============"+editVehicleRequest.deviceSrNo.toString());
    print("currentOdometer============"+editVehicleRequest.currentOdometer.toString());
    print("vehicleRc============"+editVehicleRequest.vehicleRc.toString());
    print("vehicleInsurance============"+editVehicleRequest.vehicleInsurance.toString());
    print("vehiclePuc============"+editVehicleRequest.vehiclePuc.toString());
    print("vehicleOther============"+editVehicleRequest.vehicleOther.toString());


    print("acUser============"+editVehicleRequest.acUser.toString());
    print("acStatus============"+editVehicleRequest.acStatus.toString());
    print("vehicleExpireDate============"+editVehicleRequest.vehicleExpireDate.toString());



    final response = await http.put(
      Uri.parse(Constant.editVehicleUrl + vehicleid.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(editVehicleRequest),
    );
    print("editvehicle----------->>>>>>>>>>>"+response.body);
    print("editvehicle status Code----------->>>>>>>>>>>"+response.statusCode.toString());

    if(response.statusCode==200)
    {
      return EditDeviceResponse.fromJson(jsonDecode(response.body));

    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return EditDeviceResponse.fromJson(jsonDecode(response.body));

    }
    else{
      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return EditDeviceResponse.fromJson(jsonDecode(response.body));

    }

    //  return EditDeviceResponse.fromJson(jsonDecode(response.body));
  }

  Future<AllVendorDetailResponse> getallvendor(
      int pageNumber, int pagesize, String token) async {
    String vendorurl = Constant.getAllVendorDetailUrl +
        pageNumber.toString() +
        "&pageSize=" +
        pagesize.toString();
    print(vendorurl);

  /*  final response = await http.get(
      Uri.parse(vendorurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
*/


    final url = Uri.parse(vendorurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print(responseBody);
    return AllVendorDetailResponse.fromJson(jsonDecode(responseBody));
  }

  Future<SearchVendorResponse> searchVendor(
      String searchText, String token) async {
    String searchVendorurl =
        Constant.getSearchVendorUrl + searchText.toString();
    print(searchVendorurl);

  /*  final response = await http.get(
      Uri.parse(searchVendorurl),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );*/


    final url = Uri.parse(searchVendorurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print(responseBody);
    print(response.statusCode.toString());

    if(response.statusCode==200)
    {
      return SearchVendorResponse.fromJson(jsonDecode(responseBody));

    } else if(response.statusCode==400){
      print("ElSE-----------");


      if(searchText=="0")
      {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: "The field id must be between 1 and 999999",);
      }
      return SearchVendorResponse.fromJson(jsonDecode(responseBody));

    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(responseBody));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return SearchVendorResponse.fromJson(jsonDecode(responseBody));

    }
    else{
      return SearchVendorResponse.fromJson(jsonDecode(responseBody));

    }
  }

  Future<AddNewVendorResponse> addnewvendor(
      AddNewVendorRequest addNewVendorRequest, String token) async {
    print(Constant.addNewVendorUrl);

    // String addNewVendorRequest=addNewVendorRequestToJson(addNewVendorRequest);
    /*final response = await http.post(
      Uri.parse(Constant.addNewVendorUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(addNewVendorRequest),
    );
*/
    final requestData = {

        "vendorCode": addNewVendorRequest.vendorCode,
        "vendorName": addNewVendorRequest.vendorName,
        "city": addNewVendorRequest.city,
        "mobileNo": addNewVendorRequest.mobileNo,
        "emailId": addNewVendorRequest.emailId,
        "address": addNewVendorRequest.address,
        "company": addNewVendorRequest.company,
        "acUser": addNewVendorRequest.acUser,
        "acStatus": addNewVendorRequest.acStatus

    };


    final url = Uri.parse(Constant.addNewVendorUrl);
    // final requestData = jsonEncode(assignMenuRightsRequest);


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();

    print(responseBody);
    return AddNewVendorResponse.fromJson(jsonDecode(responseBody));

  }

  Future<EditVendorResponse> editvendor(
      EditVendorRequest editVendorRequest, int vendorid, String token) async {
    print(Constant.editVendorUrl + vendorid.toString());

    final response = await http.put(
      Uri.parse(Constant.editVendorUrl + vendorid.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(editVendorRequest),
    );

    print(response.body);
    return EditVendorResponse.fromJson(jsonDecode(response.body));
  }

  //vehicle Expiry
  Future<Getallvehicleexpiry> vehicleExpirydetail(
      String token,
      int vendorid,
      int branchid,
      int pagenumber,
      int pagesize,
      ) async {
    var travelurl = Constant.veicleexpiry +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&PageNumber="+
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is travel data url " + travelurl);

    /*final response =
    await http.get(Uri.parse(travelurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/
    final url = Uri.parse(travelurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = Getallvehicleexpiry.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }else
    if (response.statusCode == 400) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = Getallvehicleexpiry.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // search vehicle Expiry
  Future<Searchvehicleexpiry> searchvehicleExpirydetail(
      String token,
      int vendorid,
      int branchid,
      String searchtext,
      int pagenumber,
      int pagesize,
      ) async {
    var travelurl = Constant.searchveicleexpiry +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&SearchText=" +
        searchtext.toString()+
        "&PageNumber="+
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is travel data url " + travelurl);

   /* final response =
    await http.get(Uri.parse(travelurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(travelurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("Successfully getting your data....."+responseBody.toString());
    if (response.statusCode == 200) {
      print("Successfully getting your data...");
      print(responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = Searchvehicleexpiry.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }else
    if (response.statusCode == 400) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = Searchvehicleexpiry.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // filter vehicle Expiry
  Future<filtervehicleExpiry> filtervehicleExpirydetail(
      String token,
      int vendorid,
      int branchid,
      String vsrno,
      int pagenumber,
      int pagesize,
      ) async {
    var travelurl = Constant.filterveicleexpiry +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&VSrNo=" +
        vsrno.toString()+
        "&PageNumber="+
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is travel data url " + travelurl);

  /*  final response =
    await http.get(Uri.parse(travelurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(travelurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("Successfully getting your data....."+responseBody.toString());
    if (response.statusCode == 200) {
      print("Successfully getting your data...");
      print(responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = filtervehicleExpiry.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }else
    if (response.statusCode == 400) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = filtervehicleExpiry.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
  //filter search vehicle expiry
  Future<filtersearchvehicleexpiry> filtersearchvehicleExpirydetail(
      String token,
      int vendorid,
      int branchid,
      String vsrno,
      String searchtext,
      int pagenumber,
      int pagesize,
      ) async {
    var travelurl = Constant.filtersearch +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&VSrNo=" +
        vsrno.toString()+
        "&SearchText=" +
        searchtext.toString()+
        "&PageNumber="+
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is travel data url " + travelurl);

/*    final response =
    await http.get(Uri.parse(travelurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(travelurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print("Successfully getting your data....."+responseBody.toString());
    if (response.statusCode == 200) {
      print("Successfully getting your data...");
      print(responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = filtersearchvehicleexpiry.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }else
    if (response.statusCode == 400) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = filtersearchvehicleexpiry.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  Future<List<VendorNameResponse>> getvendorname(String token) async {
    String getvendornameUrl = Constant.vendorNameUrl;
    print(getvendornameUrl);

    final response = await http.get(
      Uri.parse(getvendornameUrl),
      headers: <String, String>{
        'Authorization': "Bearer $token",
      },
    );
    print(response.body);
    return vendorNameResponseFromJson(response.body);
  }

  Future<BranchListResponse> getbranchname(
      String token,int vendorId, int branchid,

      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/Branch/1/1
    String getbranchnameUrl = Constant.branchNameUrl +vendorId.toString()+"/"+
        branchid.toString();

    print(getbranchnameUrl);

  /*  final response = await http.get(
      Uri.parse(getbranchnameUrl),
      headers: <String, String>{
        'Authorization': "Bearer $token",
      },
    );
*/

    final url = Uri.parse(getbranchnameUrl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    print("getbranchname--------"+ responseBody);
    return BranchListResponse.fromJson(jsonDecode(responseBody));
  }

  Future<AllDeviceResponse> getalldevice(
      int vendorId,
      int branchId,
      int pageNumber,
      int pageSize,
      String token,
      ) async {
    try {

      final String alldevicedetailurl =
          "${Constant.getAllDeviceDetailUrl}"
          "$vendorId"
          "&BranchId=$branchId"
          "&PageNumber=$pageNumber"
          "&PageSize=$pageSize";

      debugPrint("All Device URL: $alldevicedetailurl");

      final request = await customClient.getUrl(
        Uri.parse(alldevicedetailurl),
      );

      request.headers.set(
        'Content-Type',
        'application/json; charset=UTF-8',
      );

      request.headers.set(
        'Authorization',
        'Bearer $token',
      );

      final response = await request.close();

      final responseBody =
      await response.transform(utf8.decoder).join();

      debugPrint("All Device Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        return AllDeviceResponse.fromJson(
          jsonDecode(responseBody),
        );
      } else {
        throw Exception(
          "Get All Device API failed: "
              "${response.statusCode} - $responseBody",
        );
      }
    } catch (e, stackTrace) {
      debugPrint("getalldevice Error: $e");
      debugPrint("StackTrace: $stackTrace");
      rethrow;
    }
  }

  Future<AddDeviceResponse> addnewdevice(
      AddDeviceRequest addDeviceRequest, String token) async {
    print("ADD DEvice--------------" + Constant.addNewDeviceUrl +

        addDeviceRequest.srNo.toString() + "/" +
        addDeviceRequest.vendorSrNo.toString() + "/" +
        addDeviceRequest.branchSrNo.toString() + "/" +
        addDeviceRequest.deviceNo.toString() + "/" +
        addDeviceRequest.modelNo.toString() + "/" +
        addDeviceRequest.simNo1.toString() + "/" +
        addDeviceRequest.simNo2.toString() + "/" +
        addDeviceRequest.deviceName.toString() + "/" +
        addDeviceRequest.imeino.toString() + "/" +
        addDeviceRequest.portNo.toString() + "/" +
        addDeviceRequest.acUser.toString() + "/" +
        addDeviceRequest.acStatus.toString() + "/" +

        addDeviceRequest.araiNonarai.toString()


    );

    try {
      final request = await customClient.getUrl(
        Uri.parse(Constant.addNewDeviceUrl),
      );

      request.headers.set(
        'Content-Type',
        'application/json; charset=UTF-8',
      );

      request.headers.set(
        'Authorization',
        'Bearer $token',
      );

      final response = await request.close();

      final responseBody =
      await response.transform(utf8.decoder).join();

      debugPrint("All Device Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        return AddDeviceResponse.fromJson(
          jsonDecode(responseBody),
        );
      } else {
        throw Exception(
          "Get All Device API failed: "
              "${response.statusCode} - $responseBody",
        );
      }
    } catch (e, stackTrace) {
      debugPrint("getalldevice Error: $e");
      debugPrint("StackTrace: $stackTrace");
      rethrow;
    }
  }


  Future<EditDeviceResponse> editDevice(
      AddDeviceRequest addDeviceRequest, int deviceid, String token) async {
    print(Constant.editdeviceUrl + deviceid.toString());

    final response = await http.put(
      Uri.parse(Constant.editdeviceUrl + deviceid.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(addDeviceRequest),
    );
    print(response.statusCode.toString());
    print(response.body);

    if(response.statusCode==200)
    {
      return EditDeviceResponse.fromJson(jsonDecode(response.body));

    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return EditDeviceResponse.fromJson(jsonDecode(response.body));

    }
    else{
      return EditDeviceResponse.fromJson(jsonDecode(response.body));

    }
  }

  Future<SearchDeviceResponse> searchdevice(
      int vendorid, int branchid, String searchText, String token) async {
    String searchdeviceurl = Constant.getSearchDeviceUrl +
        vendorid.toString() +
        "/" +
        branchid.toString() +
        "/" +
        searchText;
    print(searchdeviceurl);

    final response = await http.get(
      Uri.parse(searchdeviceurl),
      headers: <String, String>{
        'Authorization': "Bearer $token",
      },
    );
    print(response.body);
    print("Status Code--------"+response.statusCode.toString());


    if(response.statusCode==200)
    {
      print("IFFFFFFFFFFF");
      return SearchDeviceResponse.fromJson(jsonDecode(response.body));

    }
    else if(response.statusCode==400){
      print("ElSE-----------");


      if(searchText=="0")
      {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: "The field id must be between 1 and 999999",);
      }
      return SearchDeviceResponse.fromJson(jsonDecode(response.body));

    }
    else{
      /*Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Search record not found",);
      return SearchDeviceResponse.fromJson(jsonDecode(response.body));*/

      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return SearchDeviceResponse.fromJson(jsonDecode(response.body));
    }
  }

  Future<AllBranchMasterResponse> getallbranch(
      String token, int vendorid, int pagenumber, int pagesized) async {
    String getbranchUrl = Constant.getAllBranchDetailUrl +
        vendorid.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesized.toString();
    print(getbranchUrl);

   /* final response = await http.get(
      Uri.parse(getbranchUrl),
      headers: <String, String>{
        'Authorization': "Bearer $token",
      },
    );*/

    final url = Uri.parse(getbranchUrl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    print(responseBody);
    return allBranchMasterResponseFromJson(responseBody);
  }

  Future<SearchBranchResponse> searchBranch(
      int vendorid, String searchText, String token) async {
    String searchbranchurl =
        Constant.getSearchBranchUrl + vendorid.toString() + "/" + searchText;
    print(searchbranchurl);

   /* final response = await http.get(
      Uri.parse(searchbranchurl),
      headers: <String, String>{
        'Authorization': "Bearer $token",
      },
    );*/


    final url = Uri.parse(searchbranchurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print(response.statusCode.toString());

    print(responseBody);


    if(response.statusCode==200)
    {
      print("IFFFFFFFFFFF");
      return SearchBranchResponse.fromJson(jsonDecode(responseBody));

    }
    else if(response.statusCode==400){
      print("ElSE-----------");


      if(searchText=="0")
      {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: "The field id must be between 1 and 999999",);
      }
      return SearchBranchResponse.fromJson(jsonDecode(responseBody));

    }
    else{
      /*Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Search record not found",);
      return SearchDeviceResponse.fromJson(jsonDecode(response.body));*/

      Errors e=   Errors.fromJson(jsonDecode(responseBody));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return SearchBranchResponse.fromJson(jsonDecode(responseBody));
    }
  }

  Future<AddBranchResponse> addnewbranch(
      AddBranchRequest addBranchRequest, String token) async {
    print("addNewBranchUrl=========="+Constant.addNewBranchUrl+addBranchRequest.vendorSrNo.toString()+
       addBranchRequest.branchName.toString());

    // String addNewVendorRequest=addNewVendorRequestToJson(addNewVendorRequest);
   /* final response = await http.post(
      Uri.parse(Constant.addNewBranchUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(addBranchRequest),
    );*/

    final requestData = {
    'srNo': addBranchRequest.srNo,
    'vendorSrNo': addBranchRequest.vendorSrNo,
    'branchCode': addBranchRequest.branchCode,
    'branchName': addBranchRequest.branchName,
    'city': addBranchRequest.city,
    'mobileNo': addBranchRequest.mobileNo,
    'emailId': addBranchRequest.emailId,
    'address': addBranchRequest.address,
    'acUser': addBranchRequest.acUser,
    'acStatus': addBranchRequest.acStatus,

    };



    final url = Uri.parse(Constant.addNewBranchUrl);
    // final requestData = jsonEncode(assignMenuRightsRequest);


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();




    print(responseBody);

    return AddBranchResponse.fromJson(jsonDecode(responseBody));
  }

  Future<EditDeviceResponse> editbranch(int srno, int vendorid,
      EditBranchRequest editBranchRequest, String token) async {
    print("___________Edit branch_____________"+Constant.editBranchUrl + vendorid.toString() + "/" + srno.toString());

    final response = await http.put(
      Uri.parse(
          Constant.editBranchUrl + vendorid.toString() + "/" + srno.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(editBranchRequest),
    );

    print(response.body);
    return EditDeviceResponse.fromJson(jsonDecode(response.body));
  }

  Future<AllSubscriptionResponse> getallsubscription(int verdorid, int branchid,
      int pageNumber, int total, String token) async {
    String allsubscriptionurl = Constant.getAllSubscriptionUrl +
        "" +
        verdorid.toString() +
        "&BranchID=" +
        branchid.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        total.toString();

    print(allsubscriptionurl);

    final HttpClient customClient = HttpClientManager().client;

    // Create a POST request
    final request = await customClient.getUrl(Uri.parse(allsubscriptionurl));

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print(responseBody);
    return AllSubscriptionResponse.fromJson(jsonDecode(responseBody));
  }

  Future<SearchSubscriptionResponse> searchsubscription(
      String token, int branchid, int verdorid, String searchtext) async {
    String searchsubscriptionurl = Constant.searchSubscriptionUrl +
        "" +
        verdorid.toString() +
        "/" +
        branchid.toString() +
        "/" +
        searchtext;

    print(searchsubscriptionurl);

    final response = await http.get(
      Uri.parse(searchsubscriptionurl),
      headers: <String, String>{
        'Authorization': "Bearer ${token}",
      },
    );
    print(response.body);
    if(response.statusCode==200)
    {
      print("IFFFFFFFFFFF");
      return SearchSubscriptionResponse.fromJson(jsonDecode(response.body));

    }
    else if(response.statusCode==400){
      print("ElSE-----------");


      if(searchtext=="0")
      {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: "The field id must be between 1 and 999999",);
      }
      return SearchSubscriptionResponse.fromJson(jsonDecode(response.body));

    }
    else{
      /*Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Search record not found",);
      return SearchDeviceResponse.fromJson(jsonDecode(response.body));*/

      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return SearchSubscriptionResponse.fromJson(jsonDecode(response.body));
    }
  }

  Future<EditDeviceResponse> addsubscription(
      AddSubscriptionRequest addSubscriptionRequest, String token) async {
    print(Constant.addSubscriptionUrl);

    // String addNewVendorRequest=addNewVendorRequestToJson(addNewVendorRequest);
    final response = await http.post(
      Uri.parse(Constant.addSubscriptionUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(addSubscriptionRequest),
    );
    print(response.body);
    return EditDeviceResponse.fromJson(jsonDecode(response.body));
  }

  Future<EditDeviceResponse> editSubscription(
      EditSubscriptionRequest editSubscriptionRequest,
      int subsid,
      String token) async {
    print(Constant.editSubscriptionUrl + "" + subsid.toString());

    final response = await http.put(
      Uri.parse(Constant.editSubscriptionUrl + "" + subsid.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(editSubscriptionRequest),
    );

    print(response.body);
    return EditDeviceResponse.fromJson(jsonDecode(response.body));
  }

  Future<AllDriverResponse> getalldriver(int verdorid, int branchid,
      int pageNumber, int pagesize, String token) async {
    String driverurl = Constant.getAllDriverUrl +
        verdorid.toString() +
        "&BranchID=" +
        branchid.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&pageSize=" +
        pagesize.toString();
    print(driverurl);

    // Create a POST request
    final request = await customClient.getUrl(Uri.parse(driverurl));

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print(responseBody);
    return AllDriverResponse.fromJson(jsonDecode(responseBody));
  }

  Future<SearchDriverResponse> searchdriver(
      int vendorid, int branchid, String searchText, String token) async {
    String searchdriverurl = Constant.getSearchDriverUrl +
        vendorid.toString() +
        "/" +
        branchid.toString() +
        "/" +
        searchText;
    print(searchdriverurl);

    final response = await http.get(
      Uri.parse(searchdriverurl),
      headers: <String, String>{
        'Authorization': "Bearer $token",
      },
    );
    print("Search Driver status code-------------------"+response.statusCode.toString());

    print("Search Driver-------------------"+response.body);




    if(response.statusCode==200)
    {
      print("IFFFFFFFFFFF");
      return SearchDriverResponse.fromJson(jsonDecode(response.body));

    }
    else if(response.statusCode==400){
      print("ElSE-----------");


      if(searchText=="0")
      {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: "The field id must be between 1 and 999999",);
      }
      return SearchDriverResponse.fromJson(jsonDecode(response.body));

    }
    else{
      /*Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Search record not found",);
      return SearchDeviceResponse.fromJson(jsonDecode(response.body));*/

      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return SearchDriverResponse.fromJson(jsonDecode(response.body));
    }
  }

  Future<AddDriverResponse> addnewdriver(
      AddDriverRequest addDriverRequest, String token) async {
    print(Constant.addNewDriverUrl);

    // String addNewVendorRequest=addNewVendorRequestToJson(addNewVendorRequest);
    final response = await http.post(
      Uri.parse(Constant.addNewDriverUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(addDriverRequest),
    );
    print(response.statusCode.toString());
    print(response.body);
    if(response.statusCode==200)
    {
      print("Addded Successfully---------------");
      return AddDriverResponse.fromJson(jsonDecode(response.body));
    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());

      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return AddDriverResponse.fromJson(jsonDecode(response.body));
    }
    else{
      return AddDriverResponse.fromJson(jsonDecode(response.body));
    }
  }

  Future<EditDeviceResponse> editdriver(
      AddDriverRequest addDriverRequest, int srno, String token) async {
    print(Constant.editDriverUrl + "" + srno.toString());

    final response = await http.put(
      Uri.parse(Constant.editDriverUrl + "" + srno.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(addDriverRequest),
    );
    print(response.body);
    return EditDeviceResponse.fromJson(jsonDecode(response.body));
  }

  Future<AddAlertMasterResponse> addalert(
      AddAlertMasterRequest addAlertMasterRequest, String token) async {



    print("ADD ALert ==="+Constant.addAlertUrl+addAlertMasterRequest.vendorSrNo.toString()+"/"+
       addAlertMasterRequest.branchSrNo.toString()+"/"+
        addAlertMasterRequest.alertDetails!.length.toString()+"/"
        +addAlertMasterRequest.vehicleDetails!.length.toString()+"/"+
        addAlertMasterRequest.acUser.toString()+"/"+
        addAlertMasterRequest.alertGroupName.toString()+ "/"+token
    );

    // String addNewVendorRequest=addNewVendorRequestToJson(addNewVendorRequest);
  /*  final response = await http.post(
      Uri.parse(Constant.addAlertUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(addAlertMasterRequest),
    );*/
    var responseBody;
    try {
      final url = Uri.parse(Constant.addAlertUrl);

      final requestData = {
        'vendorSrNo': addAlertMasterRequest.vendorSrNo,
        'branchSrNo': addAlertMasterRequest.branchSrNo,
        'alertGroupName': addAlertMasterRequest.alertGroupName,
        'acUser': addAlertMasterRequest.acUser,
        'vehicleDetails': addAlertMasterRequest.vehicleDetails!,
        'alertDetails': addAlertMasterRequest.alertDetails!,
      };

// Print requestData for debugging
            print("url: ${Constant.addAlertUrl}");

      print("Request Data: ${jsonEncode(requestData)}");
      // final requestData = jsonEncode(assignMenuRightsRequest);


      // Create a POST request
      final request = await customClient.postUrl(url);


      // Set headers (optional)
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('Authorization', 'Bearer $token');

      // Write the request data
      request.write(jsonEncode(requestData));

      // Send the request and get the response
      final response = await request.close();
      print("addalert--response-->>" + response.statusCode.toString());

      // Handle the response
        responseBody = await response.transform(utf8.decoder).join();

      print("addalert--success-->>" + response.statusCode.toString());
    }catch(e)
    {
      print("Exception here--->" + e.toString());

    }
    return AddAlertMasterResponse.fromJson(jsonDecode(responseBody));
  }

  Future<AllAlertMasterResponse> getallalert(String token, int vendorid,
      int branchid, int pagenumber, int pagesized) async {
    String getalertUrl = Constant.getAllAlertDetailUrl +
        vendorid.toString() +
        "&BranchID=" +
        branchid.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesized.toString();
    print(getalertUrl);

   /* final response = await http.get(
      Uri.parse(getalertUrl),
      headers: <String, String>{
        'Authorization': "Bearer $token",
      },
    );*/

    final url = Uri.parse(getalertUrl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print(responseBody);
    return allAlertMasterResponseFromJson(responseBody);
  }

  //Delete Alert Master

  Future<EditDeviceResponse> deleteAlertMasterwebservice(
      String token,
      int vendorid,
      int branchid,
      String AlertGroupName ,
      ) async
  {
    var deleteresponse =
        "https://vtsapitesting.m-techinnovations.com:444/api/AlertGroup/${vendorid}/${branchid}/${AlertGroupName}";

    // /api/AlertGroup/{VendorId}/{BranchId}/{AlertGroupName}
    print(deleteresponse.toString());

 /*   final response = await http.delete(
      Uri.parse(deleteresponse),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/

    final url = Uri.parse(deleteresponse);

    // Open the request with the custom HttpClient
    final request = await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print("DELETE ALERT MASTER RESPONSE_____"+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

//Delete Vendor

  Future<EditDeviceResponse> deleteVendorMasterwebservice(
      String token,
      int vendorid,
      ) async
  {
    var deleteresponse =
        "https://vtsapitesting.m-techinnovations.com:444/api/Vendors/${vendorid}";
    // /api/AlertGroup/{VendorId}/{BranchId}/{AlertGroupName}
    print(deleteresponse.toString());

    /*final response = await http.delete(
      Uri.parse(deleteresponse),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/


    final url = Uri.parse(deleteresponse);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("DELETE Vendor MASTER RESPONSE_____"+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }
//Delete Branch

  Future<EditDeviceResponse> deleteBranchMasterwebservice(
      String token,
      int vendorid,
      int branchid,
      ) async
  {
    var deleteresponse =
        "https://vtsapitesting.m-techinnovations.com:444/api/Branch/${vendorid}/${branchid}";

    // /api/AlertGroup/{VendorId}/{BranchId}/{AlertGroupName}
    print(deleteresponse.toString());

 /*   final response = await http.delete(
      Uri.parse(deleteresponse),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/

    final url = Uri.parse(deleteresponse);

    // Open the request with the custom HttpClient
    final request = await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    print("DELETE Branch MASTER RESPONSE_____"+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }


  //Delete Device

  Future<EditDeviceResponse> deleteDeviceMasterwebservice(
      String token,
      int vendorid,
      int branchid,
      int id
      ) async
  {
    var deleteresponse =
        "https://vtsapitesting.m-techinnovations.com:444/api/Device/${vendorid}/${branchid}/${id}";
    // /api/AlertGroup/{VendorId}/{BranchId}/{AlertGroupName}
    print(deleteresponse.toString());

   /* final response = await http.delete(
      Uri.parse(deleteresponse),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/




    final url = Uri.parse(deleteresponse);

    // Open the request with the custom HttpClient
    final request = await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    print("DELETE Device MASTER RESPONSE_____"+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }
//Delete User

  Future<EditDeviceResponse> deleteUserMasterwebservice(
      String token,
      int vendorid,
      int branchid,
      int id
      ) async
  {
    var deleteresponse =
        "https://vtsapitesting.m-techinnovations.com:444/api/Users/${vendorid}/${branchid}/${id}";
    // /api/AlertGroup/{VendorId}/{BranchId}/{AlertGroupName}
    print(deleteresponse.toString());

    /*final response = await http.delete(
      Uri.parse(deleteresponse),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/

    final url = Uri.parse(deleteresponse);

    // Open the request with the custom HttpClient
    final request = await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("DELETE User MASTER RESPONSE_____"+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }
  //Delete Driver
  Future<EditDeviceResponse> deleteDriverMasterwebservice(
      String token,
      int vendorid,
      int branchid,
      int id
      ) async
  {
    var deleteresponse =
        "https://vtsapitesting.m-techinnovations.com:444/api/Drivers/${vendorid}/${branchid}/${id}";
    // /api/AlertGroup/{VendorId}/{BranchId}/{AlertGroupName}
    print(deleteresponse.toString());

  /*  final response = await http.delete(
      Uri.parse(deleteresponse),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/

    final url = Uri.parse(deleteresponse);

    // Open the request with the custom HttpClient
    final request = await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print("DELETE Driver MASTER RESPONSE_____"+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

  //Delete Vehicles
  Future<EditDeviceResponse> deleteVehicleMasterwebservice(
      String token,
      int vendorid,
      int branchid,
      int id
      ) async
  {
    var deleteresponse =
        "https://vtsapitesting.m-techinnovations.com:444/api/Vehicles/${vendorid}/${branchid}/${id}";
    // /api/AlertGroup/{VendorId}/{BranchId}/{AlertGroupName}
    print(deleteresponse.toString());

   /* final response = await http.delete(
      Uri.parse(deleteresponse),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/

    final url = Uri.parse(deleteresponse);

    // Open the request with the custom HttpClient
    final request = await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print("DELETE vehicle MASTER RESPONSE_____"+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }



  //Delete User Subscrption
  Future<EditDeviceResponse> deleteUserSubscriptionMasterwebservice(
      String token,
      int vendorid,
      int branchid,
      int userId,
      int id
      ) async
  {
    var deleteresponse =
        "https://vtsapitesting.m-techinnovations.com:444/api/Subscription/${vendorid}/${branchid}/${userId}/${id}";
    // /api/AlertGroup/{VendorId}/{BranchId}/{AlertGroupName}
    print(deleteresponse.toString());

  /*  final response = await http.delete(
      Uri.parse(deleteresponse),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/


    final url = Uri.parse(deleteresponse);

    // Open the request with the custom HttpClient
    final request = await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print("DELETE User Subscription MASTER RESPONSE_____"+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

  Future<SearchAlertMasterResponse> searchalert(
      int vendorid, int branchid, String searchText, String token) async {
    String searchalertrurl = Constant.getSearchAlertUrl +
        vendorid.toString() +
        "/" +
        branchid.toString() +
        "/" +
        searchText;
    print(searchalertrurl);

   /* final response = await http.get(
      Uri.parse(searchalertrurl),
      headers: <String, String>{
        'Authorization': "Bearer $token",
      },
    );
*/

    final url = Uri.parse(searchalertrurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print(responseBody);
    if(response.statusCode==200)
    {
      print("IFFFFFFFFFFF");
      return SearchAlertMasterResponse.fromJson(jsonDecode(responseBody));

    }
    else if(response.statusCode==400){
      print("ElSE-----------");

      if(searchText=="0")
      {
        Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: "The field id must be between 1 and 999999",);
      }
      return SearchAlertMasterResponse.fromJson(jsonDecode(responseBody));

    }
    else{
      /*Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: "Search record not found",);
      return SearchDeviceResponse.fromJson(jsonDecode(response.body));*/
      Errors e=   Errors.fromJson(jsonDecode(responseBody));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return SearchAlertMasterResponse.fromJson(jsonDecode(responseBody));
    }
  }

  Future<EditDeviceResponse> editAlert(
      AddAlertMasterRequest addAlertMasterRequest,
      String alertText,
      String token) async {
    print(Constant.editAlertUrl + "" + alertText);


 /*   final response = await http.put(
      Uri.parse(Constant.editAlertUrl + alertText.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(addAlertMasterRequest),
    );
    */


    final requestData = {
      'vendorSrNo': addAlertMasterRequest.vendorSrNo,
      'branchSrNo': addAlertMasterRequest.branchSrNo,
      'alertGroupName': addAlertMasterRequest.alertGroupName,
      'acUser': addAlertMasterRequest.acUser,

      'vehicleDetails': addAlertMasterRequest.vehicleDetails!.map((e) => e.toJson()).toList(),
      'alertDetails': addAlertMasterRequest.alertDetails!.map((e) => e.toJson()).toList(),
    };


    final url = Uri.parse(Constant.editAlertUrl + alertText.toString());
    // final requestData = jsonEncode(assignMenuRightsRequest);


    // Create a POST request
    final request = await customClient.putUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();

    print("Edit response-->"+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

  Future<GetAllCreateUserResponse> getAllUser(int verdorid, int branchid,
      int pageNumber, int pagesize, String token) async {
    String userurl = Constant.getAllUserUrl +
        verdorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&pageSize=" +
        pagesize.toString();
    print(userurl);

    // Create a POST request
    final request = await customClient.getUrl(Uri.parse(userurl));

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print(responseBody);
    return GetAllCreateUserResponse.fromJson(jsonDecode(responseBody));
  }

  Future<SearchCreatedUserResponse> searchAllUser(
      int verdorid, int branchid, String searchText, String token) async {
    String searchuserurl = Constant.getsearchUserUrl +
        "" +
        verdorid.toString() +
        "/" +
        branchid.toString() +
        "/" +
        searchText.toString();
    print(searchuserurl);

    final response = await http.get(
      Uri.parse(searchuserurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
    print(response.body);
    return SearchCreatedUserResponse.fromJson(jsonDecode(response.body));
  }

  Future<AddCreatedUserResponse> addUser(
      AddUserRequest addUserRequest, String token) async {
    print(Constant.addUserUrl);
    print("userId: "+addUserRequest.userId.toString());
    print("userName: "+addUserRequest.userName.toString());
    print("userPwd: "+addUserRequest.userPwd.toString());
    print("userTypeId: "+addUserRequest.userType.toString());
    print("emailId: "+addUserRequest.emailId.toString());
    print("acUser: "+addUserRequest.acUser.toString());
    print("acFlag: "+addUserRequest.acFlag.toString());
    print("validFrom: "+addUserRequest.validFrom.toString());
    print("validTill: "+addUserRequest.validTill.toString());
    print("profilePhoto: "+addUserRequest.profilePhoto.toString());
    print("vehicleList vehicleId: "+addUserRequest.vehicleList!.first.vehicleId.toString());
    print("vehicleList vehicleId: "+addUserRequest.vehicleList!.first.vehicleRegNo.toString());
    print("menuList menuId: "+addUserRequest.menuList!.first.menuId.toString());
    print("menuList menuCaption: "+addUserRequest.menuList!.first.menuCaption.toString());


    final url =  Uri.parse(Constant.addUserUrl);
    final requestData = jsonEncode(addUserRequest);

    // Create a POST request
    final request = await customClient.postUrl(url);

    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(requestData);

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();

    print(responseBody);
    if(response.statusCode==200)
    {
      print("Addded Successfully---------------");
      return AddCreatedUserResponse.fromJson(jsonDecode(responseBody));
    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(responseBody));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());

      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return AddCreatedUserResponse.fromJson(jsonDecode(responseBody));
    }
    else{
      return AddCreatedUserResponse.fromJson(jsonDecode(responseBody));
    }
  }

  Future<EditDeviceResponse> editUser(
      AddUserRequest addUserRequest, String userid, String token) async {
    print(Constant.editUserUrl + "" +


        userid+ "/"+addUserRequest.userName.toString()+
        "/"+addUserRequest.vendorSrNo.toString()+
        "/"+addUserRequest.branchSrNo.toString()+
        "/"+addUserRequest.userPwd.toString()+
        "/"+addUserRequest.userId.toString()+
        "/"+addUserRequest.emailId.toString()+
        "/"+addUserRequest.acUser.toString()+
        "/"+addUserRequest.acFlag.toString()+
        "/"+addUserRequest.validFrom.toString()+
        "/"+addUserRequest.validTill.toString()+
        "/"+addUserRequest.profilePhoto.toString()+
        "/"+addUserRequest.vehicleList.toString()+
        "/"+addUserRequest.menuList.toString()
    );




    /*
    "userId": 0,
  "userName": "string",
  "vendorSrNo": 0,
  "branchSrNo": 0,
  "userPwd": "string",
  "userTypeId": "string",
  "emailId": "user@example.com",
  "acUser": "string",
  "acFlag": "string",
  "validFrom": "2024-08-23",
  "validTill": "2024-08-23",
  "profilePhoto": "string",
  "vehicleList": [
    {
      "vehicleId": 0
    }
  ],
  "menuList": [
    {
      "menuId": 0
    }
  ]*/

    final response = await http.put(
      Uri.parse(Constant.editUserUrl + userid.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(addUserRequest),
    );

  /*  final url = Uri.parse(Constant.editUserUrl + userid.toString());

    // Convert request data to JSON
    final requestData = jsonEncode(addUserRequest);

    // Create a PUT request
    final request = await customClient.putUrl(url);

    // Set headers
    request.headers.set('Content-Type', 'application/json; charset=UTF-8');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(requestData);
    final response = await request.close();

    // Read and decode the response
    final responseBody = await response.transform(utf8.decoder).join();
    print("Response: $responseBody");
*/

    if(response.statusCode==200){
      return EditDeviceResponse.fromJson(jsonDecode(response.body));
    }else
    if(response.statusCode==404){
      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return EditDeviceResponse.fromJson(jsonDecode(response.body));
    }
    else{
      return EditDeviceResponse.fromJson(jsonDecode(response.body));
    }

  }

  Future<SerialNumberResponse> getserialnumber(
      String token,
      String api,
      ) async {
    print(Constant.baseUrl + "" + api);

  /*  final response = await http.get(
      Uri.parse(Constant.baseUrl + "" + api),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/

    final url =  Uri.parse(Constant.baseUrl + "" + api);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print(responseBody);
    return SerialNumberResponse.fromJson(jsonDecode(responseBody));
  }

  Future<AlertNotificationResponse> getalertNotification(
      String token,
      int vendorId,
      int branchId,
      String Arai,
      String username,
      String displayStatus,
      int pageNumber,
      int pageSize) async {
    /*print(Constant.alertNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&Arai_Nonarai=" +
        Arai +
        "&UserName=" +
        username +
        "&DisplayStatus=" +
        displayStatus +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString());
*/
 /*   final response = await http.get(
      Uri.parse(Constant.alertNotificationUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&Arai_Nonarai=" +
          Arai +
          "&UserName=" +
          username +
          "&DisplayStatus=" +
          displayStatus +
          "&PageNumber=" +
          pageNumber.toString() +
          "&PageSize=" +
          pageSize.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/

    final url =  Uri.parse(Constant.alertNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&Arai_Nonarai=" +
        Arai +
        "&UserName=" +
        username +
        "&DisplayStatus=" +
        displayStatus +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print(responseBody);
    print("status Code---------"+response.statusCode.toString());

    return AlertNotificationResponse.fromJson(jsonDecode(responseBody));
  }


  Future<AlertNotificationResponse> getalertNotificationForDashBoard(
      String token,
      int vendorId,
      int branchId,
      String Arai,
      String username,
      String displayStatus,
      int pageNumber,
      int pageSize) async {
   /* print(Constant.alertNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&Arai_Nonarai=" +
        Arai +
        "&UserName=" +
        username +
        "&DisplayStatus=" +
        displayStatus +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString());*/

    final url =Uri.parse(Constant.alertNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&Arai_Nonarai=" +
        Arai +
        "&UserName=" +
        username +
        "&DisplayStatus=" +
        displayStatus +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString());



    // Create a POST request
    final request = await customClient.getUrl(url);


    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
/*
    final response = await http.get(
      Uri.parse(Constant.alertNotificationUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&Arai_Nonarai=" +
          Arai +
          "&UserName=" +
          username +
          "&DisplayStatus=" +
          displayStatus +
          "&PageNumber=" +
          pageNumber.toString() +
          "&PageSize=" +
          pageSize.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    */
    print("Dashboard Alert ------->"+responseBody);
    return AlertNotificationResponse.fromJson(jsonDecode(responseBody));
  }

  Future<SearchAlertNotificationResponse> searchalertNotification(
      String token,
      int vendorId,
      int branchId,
      String Arai,
      String username,
      String displayStatus,
      String search,
      int pageNumber,
      int pageSize) async {
  /*  print(Constant.searchAlertNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&Arai_Nonarai=" +
        Arai +
        "&UserName=" +
        username +
        "&DisplayStatus=" +
        displayStatus +
        "&Search=" +
        search +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString());*/

/*
    final response = await http.get(
      Uri.parse(Constant.searchAlertNotificationUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&Arai_Nonarai=" +
          Arai +
          "&UserName=" +
          username +
          "&DisplayStatus=" +
          displayStatus +
          "&Search=" +
          search +
          "&PageNumber=" +
          pageNumber.toString() +
          "&PageSize=" +
          pageSize.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/


    final url = Uri.parse(Constant.searchAlertNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&Arai_Nonarai=" +
        Arai +
        "&UserName=" +
        username +
        "&DisplayStatus=" +
        displayStatus +
        "&Search=" +
        search +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print(responseBody);
    print("Response Body of searchAlertNotificationUrl====="+responseBody);
    print("statusCode"+response.statusCode.toString());

    if(response.statusCode==200)
    {
      return SearchAlertNotificationResponse.fromJson(jsonDecode(responseBody));

    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(responseBody));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return SearchAlertNotificationResponse.fromJson(jsonDecode(responseBody));

    }
    else{
      return SearchAlertNotificationResponse.fromJson(jsonDecode(responseBody));

    }
  }

  Future<DateWiseSearchAlertNotificationResponse>
  getdateWiseSearchalertNotification(
      String token,
      int vendorId,
      int branchId,
      String Arai,
      String username,
      String displayStatus,
      String fromDate,
      String fromTime,
      String toDate,
      String toTime,
      int pagenumber,
      int pagesize) async {
/*
    print(Constant.dateWiseSearchAlertNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&Arai_Nonarai=" +
        Arai +
        "&UserName=" +
        username +
        "&DisplayStatus=" +
        displayStatus +
        "&FromDate=" +
        fromDate +
        "&FromTime=" +
        fromTime +
        "&ToDate=" +
        toDate +
        "&ToTime=" +
        toTime +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString());
*/

   /* final response = await http.get(
      Uri.parse(Constant.dateWiseSearchAlertNotificationUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&Arai_Nonarai=" +
          Arai +
          "&UserName=" +
          username +
          "&DisplayStatus=" +
          displayStatus +
          "&FromDate=" +
          fromDate +
          "&FromTime=" +
          fromTime +
          "&ToDate=" +
          toDate +
          "&ToTime=" +
          toTime +
          "&PageNumber=" +
          pagenumber.toString() +
          "&PageSize=" +
          pagesize.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/

    final url =    Uri.parse(Constant.dateWiseSearchAlertNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&Arai_Nonarai=" +
        Arai +
        "&UserName=" +
        username +
        "&DisplayStatus=" +
        displayStatus +
        "&FromDate=" +
        fromDate +
        "&FromTime=" +
        fromTime +
        "&ToDate=" +
        toDate +
        "&ToTime=" +
        toTime +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print(responseBody);
    return DateWiseSearchAlertNotificationResponse.fromJson(
        jsonDecode(responseBody));
  }

  Future<EditDeviceResponse> clearAlertNotificationById(
      int vendorId,
      int branchid,
      String aRAI_NONARAI,
      String username,
      int alertNotificatioID,
      String token) async {
 /*   print(Constant.clearAlertNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&Arai_Nonarai=" +
        aRAI_NONARAI +
        "&UserName=" +
        username +
        "&AlertNotificationId=" +
        alertNotificatioID.toString());*/

  /*  final response = await http.delete(
      Uri.parse(Constant.clearAlertNotificationUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchid.toString() +
          "&Arai_Nonarai=" +
          aRAI_NONARAI +
          "&UserName=" +
          username +
          "&AlertNotificationId=" +
          alertNotificatioID.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );*/

    final url = Uri.parse(Constant.clearAlertNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&Arai_Nonarai=" +
        aRAI_NONARAI +
        "&UserName=" +
        username +
        "&AlertNotificationId=" +
        alertNotificatioID.toString());
    final request =  await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print(responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

  Future<EditDeviceResponse> clearallAlertNotificationById(int vendorId,
      int branchid, String aRAI_NONARAI, String username, String token) async {
  /*  print(Constant.clearAllNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&Arai_Nonarai=" +
        aRAI_NONARAI +
        "&UserName=" +
        username);
*/



    final url = Uri.parse(Constant.clearAllNotificationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&Arai_Nonarai=" +
        aRAI_NONARAI +
        "&UserName=" +
        username);
    //   try{

    // Open the request with the custom HttpClient
    final request =  await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    print("clearallAlertNotificationById--"+response.statusCode.toString());

final responseBody = await response.transform(utf8.decoder).join();

   /* final response = await http.delete(
      Uri.parse(Constant.clearAllNotificationUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchid.toString() +
          "&Arai_Nonarai=" +
          aRAI_NONARAI +
          "&UserName=" +
          username),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/
    print("clearallAlertNotificationById--"+response.statusCode.toString());
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

  Future<AnalyticReportStatusClickResponse> getanalyticreportstatus(
      String token,
      int vendorId,
      int branchId,
      String openClick,
      String araiNoarai,
      String username,
      int pagenumber,
      int pagesize) async {
 /*   print(Constant.getAnalyticReportStatusClick +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&OptionClicked=" +
        openClick +
        "&ARAI_NONARAI=" +
        araiNoarai +
        "&UserName=" +
        username +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString());*/

    final response = await http.get(
      Uri.parse(Constant.getAnalyticReportStatusClick +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&OptionClicked=" +
          openClick +
          "&ARAI_NONARAI=" +
          araiNoarai +
          "&UserName=" +
          username +
          "&PageNumber=" +
          pagenumber.toString() +
          "&PageSize=" +
          pagesize.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);
    return AnalyticReportStatusClickResponse.fromJson(
        jsonDecode(response.body));
  }

  Future<SearchAnalyticReportStatusClickResponse> searchanalyticreportstatus(
      String token,
      int vendorId,
      int branchId,
      String openClick,
      String araiNoarai,
      String username,
      String vehicleno) async {
/*
    print(Constant.getSearchAnalyticReportStatusClick +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&OptionClicked=" +
        openClick +
        "&ARAI_NONARAI=" +
        araiNoarai +
        "&UserName=" +
        username +
        "&VehicleRegNo=" +
        vehicleno.toString());
*/

    final response = await http.get(
      Uri.parse(Constant.getSearchAnalyticReportStatusClick +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&OptionClicked=" +
          openClick +
          "&ARAI_NONARAI=" +
          araiNoarai +
          "&UserName=" +
          username +
          "&VehicleRegNo=" +
          vehicleno.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);



    if(response.statusCode==200)
    {
      return SearchAnalyticReportStatusClickResponse.fromJson(
          jsonDecode(response.body));
    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(response.body));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return SearchAnalyticReportStatusClickResponse.fromJson(
          jsonDecode(response.body));
    }
    else{
      Fluttertoast.showToast(
          toastLength: Toast.LENGTH_SHORT,
          timeInSecForIosWeb: 1,
          msg: "VehicleRegNo should contain digits & alphabets in MH12AB0015 format only");
      return SearchAnalyticReportStatusClickResponse.fromJson(
          jsonDecode(response.body));
    }

  }

  Future<AnalyticReportDetailsResponse> getanalyticreportdetails(
      String token,
      int vendorId,
      int branchId,
      String openClick,
      String araiNoarai,
      String username,
      int vehiclesrno) async {
  /*  print(Constant.getAnalyticReportDetails +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&OptionClicked=" +
        openClick +
        "&ARAI_NONARAI=" +
        araiNoarai +
        "&UserName=" +
        username +
        "&VehicleSrNo=" +
        vehiclesrno.toString());
*/
    final response = await http.get(
      Uri.parse(Constant.getAnalyticReportDetails +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&OptionClicked=" +
          openClick +
          "&ARAI_NONARAI=" +
          araiNoarai +
          "&UserName=" +
          username +
          "&VehicleSrNo=" +
          vehiclesrno.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);
    return AnalyticReportDetailsResponse.fromJson(jsonDecode(response.body));
  }
  Future<FilterAlertNotificationResponse> filteralertNotification(
      String token,
      int vendorId,
      int branchId,
      String araiNoarai,
      String username,
      String displaystatus,
      List<int> vehicleno,
      List<String> alertcode,
      int pageNumber,
      int pagesize) async {
    // [0].toString()

    String vehiclelistnumbers = "";
    String alertCodelist = "";
    var response;
    var responseBody;

    for (int i = 0; i < vehicleno.length; i++) {
      vehiclelistnumbers = vehiclelistnumbers + vehicleno[i].toString() + ",";
    }

    for (int i = 0; i < alertcode.length; i++) {
      alertCodelist = alertCodelist + alertcode[i].toString() + ",";
    }

    if (vehiclelistnumbers != "" && alertCodelist != "") {
      print("-------------------------------${vehiclelistnumbers}");
      print(Constant.getFilteralertNotificationClick +
         vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNoarai.toString() +
          "&UserName=" +
          username.toString() +
          "&DisplayStatus=" +
          displaystatus.toString() +
          "&VehicleList_SrNo=" +
          vehiclelistnumbers.toString() +
          "&AlertCodeList=" +
          alertCodelist.toString() +
          "&PageNumber=" +
          pageNumber.toString() +
          "&PageSize=" +
          pagesize.toString());
      // print("https://vtsapitesting.m-techinnovations.com:444/api/AlertNotification/AlertFilter?VendorId=1&BranchId=1&ARAI_NONARAI=nonarai&UserName=satyam&DisplayStatus=n&VehicleList=8&VehicleList=55&AlertCodeList=geo&AlertCodeList=RT15&AlertCodeList=NR01");
      // print("https://vtsapitesting.m-techinnovations.com:444/api/AlertNotification/AlertFilter?VendorId=1&BranchId=1&ARAI_NONARAI=nonarai&UserName=Techno&DisplayStatus=n&VehicleList=8,55,39,86,&AlertCodeList=RT15,poi,geo,stop&PageNumber=1&PageSize=10");
     /* response = await http.get(
        Uri.parse(Constant.getFilteralertNotificationClick +
            vendorId.toString() +
            "&BranchId=" +
            branchId.toString() +
            "&ARAI_NONARAI=" +
            araiNoarai +
            "&UserName=" +
            username +
            "&DisplayStatus=" +
            displaystatus +
            "&VehicleList_SrNo=" +
            vehiclelistnumbers +
            "&AlertCodeList=" +
            alertCodelist.toString() +
            "&PageNumber=" +
            pageNumber.toString() +
            "&PageSize=" +
            pagesize.toString()),

        // Uri.parse("https://vtsapitesting.m-techinnovations.com:444/api/AlertNotification/AlertFilter?VendorId=1&BranchId=1&ARAI_NONARAI=nonarai&UserName=satyam&DisplayStatus=n&VehicleList=8&VehicleList=55&AlertCodeList=geo&AlertCodeList=RT15&AlertCodeList=NR01"),
        // Uri.parse(Constant.getFilteralertNotificationClick+""+vendorId.toString()+"&BranchId=1&ARAI_NONARAI=nonarai&UserName=Techno&DisplayStatus=n&VehicleList=8,55,39,86,&AlertCodeList=RT15,poi,geo,stop&PageNumber=1&PageSize=10"),

        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );*/

      final url = Uri.parse(Constant.getFilteralertNotificationClick +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNoarai +
          "&UserName=" +
          username +
          "&DisplayStatus=" +
          displaystatus +
          "&VehicleList_SrNo=" +
          vehiclelistnumbers +
          "&AlertCodeList=" +
          alertCodelist.toString() +
          "&PageNumber=" +
          pageNumber.toString() +
          "&PageSize=" +
          pagesize.toString());

      // Open the request with the custom HttpClient
      final request = await customClient.getUrl(url);
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('Authorization', 'Bearer $token');
      // Set the authorization header with the token

      // Send the request and get the response
       response = await request.close();
       responseBody = await response.transform(utf8.decoder).join();




      print(responseBody);
    }

    print("response.statusCod==="+response.statusCode.toString());
    if(response.statusCode==200)
    {
      return FilterAlertNotificationResponse.fromJson(jsonDecode(responseBody));

    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(responseBody));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return FilterAlertNotificationResponse.fromJson(jsonDecode(responseBody));

    }
    else{
      return FilterAlertNotificationResponse.fromJson(jsonDecode(responseBody));
    }
  }



  Future<AlertFiltersearchmodel> searchFilterAlertNotification(
      String token,
      int vendorId,
      int branchId,
      String araiNoarai,
      String username,
      String displaystatus,
      List<int> vehicleno,
      List<String> alertcode,
      String searchText,
      int pageNumber,
      int pagesize) async {
    String vehiclelistnumbers = "";
    String alertCodelist = "";
    var response;
    var responseBody;

    for (int i = 0; i < vehicleno.length; i++) {
      vehiclelistnumbers = vehiclelistnumbers + vehicleno[i].toString() + ",";
    }

    for (int i = 0; i < alertcode.length; i++) {
      alertCodelist = alertCodelist + alertcode[i].toString() + ",";
    }
    if (vehiclelistnumbers != "" && alertCodelist != "") {
 /*     print(Constant.getSearchFilteralertNotification +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNoarai +
          "&UserName=" +
          username +
          "&DisplayStatus=" +
          displaystatus +
          "&VehicleList_SrNo=" +
          vehiclelistnumbers +
          "&AlertCodeList=" +
          alertCodelist +
          "&Search=" +
          searchText +
          "&PageNumber=" +
          pageNumber.toString() +
          "&PageSize=" +
          pagesize.toString());
*/

      final url = Uri.parse(Constant.getSearchFilteralertNotification +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNoarai +
          "&UserName=" +
          username +
          "&DisplayStatus=" +
          displaystatus +
          "&VehicleList_SrNo=" +
          vehiclelistnumbers +
          "&AlertCodeList=" +
          alertCodelist +
          "&Search=" +
          searchText +
          "&PageNumber=" +
          pageNumber.toString() +
          "&PageSize=" +
          pagesize.toString());

      // Open the request with the custom HttpClient
      final request = await customClient.getUrl(url);
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('Authorization', 'Bearer $token');
      // Set the authorization header with the token

      // Send the request and get the response
       response = await request.close();
       responseBody = await response.transform(utf8.decoder).join();






      /*// print("https://vtsapitesting.m-techinnovations.com:444/api/AlertNotification/SearchAlertFilter?VendorId=1&BranchId=1&Arai_Nonarai=nonarai&UserName=satyam&DisplayStatus=n&VehicleList=8&VehicleList=55&AlertCodeList=poi&AlertCodeList=rt15&Search=vehicl");
      response = await http.get(
        // Uri.parse("https://vtsapitesting.m-techinnovations.com:444/api/AlertNotification/SearchAlertFilter?VendorId=1&BranchId=1&Arai_Nonarai=nonarai&UserName=satyam&DisplayStatus=n&VehicleList=8&VehicleList=55&AlertCodeList=poi&AlertCodeList=rt15&Search=vehicl"),

        Uri.parse(Constant.getSearchFilteralertNotification +
            vendorId.toString() +
            "&BranchId=" +
            branchId.toString() +
            "&ARAI_NONARAI=" +
            araiNoarai +
            "&UserName=" +
            username +
            "&DisplayStatus=" +
            displaystatus +
            "&VehicleList_SrNo=" +
            vehiclelistnumbers +
            "&AlertCodeList=" +
            alertCodelist +
            "&Search=" +
            searchText +
            "&PageNumber=" +
            pageNumber.toString() +
            "&PageSize=" +
            pagesize.toString()),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );*/
      print(responseBody);
    }
    return AlertFiltersearchmodel.fromJson(jsonDecode(responseBody));
  }

  Future<VehicleStatusResponse> getVehicleStatus(
      String token,
      int vendorId,
      int branchId,
      String araiNoarai,
      String fromDate,
      String toDate,
      String formTime,
      String toTime,
      String vehicleRegNo,
      int pageNUmber,
      int pageSize) async {
    var vehiclestatusurl = Constant.getVehicleHistoryDetail +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&Arai_Nonarai=" +
        araiNoarai +
        "&FromDate=" +
        fromDate +
        "&FromTime=" +
        formTime +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime +
        "&VehicleRegNo=" +
        vehicleRegNo +
        "&PageNumber=" +
        pageNUmber.toString() +
        "&PageSize=" +
        pageSize.toString();

print("This is vehicle status url " + vehiclestatusurl);

   /* final response = await http.get(
      Uri.parse(vehiclestatusurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/

    final url = Uri.parse(vehiclestatusurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("statuscodevehical ${response.statusCode}");
    print("getVehicleStatus-"+responseBody);
    return VehicleStatusResponse.fromJson(jsonDecode(responseBody));
  }

  Future<List<VehicleHistoryByIdDetailResponse>> getVehiclehistroyById(
      String token,
      int vendorId,
      int branchId,
      String araiNoarai,
      String fromDate,
      String toDate,
      String formTime,
      String toTime,
      int vehicleHistoryId) async {
 print(Constant.getVehicleHistoryById +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNoarai +
        "&FromDate=" +
        fromDate +
        "&FromTime=" +
        formTime +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime +
        "&vehicleHistoryId=" +
        vehicleHistoryId.toString());

    final response = await http.get(
      Uri.parse(Constant.getVehicleHistoryById +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&Arai_Nonarai=" +
          araiNoarai +
          "&FromDate=" +
          fromDate +
          "&FromTime=" +
          formTime +
          "&ToDate=" +
          toDate.toString() +
          "&ToTime=" +
          toTime +
          "&vehicleHistoryId=" +
          vehicleHistoryId.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);
    return vehicleHistoryByIdDetailResponseFromJson(response
        .body) /*VehicleHistoryByIdDetailResponse.fromJson(jsonDecode(response.body))*/;
  }

  Future<VehicleHistoryFilterResponse> getVehicleHistoryFilter(
      String token,
      int vendorId,
      int branchId,
      String araiNoarai,
      String fromDate,
      String toDate,
      String formTime,
      String toTime,
      List<String> vehicleStatusList,
      List<String> vehicleList,
      int pageNUmber,
      int pageSize) async {
    String vehiclestatusList = "";
    String vehiclelistnumbers = "";

    var response;

    for (int i = 0; i < vehicleStatusList.length; i++) {
      vehiclestatusList =
          vehiclestatusList + vehicleStatusList[i].toString() + ",";
    }
    if (vehiclestatusList != null && vehiclestatusList.length > 0) {
      vehiclestatusList =
          vehiclestatusList.substring(0, vehiclestatusList.length - 1);
    }
    print(vehiclestatusList);
    for (int i = 0; i < vehicleList.length; i++) {
      vehiclelistnumbers = vehiclelistnumbers + vehicleList[i].toString() + ",";
    }
    if (vehiclelistnumbers != null && vehiclelistnumbers.length > 0) {
      vehiclelistnumbers =
          vehiclelistnumbers.substring(0, vehiclelistnumbers.length - 1);
    }
    print("vehiclelistnumbers IMEI---"+vehiclelistnumbers);
    https://vtsapitesting.m-techinnovations.com:444/api/VTSHistory/ApplyVehicleHistoryAPI?VendorId=1
    // &BranchId=1&ARAI_NONARAI=arai&FromDate=29-February-2024&FromTime=0%3A36&ToDate=29-February-2024&
    // ToTime=11%3A55&VehicleStatusList=Idle%2CInactive%2C
    // NoData%2COverspeed%2CRunning%2CStop&VehicleList_IMEINO=85693214587965&PageNumber=1&PageSize=10


    https://vtsapitesting.m-techinnovations.com:444/api/VTSHistory/
    // ApplyVehicleHistoryAPi?VendorId=1&BranchId=1&Arai_Nonarai=arai&FromDate=29-February-2024&
    // FromTime=0:36&ToDate=29-February-2024&ToTime=23:36&VehicleStatusList=Idle,Inactive,NoData,
    // Overspeed,
    // Running,Stop&VehicleList_IMEINO=85693214587965&PageNumber=1&PageSize=10
    if (vehiclestatusList != "") {
   /*   print(Constant.getVehicleHistoryFilterDetail +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&Arai_Nonarai=" +
          araiNoarai +
          "&FromDate=" +
          fromDate +
          "&FromTime=" +
          formTime +
          "&ToDate=" +
          toDate.toString() +
          "&ToTime=" +
          toTime +
          "&VehicleStatusList=" +
          vehiclestatusList +
          "&VehicleList_IMEINO=" +
          vehiclelistnumbers +
          "&PageNumber=" +
          pageNUmber.toString() +
          "&PageSize=" +
          pageSize.toString());*/

      response = await http.get(
        Uri.parse(Constant.getVehicleHistoryFilterDetail +
            "" +
            vendorId.toString() +
            "&BranchId=" +
            branchId.toString() +
            "&Arai_Nonarai=" +
            araiNoarai +
            "&FromDate=" +
            fromDate +
            "&FromTime=" +
            formTime +
            "&ToDate=" +
            toDate.toString() +
            "&ToTime=" +
            toTime +
            "&VehicleStatusList=" +
            vehiclestatusList +
            "&VehicleList=" +
            vehiclelistnumbers +
            "&PageNumber=" +
            pageNUmber.toString() +
            "&PageSize=" +
            pageSize.toString()),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );
      print(response.body);
    }
    return VehicleHistoryFilterResponse.fromJson(jsonDecode(response.body));
  }

  Future<VehicleHistoryFilterResponse> getVehicleHistorysearchFilter(
      String token,
      int vendorId,
      int branchId,
      String araiNoarai,
      String fromDate,
      String toDate,
      String formTime,
      String toTime,
      List<String> vehicleStatusList,
      List<String> vehicleList,
      String searchText,
      int pageNUmber,
      int pageSize) async {
    String vehiclestatusList = "";
    String vehiclelistnumbers = "";

    var response;

    for (int i = 0; i < vehicleStatusList.length; i++) {
      vehiclestatusList =
          vehiclestatusList + vehicleStatusList[i].toString() + ",";
    }
    if (vehiclestatusList != null && vehiclestatusList.length > 0) {
      vehiclestatusList =
          vehiclestatusList.substring(0, vehiclestatusList.length - 1);
    }
    print(vehiclestatusList);
    for (int i = 0; i < vehicleList.length; i++) {
      vehiclelistnumbers = vehiclelistnumbers + vehicleList[i].toString() + ",";
    }
    print(vehiclelistnumbers);

    if (vehiclestatusList != "") {
 /*     print(Constant.getVehicleHistorySearchFilterDetail +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&Arai_Nonarai=" +
          araiNoarai +
          "&FromDate=" +
          fromDate +
          "&FromTime=" +
          formTime +
          "&ToDate=" +
          toDate.toString() +
          "&ToTime=" +
          toTime +
          "&VehicleStatusList=" +
          vehiclestatusList +
          "&VehicleList=" +
          vehiclelistnumbers +
          "&SearchText_VehicleRegNo=" +
          searchText +
          "&PageNumber=" +
          pageNUmber.toString() +
          "&PageSize=" +
          pageSize.toString());
*/
      response = await http.get(
        Uri.parse(Constant.getVehicleHistorySearchFilterDetail +
            "" +
            vendorId.toString() +
            "&BranchId=" +
            branchId.toString() +
            "&Arai_Nonarai=" +
            araiNoarai +
            "&FromDate=" +
            fromDate +
            "&FromTime=" +
            formTime +
            "&ToDate=" +
            toDate.toString() +
            "&ToTime=" +
            toTime +
            "&VehicleStatusList=" +
            vehiclestatusList +
            "&VehicleList=" +
            vehiclelistnumbers +
            "&SearchText_VehicleRegNo=" +
            searchText +
            "&PageNumber=" +
            pageNUmber.toString() +
            "&PageSize=" +
            pageSize.toString()),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );
      print(response.body);
    }
    return VehicleHistoryFilterResponse.fromJson(jsonDecode(response.body));
  }

  Future<List<VehicleStatusWithCountResponse>> getvehiclestatuswithcount(
      String token, int vendorId, int branchId, String araiNonarai) async {
 /*   print(" getvehiclestatuswithcount--"+Constant.getVehilcStatusWithCountUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString());*/

   /* final response = await http.get(
      Uri.parse(Constant.getVehilcStatusWithCountUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNonarai.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/

    final url =  Uri.parse(Constant.getVehilcStatusWithCountUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("getvehiclestatuswithcount--"+responseBody);
    return vehicleStatusWithCountResponseFromJson(responseBody);
  }

  Future<LiveTrackingResponse> getlivetracking(String token, int vendorId,
      int branchId, String trackingStatus, String araiNonarai) async
  {

    final url =  Uri.parse(Constant.getLiveTrackingUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&TrackingStatus=" +
        trackingStatus.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString());

    print("getLiveTrackingUrl: "+Constant.getLiveTrackingUrl +
    "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&TrackingStatus=" +
        trackingStatus.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString());


    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    print("resopse code ${response.statusCode}");
    final responseBody = await response.transform(utf8.decoder).join();
    print("getlivetrackinggg------"+responseBody);

    return LiveTrackingResponse.fromJson(jsonDecode(responseBody));
  }

  Future<List<LiveTrackingByIdResponse>> getlivetrackingById(String token,
      int vendorId, int branchId, String araiNonarai, int transId) async {
  /*  print(Constant.getLiveTrackingByIdUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString() +
        "&TransID=" +
        transId.toString());*/

   /* final response = await http.get(
      Uri.parse(Constant.getLiveTrackingByIdUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNonarai.toString() +
          "&TransID=" +
          transId.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/
    final url =  Uri.parse(Constant.getLiveTrackingByIdUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString() +
        "&TransID=" +
        transId.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    print("getlivetrackingById-----"+responseBody);

    return liveTrackingByIdResponseFromJson(responseBody);
  }

  Future<List<StartLocationResponse>> getStartLocation(
      String token, int vendorId, int branchId, String araiNonarai) async {
   /* print(Constant.getStartLocationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString());*/

    final response = await http.get(
      Uri.parse(Constant.getStartLocationUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNonarai.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);
    return startLocationResponseFromJson(response.body);
  }



  Future<AlertNotification> postLiveAlertNotification(
      String token,
      int vendorId,
      int branchId,
      String imei,
      String vehicleRegNo,
      String vehicleType,
      String alertCode,
      String alertIndication,
      String acUser,
      String araiNonarai,
      ) async {

  /*  final body = {
      "vendorSrNo": vendorId,
      "branchSrNo": branchId,
      "imei": imei,
      "vehicleRegNo": vehicleRegNo,
      "vehicleType": vehicleType,
      "alertCode": alertCode,
      "alertIndication": alertIndication,
      "acUser": acUser,
      "araiNonarai": araiNonarai,

    };
    print("   postAlertNotification Body------------"+body.toString());
    final response = await http.post(
      Uri.parse(Constant.vtslivepostalert),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer $token",
      },
      body: jsonEncode(body),
    );*/

    final url = Uri.parse(Constant.vtslivepostalert);
    final requestData = {
      "vendorSrNo": vendorId,
      "branchSrNo": branchId,
      "imei": imei,
      "vehicleRegNo": vehicleRegNo,
      "vehicleType": vehicleType,
      "alertCode": alertCode,
      "alertIndication": alertIndication,
      "acUser": acUser,
      "araiNonarai": araiNonarai,
    };


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();



    print("postLiveAlertNotification--"+responseBody);
    return AlertNotificationResponseFromJson(responseBody);
  }

  Future<List<StartLocationImei>> getStartLocationImei(String token,
      int vendorId, int branchId, String araiNonarai, String imeino) async {
   /* print(Constant.getStartLocationImeiUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString() +
        "&IMEINO=" +
        imeino.toString());*/

 /*   final response = await http.get(
      Uri.parse(Constant.getStartLocationImeiUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNonarai.toString() +
          "&IMEINO=" +
          imeino.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    */

    final url = Uri.parse(Constant.getStartLocationImeiUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString() +
        "&IMEINO=" +
        imeino.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    print("getStartLocationImei------"+responseBody);





    print("getStartLocationImei---"+responseBody.toString());




    if(response.statusCode==200)
    {
      return startLocationImeiFromJson(responseBody);

    }
    else if(response.statusCode==404)
    {
      Errors e=   Errors.fromJson(jsonDecode(responseBody));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      return startLocationImeiFromJson(responseBody);

    }
    else{
      return startLocationImeiFromJson(responseBody);

    }
  }

  Future<List<StartLocationResponse>> getNextLocation(
      String token, int vendorId, int branchId, String araiNonarai) async {
    print(Constant.getNextLocationUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString());

    final response = await http.get(
      Uri.parse(Constant.getNextLocationUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNonarai.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);
    return startLocationResponseFromJson(response.body);
  }

  //! VTSLive Geofence------------->
  Future<List<VtsLiveGeo>> getvtslivegeo(
      String token,
      int vendorid,
      int branchid,
      String vehicleno,
      ) async {
    /*print("getvtslivegeo URL------"+   Constant.vtslivegeo +
        "" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&VehicleRegNo=" +
        vehicleno.toString());*/
/*    final response = await http.get(
      Uri.parse(Constant.vtslivegeo +
          "" +
          vendorid.toString() +
          "&BranchId=" +
          branchid.toString() +
          "&VehicleRegNo=" +
          vehicleno.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/

    final url = Uri.parse(Constant.vtslivegeo +
        "" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&VehicleRegNo=" +
        vehicleno.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print("getvtslivegeo Response------"+responseBody);

    if (response.statusCode == 200) {
      print(responseBody);
      print("Sucessfully geeting your data");
      return vtsLiveGeoFromJson(responseBody);


    } else {
      print(responseBody);
      return vtsLiveGeoFromJson(responseBody);

    }

  }


  //! VTSLive Geofence------------->
  Future<List<VtsLivePoi>> getvtslivepoi(
      String token,
      int vendorid,
      int branchid,
      String vehicleno,
      ) async {
 /*   print("getvtslivepoiiiiii URL------"+   Constant.vtslivepoi +
        "" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&VehicleRegNo=" +
        vehicleno.toString());*/
   /* final response = await http.get(
      Uri.parse(Constant.vtslivepoi +
          "" +
          vendorid.toString() +
          "&BranchId=" +
          branchid.toString() +
          "&VehicleRegNo=" +
          vehicleno.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/

    final url = Uri.parse(Constant.vtslivepoi +
        "" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&VehicleRegNo=" +
        vehicleno.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("getvtslivepoiiiii Response------"+responseBody);

    if (response.statusCode == 200) {
      print(responseBody);
      print("Sucessfully geeting your data");
      return VtsLivePoiFromJson(responseBody);
      //AddGeofenceResponse.fromJson(jsonDecode(response.body));
    } else {
      print(responseBody);
      return VtsLivePoiFromJson(responseBody);
    }

  }

//! nextlocation ime---------------->
  Future<List<NextLocationImei>> getnextLocationImei(
      String token,
      int vendorId,
      int branchId,
      String araiNonarai,
      String currentimeino,
      int prevTransactionId,
      String prevDate,
      String prevTime,
      String prevIMEINo) async {

   print("getNextLocationImeiUrl============"+Constant.getNextLocationImeiUrl+
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString() +
        "&CurrentIMEINO=" +
        currentimeino.toString() +
        "&PreviousTransactionId=" +
        prevTransactionId.toString() +
        "&PreviousDate=" +
        prevDate.toString() +
        "&PreviousTime=" +
        prevTime.toString() +
        "&PreviousIMEINo=" +
        prevIMEINo.toString()
   );
   /* final response = await http.get(
      Uri.parse(Constant.getNextLocationImeiUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNonarai.toString() +
          "&CurrentIMEINO=" +
          currentimeino.toString() +
          "&PreviousTransactionId=" +
          prevTransactionId.toString() +
          "&PreviousDate=" +
          prevDate.toString() +
          "&PreviousTime=" +
          prevTime.toString() +
          "&PreviousIMEINo=" +
          prevIMEINo.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/
    final url = Uri.parse(Constant.getNextLocationImeiUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString() +
        "&CurrentIMEINO=" +
        currentimeino.toString() +
        "&PreviousTransactionId=" +
        prevTransactionId.toString() +
        "&PreviousDate=" +
        prevDate.toString() +
        "&PreviousTime=" +
        prevTime.toString() +
        "&PreviousIMEINo=" +
        prevIMEINo.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    print("getnextLocationImei------"+responseBody);


    if (response.statusCode == 200) {
      print("Enter in the nextlocation Live----------->" + responseBody);
    } else {
      print(responseBody);
    }
    return nextLocationImeiFromJson(responseBody);
  }

  Future<LiveTrackingFilterResponse> getLiveTrackingFilter(
      String token,
      int vendorId,
      int branchId,
      String araiNonarai,
      List<String> vehicleSrNolist) async {
    String vehiclelistnumbers = "";
    var response;
    var responseBody;

    for (int i = 0; i < vehicleSrNolist.length; i++) {
      vehiclelistnumbers =
          vehiclelistnumbers + vehicleSrNolist[i].toString() + ",";
    }
   /* print(Constant.getLiveTrackingFilterUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelistnumbers.toString());
*/
    if (vehiclelistnumbers != "") {
     /* response = await http.get(
        Uri.parse(Constant.getLiveTrackingFilterUrl +
            "" +
            vendorId.toString() +
            "&BranchId=" +
            branchId.toString() +
            "&ARAI_NONARAI=" +
            araiNonarai.toString() +
            "&&VehicleList_IMEINO=" +
            vehiclelistnumbers.toString()),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );*/


      final url =  Uri.parse(Constant.getLiveTrackingFilterUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNonarai.toString() +
          "&&VehicleList_IMEINO=" +
          vehiclelistnumbers.toString());

      // Open the request with the custom HttpClient
      final request = await customClient.getUrl(url);
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('Authorization', 'Bearer $token');
      // Set the authorization header with the token

      // Send the request and get the response
       response = await request.close();
       responseBody = await response.transform(utf8.decoder).join();


    }
    https://vtsapitesting.m-techinnovations.com:444/api/VTSLive/PostApplyFilter?VendorId=14&BranchId=130&ARAI_NONARAI=nonarai&VehicleList_IMEINO=865006049169254
    print("Response=============="+responseBody);
    return liveTrackingFilterResponseFromJson(responseBody);
  }

  Future<LiveTrackingFilterResponse> getSearchLiveTrackingFilter(
      String token,
      int vendorId,
      int branchId,
      String araiNonarai,
      List<String> vehicleSrNolist,
      String searchText) async {
    String vehiclelistnumbers = "";
    var response;
    var responseBody;

    for (int i = 0; i < vehicleSrNolist.length; i++) {
      vehiclelistnumbers =
          vehiclelistnumbers + vehicleSrNolist[i].toString() + ",";
    }

  /*  print(Constant.getSearchLiveTrackingFilterUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=" +
        araiNonarai.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelistnumbers.toString() +
        "&SearchText_VehicleRegNo=" +
        searchText);*/

    if (vehiclelistnumbers != "") {
  /*   response = await http.get(
        Uri.parse(Constant.getSearchLiveTrackingFilterUrl +
            "" +
            vendorId.toString() +
            "&BranchId=" +
            branchId.toString() +
            "&ARAI_NONARAI=" +
            araiNonarai.toString() +
            "&VehicleList_IMEINO=" +
            vehiclelistnumbers.toString() +
            "&SearchText_VehicleRegNo=" +
            searchText),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );
*/


      final url = Uri.parse(Constant.getSearchLiveTrackingFilterUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&ARAI_NONARAI=" +
          araiNonarai.toString() +
          "&VehicleList_IMEINO=" +
          vehiclelistnumbers.toString() +
          "&SearchText_VehicleRegNo=" +
          searchText);

      // Open the request with the custom HttpClient
      final request = await customClient.getUrl(url);
      request.headers.set('Content-Type', 'application/json');
      request.headers.set('Authorization', 'Bearer $token');
      // Set the authorization header with the token

      // Send the request and get the response
       response = await request.close();
       responseBody = await response.transform(utf8.decoder).join();
    }
    if (response.statusCode == 200) {
      print("Successfully getting your data");

      print("getSearchLiveTrackingFilter--"+responseBody.toString());

      return liveTrackingFilterResponseFromJson(responseBody);

    } else {
      print(responseBody.toString());
      print("Error----------------");
      return liveTrackingFilterResponseFromJson(responseBody);

    }

  }

  Future<List<SearchLiveTrackingResponse>> getSearchLiveTracking(
      String token,
      int vendorId,
      int branchId,
      String araiNonarai,
      String trakingStatus,
      String searchText) async {
    // print(Constant.getSearchLiveTrackingUrl+""+vendorId.toString()+"&BranchId="+branchId.toString()+"&TrackingStatus="+trakingStatus+"&ARAI_NONARAI="+araiNonarai.toString()+"&SearchText_VehicleRegNo="+searchText);


    String url1 =
        "https://vtsapitesting.m-techinnovations.com:444/api/VTSLive/SearchLiveVehicle?VendorId=" +
            vendorId.toString() +
            "&BranchId=" +
            branchId.toString() +
            "&TrackingStatus=" +
            trakingStatus +
            "&ARAI_NONARAI=" +
            araiNonarai +
            "&SearchText_VehicleRegNo=" +
            searchText;
    print(url1);
    print("-----------------------${searchText}");
    /*  final response = await http.get(
      Uri.parse(
        url,
        // Constant.getSearchLiveTrackingUrl+""+vendorId.toString()+"&BranchId="+branchId.toString()+"&TrackingStatus="+trakingStatus+"&ARAI_NONARAI="+araiNonarai.toString()+"&SearchText_VehicleRegNo="+searchText
      ),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

*/

    final url = Uri.parse(url1);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    print("getSearchLiveTracking------"+responseBody);



    print(responseBody);
    return searchLiveTrackingResponseFromJson(responseBody);
  }

  Future<GetGeofenceCreateDetailsResponse> getGeofenceCreateDetails(
      String token,
      int vendorId,
      int branchId,
      int pageNUmber,
      int pageSize) async {
    /*print(Constant.getGeofenceCreateDetailsUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "PageNumber=" +
        pageNUmber.toString() +
        "&PageSize=" +
        pageSize.toString());*/

   /* final response = await http.get(
      Uri.parse(Constant.getGeofenceCreateDetailsUrl +
          "" +
          vendorId.toString() +
          "&BranchId=" +
          branchId.toString() +
          "&PageNumber=" +
          pageNUmber.toString() +
          "&PageSize=" +
          pageSize.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/

    final url =  Uri.parse(Constant.getGeofenceCreateDetailsUrl +
        "" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&PageNumber=" +
        pageNUmber.toString() +
        "&PageSize=" +
        pageSize.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print(responseBody);
    return GetGeofenceCreateDetailsResponse.fromJson(jsonDecode(responseBody));
  }

  Future<EditDeviceResponse> deleteGeofenceCreateById(
      String token, int vendorId, int branchId, int geofenceId) async {
/*
    print(Constant.deleteGeofenceCreateByIdUrl +
        "" +
        vendorId.toString() +
        "/" +
        branchId.toString() +
        "/" +
        geofenceId.toString());
*/



  /*  final response = await http.delete(
      Uri.parse(Constant.deleteGeofenceCreateByIdUrl +
          "" +
          vendorId.toString() +
          "/" +
          branchId.toString() +
          "/" +
          geofenceId.toString()),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/


    final url = Uri.parse(Constant.deleteGeofenceCreateByIdUrl +
        "" +
        vendorId.toString() +
        "/" +
        branchId.toString() +
        "/" +
        geofenceId.toString());

    // Open the request with the custom HttpClient
    final request = await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print(responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

  Future<SearchGeofenceCreateResponse> searchGeofenceCreateDetails(
      String token, int vendorId, int branchId, String searchText) async {
 /*   print(Constant.searchGeofenceCreateByIdUrl +
        "" +
        vendorId.toString() +
        "/" +
        branchId.toString() +
        "/" +
        searchText);*/

    final response = await http.get(
      Uri.parse(Constant.searchGeofenceCreateByIdUrl +
          "" +
          vendorId.toString() +
          "/" +
          branchId.toString() +
          "/" +
          searchText),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);
    return SearchGeofenceCreateResponse.fromJson(jsonDecode(response.body));
  }

//! AddGeofence is created-------------------------------------------------
  Future<AddGeofenceResponse> addGeofence(
      String token,
      int vendorid,
      int branchid,
      String geofencename,
      String category,
      String description,
      int tolerance,
      String showgeofence,
      String latitude,
      String longitude,
      String overlaytype,
      String rectanglebond,
      String rectanglearea,
      String rectanglehectares,
      String rectanglekilometer,
      String rectanglemiles,
      String address,
      List<Map<String,int>> vehicleid,
      String circleBounds,
      String circleRadius,
      String circleArea,
      String circlehectares,
      String circleKilometer,
      String circleMiles,
      String circleCenterLat,
      String circleCenterLng,
      String polygonPath,
      String polygonArea,
      String polygonhectares,
      String polygonKilometer,
      String polygonMiles,

      ) async {



   /* final body =
    {
      "vendorSrNo": vendorid,
      "branchSrNo": branchid,
      "geofenceName": geofencename,
      "category": category,
      "description": description,
      "tolerance": tolerance,
      "showGeofence": showgeofence,
      "locationLatitude": latitude,
      "locationLongitude": longitude,
      "overlayType": overlaytype,
      "circleBounds": circleBounds,
      "circleRadius": circleRadius,
      "circleArea": circleArea,
      "circlehectares": circlehectares,
      "circleKilometer": circleKilometer,
      "circleMiles": circleMiles,
      "circleCenterLat": circleCenterLat,
      "circleCenterLng": circleCenterLng,
      "rectangleBounds": rectanglebond,
      "rectangleArea": rectanglearea,
      "rectanglehectares": rectanglehectares,
      "rectangleKilometer": rectanglekilometer,
      "rectangleMiles": rectanglemiles,
      "polygonPath": polygonPath,
      "polygonArea": polygonArea,
      "polygonhectares": polygonhectares,
      "polygonKilometer": polygonKilometer,
      "polygonMiles": polygonMiles,
      "address": address.toString(),
      "vehicleList":vehicleid
      *//* [
        {"vehicleId": vehicleid},
      ]*//*
    };
    print("geofence Create Body------------"+body.toString());
    final response = await http.post(
      Uri.parse(Constant.addGeofenceUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer $token",
      },
      body: jsonEncode(body),
    );
*/


    final requestData = {
      "vendorSrNo": vendorid,
      "branchSrNo": branchid,
      "geofenceName": geofencename,
      "category": category,
      "description": description,
      "tolerance": tolerance,
      "showGeofence": showgeofence,
      "locationLatitude": latitude,
      "locationLongitude": longitude,
      "overlayType": overlaytype,
      "circleBounds": circleBounds,
      "circleRadius": circleRadius,
      "circleArea": circleArea,
      "circlehectares": circlehectares,
      "circleKilometer": circleKilometer,
      "circleMiles": circleMiles,
      "circleCenterLat": circleCenterLat,
      "circleCenterLng": circleCenterLng,
      "rectangleBounds": rectanglebond,
      "rectangleArea": rectanglearea,
      "rectanglehectares": rectanglehectares,
      "rectangleKilometer": rectanglekilometer,
      "rectangleMiles": rectanglemiles,
      "polygonPath": polygonPath,
      "polygonArea": polygonArea,
      "polygonhectares": polygonhectares,
      "polygonKilometer": polygonKilometer,
      "polygonMiles": polygonMiles,
      "address": address.toString(),
      "vehicleList":vehicleid
    };

    final url = Uri.parse(Constant.addGeofenceUrl);
    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();





  //  print("your token of geoFence------------" + token);
    if (response.statusCode == 201) {
      print("Your data was addedd sucessfully");
      print("ifff"+responseBody);

      return AddGeofenceResponse.fromJson(jsonDecode(responseBody));
    } else if(response.statusCode ==400)
    {
      print(" else ifff"+responseBody);
      return AddGeofenceResponse.fromJson(jsonDecode(responseBody));
    }else
    {
      print(responseBody);
      throw Exception("Failed to loaded Geofence");
    }
  }

  Future<EditDeviceResponse> createAssignMenuRights(
      AssignMenuRightsRequest assignMenuRightsRequest, String token) async {
    print("createAssignMenuRights---> "+Constant.createAssignMenuRightsUrl);


   /* final response = await http.post(
      Uri.parse(Constant.createAssignMenuRightsUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(assignMenuRightsRequest),
    );*/
   /* {
      "vendorSrNo": 0,
    "branchSrNo": 0,
    "updatedBy": "string",
    "userList": [
  {
    "userId": 0
  }
    ],
    "menuList": [
  {
    "menuId": 0
  }
    ]
  }*/

    final requestData = {
    'vendorSrNo': assignMenuRightsRequest.vendorSrNo,
    'branchSrNo': assignMenuRightsRequest.branchSrNo,
    'updatedBy': assignMenuRightsRequest.updatedBy,
    'userList': assignMenuRightsRequest.userList!.map((e) => e.toJson()).toList(),
    'menuList': assignMenuRightsRequest.menuList!.map((e) => e.toJson()).toList(),
    };


    final url = Uri.parse(Constant.createAssignMenuRightsUrl);
   // final requestData = jsonEncode(assignMenuRightsRequest);


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();



    print("createAssignMenuRights-->"+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

  Future<EditDeviceResponse> removeAssignMenuRights(
      AssignMenuRightsRequest assignMenuRightsRequest, String token) async {
    print(Constant.removeAssignMenuRightsUrl);

/*
    final response = await http.post(
      Uri.parse(Constant.removeAssignMenuRightsUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(assignMenuRightsRequest),
    );
*/

    final requestData = {
      'vendorSrNo': assignMenuRightsRequest.vendorSrNo,
      'branchSrNo': assignMenuRightsRequest.branchSrNo,
      'updatedBy': assignMenuRightsRequest.updatedBy,
      'userList': assignMenuRightsRequest.userList!.map((e) => e.toJson()).toList(),
      'menuList': assignMenuRightsRequest.menuList!.map((e) => e.toJson()).toList(),
    };


    final url = Uri.parse(Constant.removeAssignMenuRightsUrl);
    // final requestData = jsonEncode(assignMenuRightsRequest);


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();


    print(responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

// ! here we start--------------
  Future<travel_summary_response> travelsummarydetail(
      String token,
      int vendorid,
      int branchid,
      String arinonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String imeino,
      int pagenumber,
      int pagesize,
      ) async {
    var travelurl = Constant.travelSummaryReportfillvendor +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI="+
        arinonarai.toString()+
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        imeino.toString()+
        "&PageNumber="+
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is travel data url " + travelurl);

  /*  final response =
    await http.get(Uri.parse(travelurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/
    final url = Uri.parse(travelurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

print("travelsummary ${response.statusCode}");
print("travelsummary "+responseBody);


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = travel_summary_response.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = travel_summary_response.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
//! TravelSummary Search web service-------------------------
  Future<TravelSummarySearch> travelsearch_web(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdata,
      String fromtime,
      String todate,
      String totime,
      String searchtext,
      int pagenumber,
      int pagesize,
      ) async {
    var travelsearchurl = Constant.travelSummarySearch +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai&FromDate=" +
        fromdata.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&SearchText=" +
        searchtext.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    // var travelsearchurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/TravelSummaryReport/SearchTravelSummaryReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=10:30&ToDate=30-sep-2022&ToTime=15:30&SearchText=MH12&PageNumber=1&PageSize=10";
    print("This is travel summary search " + travelsearchurl);



 /*   final response =
    await http.get(Uri.parse(travelsearchurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/
    final url = Uri.parse(travelsearchurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    // if (response.statusCode == 200) {
    print("Successfully getting your data 2");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var travelsummaryjson = TravelSummarySearch.fromJson(jsonbody);
    print("Json decoded body2_" + jsonbody.toString());
    return travelsummaryjson;
    // } else {
    //   print(response.body);
    //   throw Exception('Failed to load data');
    // }
  }

  //! TravelSummary Filter web service-----------------
  Future<TravelSummaryFilter> travelfilter_web(
      String token,
      int vendorid,
      int branchid,
      String arinonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      int pagenumber,
      int pagesize,
      ) async {
    var travelfilterurl = Constant.travelSummaryFilter +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI="+
        arinonarai.toString()+
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is travel filter " + travelfilterurl);

    // var travelfilterurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/TravelSummaryReport/FilterTravelSummaryReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=02-sep-2022&FromTime=13:30&ToDate=30-sep-2022&ToTime=19:30&VehicleList=86,76&PageNumber=1&PageSize=10";
    /*final response =
    await http.get(Uri.parse(travelfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(travelfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print("response body"+responseBody);
    if(response.statusCode==200){
      print("Successfully getting your data ");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = TravelSummaryFilter.fromJson(jsonbody);

      return travelsummaryjson;
    }else
    if(response.statusCode==404){
      print("Successfully getting your data ");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = TravelSummaryFilter.fromJson(jsonbody);

      return travelsummaryjson;
    }else{
      throw Exception("Failed to load data");
    }

  }

  //! TravelSummary filter Search web service-------------------------
  Future<Travelsummaryfiltersearch> travelfiltersearch_web(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdata,
      String fromtime,
      String todate,
      String totime,
      String imeino,
      String searchtext,
      int pagenumber,
      int pagesize,
      ) async {
    var travelsearchurl = Constant.travelSummaryFilterSearch +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI="+
        arainonarai.toString()+
        "&FromDate=" +
        fromdata.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO="+
        imeino.toString()+
        "&SearchText=" +
        searchtext.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    // var travelsearchurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/TravelSummaryReport/SearchTravelSummaryReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=10:30&ToDate=30-sep-2022&ToTime=15:30&SearchText=MH12&PageNumber=1&PageSize=10";
    print("This is travel summary search " + travelsearchurl);
   /* final response =
    await http.get(Uri.parse(travelsearchurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(travelsearchurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      print("Successfully getting your data 2");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = Travelsummaryfiltersearch.fromJson(jsonbody);
      print("Json decoded body2_" + jsonbody.toString());
      return travelsummaryjson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data 2");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = Travelsummaryfiltersearch.fromJson(jsonbody);
      print("Json decoded body2_" + jsonbody.toString());
      return travelsummaryjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  //! Route Define Post----------------
  Future<RouteDefinePost> routedefinepost(
      String token,
      int vendorid,
      int branchid,
      String routefrom,
      String routeto,
      String routename,
      String midway,
      ) async {
    /*final body = {
      "vendorSrNo": vendorid,
      "branchSrNo": branchid,
      "routeName": routename.toString(),
      "routeFrom": routefrom.toString(),
      "routeTo": routeto.toString(),
      "latlang": midway.toString()
    };
    print(body.toString());
    final response = await http.post(
      Uri.parse("https://vtsapitesting.m-techinnovations.com:444/api/RouteDefine"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer $token",
      },
      body: jsonEncode(body),
    );*/


    final url =  Uri.parse("https://vtsapitesting.m-techinnovations.com:444/api/RouteDefine");
    final requestData = {
      "vendorSrNo": vendorid,
      "branchSrNo": branchid,
      "routeName": routename.toString(),
      "routeFrom": routefrom.toString(),
      "routeTo": routeto.toString(),
      "latlang": midway.toString()
    };


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();




    print("response----"+response.toString());
    if (response.statusCode == 201) {
      print("Your RouteDefine data was addedd sucessfully");
      print(responseBody);

      return RouteDefinePost.fromJson(jsonDecode(responseBody));
    } else {
      print(responseBody);

      throw Exception("Failed to loaded poidata");
    }
  }

  //! All Data Distance Summary Screen---------------------------
  Future<DistancesummaryEntity> distancesummarydetail(
      String token,
      int vendorid,
      int branchid,
      int pagenumber,
      int pagesize,
      String arinonarai,
      String fromdate,
      String fromtime,
      String totime,
      String todate,
      String IMEINO,
      ) async {
    var distanceurl = Constant.DistanceSummaryReport +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO="+
        IMEINO+
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    /*
    var distanceurl ="https://vtsapitesting.m-techinnovations.com:444/api/DistanceTravelSummary/GetDistanceTravelSummaryReport?"
        "VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=06:30&ToDate=30-sep-2022&ToTime=18:00&IMEINO"
        "=867322033819244&PageNumber=1&PageSize=10";

     */
    print("distance summary url----"+distanceurl.toString());
    final response =
    await http.get(Uri.parse(distanceurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
    if (response.statusCode == 200) {
      print("Successfully getting your data"+response.body.toString());
      var jsonbody = jsonDecode(response.body) as Map<String, dynamic>;

      var distancesummaryjson = DistancesummaryEntity.fromJson(jsonbody);
      print("Json decoded body_" + distancesummaryjson.toString());
      return distancesummaryjson;
    } else {
      print(response.body);
      throw Exception('Failed to load data');
    }
  }

  Future<DistanceSummaryFilter> distancesummaryfilter(
      String token,
      int vendorid,
      int branchid,
      int pagenumber,
      int pagesize,
      String arinonarai,
      String summaryrange,
      String vehiclelist,
      ) async {
    var distanceurl = Constant.distancesummaryfilter +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai" +
        "&SummaryRange=" +
        summaryrange.toString() +
        "&VehicleList_IMEINO=ALL" +
        //vehiclelist.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("Distance summary url dropdownselection------------------"+distanceurl.toString());
    // var distanceurl =
    //   "https://vtsapitesting.m-techinnovations.com:444/api/DistanceTravelSummary/FilterDistanceTravelSummaryReport_SummaryRange?VendorId=1&BranchId=1&ARAI_NONARAI=arai&SummaryRange=months&VehicleList=86,76&PageNumber=1&PageSize=10";
    final response =
    await http.get(Uri.parse(distanceurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
    if (response.statusCode == 200) {
      print("Successfully getting your data"+response.body.toString());
      var jsonbody = jsonDecode(response.body) as Map<String, dynamic>;

      var distancesummaryjson = DistanceSummaryFilter.fromJson(jsonbody);
      print("Json decoded body_" + distancesummaryjson.toString());
      return distancesummaryjson;
    } else {
      print(response.body);
      throw Exception('Failed to load data');
    }
  }
//Distace summary filter search

  Future<DistanceSummarySearchModel> distancesummaryfilterSearch(
      String token,
      int vendorid,
      int branchid,
      int pagenumber,
      int pagesize,
      String arinonarai,
      String summaryrange,
      String vehiclelist,
      String searchtext,
      ) async {
    var distanceurl = Constant.distancesummaryfilterSearch +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai" +
        "&SummaryRange=" +
        summaryrange.toString() +
        "&VehicleList_IMEINO=ALL" +

        "&SearchText=" +
        searchtext.toString()+
        //vehiclelist.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("Distance summary url filter searchhhh------------------"+distanceurl.toString());
    // var distanceurl =
    //   "https://vtsapitesting.m-techinnovations.com:444/api/DistanceTravelSummary/FilterDistanceTravelSummaryReport_SummaryRange?VendorId=1&BranchId=1&ARAI_NONARAI=arai&SummaryRange=months&VehicleList=86,76&PageNumber=1&PageSize=10";
    final response =
    await http.get(Uri.parse(distanceurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
    if (response.statusCode == 200) {
      print("Successfully getting your data"+response.body.toString());
      var jsonbody = jsonDecode(response.body) as Map<String, dynamic>;

      var distancesummaryjson = DistanceSummarySearchModel.fromJson(jsonbody);
      print("Json decoded body_" + distancesummaryjson.toString());
      return distancesummaryjson;
    } else {
      print(response.body);
      throw Exception('Failed to load data');
    }
  }

  // distance summary search
  Future<DistanceSummarySearchModel> distancesummarysearch(
      String token,
      int vendorid,
      int branchid,
      int pagenumber,
      int pagesize,
      String arinonarai,
      String fromdate,
      String fromtime,
      String searchtext,
      String totime,
      String todate,
      ) async {
    var distancesummarysearch = Constant.distancesummarysearch +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=$arinonarai" +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&SearchText=$searchtext" +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    print("distancesummarysearch urll-----------------"+distancesummarysearch.toString());
    final response =
    await http.get(Uri.parse(distancesummarysearch), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
    print("distancesummarysearch response-------------"+response.body.toString());
    var jsonbody = jsonDecode(response.body) as Map<String, dynamic>;
    var distancesummaryjson = DistanceSummarySearchModel.fromJson(jsonbody);
    return distancesummaryjson;
  }

  // Driver wise vehicle assign
  Future<DriverWiseVehicleAssign> driverwisevehicleassign(
      String token,
      int vendorid,
      int branchid,
      int pagenumber,
      int pagesize,
      ) async {
    var driverwisevehicleassignurl = Constant.driverwisevehicleassign +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is driver wise url " + driverwisevehicleassignurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
   /* final response = await http
        .get(Uri.parse(driverwisevehicleassignurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(driverwisevehicleassignurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
      var driverwisevehiclejson = DriverWiseVehicleAssign.fromJson(jsonbody);
      return driverwisevehiclejson;
    }else
    if (response.statusCode == 400) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
      var driverwisevehiclejson = DriverWiseVehicleAssign.fromJson(jsonbody);
      print("Json decoded body_" + driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Driver wise vehicle filter
  Future<DriverWiseVehicleFilter> driverwisevehiclefilter(
      String token,
      int vendorid,
      int branchid,
      String vsrno,
      int pagenumber,
      int pagesize,
      ) async {
    var driverwisevehiclefilternurl = Constant.driverwisevehiclefilter +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&VSrNo=" +
        vsrno.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is driver wise url " + driverwisevehiclefilternurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
/*
    final response = await http
        .get(Uri.parse(driverwisevehiclefilternurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/



    final url = Uri.parse(driverwisevehiclefilternurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = DriverWiseVehicleFilter.fromJson(jsonbody);
      print("Json decoded body_" + driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    } else
    if (response.statusCode == 400) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = DriverWiseVehicleFilter.fromJson(jsonbody);
      print("Json decoded body_" + driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Date wise travel history filter
  Future<DateWiseTravelFilterModel> datewisetravelfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String todate,
      String vehiclelist,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var datewisetravelfilterurl = Constant.datewisetravelfilter +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&ToDate=" +
        todate.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is date wise travel filter url " + datewisetravelfilterurl);

   /* final response = await http
        .get(Uri.parse(datewisetravelfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(datewisetravelfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = DateWiseTravelFilterModel.fromJson(jsonbody);
      print("Json decoded body_" + datewisetravelfilterurl.toString());
      return driverwisevehiclejson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = DateWiseTravelFilterModel.fromJson(jsonbody);
      print("Json decoded body_" + datewisetravelfilterurl.toString());
      return driverwisevehiclejson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Frame packet grid filter
  Future<FrameGridFilterMode> framepacketgridfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var framegridreportfilterurl = Constant.framegridfilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var datewisetravelfilterurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10';

    print("This is frame packet grid filter url " + framegridreportfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
   /* final response = await http
        .get(Uri.parse(framegridreportfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(framegridreportfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    print("response statuscode..."+response.statusCode.toString());
    print("responseBody "+responseBody.toString());


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = FrameGridFilterMode.fromJson(jsonbody);
      print("Json decoded body_" + framegridreportfilterurl.toString());
      print("this is packet frame grid filter data" +
          driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = FrameGridFilterMode.fromJson(jsonbody);
      print("Json decoded body_" + framegridreportfilterurl.toString());
      print("this is packet frame grid filter data" +
         driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Frame packet filter
  Future<FramePacketFilterModel> frampacketfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var framepacketfilterurl = Constant.framefilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var datewisetravelfilterurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/FramePacketReport/FilterFramepacketReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=09:30&ToDate=30-sep-2022&ToTime=20:30&VehicleList=86,76&FramePacketOption=loginpacket&PageNumber=1&PageSize=10';

    print("This is Frame packet filter url " + framepacketfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
  /*  final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var driverwisevehiclejson = FramePacketFilterModel.fromJson(jsonbody);
    print("Json decoded body_" + framepacketfilterurl.toString());
    return driverwisevehiclejson;
    // } else {
    //   print(response.body);
    //   throw Exception('Failed to load data');
    // }
  }

  // filter search
  Future<FrameFilterSearchModel> framefiltersearch(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketfilterurl = Constant.FramefiltersearchUrl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+ searchtext.toString()+
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is Frame packet filter search url " + framepacketfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
/*    final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var driverwisevehiclejson = FrameFilterSearchModel.fromJson(jsonbody);
    print("Json decoded body_" + framepacketfilterurl.toString());
    return driverwisevehiclejson;

  }

  // filter search Grid
  Future<FrameGridFilterSearchModel> framegridfiltersearch(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketfilterurl = Constant.FramegridfiltersearchUrl +

        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+ searchtext.toString()+
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is Frame packet Grid filter search url " + framepacketfilterurl);
  /*  final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print("response status code..."+response.statusCode.toString());
    print("responseBody.."+responseBody.toString());


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = FrameGridFilterSearchModel.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = FrameGridFilterSearchModel.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    }else
    {
      throw Exception('Failed to load data');
    }


  }

  // vehicle status report filter
  Future<VehicleStatusReportFilter> vehiclestatusreportfilter(
      String token,
      int vendorId,
      int branchid,
      String araino,
      String fromdate,
      String fromTime,
      String vehiclelist,
      String toDate,
      String toTime,
      String imeno,
      int pagenumber,
      int pagesize,
      ) async {
    var travelurl = Constant.vehiclestatusfilter +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is Vehicle status filter url " + travelurl);
   /* final response =
    await http.get(Uri.parse(travelurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/



    final url = Uri.parse(travelurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
      var searchtextresponce = VehicleStatusReportFilter.fromJson(jsonbody);
      print("Json decoded body_" + searchtextresponce.toString());
      return searchtextresponce;
    }
    if(response.statusCode==404){
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
      var searchtextresponce = VehicleStatusReportFilter.fromJson(jsonbody);
      print("Json decoded body_" + searchtextresponce.toString());
      return searchtextresponce;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  Future<DriverWiseVehicleAssignSearch> driverwisevehicleassignsearch(
      String token,
      int vendorid,
      int branchid,
      String searchtext,
      int pagenumber,
      int pagesize,
      ) async {
    var drivervehicleassigsearchnurl = Constant.driverwisevehicleassignsearch +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&SearchText=" +
        searchtext.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // print("This is driver wise url "+drivervehicleassigsearchnurl);
    /*
    var driverwisevehicleassignsearch ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/SearchDriverVehicleAssign?VendorId=1&BranchId=1&SearchText=sandhya&PageNumber=1&PageSize=10";

     */
    final response = await http
        .get(Uri.parse(drivervehicleassigsearchnurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(response.body) as Map<String, dynamic>;

      var driverwisevehiclesearchjson =
      DriverWiseVehicleAssignSearch.fromJson(jsonbody);
      print("Json decoded body_" + driverwisevehiclesearchjson.toString());
      return driverwisevehiclesearchjson;
    } else {
      print(response.body);
      throw Exception('Failed to load data');
    }
  }

  Future<DateWiseTravelHistory> datewisetravelhistory(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String todate,
      String imeino,
      int pageSize,
      int pageNumber,
      ) async {
    var datewisetravelhistoryurl = Constant.datewisetravelhistory +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI="+
        arainonarai.toString()+
        "&FromDate=" +
        fromdate.toString() +
        "&ToDate=" +
        todate.toString() +
        "&VehicleList_IMEINO=" +
        imeino.toString()+
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is date wise travel history url " + datewisetravelhistoryurl);

    print("This is date wise travel history url " + datewisetravelhistoryurl);

  /*  final response = await http
        .get(Uri.parse(datewisetravelhistoryurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/


    final url = Uri.parse(datewisetravelhistoryurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();






    print("responsebody"+responseBody);
    if (response.statusCode == 200) {
      print("Successfully getting your data");

      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var datewisetravelhistoryjson = DateWiseTravelHistory.fromJson(jsonbody);
      print("Json decoded body_" + datewisetravelhistoryjson.toString());

      return datewisetravelhistoryjson;
    }
    if(response.statusCode == 404){
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var datewisetravelhistoryjson = DateWiseTravelHistory.fromJson(jsonbody);
      print("Json decoded body_" + datewisetravelhistoryjson.toString());
      return datewisetravelhistoryjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
  // Vehicle wise travel history
  Future<VehicleWiseTravelModel> vehiclewisetravelhistory(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String todate,
      String imeino,
      int pageNumber,
      int pageSize,
      ) async {
    var vehiclewisetravelhistory = Constant.vehiclewisetravelhistory +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI="+
        arainonarai.toString()+
        "&FromDate=" +
        fromdate.toString() +
        "&ToDate=" +
        todate.toString() +
        "&VehicleList_IMEINO=" +
        imeino.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print(
       "This is Vehicle wise travel history url " + vehiclewisetravelhistory);

 /*   final response = await http
        .get(Uri.parse(vehiclewisetravelhistory), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/




    final url = Uri.parse(vehiclewisetravelhistory);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("respons body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var datewisetravelhistoryjson = VehicleWiseTravelModel.fromJson(jsonbody);
      print("Json decoded body_" + datewisetravelhistoryjson.toString());
      return datewisetravelhistoryjson;
    } else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Vehicle wise Time wise travel history


  Future<VehicleWiseTimeWiseTravelModel> vehiclewisetimewisetravelhistory(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String imeino,
      int pageNumber,
      int pageSize,
      ) async {
    var vehiclewisetimewisetravelhistory =
        Constant.vehicletimewisetravelhistory +
            "?VendorId=" +
            vendorid.toString() +
            "&BranchId=" +
            branchid.toString() +
            "&ARAI_NONARAI=" +
            arainonarai.toString()+
            "&FromDate="+
            fromdate.toString() +
            "&FromTime=" +
            fromtime.toString() +
            "&ToDate=" +
            todate.toString() +
            "&ToTime=" +
            totime.toString() +
            "&VehicleList_IMEINO=" +
            imeino.toString() +
            "&PageNumber=" +
            pageNumber.toString() +
            "&PageSize=" +
            pageSize.toString();

    print("This is vehicle wise Time wise travel history url " +
     vehiclewisetimewisetravelhistory);

   /* final response = await http.get(Uri.parse(vehiclewisetimewisetravelhistory),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        });
*/



    final url = Uri.parse(vehiclewisetimewisetravelhistory);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();







    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclewisetravelhistoryjson =
      VehicleWiseTimeWiseTravelModel.fromJson(jsonbody);
      return vehiclewisetravelhistoryjson;
    } else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
  // Vehicle wise FIlter
  Future<VehicleWiseFilterModel> vehiclewisefilter(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String todate,
      String vehiclelist,
      int pageNumber,
      int pageSize,
      ) async {
    var vehiclewisefilter = Constant.vehiclewisefilter +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI="+
        arainonarai.toString()+
        "&FromDate=" +
        fromdate.toString() +
        "&ToDate=" +
        todate.toString() +
        "&Vehiclelist_IMEINO=" +
        vehiclelist.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is vehicle wise Time wise travel filter url " +
       vehiclewisefilter);

  /*  final response =
    await http.get(Uri.parse(vehiclewisefilter), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(vehiclewisefilter);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclewisetravelhistoryjson =
      VehicleWiseFilterModel.fromJson(jsonbody);
      return vehiclewisetravelhistoryjson;
    } else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclewisetravelhistoryjson =
      VehicleWiseFilterModel.fromJson(jsonbody);
      return vehiclewisetravelhistoryjson;
    }
    else {
      throw Exception("Failed to load data");
    }
  }

// filter search
  Future<VehicleWiseFilterSearchModel> vehiclewisefiltersearch(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String todate,
      String vehiclelist,
      String searchtext,
      int pageNumber,
      int pageSize,
      ) async {
    var vehiclewisefilter = Constant.vehiclewisefiltersearch +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai&FromDate=" +
        fromdate.toString() +
        "&ToDate=" +
        todate.toString() +
        "&Vehiclelist_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText=" +
        searchtext.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is vehicle wise Time wise travel filter search url " +
       vehiclewisefilter);

  /*  final response =
    await http.get(Uri.parse(vehiclewisefilter), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/
    final url = Uri.parse(vehiclewisefilter);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var vehiclewisetravelhistoryjson =
    VehicleWiseFilterSearchModel.fromJson(jsonbody);
    return vehiclewisetravelhistoryjson;
  }

  // filter search
  Future<VehicleWiseTWiseFilterSearchModel> vehiclewisetwisefiltersearch(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      int pageNumber,
      int pageSize,
      ) async {
    var vehiclewisefilter = Constant.vehiclewisetwisefiltersearch +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arainonarai.toString()+
        "&FromDate="+
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText=" +
        searchtext.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is vehicle wise Time wise travel filter search url " +
        vehiclewisefilter);

   /* final response =
    await http.get(Uri.parse(vehiclewisefilter), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(vehiclewisefilter);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    if(response.statusCode==200){
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclewisetravelhistoryjson =
      VehicleWiseTWiseFilterSearchModel.fromJson(jsonbody);
      return vehiclewisetravelhistoryjson;
    }else
    {
      throw Exception("failed to load data");
    }

  }

  // Vehicle wise Time wise FIlter
  Future<VehicleWiseTimeWiseFilterModel> vehiclewisetimewisefilter(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      int pageNumber,
      int pageSize,
      ) async {
    var vehiclewisetimewisefilter = Constant.vehicletimewisefilter +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arainonarai.toString()+
        "&FromDate="+
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is vehicle wise Time wise travel filter url " +
      vehiclewisetimewisefilter);

  /*  final response = await http
        .get(Uri.parse(vehiclewisetimewisefilter), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
    */

    final url = Uri.parse(vehiclewisetimewisefilter);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclewisetravelhistoryjson =
      VehicleWiseTimeWiseFilterModel.fromJson(jsonbody);
      return vehiclewisetravelhistoryjson;
    }
    else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclewisetravelhistoryjson =
      VehicleWiseTimeWiseFilterModel.fromJson(jsonbody);
      return vehiclewisetravelhistoryjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Vehicle wise  search
  Future<VehicleWiseSearchModel> vehiclewisesearch(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String todate,
      String searchtxt,
      int pageNumber,
      int pageSize,
      ) async {
    var vehiclewisetimewisefilter = Constant.vehiclewisesearch +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai&FromDate=" +
        fromdate.toString() +
        "&ToDate=" +
        todate.toString() +
        "&SearchText=" +
        searchtxt.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print(
       "This is vehicle wise travel search url " + vehiclewisetimewisefilter);

 /*   final response = await http
        .get(Uri.parse(vehiclewisetimewisefilter), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(vehiclewisetimewisefilter);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var vehiclewisetravelhistoryjson =
    VehicleWiseSearchModel.fromJson(jsonbody);
    return vehiclewisetravelhistoryjson;
    // } else {
    //   print(response.body);
    //   throw Exception('Failed to load data');
    // }
  }

  // Vehicle wise Time wise search
  Future<VehicleWiseTimeWiseSearchModel> vehiclewisetimewisesearch(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String searchtxt,
      int pageNumber,
      int pageSize,
      ) async {
    var vehiclewisetimewisefilter = Constant.vehicletimewisesearch +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arainonarai.toString()+
        "&FromDate="+
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&SearchText=" +
        searchtxt.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is vehicle wise Time wise travel search url " +
        vehiclewisetimewisefilter);

/*    final response = await http
        .get(Uri.parse(vehiclewisetimewisefilter), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(vehiclewisetimewisefilter);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if (response.statusCode == 200) {
      print(responseBody);
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclewisetravelhistoryjson =
      VehicleWiseTimeWiseSearchModel.fromJson(jsonbody);
      return vehiclewisetravelhistoryjson;
    } else
    if (response.statusCode == 404) {
      print(responseBody);
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclewisetravelhistoryjson =
      VehicleWiseTimeWiseSearchModel.fromJson(jsonbody);
      return vehiclewisetravelhistoryjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
  Future<Timewisetravelhistory> timewisetravelhistory(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String imeino,
      int pagenumber,
      int pagesize

      ) async {
    var dateandtimewisetravelhistory = Constant.timewisetravelhistorydistance +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arainonarai.toString()+
        "&FromDate=" +
        fromdate.toString() +
        //"28-nov-2023"+
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        imeino.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString()
    ;
    print("from date....."+ fromdate.toString());
    print("This is date and Time wise travel history url " +
       dateandtimewisetravelhistory);

  /*  final response = await http
        .get(Uri.parse(dateandtimewisetravelhistory), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    })*/;





    final url = Uri.parse(dateandtimewisetravelhistory);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();







    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("response date...."+responseBody.toString());
      print("response date...."+response.toString());

      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic> ;
      print("jsonbody.."+jsonbody.toString());
      print("Timewisetravelhistory.fromJson(jsonbody)"+Timewisetravelhistory.fromJson(jsonbody).toString());
      var vehiclewisetravelhistoryjson =
      Timewisetravelhistory.fromJson(jsonbody);
      print("response date....vehiclewisetravelhistoryjson"+vehiclewisetravelhistoryjson .toString());
      print("vehiclewisetravelhistoryjson"+vehiclewisetravelhistoryjson.totalRecords.toString());
      return vehiclewisetravelhistoryjson;

    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
  // Date and time wise travel
  Future<DateAndTimeWiseTravel> dateandtimewisetravelhistory(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String imeino,
      int pageNumber,
      int pageSize,
      ) async {
    var dateandtimewisetravelhistory = Constant.dateandtimewisedistance +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&IMEINO=" +
        imeino.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is date and Time wise travel history url " +
        dateandtimewisetravelhistory);




 /*   final response = await http
        .get(Uri.parse(dateandtimewisetravelhistory), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(dateandtimewisetravelhistory);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclewisetravelhistoryjson =
      DateAndTimeWiseTravel.fromJson(jsonbody);
      return vehiclewisetravelhistoryjson;
    } else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Date and time wise filter
  Future<DateAndTimeWiseFilter> dateandtimewisefilter(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      int pageNumber,
      int pageSize,
      ) async {
    var dateandtimewisefilter = Constant.dateandtimewisefilter +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&Vehiclelist_IMEINO=" +
        vehiclelist.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is date and Time wise filter url " + dateandtimewisefilter);

/*    final response = await http
        .get(Uri.parse(dateandtimewisefilter), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(dateandtimewisefilter);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var vehiclewisetravelhistoryjson = DateAndTimeWiseFilter.fromJson(jsonbody);
    return vehiclewisetravelhistoryjson;
    // } else {
    //   print(response.body);
    //   throw Exception('Failed to load data');
    // }
  }
  // ota packet filter search Grid
  Future<otafiltersearchgridview> otapacframegridfiltersearch(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketfilterurl = Constant.FramegridfiltersearchUrl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+ searchtext.toString()+
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is Frame packet Grid filter search url " + framepacketfilterurl);
   /* final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    print("response body"+responseBody);
    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = otafiltersearchgridview.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = otafiltersearchgridview.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    }
    else{
      throw Exception("Failed to load data");
    }


  }
  // emr packet filter search Grid
  Future<emrfiltersearchgridview> emrpacframegridfiltersearch(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketfilterurl = Constant.FramegridfiltersearchUrl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+ searchtext.toString()+
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is Frame packet Grid filter search url " + framepacketfilterurl);
   /* final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("response body"+responseBody);
    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = emrfiltersearchgridview.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = emrfiltersearchgridview.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    }
    else{
      throw Exception("Failed to load data");
    }


  }
  // health packet filter search Grid
  Future<healthfiltersearchgridview> healthpacframegridfiltersearch(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketfilterurl = Constant.FramegridfiltersearchUrl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+ searchtext.toString()+
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is Frame packet Grid filter search url " + framepacketfilterurl);
   /* final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    print("response body"+responseBody);
    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = healthfiltersearchgridview.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = healthfiltersearchgridview.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    }
    else{
      throw Exception("Failed to load data");
    }


  }

// login packet filter search Grid
  Future<loginfiltersearchgridview> loginpacframegridfiltersearch(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketfilterurl = Constant.FramegridfiltersearchUrl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+ searchtext.toString()+
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is Frame packet Grid filter search url " + framepacketfilterurl);
   /* final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    print("response.statuscode"+response.statusCode.toString());
    print("responseBody"+responseBody.toString());

    print("response body"+responseBody);
    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = loginfiltersearchgridview.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = loginfiltersearchgridview.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    }
    else{
      throw Exception("Failed to load data");
    }


  }
  // Frame emrpacket grid filter
  Future<emrpacketgridviewModel> frameemrpacketgridfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var framegridreportfilterurl = Constant.framegridfilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var datewisetravelfilterurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10';

    print("This is frame packet grid filter url " + framegridreportfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
  /*  final response = await http
        .get(Uri.parse(framegridreportfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(framegridreportfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    print("response body"+responseBody);
    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = emrpacketgridviewModel.fromJson(jsonbody);
      print("Json decoded body_" + framegridreportfilterurl.toString());
      print("this is packet frame grid filter data" +
          driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = emrpacketgridviewModel.fromJson(jsonbody);
      print("Json decoded body_" + framegridreportfilterurl.toString());
      print("this is packet frame grid filter data" +
        driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Frame otapacket grid filter
  Future<otapacketgridviewModel> frameotapacketgridfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var framegridreportfilterurl = Constant.framegridfilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var datewisetravelfilterurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10';

    print("This is frame packet grid filter url " + framegridreportfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
 /*   final response = await http
        .get(Uri.parse(framegridreportfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(framegridreportfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = otapacketgridviewModel.fromJson(jsonbody);
      print("Json decoded body_" + framegridreportfilterurl.toString());
      print("this is packet frame grid filter data" +
          driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = otapacketgridviewModel.fromJson(jsonbody);
      print("Json decoded body_" + framegridreportfilterurl.toString());
      print("this is packet frame grid filter data" +
         driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
  // Frame healthpacket grid filter
  Future<healthpacketgridviewModel> framehealthpacketgridfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var framegridreportfilterurl = Constant.framegridfilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var datewisetravelfilterurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10';

    print("This is frame packet grid filter url " + framegridreportfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
   /* final response = await http
        .get(Uri.parse(framegridreportfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(framegridreportfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    print("response"+response.statusCode.toString());
    print("responseBody..."+responseBody.toString());



    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = healthpacketgridviewModel.fromJson(jsonbody);
      print("Json decoded body_" + framegridreportfilterurl.toString());
      print("this is packet frame grid filter data" +
          driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }
    if (response.statusCode == 404) {
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = healthpacketgridviewModel.fromJson(jsonbody);
      print("Json decoded body_" + framegridreportfilterurl.toString());
      print("this is packet frame grid filter data" +
        driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
  // Frame loginpacket grid filter
  Future<loginpacketgridviewModel> frameloginpacketgridfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var framegridreportfilterurl = Constant.framegridfilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var datewisetravelfilterurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10';

    print("This is frame packet grid filter url " + framegridreportfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
    /*final response = await http
        .get(Uri.parse(framegridreportfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(framegridreportfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = loginpacketgridviewModel.fromJson(jsonbody);
      print("Json decoded body_" + framegridreportfilterurl.toString());
      print("this is packet frame grid filter data" +
         driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = loginpacketgridviewModel.fromJson(jsonbody);
      print("Json decoded body_" + framegridreportfilterurl.toString());
      print("this is packet frame grid filter data" +
         driverwisevehiclejson.toString());
      return driverwisevehiclejson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
  // date and time wise filter search
  Future<DateTimeWiseDFilterSearchModel> datetimewisefiltersearch(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      int pageNumber,
      int pageSize,
      ) async {
    var dateandtimewisefilter = Constant.DateTimewiseDFilterSearchurl +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&Vehiclelist_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+searchtext.toString()+
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is date and Time wise filter url " + dateandtimewisefilter);

  /*  final response = await http
        .get(Uri.parse(dateandtimewisefilter), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/


    final url = Uri.parse(dateandtimewisefilter);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    // if (response.statusCode == 200) {
    // print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
    print("This is the response data ---- > "+ response.toString());
    print("This is the json data ---- > "+ jsonbody.toString());
    var vehiclewisetravelhistoryjson = DateTimeWiseDFilterSearchModel.fromJson(jsonbody);
    return vehiclewisetravelhistoryjson;

  }

  // Date and time wise search
  Future<DateAndTimeWiseSearchModel> dateandtimewisesearch(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String searchtxt,
      int pageNumber,
      int pageSize,
      ) async {
    var dateandtimewisesearch = Constant.dateandtimewisesearch +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&SearchText=" +
        searchtxt.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is date and Time wise filter url " + dateandtimewisesearch);
/*
    final response = await http
        .get(Uri.parse(dateandtimewisesearch), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/





    final url = Uri.parse(dateandtimewisesearch);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();







    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var vehiclewisetravelhistoryjson =
    DateAndTimeWiseSearchModel.fromJson(jsonbody);
    return vehiclewisetravelhistoryjson;
    // } else {
    //   print(response.body);
    //   throw Exception('Failed to load data');
    // }
  }

  Future<GetOverspeedReportResponse> overspeedreport(
      String token,
      int vendorid,
      int branchid,
      String arai,
      String fromDate,
      String toDate,
      String imeno,
      int pagenumber,
      int pagesize) async {
    var overspeedurl = Constant.getOverSpeedReportUrl +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromDate.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&VehicleList_IMEINO=" +
        imeno +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    print("IMEINO"+ imeno.toString());
    print("This is overspeed url " + overspeedurl);
    // var overspeedurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/VehicleWiseOverSpeedReport/GetOverSpeedReport?VendorId=1&BranchId=1&ARAI_NONARAI=nonarai&FromDate=01-sep-2022&ToDate=30-sep-2022&IMEINO=862430050555255&PageNumber=1&PageSize=10";

  /*  final response =
    await http.get(Uri.parse(overspeedurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(overspeedurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data" +responseBody );
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var overspeedurljson = GetOverspeedReportResponse.fromJson(jsonbody);
      print("Json decoded body_" + overspeedurl.toString());
      return overspeedurljson;
    }
    else if(response.statusCode == 404)
    {
      print("Successfully getting your data" +responseBody );
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var overspeedurljson = GetOverspeedReportResponse.fromJson(jsonbody);
      print("Json decoded body_" + overspeedurl.toString());
      return overspeedurljson;
    }
    else {
      print("Else Block Web Service----------->"+responseBody);
      throw Exception('Failed to load data');
    }
  }


  Future<OverSpeedFilter> overspeedfilter(
      String token,
      int vendorid,
      int branchid,
      String arai,
      String fromDate,
      String toDate,
      String vehiclelist,
      int pagenumber,
      int pagesize) async {
    var overspeedurl = Constant.filterOverSpeedUrl +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromDate.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("Over speed filter url " + overspeedurl);

    // var overspeedurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/VehicleWiseOverSpeedReport/FilterOverSpeed?VendorId=1&BranchId=1&ARAI_NONARAI=nonarai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=8,46&PageNumber=1&PageSize=10";

   /* final response =
    await http.get(Uri.parse(overspeedurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(overspeedurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("This is overspeed filter -------- " + responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var overspeedurljson = OverSpeedFilter.fromJson(jsonbody);
      print("Json decoded body_" + overspeedurl.toString());
      return overspeedurljson;
    }
    else if (response.statusCode == 404) {
      print("rocord not found.................");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var overspeedurljson = OverSpeedFilter.fromJson(jsonbody);
      print("Json decoded body_" + overspeedurl.toString());
      return overspeedurljson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }


// filter search
  Future<OverSpeedFilterSearchModel> overspeedfiltersearch(
      String token,
      int vendorid,
      int branchid,
      String arai,
      String fromDate,
      String toDate,
      String vehiclelist,
      String searchtext,
      int pagenumber,
      int pagesize) async {
    var overspeedurl = Constant.OverSpeedfiltersearchUrl +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromDate.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText=" + searchtext.toString()+
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("Over speed filter search url " + overspeedurl);

    // var overspeedurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/VehicleWiseOverSpeedReport/FilterOverSpeed?VendorId=1&BranchId=1&ARAI_NONARAI=nonarai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=8,46&PageNumber=1&PageSize=10";
/*
    final response =
    await http.get(Uri.parse(overspeedurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(overspeedurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("This is overspeed filter -------- " + responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var overspeedurljson = OverSpeedFilterSearchModel.fromJson(jsonbody);
      print("Json decoded body_" + overspeedurl.toString());
      return overspeedurljson;
    } else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      print("This is overspeed filter -------- " + responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var overspeedurljson = OverSpeedFilterSearchModel.fromJson(jsonbody);
      print("Json decoded body_" + overspeedurl.toString());
      return overspeedurljson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // ----------------------------------
  Future<DateWiseTravelHistory> datewisesearch(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String todate,
      String imeino,
      int pageSize,
      int pageNumber,
      ) async {
    var datewisesearchurl = Constant.datewisesearch +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=arai&FromDate=" +
        fromdate.toString() +
        "&ToDate=" +
        todate.toString() +
        "&IMEINO=867322033819244" +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is date wise travel history url " + datewisesearchurl);

    print("This is date wise travel history url " + datewisesearchurl);

    final response =
    await http.get(Uri.parse(datewisesearchurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(response.body) as Map<String, dynamic>;

      var datewisesearchjson = DateWiseTravelHistory.fromJson(jsonbody);
      print("Json decoded body_" + datewisesearchurl.toString());
      return datewisesearchjson;
    } else {
      print(response.body);
      throw Exception('Failed to load data');
    }
  }

  Future<DateWiseTravelHFilterSearch> datewisetravelfiltersearch(
      String token,
      int vendorid,
      int branchid,
      String arainonarai,
      String fromdate,
      String todate,
      String imeino,
      String searchtext,
      int pageNumber,
      int pageSize,

      ) async {
    var datewisesearchurl = Constant.DatewiseTravelHFilterSearchurl +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI="+
        arainonarai.toString()+
        "&FromDate=" +
        fromdate.toString() +
        "&ToDate=" +
        todate.toString() +
        "&VehicleList_IMEINO=" +
        imeino.toString() +
        "&SearchText="
        +searchtext.toString()+
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is date wise travel history url " + datewisesearchurl);

    print("This is date wise travel history url " + datewisesearchurl);

  /*  final response =
    await http.get(Uri.parse(datewisesearchurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/




    final url = Uri.parse(datewisesearchurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();








    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("response bode"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var datewisesearchjson = DateWiseTravelHFilterSearch.fromJson(jsonbody);
      print("Json decoded body_" + datewisesearchurl.toString());
      return datewisesearchjson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      print("response bode"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var datewisesearchjson = DateWiseTravelHFilterSearch.fromJson(jsonbody);
      print("Json decoded body_" + datewisesearchurl.toString());
      return datewisesearchjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  //Start Search Element in Vehicle Report- API----
  // Future<SearchDatewiseTravelHistryRpt> searchTxtDateWiseTravelHistoryRpt(
  //     String token,
  //     int vendorId,
  //     String fromDate,
  //     String toDate,
  //     String searchText,
  //     int branchId,
  //     int pageNumber,
  //     int pageSize) async {
  //   String searchdmdataurl = Constant.searchDatewiseTravelrurl +
  //       vendorId.toString() +
  //       "&BranchId=1" +
  //       // branchId.toString() +
  //       "&ARAI_NONARAI=arai" +
  //       "&FromDate=01-sep-2022" +
  //       "&ToDate=30-sep-2022" +
  //       "&SearchText=" +
  //       searchText +
  //       "&PageNumber=1" +
  //       // pageNumber.toString() +
  //       "&PageSize=10";
  //   // pageSize.toString();
  //   // String searchdmdataurl ='https://vtsapitesting.m-techinnovations.com:444/api/DeviceMasterReports/SearchDeviceMasterReport?
  //   // VendorId=1&BranchId=1&SearchText=AIS&PageNumber=1&PageSize=8';
  //   https: //vtsgpsapi.m-techinnovations.com/api/DateWiseTravelHistoryReport/SearchDatewiseTravelHistory?
  //   // VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&SearchText=MH12&PageNumber=1&PageSize=10
  //   final response = await http.get(
  //     Uri.parse(searchdmdataurl),
  //     headers: <String, String>{
  //       // 'Content-Type': 'application/json; charset=UTF-8',
  //       'Authorization': "Bearer ${token}",
  //     },
  //   );

  //   var jsonBody =
  //       SearchDatewiseTravelHistryRpt.fromJson(json.decode(response.body));
  //   print("JSon  assign body are:-------------$jsonBody");
  //   return jsonBody;
  // }
//End

// Pritis code ----------------------------------------------------------------
  Future<SearchVehOverSpeedRpt> searchoverspeedRpt(
      String token,
      int vendorId,
      int branchId,
      String arainonarai,
      String fromDate,
      String toDate,
      String searchText,
      int pageNumber,
      int pageSize) async {
    String searchurl = Constant.searchOverSpeedReportUrl +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&ARAI_NONARAI=nonarai" +
        "&FromDate=$fromDate" +
        "&ToDate=$toDate" +
        "&SearchText=" +
        searchText +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();
    // String searchurl ='https://vtsapitesting.m-techinnovations.com:444/api/VehicleWiseOverSpeedReport/SearchOverSpeedReport?VendorId=1&BranchId=1&ARAI_NONARAI=nonarai&FromDate=01-sep-2022&ToDate=30-sep-2022&SearchText=MH&PageNumber=1&PageSize=10';

    print("URi of search overspeed is ----------$searchurl");
   /* final response = await http.get(
      Uri.parse(searchurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/

    final url = Uri.parse(searchurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    print("Response body is:-------->>${response.statusCode}");

    if (response.statusCode == 200) {
      print("Response body is:-------->>${response.statusCode}");
      print("Response body is:-------->>${responseBody}");
      var jsonBody = SearchVehOverSpeedRpt.fromJson(json.decode(responseBody));
      print("JSon  overspeed search body are:-------------$jsonBody");
      return jsonBody;
    }
    if (response.statusCode == 404) {
      print("Response body is:-------->>${response.statusCode}");
      print("Response body is:-------->>${responseBody}");
      var jsonBody = SearchVehOverSpeedRpt.fromJson(json.decode(responseBody));
      print("JSon  overspeed search body are:-------------$jsonBody");
      return jsonBody;
    }
    else {
      throw Exception("Failed to load");
    }
  }

//
  ///Start Search Element in driver veh Assign Report- API----
  Future<SearchDriverwiseVehRpt> searchStrDriverwiseVehicleAssignRpt(
      String token,
      int vendorId,
      int branchId,
      String searchText,
      int pageNumber,
      int pageSize) async {
    String searchdmdataurl = Constant.searchDriverwiseAssignReportUrl +
        vendorId.toString()+
        "&BranchId=$branchId" +
        // branchId.toString() +
        "&SearchText=" +
        searchText .toString()+
        "&PageNumber=$pageNumber" +
        // pageNumber.toString() +
        "&PageSize=$pageSize";

    print("URL of driver wise veh------${searchdmdataurl}");
   /* final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/

    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if(response.statusCode==200){
      var jsonBody = SearchDriverwiseVehRpt.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }else
    if(response.statusCode==400){
      var jsonBody = SearchDriverwiseVehRpt.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }else{
      throw Exception("failed to load data");
    }


  }

  // driverwise vehicle assign filter search
  Future<DriverWiseVAFilterSearchModel> driverwisevafiltersearch(
      String token,
      int vendorid,
      int branchid,
      String vsrno,
      String searchText,
      int pageNumber,
      int pageSize,) async {
    String searchdmdataurl = Constant.driverwisevafiltersearchurl +
        vendorid.toString()+
        "&BranchId=$branchid" +
        "&VSrNo="+vsrno.toString()+
        "&SearchText=" +
        searchText.toString() +
        "&PageNumber=$pageNumber" +
        "&PageSize=$pageSize";

    print("URL of driver wise veh------${searchdmdataurl}");
   /* final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/
    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();








    if(response.statusCode==200){
      var jsonBody = DriverWiseVAFilterSearchModel.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }else
    if(response.statusCode==400){
      var jsonBody = DriverWiseVAFilterSearchModel.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }else{
      throw Exception("Failed to load data");
    }

  }

  /// Search api fpr date wise travel history
  Future<SearchDatewiseTravelHistryRpt> searchTxtDateWiseTravelHistoryRpt(
      String token,
      int vendorId,
      int branchId,
      String arai,
      String fromDate,
      String toDate,
      String searchText,
      int pageNumber,
      int pageSize) async {
    String searchdmdataurl = Constant.searchDatewiseTravelrurl +
        vendorId.toString() +
        "&BranchId=$branchId" +
        // branchId.toString() +
        "&ARAI_NONARAI=$arai" +
        "&FromDate=$fromDate" +
        "&ToDate=$toDate" +
        "&SearchText=" +
        searchText +
        "&PageNumber=$pageNumber" +
        // pageNumber.toString() +
        "&PageSize=$pageSize";
    print("URL datewise travel histry----$searchdmdataurl");
 /*   final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
*/

    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if(response.statusCode==200){
      print("responsebody.."+responseBody);
      var jsonBody =
      SearchDatewiseTravelHistryRpt.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }else
    if(response.statusCode==404){
      print("responsebody.."+responseBody);
      var jsonBody =
      SearchDatewiseTravelHistryRpt.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }
    else
    {
      throw Exception("Failed to load data..");
    }

  }

  /// Search api for frame packet
//  Future<SearchFramePcktRpt> searchTextFramePckt(
//     String token,
//     int vendorId,
//     int branchid,
//     String araino,
//     String fromdate,
//     String fromTime,
//     String toDate,
//     String toTime,
//     String searchText,
//     String frampacketoption,
//     int pagenumber,
//     int pagesize,
//   ) async {
//     // print(
//     //     "${searchStrClass.searchStr}-----Enter in SEARCH assign future api ----$searchText");
//     String searchdmdataurl = Constant.searchFramePacketrurl +
//         vendorId.toString() +
//         "&BranchId=" +
//         branchid.toString() +
//         "&ARAI_NONARAI=$araino" +
//         "&FromDate=$fromdate" +
//         "&FromTime=$fromTime" +
//         "&ToDate=$toDate" +
//         "&ToTime=$toTime" +
//         "&SearchText=$searchText" +
//         "&FramePacketOption=$frampacketoption" +
//         "&PageNumber=" +
//         pagenumber.toString() +
//         "&PageSize=" +
//         pagesize.toString();
//     // String searchdmdataurl =
//     //     "  https://vtsapitesting.m-techinnovations.com:444/api/FramePacketReport/SearchFramePacketReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=07:00&ToDate=30-sep-2022&ToTime=18:00&SearchText=MH12&FramePacketOption=loginpacket&PageNumber=1&PageSize=10";
//     https: //vtsgpsapi.m-techinnovations.com/api/FramePacketReport/
//     // SearchFramepacketReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai
//     // &FromDate=01-sep-2022&FromTime=07:00&ToDate=30-sep-2022&ToTime=18:00
//     // &SearchText=MH12&FramePacketOption=loginpacket&PageNumber=1&PageSize=10

//     print("Search frame url is:----$searchdmdataurl");
//     final response = await http.get(
//       Uri.parse(searchdmdataurl),
//       headers: <String, String>{
//         'Content-Type': 'application/json; charset=UTF-8',
//         'Authorization': "Bearer ${token}",
//       },
//     );
//     // if (response.statusCode == 200) {
//       print("Response body is:-------->>${response.statusCode}");
//       print("Response body is:-------->>${response.body}");
//       var jsonBody = SearchFramePcktRpt.fromJson(json.decode(response.body));
//       print("JSon  assign body are:-------------${jsonBody.data!}");
//       return jsonBody;
//     // } else {
//     //   throw Exception(e);
//     // }
//   }

  /// Search api for frame packet grid
//  Future<SearchFramepacketgrid> searchTextFramePcktgrid(
//     String token,
//     int vendorId,
//     int branchid,
//     String araino,
//     String fromdate,
//     String fromTime,
//     String toDate,
//     String toTime,
//     String searchText,
//     String frampacketoption,
//     int pagenumber,
//     int pagesize,
//   ) async {
//      String searchdmdataurl = Constant.searchFramePacketgridurl +
//         "$vendorId" +
//         "&BranchId=$branchid" +
//         "&ARAI_NONARAI=$araino" +
//         "&FromDate=$fromdate" +
//         "&FromTime=$fromTime" +
//         "&ToDate=$toDate" +
//         "&ToTime=$toTime" +
//         "&SearchText=$searchText" +
//         "&FramePacketOption=$frampacketoption" +
//         "&PageNumber=$pagenumber" +
//         "&PageSize=$pagesize";
//      print("Search frame url is:----$searchdmdataurl");
//     final response = await http.get(
//       Uri.parse(searchdmdataurl),
//       headers: <String, String>{
//         'Content-Type': 'application/json; charset=UTF-8',
//         'Authorization': "Bearer ${token}",
//       },
//     );
//     // if (response.statusCode == 200) {
//       print("Response body is:-------->>${response.statusCode}");
//       print("Response body is:-------->>${response.body}");
//       var jsonBody = SearchFramepacketgrid.fromJson(json.decode(response.body));
//       print("JSon  assign body are:-------------$jsonBody");
//       return jsonBody;
//     // } else {
//     //   print("Exception found from frame pkt grid search..");
//     //   throw Exception("e");
//     // }
//   }

//Future method for search vehicle status report------------
  Future<SearchVehicleStatusRpt> searchvehstatusrpt(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String searchText,
      int pagenumber,
      int pagesize,
      ) async {
    // print(
    //     "${searchStrClass.searchStr}-----Enter in SEARCH assign future api ----$searchText");
    String searchdmdataurl = Constant.searchvehiclestatusreporturl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&SearchText=" +
        searchText +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    // String searchdmdataurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusGroupByReport/SearchVehicleStatusGroupByReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=12%3A30&ToDate=30-sep-2022&ToTime=18%3A30&SearchText=MH12&PageNumber=1&PageSize=10 ";
    print("Search frame url is:----$searchdmdataurl");
   /* final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/






    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if(response.statusCode==200){

      var jsonBody = SearchVehicleStatusRpt.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }
    else
    if(response.statusCode==404){

      var jsonBody = SearchVehicleStatusRpt.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }else{
      throw Exception("Failed to load data");
    }

  }

  /// Search api for Vehicle status group by
  // Future<SearchVehicleStatusGroupRpt> searchvehstatusgrouprpt(
  //   String token,
  //   int vendorId,
  //   int branchid,
  //   String arai,
  //   String fromdate,
  //   String fromTime,
  //   String toDate,
  //   String toTime,
  //   String searchText,
  //   int pagenumber,
  //   int pagesize,
  // ) async {
  // print(
  //     "${searchStrClass.searchStr}-----Enter in SEARCH assign future api ----$searchText");
  //   String searchdmdataurl = Constant.searchvehiclestatusgroupurl +
  //       vendorId.toString() +
  //       "&BranchId=" +
  //       branchid.toString() +
  //       "&ARAI_NONARAI=" +
  //       arai.toString() +
  //       "&FromDate=" +
  //       fromdate.toString() +
  //       "&FromTime=" +
  //       fromTime.toString() +
  //       "&ToDate=" +
  //       toDate.toString() +
  //       "&ToTime=" +
  //       toTime.toString() +
  //       "&SearchText=" +
  //       searchText +
  //       "&PageNumber=" +
  //       pagenumber.toString() +
  //       "&PageSize=" +
  //       pagesize.toString();
  //   // String searchdmdataurl =
  //   //     "https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusGroupByReport/SearchVehicleStatusGroupByReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=12%3A30&ToDate=30-sep-2022&ToTime=18%3A30&SearchText=MH12&PageNumber=1&PageSize=10 ";
  //   print("Search frame url is:----$searchdmdataurl");
  //   final response = await http.get(
  //     Uri.parse(searchdmdataurl),
  //     headers: <String, String>{
  //       'Content-Type': 'application/json; charset=UTF-8',
  //       'Authorization': "Bearer ${token}",
  //     },
  //   );
  //   // if (response.statusCode == 200) {
  //     print("Response body is:-------->>${response.statusCode}");
  //     print("Response body is:-------->>${response.body}");
  //     var jsonBody =
  //         SearchVehicleStatusGroupRpt.fromJson(json.decode(response.body));
  //     print("JSon  assign body are:-------------$jsonBody");
  //     return jsonBody;
  //   // } else {
  //   //   throw Exception(e);
  //   // }
  // }

// search Vehicle status summary
  Future<SearchVehicleStatusSummaryRpt> searchvehicleStatusSummary(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String searchText,
      int pagenumber,
      int pagesize,
      ) async {
    String vehiclestatussummaryurl = Constant.searchvehiclestatussummaryurl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&SearchText=" +
        searchText.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("search url of veh status summary----$vehiclestatussummaryurl");
  /*  final response = await http.get(
      Uri.parse(vehiclestatussummaryurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
*/

    final url = Uri.parse(vehiclestatussummaryurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      var jsonBody =
      SearchVehicleStatusSummaryRpt.fromJson(json.decode(responseBody));

      return jsonBody;
    }else
    if(response.statusCode == 404){
      var jsonBody =
      SearchVehicleStatusSummaryRpt.fromJson(json.decode(responseBody));

      return jsonBody;
    }else{
      throw Exception("failed to load data");
    }

  }
// ----------------------------------------------------------------

// Vehicle status filter search
  Future<VehicleStatusRFilterSearchModel> vehstatusfiltersearch(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String imeino,
      String searchText,
      int pagenumber,
      int pagesize,
      ) async {
    String vehiclestatussummaryurl = Constant.vehstatusfiltersearchurl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" + imeino.toString()+
        "&SearchText=" +
        searchText.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("search url of veh status summary----$vehiclestatussummaryurl");
   /* final response = await http.get(
      Uri.parse(vehiclestatussummaryurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
*/

    final url = Uri.parse(vehiclestatussummaryurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    if(response.statusCode==200){
      var jsonBody =
      VehicleStatusRFilterSearchModel.fromJson(json.decode(responseBody));

      return jsonBody;
    }else
    if(response.statusCode==404){
      var jsonBody =
      VehicleStatusRFilterSearchModel.fromJson(json.decode(responseBody));

      return jsonBody;
    }else
    {
      throw Exception("Failed to load data");
    }

  }

  // vehicle Summary filter search
  Future<VehicleSummaryFilterSearchModel> vehsummaryfiltersearch(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String imeino,
      String searchText,
      int pagenumber,
      int pagesize,
      ) async {
    String vehiclestatussummaryurl = Constant.vehsummaryfiltersearchurl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" +
        imeino.toString()+
        "&SearchText=" +
        searchText.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("search url of veh summary----$vehiclestatussummaryurl");
  /*  final response = await http.get(
      Uri.parse(vehiclestatussummaryurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/

    final url = Uri.parse(vehiclestatussummaryurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if(response.statusCode==200){
      var jsonBody =
      VehicleSummaryFilterSearchModel.fromJson(json.decode(responseBody));
      return jsonBody;
    }else
    if(response.statusCode==404){

      var jsonBody =
      VehicleSummaryFilterSearchModel.fromJson(json.decode(responseBody));
      return jsonBody;
    }else{
      throw Exception("Failed to load data");
    }

  }


// vehicle Group filter search
// vehicle Group filter search
  Future<VehicleGroupFilterSearchModel> vehgroupfiltersearch(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String imeino,
      String searchText,
      int pagenumber,
      int pagesize,
      ) async {
    String vehiclestatussummaryurl = Constant.vehgroupfiltersearchurl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" + imeino.toString()+
        "&SearchText=" +
        searchText.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("search url of veh summary----$vehiclestatussummaryurl");
   /* final response = await http.get(
      Uri.parse(vehiclestatussummaryurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/


    final url = Uri.parse(vehiclestatussummaryurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    if(response.statusCode==200){
      var jsonBody =
      VehicleGroupFilterSearchModel.fromJson(json.decode(responseBody));
      return jsonBody;
    }else
    if(response.statusCode==404){
      var jsonBody =
      VehicleGroupFilterSearchModel.fromJson(json.decode(responseBody));
      return jsonBody;
    }else
    {
      throw Exception("Failed to load data");
    }

  }








// search device master
  Future<SearchDeviceMasterReport> findStringInDMReport(
      String token,
      int vendorId,
      int branchId,
      String searchText,
      int pageNumber,
      int pageSize) async {
    print(
       "${searchStrClass.searchStr}-----Enter in SEARCH dm future api ----$searchText");
    String searchdmdataurl = Constant.searchDeviceMasterReportUrl +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&SearchText=" +
        searchText +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("page number....."+ pageNumber.toString());
    print("page size....."+ pageSize.toString());
    // String searchdmdataurl ='https://vtsapitesting.m-techinnovations.com:444/api/DeviceMasterReports/SearchDeviceMasterReport?
    // VendorId=1&BranchId=1&SearchText=AIS&PageNumber=1&PageSize=8';
    print("URi is DM Report---------$searchdmdataurl");
    /*final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/

    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print("response search....."+responseBody);
    if (response.statusCode == 200) {
      var jsonBody =
      SearchDeviceMasterReport.fromJson(json.decode(responseBody));
      print("JSon  dm body are:-------------$jsonBody");
      return jsonBody;
    }
    else if(response.statusCode == 400){
      var jsonBody =
      SearchDeviceMasterReport.fromJson(json.decode(responseBody));
      print("JSon  dm body are:-------------$jsonBody");
      return jsonBody;
    }
    else  {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

// device master filter search
  Future<DeviceMasterFilterSearchModel> devicemasterfiltersrch(
      String token,
      int vendorId,
      int branchId,
      String deviceno,
      String searchText,
      int pageNumber,
      int pageSize) async {
    print(
    "${searchStrClass.searchStr}-----Enter in SEARCH dm future api ----$searchText");
    String searchdmdataurl = Constant.DeviceMasterFilterSearchUrl +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&DeviceNo="+
        deviceno.toString() +
        "&SearchText=" +
        searchText +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize="+
        pageSize.toString();
    print("page number search.... "+pageNumber.toString());
    print("URi is DM filtersearch Report---------$searchdmdataurl");
    /*final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
*/
    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if (response.statusCode == 200) {
      var jsonBody =
      DeviceMasterFilterSearchModel.fromJson(json.decode(responseBody));
      print("JSon  dm body are:-------------$jsonBody");
      return jsonBody;
    }
    else if(response.statusCode == 400){
      var jsonBody =
      DeviceMasterFilterSearchModel.fromJson(json.decode(responseBody));
      print("JSon  dmm body are:-------------"+responseBody);
      return jsonBody;
    }
    else  {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }


  // device master filter
  Future<DeviceMasterFilterModel> devicemasterwebfilter(
      String token,
      int vendorid,
      int branchid,
      String deviceno,
      int pageSize,
      int pageNumber,
      ) async {
    var devicemasterurl = Constant.devicemasterfilterurl +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&DeviceNo=" +
        deviceno.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();
    print("urrrrl------"+devicemasterurl);
    // var devicemasterurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/DeviceMasterReports/FilterApplyDeviceReport?VendorId=1&BranchId=1&DeviceNo=DC00001&PageNumber=1&PageSize=10";

    print("This is device master filter url " + devicemasterurl);

   /* final response =
    await http.get(Uri.parse(devicemasterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(devicemasterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var ddevicemasterjson = DeviceMasterFilterModel.fromJson(jsonbody);
    print("Json decoded body_" + devicemasterurl.toString());
    return ddevicemasterjson;
    // } else {
    //   print(response.body);
    //   throw Exception('Failed to load data');
    // }
  }

  // Vehicle Status Report Driver code
  Future<VehicleStatusReportDriverCodeModel> vsrdcdrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusReport/FillVehicleListIMEINo/${vendorid}/${branchid}";

    print("This is vehicle status report filter driver code url " +
      dmfdrivercodeurl);

   /* final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/



    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      VehicleStatusReportDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      VehicleStatusReportDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Vehicle Status Summary Driver code
  Future<VehicleStatusSummaryDriverCodeModel> vssdcdrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusSummaryReport/FillVehicleListIMEINo/${vendorid}/${branchid}";

    print("This is vehicle status report filter driver code url " +
   dmfdrivercodeurl);

    /*final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });

*/

    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      VehicleStatusSummaryDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      VehicleStatusSummaryDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Vehicle Status Group Driver code
  Future<VehicleStatusGroupDriverCodeModel> vsgdcdrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusGroupByReport/FillVehicleListIMEINo/${vendorid}/${branchid}";

    print("This is vehicle status report filter driver code url " +
           dmfdrivercodeurl);

  /*  final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/




    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      VehicleStatusGroupDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      VehicleStatusGroupDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Vehicle wise Driver code
  Future<VehicleWiseDriverCodeModel> vwdrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/VehicleWiseTravelHistoryReport/FillVehicleList_IMEINo/${vendorid}/${branchid}";

    print("This is vehicle status report filter driver code url " +
        dmfdrivercodeurl);

   /* final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/


    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      VehicleWiseDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      VehicleWiseDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

// Vehicle wise time wise Driver code
  Future<VehicleWiseTwiseDriverCodeModel> vwtwdrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/VehiclewiseTimewiseTravelHistoryReport/FillVehicleList_IMEINo/${vendorid}/${branchid}";

    print("This is vehicle status report filter driver code url " +
       dmfdrivercodeurl);

  /*  final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();








    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      VehicleWiseTwiseDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    } else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      VehicleWiseTwiseDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }




  // Vehicle VSrNo
  Future<VehicleVSrNoModel> vehiclevsrno(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/Vehicles/FillVehicleListVSrNoAll/${vendorid}/${branchid}";
    print("This is vehicle vsrno url " + dmfdrivercodeurl);

 /*   final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();






    print("response---"+responseBody);
    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = VehicleVSrNoModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    } else {
      Errors e=   Errors.fromJson(jsonDecode(responseBody));
      print("Message---"+ e.message.toString());
      print("Message---"+ e.succeeded.toString());


      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_SHORT,
        timeInSecForIosWeb: 1,
        msg: e.message.toString(),);
      print("else----"+responseBody);
      //   throw Exception('Failed to load data');
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = VehicleVSrNoModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
  }


/*
  // Vehicle VSrNo
  Future<VehicleMasterVSrModel> vehiclemastervsrno(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/VehicleMasterReports/FillVehicleVSrNo/${vendorid}/${branchid}";

    print("This is vehicle vsrno url " + dmfdrivercodeurl);

    final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(response.body) as Map<String, dynamic>;

      var vehiclemasterjson = VehicleMasterVSrModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return vehiclemasterjson;
    } else {
      print(response.body);
      throw Exception('Failed to load data');
    }
  }
*/


  // Vehicle VSrNo
  Future<VehicleMasterVSrModel> vehiclemastervsrno(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/VehicleMasterReports/FillVehicleVSrNo/${vendorid}/${branchid}";

    print("This is vehicle vsrno url " + dmfdrivercodeurl);

   /* final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/
    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print("Json decoded body_========" + responseBody.toString());

    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      print("Json decoded body_========" + responseBody.toString());

      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclemasterjson = VehicleMasterVSrModel.fromJson(jsonbody);
      print("Json decoded body_========" + responseBody.toString());
      return vehiclemasterjson;
    } else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      print("Json decoded body_========" + responseBody.toString());

      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclemasterjson = VehicleMasterVSrModel.fromJson(jsonbody);
      print("Json decoded body_========" + responseBody.toString());
      return vehiclemasterjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Frame packet option
  Future<FramePacketOptionGridModel> framepacketoptiongrid(
      String token,
      String arai,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/FramePacketGridviewReport/FillFramePacket?ARAI_NONARAI=arai";

    print("This is vehicle vsrno url " + dmfdrivercodeurl);

    /*final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = FramePacketOptionGridModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    } else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Driver Master Driver code
  Future<DriverMasterDriverCodeModel> drivermasterdrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/DriverMasterReports/FillDriver/${vendorid}/${branchid}";

    print("This is vehicle status report filter driver code url " +
       dmfdrivercodeurl);

   /* final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/



    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = DriverMasterDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = DriverMasterDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // device master filter driver code (dmfdrivercode)
  Future<DeviceDriverCode> dmfdrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/DeviceMasterReports/FillDevice/${vendorid}/${branchid}";

    print("This is device master filter driver code url " + dmfdrivercodeurl);

  /*  final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = DeviceDriverCode.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = DeviceDriverCode.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Date wise Driver code
  Future<DateWiseDriverCodeModel> datewisedrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/FillVehicleList_IMEINo/${vendorid}/${branchid}";

    print("This is date wise vehicle assign filter driver code url " +
       dmfdrivercodeurl);

/*
    final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });

*/


    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = DateWiseDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = DateWiseDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  Future<DateAndTimeWiseDriverCodeModel> dateandtimewisedrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/TimeWiseTravelHistoryReport/FillVehicleList_IMEINo/${vendorid}/${branchid}";

    print("This is date and time wise vehicle assign filter driver code url " +
       dmfdrivercodeurl);

    /*final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/




    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = DateAndTimeWiseDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = DateAndTimeWiseDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Driver wise Driver code
  Future<DriverWiseDriverCodeModel> driverwisedrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/FillVehicleVSrNo/${vendorid}/${branchid}";

    print("This is driver wise vehicle assign filter driver code url " +
     dmfdrivercodeurl);

 /*   final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = DriverWiseDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = DriverWiseDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Frame packet driver code
  Future<FramePacketRptDriverCodeModel> framepacketdrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/FramePacketReport/FillVehicleListIMEINo/${vendorid}/${branchid}";

    print("This is frame packet filter driver code url " + dmfdrivercodeurl);

    /*final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/



    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = FramePacketRptDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = FramePacketRptDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Frame packet grid driver code
  Future<FramePacketGridRptDriverCodeModel> framepacketgriddrivercode(
      String token,
      int vendorid,
      int branchid,
      ) async {
    var dmfdrivercodeurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/FramePacketGridviewReport/FillVehicleListIMEINo/${vendorid}/${branchid}";

    print(
        "This is frame packet grid filter driver code url " + dmfdrivercodeurl);

  /*  final response =
    await http.get(Uri.parse(dmfdrivercodeurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(dmfdrivercodeurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      FramePacketGridRptDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson =
      FramePacketGridRptDriverCodeModel.fromJson(jsonbody);
      print("Json decoded body_" + dmfdrivercodeurl.toString());
      return ddevicemasterjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Overspeed vehicle filter
  Future<OverSpeedVehicleFilter> overspeedvehiclefilter(
      String token,
      int vendorId,
      int branchId,
      ) async {
    var overspeedvehiclefilterurl =
        "https://vtsapitesting.m-techinnovations.com:444/api/VehicleWiseOverSpeedReport/FillVehicleList_IMEINo/${vendorId}/${branchId}";

    print("This is overspeed vehicle filter  url " + overspeedvehiclefilterurl);

    /*final response = await http
        .get(Uri.parse(overspeedvehiclefilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(overspeedvehiclefilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = OverSpeedVehicleFilter.fromJson(jsonbody);
      print("Json decoded body_" + overspeedvehiclefilterurl.toString());
      return ddevicemasterjson;
    }
    else
    if (response.statusCode == 404) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = OverSpeedVehicleFilter.fromJson(jsonbody);
      print("Json decoded body_" + overspeedvehiclefilterurl.toString());
      return ddevicemasterjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data ovrespeed');
    }
  }

  //get vehicle master report
  Future<VehicleReportDetails> getvehicleMasterdetailReport(String token,
      int vendorId, int branchId, int pageNumber, int pageSize) async {
    print("Enter in api----");
    String allvehicledetailurl = Constant.getVehcleReportUrl +
        vendorId.toString() +
        "&Branchid=" +
        branchId.toString() +
        "&pageNumber=" +
        pageNumber.toString() +
        "&pageSize=" +
        pageSize.toString();

    // String allvehicledetailurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/VehicleMasterReports/GetVehicleReport?VendorId=1&BranchId=1&PageNumber=1&PageSize=5';
    print("uri is------------" + allvehicledetailurl);
/*
    final response = await http.get(
      Uri.parse(allvehicledetailurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
*/


    final url = Uri.parse(allvehicledetailurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if(response.statusCode==200){
      print("successfully getting your data");
      print(responseBody);
      var jsonBody = VehicleReportDetails.fromJson(json.decode(responseBody));
      return jsonBody;
    }else if(response.statusCode==400){
      print(responseBody);
      var jsonBody = VehicleReportDetails.fromJson(json.decode(responseBody));
      return jsonBody;
    }else{
      throw Exception("Failed to load data");
    }

  }

  //vehicle masterfiltersearch
  Future<Vehiclemaster> vehiclemasterfiltersearch(
      String token,
      int vendorid,
      int branchid,
      String VsrNo,
      String searchtext,
      int pagenumber,
      int pagesize
      ) async {
    var vehiclemasterfiltersearch = Constant.vehiclefiltersearch+
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&VSrNo=" +
        VsrNo.toString() +
        "&SearchText="+
        searchtext.toString()+
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is vehicle filtersearch "  + vehiclemasterfiltersearch);

  /*  final response =
    await http.get(Uri.parse(vehiclemasterfiltersearch), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(vehiclemasterfiltersearch);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclemasterjson = Vehiclemaster.fromJson(jsonbody);
      print("Json decoded body_" + vehiclemasterfiltersearch.toString());
      return vehiclemasterjson;
    }else
    if(response.statusCode==400){
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
      var vehiclemasterjson = Vehiclemaster.fromJson(jsonbody);
      print("Json decoded body_" + vehiclemasterfiltersearch.toString());
      return vehiclemasterjson;

    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
//vehicle masterfiltersearch
  Future<Vehiclemaster> vehiclefiltersearch(
      String token,
      int vendorid,
      int branchid,
      String VsrNo,
      String searchtext,
      int pagenumber,
      int pagesize
      ) async {
    var vehiclemasterfiltersearch = Constant.vehiclefiltersearch+
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&VSrNo=" +
        VsrNo.toString() +
        "&SearchText="+
        searchtext.toString()+
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is vehicle filtersearch "  + vehiclemasterfiltersearch);

    /*final response =
    await http.get(Uri.parse(vehiclemasterfiltersearch), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/
    final url = Uri.parse(vehiclemasterfiltersearch);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      print("Successfully getting your driver code data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var vehiclemasterjson = Vehiclemaster.fromJson(jsonbody);
      print("Json decoded body_" + vehiclemasterfiltersearch.toString());
      return vehiclemasterjson;
    }else
    if(response.statusCode==400){
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
      var vehiclemasterjson = Vehiclemaster.fromJson(jsonbody);
      print("Json decoded body_" + vehiclemasterfiltersearch.toString());
      return vehiclemasterjson;

    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
  // Vehicle Report Filter
  Future<VehicleReportFilter> vehiclereportfilter(
      String token,
      int vendorId,
      int branchid,
      String vsrno,
      int pagenumber,
      int pagesize,
      ) async {
    var vehiclereporturl = Constant.filterVehicleReporturl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&VSrNo=" +
        vsrno.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var vehiclereporturl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/VehicleMasterReports/ApplyFilterVehicleMaster?VendorId=1&BranchId=1&VSrNo=8&PageNumber=1&PageSize=10";

    print("This is vehicle report filter url " + vehiclereporturl);

    /*final response =
    await http.get(Uri.parse(vehiclereporturl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(vehiclereporturl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print("Successfully getting your data" + responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = VehicleReportFilter.fromJson(jsonbody);
      print("Json decoded body_" + vehiclereporturl.toString());
      return ddevicemasterjson;
    } else
    if (response.statusCode == 400) {
      print("Successfully getting your data" + responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = VehicleReportFilter.fromJson(jsonbody);
      print("Json decoded body_" + vehiclereporturl.toString());
      return ddevicemasterjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Vehicle Summary Report Filter
  Future<VehicleSummaryFilterModel> vehiclersummaryfilter(
      String token,
      int vendorId,
      int branchid,
      String araino,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String vehiclelist,
      int pagenumber,
      int pagesize,
      ) async {
    var vehiclereporturl = Constant.vehiclesummaryfilter +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        araino.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var vehiclereporturl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusSummaryReport/FilterVehicleStatusSummaryReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=08:30&ToDate=30-sep-2022&ToTime=19:30&VehicleList=86,76&PageNumber=1&PageSize=10";

    print(
        "This is vehicle status summary report filter url " + vehiclereporturl);

  /*  final response =
    await http.get(Uri.parse(vehiclereporturl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/



    final url = Uri.parse(vehiclereporturl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      print("Successfully getting your data" + responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = VehicleSummaryFilterModel.fromJson(jsonbody);
      print("Json decoded body_" + vehiclereporturl.toString());
      return ddevicemasterjson;
    } else
    if(response.statusCode ==404){
      print("Successfully getting your data" + responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = VehicleSummaryFilterModel.fromJson(jsonbody);
      print("Json decoded body_" + vehiclereporturl.toString());
      return ddevicemasterjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Vehicle group Report Filter
  Future<VehicleGroupFilterModel> vehiclergroupfilter(
      String token,
      int vendorId,
      int branchid,
      String araino,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String vehiclelist,
      int pagenumber,
      int pagesize,
      ) async {
    var vehiclereporturl = Constant.vehiclegroupfilter +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        araino.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var vehiclereporturl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusGroupByReport/FilterVehicleStatusGroupByReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=08:30&ToDate=30-sep-2022&ToTime=19:30&VehicleList=86,76&PageNumber=1&PageSize=10";

    print("This is vehicle status group report filter url " + vehiclereporturl);

 /*   final response =
    await http.get(Uri.parse(vehiclereporturl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/


    final url = Uri.parse(vehiclereporturl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      print("Successfully getting your data" + responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = VehicleGroupFilterModel.fromJson(jsonbody);
      print("Json decoded body_" + responseBody);
      return ddevicemasterjson;
    }else
    if(response.statusCode==404){
      print("Successfully getting your data" + responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddevicemasterjson = VehicleGroupFilterModel.fromJson(jsonbody);
      print("Json decoded body_" + responseBody);
      return ddevicemasterjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  Future<SearchFramePcktRpt> searchTextFramePckt(
      String token,
      int vendorId,
      int branchid,
      String araino,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String searchText,
      String frampacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // print(
    //     "${searchStrClass.searchStr}-----Enter in SEARCH assign future api ----$searchText");
    String searchdmdataurl = Constant.searchFramePacketrurl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=$araino" +
        "&FromDate=$fromdate" +
        "&FromTime=$fromTime" +
        "&ToDate=$toDate" +
        "&ToTime=$toTime" +
        "&SearchText=$searchText" +
        "&FramePacketOption=$frampacketoption" +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    // pageSize.toString();
    // String searchdmdataurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/FramePacketReport/SearchFramepacketReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=12%3A30&ToDate=30-sep-2022&ToTime=18%3A30&SearchText=MH12&FramePacketOption=loginpacket&PageNumber=1&PageSize=10";
    // https: //vtsgpsapi.m-techinnovations.com/api/FramePacketReport/SearchFramepacketReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=07:00&ToDate=30-sep-2022&ToTime=18:00&SearchText=MH12&FramePacketOption=loginpacket&PageNumber=1&PageSize=10

    print("Search frame url is:----$searchdmdataurl");
  /*  final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/

    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    var jsonBody = SearchFramePcktRpt.fromJson(json.decode(responseBody));

    return jsonBody;
  }

//! SearchFramePacket GridAPI------------------------------
  Future<SearchFramepacketgrid> searchTextFramePcktgrid(
      String token,
      int vendorId,
      int branchid,
      String araino,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String searchText,
      String frampacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    String searchdmdataurl = Constant.searchFramePacketgridurl +
        "$vendorId" +
        "&BranchId=$branchid" +
        "&ARAI_NONARAI=$araino" +
        "&FromDate=$fromdate" +
        "&FromTime=$fromTime" +
        "&ToDate=$toDate" +
        "&ToTime=$toTime" +
        "&SearchText=$searchText" +
        "&FramePacketOption=$frampacketoption" +
        "&PageNumber=$pagenumber" +
        "&PageSize=$pagesize";
    print("Search Grid URl-------------------" + searchdmdataurl);
    /*final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/

    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print("response :-------->>${response.statusCode}");
    print("responseBody :-------->>${responseBody}");


    var jsonBody = SearchFramepacketgrid.fromJson(json.decode(responseBody));
    return jsonBody;





  }

  Future<SearchVehicleStatusGroupRpt> searchvehstatusgrouprpt(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String searchText,
      int pagenumber,
      int pagesize,
      ) async {
    // print(
    //     "${searchStrClass.searchStr}-----Enter in SEARCH assign future api ----$searchText");
    String searchdmdataurl = Constant.searchvehiclestatusgroupurl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&SearchText=" +
        searchText +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    // String searchdmdataurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusGroupByReport/SearchVehicleStatusGroupByReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=12%3A30&ToDate=30-sep-2022&ToTime=18%3A30&SearchText=MH12&PageNumber=1&PageSize=10 ";
    print("Search frame url is:----$searchdmdataurl");
 /*   final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/

    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    if (response.statusCode == 200) {
      print("Response body is:-------->>${response.statusCode}");
      print("Response body is:-------->>${responseBody}");
      var jsonBody =
      SearchVehicleStatusGroupRpt.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }else
    if (response.statusCode == 404) {
      print("Response body is:-------->>${response.statusCode}");
      print("Response body is:-------->>${responseBody}");
      var jsonBody =
      SearchVehicleStatusGroupRpt.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }

    else {
      throw Exception('Failed to load data');
    }
  }
  //! POI API Start from here--------------------------------->

  Future<CreatePointOfInterest> createPointOfInterestGetApi(String token,
      int vendorId, int branchId, int pageNumber, int pageSize) async {
    // print("Api uri is-------" +
    // "${Constant.getPointOfInterstCreateUrl}VendorId=${vendorId}&BranchId=${branchId}&PageNumber=${pageNumber}&PageSize=${pageSize}" );

    var uriString = Constant.getPointOfInterstCreateUrl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    //  var uriString =
    //    'https://vtsapitesting.m-techinnovations.com:444/api/PointOfInterestCreate/GetPointofInterestDetails?VendorId=1&BranchId=1&PageNumber=1&PageSize=10';

    // var uriString ='${Constant.getPointOfInterstCreateUrl}?VendorId=${vendorId}&BranchId=${branchId}&PageNumber=${pageNumber}&PageSize=${pageSize}';

    print("New Uri of Point of interset is------------*********${uriString}");

   /* final response = await http.get(
      // Uri.parse(Constant.getPointOfInterstCreateUrl +
      //         "?VendorId=" +
      //         vendorId.toString() +
      //         "&BranchId=" +
      //         branchId.toString() +
      //         "&IMEINO=867322033819244&PageNumber=" +
      //         pageNumber.toString() +
      //         "&PageSize=" +
      //         pageSize.toString()),

      // Uri.parse('${Constant.getPointOfInterstCreateUrl}VendorId=${vendorId}&BranchId=${branchId}&PageNumber=${pageNumber}&PageSize=${pageSize}'),

      // Uri.parse('https://vtsapitesting.m-techinnovations.com:444/api/PointOfInterestCreate/GetPointofInterestDetails?VendorId=1&BranchId=1PageNumber=1&PageSize=10'),
*/
    /*  Uri.parse(uriString),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );*/


    final url = Uri.parse(uriString);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print(responseBody);
      var createResponce =
      CreatePointOfInterest.fromJson(jsonDecode(responseBody));

      return createResponce;
    } else {
      print("Data loading failed....");
      return throw Exception();
    }
  }
  //!--------------End API---------------------------

//!------------- API for Search Point of Interest -----------------//
  Future<SearchPointOfInterest> fetchSearchPointInterestDetails(
      String token,
      int vendorid,
      int branchid,
      String searchtext,
      ) async {
    print("Enter in main  web service api block");
    var searchurl =
        '${Constant.searchStrPointOfInterstCreateUrl}/${vendorid}/${branchid}/${searchtext}';
    // Constant.searchStrPointOfInterstCreateUrl +
    //  "?VendorId=" +
    //  vendorid.toString() +
    //  "&BranchId=" +
    //  branchid.toString() +
    //  "&IMEINO=867322033819244&searchString=" +
    //  searchtext.toString();

    // var searchurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/PointOfInterestCreate/1/1/air";
    https: //vtsgpsapi.m-techinnovations.com/api/PointOfInterestCreate?VendorId=1&BranchId=1&IMEINO=867322033819244&searchString=c
    print("Uri is-----------${searchurl}");

  /*  final response =
    await http.get(Uri.parse(searchurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(searchurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
    var searchtextresponce = SearchPointOfInterest.fromJson(jsonbody);
    print("Json decoded body_" + searchtextresponce.toString());
    return searchtextresponce;
  }

  //! Dropdown point of Interest---------------------------------
  Future<DropdownPointofInterest> dropdownpointofinterest(String token) async {
    final response = await http
        .get(Uri.parse(Constant.getPOITypeUrl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(response.body) as Map<String, dynamic>;
      var searchtextresponce = DropdownPointofInterest.fromJson(jsonbody);
      print("Json decoded body_" + searchtextresponce.toString());
      return searchtextresponce;
    } else {
      print(response.body);
      throw Exception('Failed to load data');
    }
  }

  //! POI type code--------------------------
  Future<POITypeCode> poitypecode(
      String token,
      ) async {



    var routenamelist =
        "https://vtsapitesting.m-techinnovations.com:444/api/PointOfInterestCreate/GETPOITypeDetails";
   /* final response =
    await http.get(Uri.parse(routenamelist), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(routenamelist);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data POI detail data");
      var jsonbody = jsonDecode(responseBody) as List<dynamic>;
      var searchtextresponce = POITypeCode.fromJson(jsonbody);

      return searchtextresponce;
    } else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

//! POI Post data added------------------
  Future<POIPost> poiaddeddata(
      String token,
      int vendorid,
      int branchid,
      String poiname,
      int poitypeID,
      String description,
      int tolerance,
      String locationlatitude,
      String locationlongitude,
      String showpoi,
      String address,
      List<Map<String,int>> vehicleid,
      ) async {

/*
    final body = {
      "vendorSrNo": vendorid,
      "branchSrNo": branchid,
      "poiname": poiname.toString(),
      "poiTypeID": poitypeID,
      "description": description.toString(),
      "tolerance": tolerance,
      "locationLatitude": locationlatitude.toString(),
      "locationLongitude": locationlongitude.toString(),
      "showPoi": showpoi.toString(),
      "address": address.toString(),
      "vehicleList":vehicleid

      *//* [
        {"vehicleId": vehicleid}
      ]*//*
    };
    print("BODYYYY----"+body.toString());
    final response = await http.post(
      Uri.parse(
          "https://vtsapitesting.m-techinnovations.com:444/api/PointOfInterestCreate"),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer $token",
      },
      body: jsonEncode(body),
    );*/



    final url =Uri.parse("https://vtsapitesting.m-techinnovations.com:444/api/PointOfInterestCreate");
    final requestData = {
      "vendorSrNo": vendorid,
      "branchSrNo": branchid,
      "poiname": poiname.toString(),
      "poiTypeID": poitypeID,
      "description": description.toString(),
      "tolerance": tolerance,
      "locationLatitude": locationlatitude.toString(),
      "locationLongitude": locationlongitude.toString(),
      "showPoi": showpoi.toString(),
      "address": address.toString(),
      "vehicleList":vehicleid
    };


    // Create a POST request
    final request = await customClient.postUrl(url);


    // Set headers (optional)
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');

    // Write the request data
    request.write(jsonEncode(requestData));

    // Send the request and get the response
    final response = await request.close();

    // Handle the response
    final responseBody = await response.transform(utf8.decoder).join();



    print("your token of geoFence------------" + token);
    if (response.statusCode == 201) {
      print("Your POI data was addedd sucessfully");
      return POIPost.fromJson(jsonDecode(responseBody));
    } else {
      print(responseBody);
      //throw Exception("Failed to loaded poidata");
      return POIPost.fromJson(jsonDecode(responseBody));

    }
  }

  //!  Delete poi data--------------------------
  Future<EditDeviceResponse> poideletewebservice(
      String token,
      int vendorid,
      int branchid,
      int srno,
      ) async
  {
    var deleteresponse =
        "https://vtsapitesting.m-techinnovations.com:444/api/PointOfInterestCreate/${vendorid}/${branchid}/${srno}";
    print("delete poi--"+deleteresponse.toString());

/*
    final response = await http.delete(
      Uri.parse(deleteresponse),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
*/

    final url = Uri.parse(deleteresponse);

    // Open the request with the custom HttpClient
    final request = await customClient.deleteUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print("Delete POI--."+responseBody);
    return EditDeviceResponse.fromJson(jsonDecode(responseBody));
  }

  //! RouteDefine by Geofence----------------
  Future<RouteNameList> routedefinelist(
      String token,
      int vendorId,
      int branchid,
      ) async {
    var routenamelist =
        "https://vtsapitesting.m-techinnovations.com:444/api/RouteDefine/FillRoute?VendorId=${vendorId}&BranchId=${branchid}";

    /*print("routenamelist url:"+routenamelist);
    final response =
    await http.get(Uri.parse(routenamelist), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/



    final url = Uri.parse(routenamelist);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    if (response.statusCode == 200) {
      print("Successfully getting your data route data");
      var jsonbody = jsonDecode(responseBody) as List<dynamic>;
      var searchtextresponce = RouteNameList.fromJson(jsonbody);
      print("response body:"+responseBody);
      return searchtextresponce;
    } else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  //! vehicle history---------------->
  Future<GetVehSpeedResponse> getvehspeedDetail(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String vehicleStatusList,
      String vehicleList,
      int pagenumber,
      int pagesize,
      ) async {
    String speedurl = Constant.speedurl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleStatusList=" +
        "$vehicleStatusList" +
        "&VehicleList=" +
        "$vehicleList" +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    print("Speed URL is---------------$speedurl");
    final response = await http.get(
      Uri.parse(speedurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
    print("Respnse body of speed details is----------${response.body}");
    var jsonBody = GetVehSpeedResponse.fromJson(json.decode(response.body));
    print(
        "json responce body of speed details is----------${jsonBody.data!.length}");
    return jsonBody;
  }

  //!Get Geofence------------------------->
  Future<RoutesDetailByRouteName> routesdetailbyname(
      String token,
      int vendorId,
      int branchid,
      String routename,
      ) async {
   /* print(Constant.routesdetailbyname +
        "/" +
        vendorId.toString() +
        "/" +
        branchid.toString() +
        "/" +
        routename.toString());*/
    var routenamelist = Constant.routesdetailbyname +
        "/" +
        vendorId.toString() +
        "/" +
        branchid.toString() +
        "/" +
        routename.toString();

    // var routenamelist =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/RouteDefine/GetRoutesDetailsByRouteName/1/1/h";
   /* final response =
    await http.get(Uri.parse(routenamelist), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/


    final url = Uri.parse(routenamelist);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data route detail data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
      var searchtextresponce = RoutesDetailByRouteName.fromJson(jsonbody);

      return searchtextresponce;
    } else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  // Driver master report filter
  Future<DriverMasterFilter> drivermasterfilter(
      String token,
      int vendorId,
      int branchid,
      String drivercode,
      int pagenumber,
      int pagesize,
      ) async {
    var drivermasterurl = Constant.drivermasterfilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&DriverCode=" +
        drivercode.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var drivermasterurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/DriverMasterReports/FilterApplyDriverReport?VendorId=1&BranchId=1&DriverCode=DC0214&PageNumber=1&PageSize=10";

    print("This is drivermaster filter url " + drivermasterurl);

 /*   final response =
    await http.get(Uri.parse(drivermasterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(drivermasterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddrivermasterjson = DriverMasterFilter.fromJson(jsonbody);
      print("Json decoded body_" + drivermasterurl.toString());
      return ddrivermasterjson;
    } else
    if(response.statusCode==400){
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var ddrivermasterjson = DriverMasterFilter.fromJson(jsonbody);
      print("Json decoded body_" + drivermasterurl.toString());
      return ddrivermasterjson;
    }
    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  //Start Search Element in Vehicle Report- API----
  Future<SearchDriverMasterRpt> searchtextdriverRpt(String token, int vendorId,
      int branchId,String searchText, int pageNumber, int pageSize) async {
    String searchdmdataurl = Constant.searchdrivermasterurl +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString() +
        "&SearchText=" +
        searchText +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize="+
        pageSize.toString();

    print("searchdmdataurl  " + searchdmdataurl+token);
    // String searchdmdataurl ='https://vtsapitesting.m-techinnovations.com:444/api/DeviceMasterReports/SearchDeviceMasterReport?
    // VendorId=1&BranchId=1&SearchText=AIS&PageNumber=1&PageSize=8';
    //vtsgpsapi.m-techinnovations.com/api/DriverWiseVehicalAssignReports/
    // SearchDriverVehicleAssign?VendorId=1&BranchId=1&SearchText=as&PageNumber=1&PageSize=10

   /* final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
*/


    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    print("search response...."+responseBody.toString());
    var jsonBody = SearchDriverMasterRpt.fromJson(json.decode(responseBody));
    print("JSon  assign body are:-------------$jsonBody");
    return jsonBody;
  }
  //End..drivermasterfilter
  // drivermaster filter search
  Future<DriverMasterFilterSearchModel> drivermasterfilsearch(String token, int vendorId,int branchId, String drivercode,
      String searchText,  int pageNumber, int pageSize) async {
    String searchdmdataurl = Constant.searchdrivermasterurl +
        vendorId.toString() +
        "&BranchId=" +
        branchId.toString()+
        "&DriverCode=" +
        drivercode.toString()+
        "&SearchText=" +
        searchText.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize="+
        pageSize.toString();

    print("filter search url " + searchdmdataurl);
    // /DriverMasterReports/FilterSearchApplyDriverReport?VendorId=1&BranchId=1&DriverCode=ALL&SearchText=adi&PageNumber=1&PageSize=10
    // VendorId=1&BranchId=1&SearchText=AIS&PageNumber=1&PageSize=8';
    //vtsgpsapi.m-techinnovations.com/api/DriverWiseVehicalAssignReports/
    // SearchDriverVehicleAssign?VendorId=1&BranchId=1&SearchText=as&PageNumber=1&PageSize=10

    /*final response = await http.get(
      Uri.parse(searchdmdataurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/

    final url = Uri.parse(searchdmdataurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    print("response statusCode:-------------"+response.statusCode.toString());

    if(response.statusCode==200){
      var jsonBody = DriverMasterFilterSearchModel.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }else
    if(response.statusCode==400){
      var jsonBody = DriverMasterFilterSearchModel.fromJson(json.decode(responseBody));
      print("JSon  assign body are:-------------$jsonBody");
      return jsonBody;
    }
    else  {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }


  /// Frame Packet Records

  //filter search emr packet
  Future<Frampacketfiltersearchemrpacket> framefiltersearchemrpacket(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketfilterurl = Constant.FramefiltersearchUrl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+ searchtext.toString()+
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is Frame packet filter search url " + framepacketfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
 /*   final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/



    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var driverwisevehiclejson = Frampacketfiltersearchemrpacket.fromJson(jsonbody);
    print("Json decoded body_" + framepacketfilterurl.toString());
    return driverwisevehiclejson;

  }
  //filter search login packet
  Future<Frampacketfiltersearchloginpacket> framefiltersearchloginpacket(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketfilterurl = Constant.FramefiltersearchUrl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+ searchtext.toString()+
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is Frame packet filter search url " + framepacketfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
  /*  final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/



    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = Frampacketfiltersearchloginpacket.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;}
    else
    if (response.statusCode == 404) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = Frampacketfiltersearchloginpacket.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;}
    else{
      throw Exception("failed to load data");
    }
  }
  //filter search health packet
  Future<Frampacketfiltersearchhealthpacket> framefiltersearchhealthpacket(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketfilterurl = Constant.FramefiltersearchUrl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+ searchtext.toString()+
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is Frame packet filter search url " + framepacketfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
 /*   final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var driverwisevehiclejson = Frampacketfiltersearchhealthpacket.fromJson(jsonbody);
    print("Json decoded body_" + framepacketfilterurl.toString());
    return driverwisevehiclejson;

  }
  //filter search ota packet
  Future<Frampacketfiltersearchotapacket> framefiltersearchotapacket(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String searchtext,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketfilterurl = Constant.FramefiltersearchUrl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&SearchText="+ searchtext.toString()+
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();


    print("This is Frame packet filter search url " + framepacketfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
 /*   final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/



    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var driverwisevehiclejson = Frampacketfiltersearchotapacket.fromJson(jsonbody);
    print("Json decoded body_" + framepacketfilterurl.toString());
    return driverwisevehiclejson;

  }
  // filter emr packet
  Future<FrampacketemrModel> frampacketemrpacketfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var framepacketfilterurl = Constant.framefilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var datewisetravelfilterurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/FramePacketReport/FilterFramepacketReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=09:30&ToDate=30-sep-2022&ToTime=20:30&VehicleList=86,76&FramePacketOption=loginpacket&PageNumber=1&PageSize=10';

    print("This is Frame packet filter url " + framepacketfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
    /*final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/


    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    print("response body"+responseBody);
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var driverwisevehiclejson = FrampacketemrModel.fromJson(jsonbody);
    print("Json decoded body_" + framepacketfilterurl.toString());
    return driverwisevehiclejson;
    // } else {
    //   print(response.body);
    //   throw Exception('Failed to load data');
    // }
  }
  //filter ota packet
  Future<FramepacketotaModel> frampacketotapacketfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var framepacketfilterurl = Constant.framefilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var datewisetravelfilterurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/FramePacketReport/FilterFramepacketReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=09:30&ToDate=30-sep-2022&ToTime=20:30&VehicleList=86,76&FramePacketOption=loginpacket&PageNumber=1&PageSize=10';

    print("This is Frame packet filter url " + framepacketfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
/*    final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
    */




    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    print("response body"+responseBody);
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var driverwisevehiclejson = FramepacketotaModel.fromJson(jsonbody);
    print("Json decoded body_" + framepacketfilterurl.toString());
    return driverwisevehiclejson;
    // } else {
    //   print(response.body);
    //   throw Exception('Failed to load data');
    // }
  }
  //filter health packet
  Future<FramepackethealthModel> frampackethealthpacketfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var framepacketfilterurl = Constant.framefilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var datewisetravelfilterurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/FramePacketReport/FilterFramepacketReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=09:30&ToDate=30-sep-2022&ToTime=20:30&VehicleList=86,76&FramePacketOption=loginpacket&PageNumber=1&PageSize=10';

    print("This is Frame packet filter url " + framepacketfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
    /*final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/



    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    // if (response.statusCode == 200) {
    print("Successfully getting your data");
    print("response body"+responseBody);
    var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

    var driverwisevehiclejson = FramepackethealthModel.fromJson(jsonbody);
    print("Json decoded body_" + framepacketfilterurl.toString());
    return driverwisevehiclejson;
    // } else {
    //   print(response.body);
    //   throw Exception('Failed to load data');
    // }
  }
  //frame packet filter data packet
  Future<FramePacketFilterdatapacketModel> frampacketdatapacketfilter(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String fromdate,
      String fromtime,
      String todate,
      String totime,
      String vehiclelist,
      String framepacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    // https://vtsapitesting.m-techinnovations.com:444/api/DateWiseTravelHistoryReport/ApplyFilterDatewiseTravelHistory?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&ToDate=30-sep-2022&VehicleList=86,76&PageNumber=1&PageSize=10
    var framepacketfilterurl = Constant.framefilterurl +
        "?VendorId=" +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromtime.toString() +
        "&ToDate=" +
        todate.toString() +
        "&ToTime=" +
        totime.toString() +
        "&VehicleList_IMEINO=" +
        vehiclelist.toString() +
        "&FramePacketOption=" +
        framepacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var datewisetravelfilterurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/FramePacketReport/FilterFramepacketReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=09:30&ToDate=30-sep-2022&ToTime=20:30&VehicleList=86,76&FramePacketOption=loginpacket&PageNumber=1&PageSize=10';

    print("This is Frame packet filter url " + framepacketfilterurl);
    /*
    var driverwisevehicleassign ="https://vtsapitesting.m-techinnovations.com:444/api/DriverWiseVehicalAssignReports/GetDriverVehicleAssign?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

     */
 /*   final response = await http
        .get(Uri.parse(framepacketfilterurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/


    final url = Uri.parse(framepacketfilterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var driverwisevehiclejson = FramePacketFilterdatapacketModel.fromJson(jsonbody);
      print("Json decoded body_" + framepacketfilterurl.toString());
      return driverwisevehiclejson;
    } else {
      print(responseBody);
      throw Exception(responseBody);
    }
  }
  //Frame packet
  Future<FramePacketData> getframepacketreport(
      String token,
      int vendorId,
      int branchid,
      String araino,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String imeno,
      String frampacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketurl = Constant.FramePacketReportUrl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        araino.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" +
        imeno.toString() +
        "&FramePacketOption=" +
        frampacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var framepacketurl =
       // "https://vtsapitesting.m-techinnovations.com:444/api/FramePacketReport/GetFramepacketReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=12:30&ToDate=30-sep-2022&ToTime=18:30&IMEINO=867322033819244&FramePacketOption=datapacket&PageNumber=1&PageSize=10";

    print("this is frame paket url " + framepacketurl);

  /*  final response =
    await http.get(Uri.parse(framepacketurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(framepacketurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("response body"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var framepacketurljson = FramePacketData.fromJson(jsonbody);
      print("Json decoded body_" + framepacketurl.toString());
      return framepacketurljson;
    } else {
       print(responseBody);
       var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
       var framepacketurljson = FramePacketData.fromJson(jsonbody);
       if( framepacketurljson.succeeded == false){
         return framepacketurljson;
       }
      throw Exception('Failed to load data');
    }
  }







/// Frame packet grid ------------------------
  Future<FramePacketGridModel> framepacketgrid(
      String token,
      int vendorId,
      int branchid,
      String araino,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String imeino,
      String frampacketoption,
      int pagenumber,
      int pagesize,
      ) async {
    var framepacketgridurl = Constant.FramePacketGridUrl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        araino.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" +
        imeino.toString() +
        "&FramePacketOption=" +
        frampacketoption.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // var framepacketgridurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/FramePacketGridviewReport/FilterFramePacketGridViewReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=10:20&ToDate=30-sep-2022&ToTime=19:30&VehicleList=86,76&FramePacketOption=healthpacket&PageNumber=1&PageSize=10";

    print("this is frame paket grid url " + framepacketgridurl);

  /*  final response =
    await http.get(Uri.parse(framepacketgridurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/


    final url = Uri.parse(framepacketgridurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var framepacketgridurl = FramePacketGridModel.fromJson(jsonbody);
      print("Json decoded body_" + framepacketgridurl.toString());
      return framepacketgridurl;
    } else {
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var framePacketGrid = FramePacketGridModel.fromJson(jsonbody);
      print("frame packate grid body: $responseBody");
      if(framePacketGrid.succeeded == false){
        return framePacketGrid;
      }
      throw Exception('Failed to load data');
    }
  }


// Driver Master Report API ------

  Future<DriverMasterReport> drivermaster(
      String token,
      int vendorid,
      int branchid,
      int pageSize,
      int pageNumber,
      ) async {
    var drivermasterreportyurl = Constant.drivermasterurl +
        "?VendorId=" +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize=" +
        pageSize.toString();

    print("This is driver master report url " + drivermasterreportyurl);

    // var drivermasterreportyurl =
    //     "https://vtsapitesting.m-techinnovations.com:444/api/DriverMasterReports/DriverMasterReport?VendorId=1&BranchId=1&PageNumber=1&PageSize=10";

    print("This is driver master report url " + drivermasterreportyurl);

   /* final response = await http
        .get(Uri.parse(drivermasterreportyurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });*/

    final url = Uri.parse(drivermasterreportyurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();


    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("responsebody"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var drivermasterreporturl = DriverMasterReport.fromJson(jsonbody);
      print("Json decoded body_" + drivermasterreporturl.toString());
      print(response.toString());

      return drivermasterreporturl;
    }
    else if(response.statusCode == 400){
      print(responseBody.toString());
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var drivermasterreporturl = DriverMasterReport.fromJson(jsonbody);
      print("else iffffffffffff-"+response.toString());

      return drivermasterreporturl;
      // throw Exception('Failed to loaddddd data');

    }
    else  {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }

  Future<VTSHistorySpeedParameter> getvehhistoryspeed(
      String token,
      int vendorId,
      int branchid,
      String arai,
      String imei,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,

      int pagenumber,
      int pagesize,
      ) async {
    String speedurl = Constant.vtshistoryspeedparameter +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        arai.toString() +
        "&IMEINO="+
        imei.toString()+
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    print("Speed URL is---------------$speedurl");
    final response = await http.get(
      Uri.parse(speedurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
    print("Respnse body of speed details is----------${response.body}");
    var jsonBody = VTSHistorySpeedParameter.fromJson(json.decode(response.body));
    print(
       "json responce body of speed details is----------${jsonBody.details!.data!.length}");
    return jsonBody;
  }


//Start Get Vehicle Report API----
  Future<VehicleReportDetails> getvehicledetailReport(String token,
      int vendorId, int branchId, int pageNumber, int pageSize) async {
    print("Enter in api----");
    String allvehicledetailurl = Constant.getVehcleReportUrl +
        vendorId.toString() +
        "&Branchid=" +
        branchId.toString() +
        "&pageNumber=" +
        pageNumber.toString() +
        "&pageSize=" +
        pageSize.toString();

    // String allvehicledetailurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/VehicleMasterReports/GetVehicleReport?VendorId=1&BranchId=1&PageNumber=1&PageSize=5';
    print("uri is------------" + allvehicledetailurl);
  /*  final response = await http.get(
      Uri.parse(allvehicledetailurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );*/


    final url = Uri.parse(allvehicledetailurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if(response.statusCode==200){
      print("successfully getting your data");
      print(responseBody);
      var jsonBody = VehicleReportDetails.fromJson(json.decode(responseBody));
      return jsonBody;
    }else if(response.statusCode==400){
      print(responseBody);
      var jsonBody = VehicleReportDetails.fromJson(json.decode(responseBody));
      return jsonBody;
    }else{
      throw Exception("Failed to load data");
    }

  }

//End of API

//
//Start Search Element in Vehicle Report- API----
/*  Future<SearchingVehicleDetailsReportData> findStringInvehicledetailReport(
      String token,
      int vendorId,
      String searchText,
      int branchId,
      int pageNumber,
      int pageSize) async {
    print("Enter in future api----");
    String searchvehicledetailurl = Constant.searchVehicleReporturl +
        // vendorId.toString() +
        "1&Branchid=1" +
        // branchId.toString() +
        "&SearchText=" +
        searchText +
        "&pageNumber=1" +
        // pageNumber.toString() +
        "&pageSize=10";
    // pageSize.toString();

    // String searchvehicledetailurl = 'https://vtsapitesting.m-techinnovations.com:444/api/VehicleMasterReports/SearchVehicleReport?VendorId=1&BranchId=1&SearchText=MH12&PageNumber=1&PageSize=10';
    print("uri is------------" + searchvehicledetailurl);
    final response = await http.get(
      Uri.parse(searchvehicledetailurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );

    print(response.body);
    var jsonBody =
    SearchingVehicleDetailsReportData.fromJson(json.decode(response.body));
    print("JSon body are:-------------$jsonBody");
    return jsonBody;
  }*/

//End API
  Future<SearchingVehicleDetailsReportData> findStringInvehicledetailReport(
      String token,
      int vendorId,
      int branchId,
      String searchText,
      int pageNumber,
      int pageSize) async {
    print("Enter in future api----");
    String searchvehicledetailurl = Constant.searchVehicleReporturl +
        vendorId.toString() +
        "&Branchid=" +
        branchId.toString() +
        "&SearchText=" +
        searchText +
        "&PageNumber=" +
        pageNumber.toString() +
        "&PageSize="+
        pageSize.toString();
    print("page size"+pageSize.toString());
    // String searchvehicledetailurl = 'https://vtsapitesting.m-techinnovations.com:444/api/VehicleMasterReports/SearchVehicleReport?VendorId=1&BranchId=1&SearchText=MH12&PageNumber=1&PageSize=10';
    print("uri is------------" + searchvehicledetailurl);
   /* final response = await http.get(
      Uri.parse(searchvehicledetailurl),
      headers: <String, String>{
        // 'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
*/

    final url = Uri.parse(searchvehicledetailurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();




    print("response statuscode:-------------"+response.statusCode.toString());


    if(response.statusCode==200){
      print(responseBody);
      var jsonBody =
      SearchingVehicleDetailsReportData.fromJson(json.decode(responseBody));
      print("JSon body are:-------------$jsonBody");
      return jsonBody;
    }else
    if(response.statusCode==400){
      print(responseBody);
      var jsonBody =
      SearchingVehicleDetailsReportData.fromJson(json.decode(responseBody));
      print("JSon body are:-------------$jsonBody");
      return jsonBody;
    }else
    {
      throw Exception("Failed to load data..");
    }

  }
  ///Start fetch Element in Device master Report- API----
  ///Start fetch Element in Device master Report- API----
  Future<DeviceMasterModel> devicemasterreport(String token, int vendorid,
      int branchid, int pageNumber, int pageSize) async {
    print("Enter in future api----");
    print("vendorid "+vendorid.toString());
    print("branchid "+branchid.toString());

    String devicemasterurl = Constant.devicemasterreporturl +
        vendorid.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&pageNumber=" +
        pageNumber.toString() +
        "&pageSize=" +
        pageSize.toString();

    // String urlString =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/DeviceMasterReports/DeviceMasterReport?VendorId=1&BranchId=1&PageNumber=1&PageSize=4';
    print("device master report url is------------" + devicemasterurl);
    print("page num..."+ pageNumber.toString());
   /* final response = await http.get(
      Uri.parse(devicemasterurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
*/

    final url = Uri.parse(devicemasterurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if(response.statusCode==200){
      print(responseBody);
      var jsonBody = DeviceMasterModel.fromJson(json.decode(responseBody));
      print("JSon body are:-------------$jsonBody");
      return jsonBody;
    }else if(response.statusCode==400){
      print(responseBody);
      var jsonBody = DeviceMasterModel.fromJson(json.decode(responseBody));
      print("JSon body are:-------------$jsonBody");
      return jsonBody;
    }else  {
      print(responseBody);
      throw Exception('Failed to load data');
    }




  }



  Future<VehicleStatusGroupModel> vehicleStatusGroup(
      String token,
      int vendorId,
      int branchid,
      String araino,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String imeno,
      int pagenumber,
      int pagesize,
      ) async {
    String vehiclestatusurl = Constant.vehiclestatusgroupurl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        araino.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime=" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" +
        imeno.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    print("This is vehicle status report url " + vehiclestatusurl);
    // String vehiclestatusurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusGroupByReport/GetVehicleStatusGroupByReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=08:30&ToDate=30-sep-2022&ToTime=18:30&IMEINO=867322033819244&PageNumber=1&PageSize=10';

  /*  final response = await http.get(
      Uri.parse(vehiclestatusurl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': "Bearer ${token}",
      },
    );
*/
    final url = Uri.parse(vehiclestatusurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();





    if(response.statusCode==200){
      var jsonBody = VehicleStatusGroupModel.fromJson(json.decode(responseBody));
      print("JSon  dm body are:-------------$jsonBody");
      return jsonBody;
    }else
    if(response.statusCode==404){
      var jsonBody = VehicleStatusGroupModel.fromJson(json.decode(responseBody));
      print("JSon  dm body are:-------------$jsonBody");
      return jsonBody;
    }else
    {
      throw Exception("Failed to load data");
    }

  }

  //Vehicle Status Report

  Future<VehicleStatusReportModel> vehicleStatusReport(
      String token,
      int vendorId,
      int branchid,
      String araino,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String imeno,
      int pagenumber,
      int pagesize,
      ) async {
    String vehiclestatusreporturl = Constant.vehiclestatusreporturl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        araino.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" +
        imeno.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();
    print("venderid"+vendorId.toString());
    print("This is vehicle status report url " + vehiclestatusreporturl);

    // String vehiclestatusreporturl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusGroupByReport/GetVehicleStatusGroupByReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=08:30&ToDate=30-sep-2022&ToTime=18:30&IMEINO=867322033819244&PageNumber=1&PageSize=10';
/*

    final response = await http
        .get(Uri.parse(vehiclestatusreporturl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/



    final url = Uri.parse(vehiclestatusreporturl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();

    if (response.statusCode == 200) {
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
      var travelsummaryjson = VehicleStatusReportModel.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }
    if(response.statusCode==404){
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
      var travelsummaryjson = VehicleStatusReportModel.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }
    else {
      print(responseBody);
      throw Exception("failed to load data");
    }
  }

//  Vehicle status summary
  Future<VehicleStatusSummaryModel> vehicleStatusSummary(
      String token,
      int vendorId,
      int branchid,
      String araino,
      String fromdate,
      String fromTime,
      String toDate,
      String toTime,
      String imeno,
      int pagenumber,
      int pagesize,
      ) async {
    String vehiclestatussummaryurl = Constant.vehiclestatussummaryurl +
        vendorId.toString() +
        "&BranchId=" +
        branchid.toString() +
        "&ARAI_NONARAI=" +
        araino.toString() +
        "&FromDate=" +
        fromdate.toString() +
        "&FromTime" +
        fromTime.toString() +
        "&ToDate=" +
        toDate.toString() +
        "&ToTime=" +
        toTime.toString() +
        "&VehicleList_IMEINO=" +
        imeno.toString() +
        "&PageNumber=" +
        pagenumber.toString() +
        "&PageSize=" +
        pagesize.toString();

    // String vehiclestatussummaryurl =
    //     'https://vtsapitesting.m-techinnovations.com:444/api/VehicleStatusSummaryReport/GetVehicleStatusSummaryReport?VendorId=1&BranchId=1&ARAI_NONARAI=arai&FromDate=01-sep-2022&FromTime=12:30&ToDate=30-sep-2022&ToTime=19:30&IMEINO=867322033819244&PageNumber=1&PageSize=10';

    print("This is vehicle status summary url " + vehiclestatussummaryurl);
 /*   final response = await http
        .get(Uri.parse(vehiclestatussummaryurl), headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization': 'Bearer $token',
    });
*/

    final url = Uri.parse(vehiclestatussummaryurl);

    // Open the request with the custom HttpClient
    final request = await customClient.getUrl(url);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $token');
    // Set the authorization header with the token

    // Send the request and get the response
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();



    if (response.statusCode == 200) {
      print("Successfully getting your data");
      print("respondebody"+responseBody);
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;
      var travelsummaryjson = VehicleStatusSummaryModel.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }else
    if(response.statusCode==404){
      print("Successfully getting your data");
      var jsonbody = jsonDecode(responseBody) as Map<String, dynamic>;

      var travelsummaryjson = VehicleStatusSummaryModel.fromJson(jsonbody);
      print("Json decoded body_" + travelsummaryjson.toString());
      return travelsummaryjson;
    }

    else {
      print(responseBody);
      throw Exception('Failed to load data');
    }
  }
  Future<SearchVehOverSpeedRpt> searchOverSpeedCreateDetails(
      String token,
      String vehicleRegNo,
      int imeino,
      int latitude,
      int longitude,
      String address,
      int transDate,
      int transTime,
      int speed,
      int overSpeed,
      int updatedOn,
      int distancetravel,
      int speedLimit,
      String searchText) async {
 /*   print(Constant.searchOverSpeedReportUrl +
        "" +
        vehicleRegNo.toString() +
        "/" +
        imeino.toString() +
        "/" +
        latitude.toString() +
        "/" +
        longitude.toString() +
        "/" +
        address.toString() +
        "/" +
        transDate.toString() +
        "/" +
        transTime.toString() +
        "/" +
        speed.toString() +
        "/" +
        overSpeed.toString() +
        "/" +
        updatedOn.toString() +
        "/" +
        distancetravel.toString() +
        "/" +
        speedLimit.toString() +
        "/" +
        searchText);*/

    //required this.vehicleRegNo,required this.imeino,required this.latitude,required this.longitude,required this.address,required this.transDate,
    //     required this.transTime,required this.speed,required this.overSpeed,required this.updatedOn,required this.distancetravel,required this.speedLimit,required this.searchText
    final response = await http.get(
      Uri.parse(Constant.searchOverSpeedReportUrl +
          "" +
          vehicleRegNo.toString() +
          "/" +
          imeino.toString() +
          "/" +
          latitude.toString() +
          "/" +
          longitude.toString() +
          "/" +
          address.toString() +
          "/" +
          transDate.toString() +
          "/" +
          transTime.toString() +
          "/" +
          speed.toString() +
          "/" +
          overSpeed.toString() +
          "/" +
          updatedOn.toString() +
          "/" +
          distancetravel.toString() +
          "/" +
          speedLimit.toString() +
          "/" +
          searchText),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.body);
    return SearchVehOverSpeedRpt.fromJson(jsonDecode(response.body));
  }
}
