import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
class help extends StatefulWidget {
  const help({Key? key}) : super(key: key);

  @override
  State<help> createState() => _helpState();
}

class _helpState extends State<help> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:AppBar (
      title: Text("PDF Viewer"),

      ),
      body:  SfPdfViewer.asset("assets/VTS_UserManual.pdf"),
    );
  }
}