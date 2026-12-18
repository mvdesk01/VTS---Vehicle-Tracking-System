import 'dart:io';

// bypass ssl certificate verification
class HttpClientManager {
  static HttpClient? _httpClient;

  static final HttpClientManager _instance =
  HttpClientManager._internal();

  factory HttpClientManager() {
    return _instance;
  }

  HttpClientManager._internal();

  Future<void> initialize() async {
    if (_httpClient == null) {
      _httpClient = HttpClient();

      // TEMPORARY: Bypass SSL certificate verification.
      // DEBUGGING ONLY - NEVER USE IN PRODUCTION.
      _httpClient!.badCertificateCallback =
          (X509Certificate cert, String host, int port) {
        print('WARNING: SSL verification bypassed for $host');
        print('Certificate subject: ${cert.subject}');
        print('Certificate validity: ${cert.startValidity} - ${cert.endValidity}');

        return true;
      };
    }
  }

  HttpClient get client {
    if (_httpClient == null) {
      throw Exception('HttpClient is not initialized.');
    }

    return _httpClient!;
  }
}



// import 'dart:io';
// import 'package:flutter/services.dart';
// import 'package:flutter/material.dart';
//
// class HttpClientManager {
//   static HttpClient? _httpClient;
//   static final HttpClientManager _instance = HttpClientManager._internal();
//
//   factory HttpClientManager() {
//     return _instance;
//   }
//
//   HttpClientManager._internal();
//
//   Future<void> initialize() async {
//     if (_httpClient == null) {
//       final securityContext = SecurityContext.defaultContext;
//       try {
//         final certificate = await rootBundle.load('assets/m-techinnovations-com.pem');
//         securityContext.setTrustedCertificatesBytes(certificate.buffer.asUint8List());
//       } catch (e) {
//         //print('Error loading certificate: $e');
//         throw Exception('Failed to load certificate, cannot proceed securely.');
//       }
//       _httpClient = HttpClient(context: securityContext);
//     }
//   }
//
//   HttpClient get client {
//     if (_httpClient == null) {
//       throw Exception('HttpClient is not initialized.');
//     }
//     return _httpClient!;
//   }
// }
