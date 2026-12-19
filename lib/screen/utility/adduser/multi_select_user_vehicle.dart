/*import 'package:flutter/material.dart';
import 'package:flutter_vts/model/user/create_user/add_user_request.dart';

class MultiSelectUserVehicle extends StatefulWidget {
  List<String> items;
  List<VehicleList> vehicleList=[];
  List<VehicleList> selectedvehicleIDlist=[];


  MultiSelectUserVehicle({Key? key, required this.items,required this.vehicleList,required this.selectedvehicleIDlist}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _MultiSelectUserVehicleState();
}

class _MultiSelectUserVehicleState extends State<MultiSelectUserVehicle> {
  final List<String> _selectedItems = [];
  List<VehicleList> _selectedItemslist=[];

  void _itemChange(String itemValue, bool isSelected) {
    setState(() {
      if (isSelected) {

        _selectedItems.add(itemValue);
        for(int i=0;i<widget.vehicleList.length;i++){
          if(widget.vehicleList[i].vehicleRegNo==itemValue){
            _selectedItemslist.add(VehicleList(vehicleId: widget.vehicleList[i].vehicleId,vehicleRegNo: widget.vehicleList[i].vehicleRegNo));
          }
        }
      } else {
        _selectedItems.remove(itemValue);
        _selectedItemslist.removeWhere((item) => item.vehicleRegNo == itemValue);
      }
    });
  }

  void _cancel() {
    Navigator.pop(context);
  }

  void _submit() {
    //print(_selectedItems);
    for(int i=0;i<_selectedItemslist.length;i++){
      //print("selected list : ${_selectedItemslist[i].vehicleRegNo}");
    }

    Navigator.pop(context, {
      "SelectedUserItemsList":_selectedItems,
      "SelectedUserVehicleList":_selectedItemslist,

    });

  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Vehicle'),
      content: SingleChildScrollView(
        child: ListBody(
          children: widget.items
              .map((item) => CheckboxListTile(
            value: _selectedItems.contains(item),
            title: Text(item),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (isChecked) => _itemChange(item, isChecked!),
          ))
              .toList(),
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Cancel'),
          onPressed: _cancel,
        ),
        ElevatedButton(
          child: const Text('Submit'),
          onPressed: _submit,
        ),
      ],
    );
  }
}*/

import 'package:flutter/material.dart';
import 'package:flutter_vts/model/user/create_user/add_user_request.dart';
class MultiSelectUserVehicle extends StatefulWidget {
  List<String> items;
  List<VehicleList> vehicleList=[];
  List<VehicleList> selectedvehicleIDlist=[];
  MultiSelectUserVehicle({Key? key, required this.items,required this.vehicleList,required this.selectedvehicleIDlist}) : super(key: key);
  @override
  State<StatefulWidget> createState() => _MultiSelectUserVehicleState();
}
class _MultiSelectUserVehicleState extends State<MultiSelectUserVehicle> {
  final List<String> _selectedItems = [];
  List<VehicleList> _selectedItemslist=[];
  List<VehicleLists> vehiclelist=[];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    for(int i=0;i<widget.selectedvehicleIDlist.length;i++){
      _selectedItems.add(widget.selectedvehicleIDlist[i].vehicleRegNo!);
      _selectedItemslist.add(VehicleList(
          vehicleId: widget.selectedvehicleIDlist[i].vehicleId,
          vehicleRegNo: widget.selectedvehicleIDlist[i].vehicleRegNo));
    }
    for(int i=0;i<widget.items.length;i++){
      vehiclelist.add(VehicleLists(vehicleno: widget.items[i], vehicleselected: false));
    }
    for(int i=0;i<widget.items.length;i++){
      for(int j=0;j<widget.selectedvehicleIDlist.length;j++){
        if(widget.items[i]==widget.selectedvehicleIDlist[j].vehicleRegNo){
          vehiclelist[i].vehicleselected=true;
        }else{
        }
      }
    }
  }
  void _itemChange(String itemValue, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedItems.add(itemValue);
        for(int i=0;i<widget.vehicleList.length;i++){
          if(widget.vehicleList[i].vehicleRegNo==itemValue){
            _selectedItemslist.add(VehicleList(vehicleId: widget.vehicleList[i].vehicleId,vehicleRegNo: widget.vehicleList[i].vehicleRegNo));
          }
        }
      } else {
        _selectedItems.remove(itemValue);
        _selectedItemslist.removeWhere((item) => item.vehicleRegNo == itemValue);
      }
    });
  }
  void _itemChangee(String itemValue, bool isSelected) {
    //print("Called-------"+isSelected.toString()+itemValue.toString());
    setState(() {
      if (isSelected) {

        _selectedItems.add(itemValue);
        for(int i=0;i<widget.vehicleList.length;i++){
          if(widget.vehicleList[i].vehicleRegNo==itemValue){
            _selectedItemslist.add(VehicleList(vehicleId: widget.vehicleList[i].vehicleId,vehicleRegNo: widget.vehicleList[i].vehicleRegNo));
          }
        }        //print("_selectedItems"+_selectedItems.length.toString());
        for(int i=0;i<_selectedItems.length;i++)
        {
          String aa=_selectedItems.elementAt(i);
          //print("aa"+aa.toString());
          if(aa=="ALL")
          {
            //print("Contains");
            _selectedItems.remove("ALL");
            _selectedItemslist.removeWhere((item) => item.vehicleRegNo == itemValue);
          }
        }

      } else {
       /* for(int i=0;i<_selectedItems.length;i++)
        {
          String aa=_selectedItems.elementAt(i);
          //print("aa"+aa.toString());
          if(aa=="ALL")
          {
            //print("Contains");
            _selectedItems.remove("ALL");


          }
        }*/
        setState(() {
          _selectedItems.remove("ALL");

          _selectedItems.remove(itemValue);
          _selectedItemslist.removeWhere((item) => item.vehicleRegNo == itemValue);
        });


        //print("_selectedItems"+_selectedItems.length.toString());




        // _selectedItemslist.removeWhere((item) => item.vehicleRegNo == itemValue);
      }
    });
  }

  void _cancel() {
    Navigator.pop(context);
  }

  void _submit() {
    //print(_selectedItems);
    for(int i=0;i<_selectedItemslist.length;i++){
      //print("selected list : ${_selectedItemslist[i].vehicleRegNo}");
    }

    Navigator.pop(context, {
      "SelectedUserItemsList":_selectedItems,
      "SelectedUserVehicleList":_selectedItemslist,

    });

  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Vehicle'),
      content: SingleChildScrollView(
        child: ListBody(
          children: vehiclelist
              .map((item) => CheckboxListTile(
            value: _selectedItems.contains(item.vehicleno),
            title: Text(item.vehicleno),
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (isChecked) => {
              setState(() {

                if(item.vehicleno == "ALL"){       // call when 'ALL' selection is done
                  if (isChecked!) {           // IF checked 'ALL' selection all
                    _selectedItems.clear();
                    _selectedItemslist.clear();
                    /*vehiclelist.forEach((item) {
                      _selectedItems.add(item.vehicleno);
                      _itemChange(item.vehicleno, isChecked!);
                      });*/
                    for(int i=0; i<vehiclelist.length; i++){
                      _selectedItems.add(vehiclelist[i].vehicleno);
                      _itemChange(vehiclelist[i].vehicleno, isChecked!);
                    }
                  } else {                    //else clear all selection
                    _selectedItems.clear();
                    _selectedItemslist.clear();
                    /*  vehiclelist.forEach((item) {
                      // _selectedItems.contains(item.vehicleno);
                      _itemChange(item.vehicleno, isChecked);
                      });*/
                    for(int i=0; i<vehiclelist.length; i++){
                     //_selectedItems.add(vehiclelist[i].vehicleno);
                     _itemChange(vehiclelist[i].vehicleno, isChecked!);
                    //  _itemChangee(vehiclelist[i].vehicleno, isChecked!);

                    }

                  }
                }
                else{
                  _itemChangee(item.vehicleno, isChecked!);

                }

              })
            },
          ))
              .toList(),
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Cancel'),
          onPressed: _cancel,
        ),
        ElevatedButton(
          child: const Text('Submit'),
          onPressed: _submit,
        ),
      ],
    );
  }
}
class VehicleLists{
  late String vehicleno;
  late bool vehicleselected;
  VehicleLists({required this.vehicleno,required this.vehicleselected});
}
