import 'package:flutter/material.dart';
import 'package:flutter_vts/model/searchString.dart';
import 'package:flutter_vts/util/MyColor.dart';


class SearchBar extends StatefulWidget {
  const SearchBar(
      {Key? key,
        required this.searchStrClass,
        required this.controller,
        required this.onChanged
      })
      : super(key: key);
  final SearchStringClass searchStrClass;
  final TextEditingController controller;
  final Function(String) onChanged;

  @override
  State<SearchBar> createState() => _SearchBarScreenState();
}

class _SearchBarScreenState extends State<SearchBar> {
  // This list holds the data for the list view
  SearchStringClass searchStrClass = SearchStringClass(searchStr: '');
  TextEditingController searchController = TextEditingController();

  String str = '';

  @override
  initState() {
    super.initState();
    if (str == '' || str.isEmpty) {
      str = searchStrClass.searchStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          maxLength: 150,
          controller: widget.controller,
          // onChanged: widget.onChanged,
          onSubmitted: widget.onChanged,
          decoration: InputDecoration(
            counterText: "",
            prefixIcon: IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  setState(() {
                    widget.onChanged;
                  });

                }),
            // prefixIcon: IconButton(icon:const Icon(Icons.clear), onPressed: () {
            //
            //   widget.controller.clear() ;
            // }
            //  ),
            hintText: "Enter Vehicle Number",
            filled: true,
            fillColor: MyColors.whiteColorCode,
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(10.0)),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4.0)),
              borderSide:
              BorderSide(width: 2, color: MyColors.blueChartColorCode),
            ),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(4.0)),
              // borderSide: BorderSide(width: 2,)
            ),
          ),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
        ),
        SizedBox(
          height: 10.0,
        )
      ],
    );
  }

  onSearchTextChanged(String? text) async {
    if (text!.isEmpty) {
      setState(() {
        searchStrClass.searchStr = '';
      });
      return;
    } else {
      setState(() {
        searchStrClass.searchStr = text;
      });
    }
  }
}
