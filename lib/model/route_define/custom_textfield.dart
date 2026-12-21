// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_maps_webservice/places.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../../util/MyColor.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
//
// class CustomTextformfield extends StatefulWidget {
//   final TextEditingController controller;
//   final Function(PlacesAutocompleteResponse) onTextChanged;
//
//   CustomTextformfield({
//     Key? key,
//     required this.controller,
//     required this.onTextChanged,
//   }) : super(key: key);
//   @override
//   State<CustomTextformfield> createState() => _CustomTextformfieldState();
// }
//
//
// TextEditingController _waypointcontrollers = TextEditingController();
//
// List<Prediction> _predictions = [];
// var textfiled;
// bool customtextclicked = false;
//
// class _CustomTextformfieldState extends State<CustomTextformfield> {
//
//  // late SharedPreferences sharedPreferences;
//   late String googleMapApiKey;
//
//   final storage = FlutterSecureStorage();
//   @override
//   void initState() {
// getData();
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         TextFormField(
//           onTap: () {},
//
//           enabled: true,
//           onEditingComplete: () {},
//           onChanged: (value) async {
//             if (value.isNotEmpty) {
//               customtextclicked = true;
//               setState(() {});
//               final _placesApiClient =
//               GoogleMapsPlaces(apiKey: googleMapApiKey);
//               PlacesAutocompleteResponse response =
//                   await _placesApiClient.autocomplete(
//                 value,
//                 language: "en",
//                 types: [],
//                 components: [Component(Component.country, "IND")],
//               );
//               setState(() {
//                 _predictions = response.predictions;
//               });
//               widget.onTextChanged(response);
//             } else {
//               customtextclicked = false;
//               setState(() {});
//             }
//           },
//           controller: widget.controller,
//           // to trigger disabledBorder
//           decoration: InputDecoration(
//             filled: true,
//             fillColor: MyColors.whiteColorCode,
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.all(Radius.circular(4)),
//               borderSide: BorderSide(width: 1, color: MyColors.buttonColorCode),
//             ),
//             disabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.all(Radius.circular(4)),
//               borderSide: BorderSide(width: 1, color: Colors.orange),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.all(Radius.circular(4)),
//               borderSide:
//                   BorderSide(width: 1, color: MyColors.textBoxBorderColorCode),
//             ),
//             border: OutlineInputBorder(
//                 borderRadius: BorderRadius.all(Radius.circular(4)),
//                 borderSide: BorderSide(
//                   width: 1,
//                 )),
//             errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.all(Radius.circular(4)),
//                 borderSide: BorderSide(
//                     width: 1, color: MyColors.textBoxBorderColorCode)),
//             focusedErrorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.all(Radius.circular(4)),
//                 borderSide:
//                     BorderSide(width: 2, color: MyColors.buttonColorCode)),
//             hintText: "Searchable Dropdown",
//             hintStyle:
//                 TextStyle(fontSize: 16, color: MyColors.textFieldHintColorCode),
//             errorText: "",
//           ),
//           // controller: _passwordController,
//           // onChanged: _authenticationFormBloc.onPasswordChanged,
//           obscureText: false,
//         ),
//         customtextclicked
//             ? SizedBox(height: 150.0, child: _buildSuggestions())
//             : SizedBox()
//       ],
//     );
//   }
//
//   Widget _buildSuggestions() {
//     return ListView.builder(
//       shrinkWrap: true,
//       itemCount: _predictions.length,
//       itemBuilder: (context, index) {
//         return ListTile(
//           onTap: () {
//             widget.controller.text = _predictions[index].description.toString();
//
//             setState(() {
//               customtextclicked = false;
//             });
//           },
//           title: Text(_predictions[index].description.toString()),
//         );
//       },
//     );
//   }
//
//   Future<void> getData() async {
//    /* sharedPreferences = await SharedPreferences.getInstance();
//
//     if (sharedPreferences.getString("GoogleMapApiKey") != null) {
//       googleMapApiKey = sharedPreferences.getString("GoogleMapApiKey")!;
//     }*/
//     String? mapKey = await storage.read(key: 'GoogleMapApiKey');
//     googleMapApiKey=mapKey!;
//     //print("googleMapApiKey----"+googleMapApiKey.toString());
//
//   }
//
//
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../util/MyColor.dart';


// Replacement for Prediction from google_maps_webservice
class Prediction {
  final String? description;
  final String? placeId;

  Prediction({
    this.description,
    this.placeId,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      description: json['description'] as String?,
      placeId: json['place_id'] as String?,
    );
  }
}


// Replacement for PlacesAutocompleteResponse
class PlacesAutocompleteResponse {
  final List<Prediction> predictions;
  final String status;
  final String? errorMessage;

  PlacesAutocompleteResponse({
    required this.predictions,
    required this.status,
    this.errorMessage,
  });

  bool get isOkay => status == 'OK';

  factory PlacesAutocompleteResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return PlacesAutocompleteResponse(
      predictions: (json['predictions'] as List<dynamic>? ?? [])
          .map(
            (item) => Prediction.fromJson(
          item as Map<String, dynamic>,
        ),
      )
          .toList(),
      status: json['status']?.toString() ?? '',
      errorMessage: json['error_message'] as String?,
    );
  }
}


class CustomTextformfield extends StatefulWidget {
  final TextEditingController controller;
  final Function(PlacesAutocompleteResponse) onTextChanged;

  CustomTextformfield({
    Key? key,
    required this.controller,
    required this.onTextChanged,
  }) : super(key: key);

  @override
  State<CustomTextformfield> createState() =>
      _CustomTextformfieldState();
}


class _CustomTextformfieldState
    extends State<CustomTextformfield> {

  List<Prediction> _predictions = [];

  bool customtextclicked = false;

  String googleMapApiKey = '';

  final storage = FlutterSecureStorage();

  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    getData();
  }


  // Fetch existing Google Maps API key
  Future<void> getData() async {
    String? mapKey = await storage.read(
      key: 'GoogleMapApiKey',
    );

    googleMapApiKey = mapKey ?? '';
  }


  // Replacement for GoogleMapsPlaces.autocomplete()
  Future<PlacesAutocompleteResponse> fetchSuggestions(
      String value,
      ) async {

    if (googleMapApiKey.isEmpty) {
      await getData();
    }

    if (googleMapApiKey.isEmpty) {
      throw Exception('Google Maps API key is unavailable');
    }

    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/autocomplete/json',
      {
        'input': value,
        'key': googleMapApiKey,
        'language': 'en',
        'components': 'country:in',
      },
    );

    final response = await http.get(uri).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode == 200) {
      return PlacesAutocompleteResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw Exception(
        'Failed to fetch location suggestions: '
            '${response.statusCode}',
      );
    }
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

            final requestId = ++_requestId;

            if (value.trim().isNotEmpty) {

              setState(() {
                customtextclicked = true;
              });

              try {
                PlacesAutocompleteResponse response =
                await fetchSuggestions(value);

                if (!mounted || requestId != _requestId) {
                  return;
                }

                setState(() {
                  _predictions = response.predictions;
                });

                if (response.status != 'OK' &&
                    response.status != 'ZERO_RESULTS') {
                  debugPrint(
                    'Places API error: ${response.status}',
                  );
                }

                widget.onTextChanged(response);

              } catch (e) {

                if (!mounted || requestId != _requestId) {
                  return;
                }

                setState(() {
                  _predictions.clear();
                  customtextclicked = false;
                });

                debugPrint(
                  'Unable to fetch location suggestions',
                );
              }

            } else {

              setState(() {
                customtextclicked = false;
                _predictions.clear();
              });
            }
          },

          controller: widget.controller,

          decoration: InputDecoration(
            filled: true,
            fillColor: MyColors.whiteColorCode,

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(4),
              ),
              borderSide: BorderSide(
                width: 1,
                color: MyColors.buttonColorCode,
              ),
            ),

            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(4),
              ),
              borderSide: BorderSide(
                width: 1,
                color: Colors.orange,
              ),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(4),
              ),
              borderSide: BorderSide(
                width: 1,
                color: MyColors.textBoxBorderColorCode,
              ),
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(4),
              ),
              borderSide: BorderSide(
                width: 1,
              ),
            ),

            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(4),
              ),
              borderSide: BorderSide(
                width: 1,
                color: MyColors.textBoxBorderColorCode,
              ),
            ),

            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(4),
              ),
              borderSide: BorderSide(
                width: 2,
                color: MyColors.buttonColorCode,
              ),
            ),

            hintText: "Searchable Dropdown",

            hintStyle: TextStyle(
              fontSize: 16,
              color: MyColors.textFieldHintColorCode,
            ),

            errorText: "",
          ),

          obscureText: false,
        ),

        customtextclicked
            ? SizedBox(
          height: 150.0,
          child: _buildSuggestions(),
        )
            : SizedBox(),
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

            ++_requestId;

            widget.controller.text =
                _predictions[index].description ?? '';

            setState(() {
              customtextclicked = false;
            });
          },

          title: Text(
            _predictions[index].description ?? '',
          ),
        );
      },
    );
  }
}