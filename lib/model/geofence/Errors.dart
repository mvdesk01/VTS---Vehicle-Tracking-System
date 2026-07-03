class Errors {
  ErrorsClass errors;
  String type;
  String title;
  int status;
  String traceId;

  Errors({
    required this.errors,
    required this.type,
    required this.title,
    required this.status,
    required this.traceId,
  });

}

class ErrorsClass {
  List<String> empty;
  List<String> geofenceName;

  ErrorsClass({
    required this.empty,
    required this.geofenceName,
  });

}
