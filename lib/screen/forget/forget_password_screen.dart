import 'package:flutter/material.dart';
import 'package:flutter_vts/bloc/main_bloc.dart';
import 'package:flutter_vts/bloc/main_event.dart';
import 'package:flutter_vts/bloc/main_state.dart';
import 'package:flutter_vts/util/MyColor.dart';
import 'package:loading_overlay/loading_overlay.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter_vts/service/web_service.dart';
import '../change_password/change_password_screen.dart';
import 'UpdatePassword_Screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';


class ForgetPasswordScreen extends StatefulWidget {
  // const ForgetPasswordScreen({Key? key}) : super(key: key);

  @override
  _ForgetPasswordScreenState createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  //late SharedPreferences sharedPreferences;
  late String token="";
  //late String tokenvalue="";
  String otpp="";
  late bool _isLoading = false;
  late MainBloc _mainBloc;
  TextEditingController emailidcontroller=new TextEditingController();
  TextEditingController otpwordcontroller = new TextEditingController();
  late int branchid = 0, vendorid = 0, userId = 0;
  int pageNumber=1;
  late String userName = "";
  late String vendorName = "", branchName = "", userType = "";
  final storage = FlutterSecureStorage();


  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _mainBloc = BlocProvider.of(context);
    getdata();
  }


  getdata() async {
  /*  sharedPreferences = await SharedPreferences.getInstance();
    if (sharedPreferences.getString("auth_token") != null) {
      token = sharedPreferences.getString("auth_token")!;
      print("token : ${token}");
    }
    else{
      print("token blank");

    }


    if (sharedPreferences.getInt("VendorId") != null) {
      vendorid = sharedPreferences.getInt("VendorId")!;
    }
    if (sharedPreferences.getInt("BranchId") != null) {
      branchid = sharedPreferences.getInt("BranchId")!;
    }
    if (sharedPreferences.getString("Username") != null) {
      userName = sharedPreferences.getString("Username")!;
    }
    if (sharedPreferences.getString("VendorName") != null) {
      vendorName = sharedPreferences.getString("VendorName")!;
    }
    if (sharedPreferences.getString("BranchName") != null) {
      branchName = sharedPreferences.getString("BranchName")!;
    }
    if (sharedPreferences.getString("UserType") != null) {
      userType = sharedPreferences.getString("UserType")!;
    }
    if (sharedPreferences.getInt("UserID") != null) {
      userId = sharedPreferences.getInt("UserID")!;
    }

*/

    String? tokenn = await storage.read(key: 'auth_token');
    token=tokenn!;
    print("token--**********---- ${token}");


    String? vendorIdd = await storage.read(key: 'VendorId');
    vendorid=int.parse(vendorIdd!);


    String? branchidd = await storage.read(key: 'BranchId');
    branchid=int.parse(branchidd!);

    String? userIdd = await storage.read(key: 'UserID');
    userId=int.parse(userIdd!);

    String? userNamee = await storage.read(key: 'Username');
    userName=userNamee!;

    String? vendorNamee = await storage.read(key: 'VendorName');
    vendorName=vendorNamee!;


    String? branchNamee = await storage.read(key: 'BranchName');
    branchName=branchNamee!;


    String? userTypee = await storage.read(key: 'UserType');
    userType=userTypee!;



  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("FORGET PASSWORD"),
      ),
      body: _changePassword(),
    );
  }
  /*Future<void> sendVerificationCode(String recipientEmail, String verificationCode)
  async {
    final Email email = Email( body: 'Your verification code is:'
      ' $verificationCode',
    subject: 'Verification Code', recipients: ['gadgepriyanka24@gmail.com'], isHTML: false, );
    try { await FlutterEmailSender.send(email);
      print('Verification code sent successfully'); }
  catch (error) { print('Error sending verification code: $error'); } }*/

/*
  Future<void> sendVerificationEmail(String recipientEmail, String verificationCode) async {
    final smtpServer = gmail('manishmv52727@gmail.com', 'Manish@1801');

    final message = Message()
      ..from = Address('manishmv52727@gmail.com', 'Manish')
      ..recipients.add(recipientEmail)
      ..subject = 'Verification Code for Registration'
      ..text = 'Your verification code is: $verificationCode';

    try {
      final sendReport = await send(message, smtpServer);
      print('Message sent: ' + sendReport.toString());
    } on MailerException catch (e) {
      print('Message not sent.');
      for (var p in e.problems) {
        print('Problem: ${p.code}: ${p.msg}');
      }
    }
    */
/*try {
      final sendReport = await send(message, smtpServer);
      print('Message sent: ${sendReport.toString()} ');
    } catch (e) {
      print('Error sending email: $e');
    }*/


  _changePassword(){
    return LoadingOverlay(
      isLoading: _isLoading,
      opacity: 0.5,
      color: Colors.white,
      progressIndicator: CircularProgressIndicator(
        backgroundColor: Color(0xFFCE4A6F),
        valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
      ),
      child: BlocListener<MainBloc, MainState>(
        listener: (context,state){
          if(state is ForgotpasswordLoadingState){
            setState(() {
              _isLoading = true;
            });
          }else
          if(state is ForgotpasswordLoadedState){
            setState(() {
              _isLoading = false;
            });
            otpp=state.forgotpassResponse.value!;
            print("otp received"+otpp.toString());
          }
          else
          if(state is ForgotpasswordErrorState){
            setState(() {
              _isLoading = false;
            });
          }
          else
          if (state is CheckForgetPasswordUserLoadingState) {
            setState(() {
              _isLoading = true;
            });
          }else   if (state is CheckForgetPasswordUserLoadedState) {
            setState(() {
              _isLoading = false;
            });
            if (state.checkForgetPasswordUserResponse.succeeded != null) {
              if (state.checkForgetPasswordUserResponse.succeeded!) {
                Fluttertoast.showToast(
                  msg: "Email-ID verify successfully",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );

              /*  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => BlocProvider(
                            create: (context) {
                              return MainBloc(webService: WebService());
                            },
                            child: UpdatePasswordScreen()
                        )));
*/
                /* Navigator.push(context,
                    MaterialPageRoute(builder: (_) => BlocProvider(
                        create: (context) {
                          return MainBloc(webService: WebService());
                        },
                        child: ChangePasswordScreen(userid: state.checkForgetPasswordUserResponse.value!,)
                    )));*/
                // CustomDialog()
                //     .popUp(context, state.checkForgetPasswordUserResponse.message!);
              } else {
                Fluttertoast.showToast(
                  msg: "This Email-ID does not exist,please try another one.",
                  toastLength: Toast.LENGTH_SHORT,
                  timeInSecForIosWeb: 1,
                );
              }
            }
          }else   if (state is CheckForgetPasswordUserErrorState) {
            setState(() {
              _isLoading = false;
            });
          }


          if(state is OtpVerificationLoadingState){
            setState(() {
              _isLoading = true;
            });
          }else
          if(state is OtpVerificationLoadedState){
            setState(() {
              _isLoading = false;
            });
            print("OtpVerificationLoadedState"+state.otpVerificationResponse.toString());

            if(state.otpVerificationResponse.toString()!="") {

              Fluttertoast.showToast(
                msg: state.otpVerificationResponse.toString(),
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 2,
              );


              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BlocProvider(
                          create: (context) {
                            return MainBloc(webService: WebService());
                          },
                          child: UpdatePasswordScreen(
                              userid:int.parse(otpp)
                          )
                      )));

            } else{
              Fluttertoast.showToast(
                msg: "enter wrong code or OTP expired",
                toastLength: Toast.LENGTH_SHORT,
                timeInSecForIosWeb: 1,
              );
            }
          }
          else
          if(state is OtpVerificationErrorState){
            setState(() {
              _isLoading = false;
            });
          }
        },
        child: SingleChildScrollView(
          child:Padding(
            padding: const EdgeInsets.only(top:100.0,left: 15,right: 15,bottom: 20),
            child:
            Column(
              children: [
                Text("FORGOT PASSWORD",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 22),),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top:30.0,bottom: 8),
                      child:
                      Row(
                        children: [
                          Text("Register Email Id",style: TextStyle(fontSize: 18,color: MyColors.blackColorCode),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  controller: emailidcontroller,
                  enabled: true, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Color(0xFFF2F2F2),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    labelText: "example@gmail.com",
                    labelStyle: TextStyle(fontSize: 16,color: MyColors.textfieldlableColorCode),
                    // hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),

                Column(
                  children: [
                    TextField(
                      controller: otpwordcontroller,
                      enabled: true, // to trigger disabledBorder
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Color(0xFFF2F2F2),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          borderSide: BorderSide(width: 1,color: Colors.orange),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                        ),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(4)),
                            borderSide: BorderSide(width: 1,)
                        ),
                        errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(4)),
                            borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode)
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(4)),
                            borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                        ),
                        // hintText: "HintText",
                        labelText: "Enter OTP",
                        labelStyle: TextStyle(fontSize: 16,color: MyColors.textfieldlableColorCode),
                        // hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                        errorText: "",
                      ),
                      // controller: _passwordController,
                      // onChanged: _authenticationFormBloc.onPasswordChanged,
                      obscureText: true,
                    ),
                    GestureDetector(
                      onTap:(){
                        // CustomDialog().popUp(context,"Link successfully sent on your register email.");

                        if(!EmailValidator.validate(emailidcontroller.text)){
                          Fluttertoast.showToast(
                            msg: "Please Enter Valid Email-Id",
                            toastLength: Toast.LENGTH_SHORT,
                            timeInSecForIosWeb: 1,);
                        }

                        else{
                          print("success");
                          _mainBloc.add(Forgotpasswords(token: token, email: emailidcontroller.text));

                        }

                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: 148,
                        height: 48,
                        margin: const EdgeInsets.only(left: 15),
                        padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 20,right: 20),
                        decoration: BoxDecoration(
                            color: MyColors.blueColorCode,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            border: Border.all(color: MyColors.textBoxBorderColorCode)
                        ),
                        child: Text("Get OTP",style: TextStyle(color: MyColors.whiteColorCode,fontSize: 20),),
                      ),
                    )
                  ],
                )
                ,

                /* Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      *//* Container(
                        alignment: Alignment.center,
                        width: 148,
                        height: 48,
                        padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 20,right: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          border: Border.all(color: MyColors.textBoxBorderColorCode)
                        ),
                        child: Text("Close",style: TextStyle(color: MyColors.textColorCode,fontSize: 20)),
                      ),*//*

                      GestureDetector(
                        onTap:(){
                          // CustomDialog().popUp(context,"Link successfully sent on your register email.");

                          if(!EmailValidator.validate(emailidcontroller.text)){
                            Fluttertoast.showToast(
                              msg: "Please Enter Valid Email-Id",
                              toastLength: Toast.LENGTH_SHORT,
                              timeInSecForIosWeb: 1,);
                          }

                          else{
                            print("success");
                            _mainBloc.add(Forgotpasswords(token: token, email: emailidcontroller.text));
                            sendVerificationCode(emailidcontroller.text,otp);
                            //sendVerificationEmail(emailidcontroller.text, otp);
                            if(otpwordcontroller.text==otp){
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => BlocProvider(
                                          create: (context) {
                                            return MainBloc(webService: WebService());
                                          },
                                          child: ChangePasswordScreen()
                                      )));

                            }else
                            {
                              Fluttertoast.showToast(msg: "enter correct code");
                            }
                          }

                        },
                        child: Container(
                          alignment: Alignment.center,
                          width: 148,
                          height: 48,
                          margin: const EdgeInsets.only(left: 15),
                          padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 20,right: 20),
                          decoration: BoxDecoration(
                              color: MyColors.blueColorCode,
                              borderRadius: BorderRadius.all(Radius.circular(10)),
                              border: Border.all(color: MyColors.textBoxBorderColorCode)
                          ),
                          child: Text("Get OTP",style: TextStyle(color: MyColors.whiteColorCode,fontSize: 20),),
                        ),
                      )

                    ],
                  ),
                ),*/
                /*Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top:6.0,bottom: 8),
                      child: Row(
                        children: [
                          Text("New Password",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  enabled: true, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Color(0xFFF2F2F2),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: Colors.black)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(top:6.0,bottom: 8),
                      child: Row(
                        children: [
                          Text("Confirm Password",style: TextStyle(fontSize: 18),),
                          Padding(
                            padding: const EdgeInsets.only(left: 3.0),
                            child: Text("*",style: TextStyle(fontSize: 18,color: MyColors.redColorCode)),
                          )
                        ],
                      ),
                    )
                ),
                TextField(
                  enabled: true, // to trigger disabledBorder
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Color(0xFFF2F2F2),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.buttonColorCode),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: Colors.orange),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                      borderSide: BorderSide(width: 1,color: MyColors.textBoxBorderColorCode),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,)
                    ),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 1,color: Colors.black)
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4)),
                        borderSide: BorderSide(width: 2,color: MyColors.buttonColorCode)
                    ),
                    // hintText: "HintText",
                    hintStyle: TextStyle(fontSize: 16,color:  MyColors.textBoxColorCode),
                    errorText: "",
                  ),
                  // controller: _passwordController,
                  // onChanged: _authenticationFormBloc.onPasswordChanged,
                  obscureText: false,
                ),*/
                Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      /* Container(
                        alignment: Alignment.center,
                        width: 148,
                        height: 48,
                        padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 20,right: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          border: Border.all(color: MyColors.textBoxBorderColorCode)
                        ),
                        child: Text("Close",style: TextStyle(color: MyColors.textColorCode,fontSize: 20)),
                      ),*/

                      GestureDetector(
                        onTap:(){

                          String otp=otpwordcontroller.text.toString();
                          print("OTP---"+otp);
                          if(otp == ""){
                            Fluttertoast.showToast(
                              msg: "Please Enter OTP",
                              toastLength: Toast.LENGTH_SHORT,
                              timeInSecForIosWeb: 1,);
                          } else {
                          _mainBloc.add(OtpVerificationEvents(token: token,
                                otp: otp,
                                userId: int.parse(otpp)));


                          }

                        },
                        child: Container(
                          alignment: Alignment.center,
                          width: 148,
                          height: 48,
                          margin: const EdgeInsets.only(left: 15),
                          padding: const EdgeInsets.only(top:6.0,bottom: 6,left: 20,right: 20),
                          decoration: BoxDecoration(
                              color: MyColors.blueColorCode,
                              borderRadius: BorderRadius.all(Radius.circular(10)),
                              border: Border.all(color: MyColors.textBoxBorderColorCode)
                          ),
                          child: Text("Verify",style: TextStyle(color: MyColors.whiteColorCode,fontSize: 20),),
                        ),
                      )

                    ],
                  ),
                ),
                /* GestureDetector(
                  onTap: (){
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => BlocProvider(
                            create: (context) {
                              return MainBloc(webService: WebService());
                            },
                            child: LoginScreen()
                        )));
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(top:10,bottom: 10.0),
                    child: Text("Forget Password" *//*"Back to login"*//*,style: TextStyle(decoration:TextDecoration.underline,color: MyColors.blueColorCode,fontSize: 18),),
                  ),
                ),*/
              ],
            ),
          ) ,
        ),
      ),
    );
  }
}
