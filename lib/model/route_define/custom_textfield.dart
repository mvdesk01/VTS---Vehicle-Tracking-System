import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:google_maps_webservice/places.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../util/MyColor.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CustomTextformfield extends StatefulWidget {
  final TextEditingController controller;
  final Function(List<Prediction>)? onTextChanged;
  CustomTextformfield({
    Key? key,
    required this.controller,
    required this.onTextChanged,
  }) : super(key: key);
  @override
  State<CustomTextformfield> createState() => _CustomTextformfieldState();
}


TextEditingController _waypointcontrollers = TextEditingController();

List<Prediction> _predictions = [];
var textfiled;
bool customtextclicked = false;

class _CustomTextformfieldState extends State<CustomTextformfield> {

 // late SharedPreferences sharedPreferences;
  late String googleMapApiKey;

  final storage = FlutterSecureStorage();
  @override
  void initState() {
getData();
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          onTap: () {},

          enabled: true,
          onEditingComplete: () {},
          onChanged: (value) async {
            if (value.isNotEmpty) {
              customtextclicked = true;

              final predictions = await getPlaces(value);

              setState(() {
                _predictions = predictions;
              });

              widget.onTextChanged?.call(predictions);
            } else {
              setState(() {
                customtextclicked = false;
                _predictions.clear();
              });
            }
          },
          controller: widget.controller,
          // to trigger disabledBorder
          decoration: InputDecoration(
            filled: true,
            fillColor: MyColors.whiteColorCode,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              borderSide: BorderSide(width: 1, color: MyColors.buttonColorCode),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              borderSide: BorderSide(width: 1, color: Colors.orange),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              borderSide:
                  BorderSide(width: 1, color: MyColors.textBoxBorderColorCode),
            ),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(
                  width: 1,
                )),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(
                    width: 1, color: MyColors.textBoxBorderColorCode)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide:
                    BorderSide(width: 2, color: MyColors.buttonColorCode)),
            hintText: "Searchable Dropdown",
            hintStyle:
                TextStyle(fontSize: 16, color: MyColors.textFieldHintColorCode),
            errorText: "",
          ),
          // controller: _passwordController,
          // onChanged: _authenticationFormBloc.onPasswordChanged,
          obscureText: false,
        ),
        customtextclicked
            ? SizedBox(height: 150.0, child: _buildSuggestions())
            : SizedBox()
      ],
    );
  }

  Widget _buildSuggestions() {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: _predictions.length,
      itemBuilder: (context, index) {
        return ListTile(
          onTap: () {
            widget.controller.text = _predictions[index].description.toString();

            setState(() {
              customtextclicked = false;
            });
          },
          title: Text(_predictions[index].description.toString()),
        );
      },
    );
  }

  Future<void> getData() async {
   /* sharedPreferences = await SharedPreferences.getInstance();

    if (sharedPreferences.getString("GoogleMapApiKey") != null) {
      googleMapApiKey = sharedPreferences.getString("GoogleMapApiKey")!;
    }*/
    String? mapKey = await storage.read(key: 'GoogleMapApiKey');
    googleMapApiKey=mapKey!;
    print("googleMapApiKey----"+googleMapApiKey.toString());

  }

  Future<List<Prediction>> getPlaces(String input) async {
    final url =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json'
        '?input=$input'
        '&components=country:in'
        '&language=en'
        '&key=$googleMapApiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['predictions'] != null) {
        return (data['predictions'] as List)
            .map((e) => Prediction.fromJson(e))
            .toList();
      }
    }

    return [];
  }

}
