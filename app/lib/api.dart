import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';
import 'models.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Talks to the CampusFix .NET API (see docs/api-contract.md).
class CampusFixApi {
  CampusFixApi({http.Client? client}) : _http = client ?? http.Client();
  final http.Client _http;
  static const _json = {'Content-Type': 'application/json'};

  Map<String, dynamic> _body(String description, String area, String location, {bool sendToStaff = false}) => {
        'description': description,
        'area': area,
        'location': location,
        'reporterId': DemoStudent.studentNumber,
        'sendToStaff': sendToStaff,
      };

  Future<dynamic> _send(Future<http.Response> request) async {
    final http.Response res;
    try {
      res = await request.timeout(const Duration(seconds: 10));
    } catch (_) {
      throw ApiException("Can't reach CampusFix. Check your connection and try again.");
    }
    if (res.statusCode >= 400) {
      throw ApiException('Something went wrong (${res.statusCode}). Please try again.');
    }
    return jsonDecode(utf8.decode(res.bodyBytes));
  }

  Future<CheckResult> check(String description, String area, String location) async =>
      CheckResult.fromJson(await _send(_http.post(Uri.parse('$apiUrl/api/reports/check'),
          headers: _json, body: jsonEncode(_body(description, area, location)))));

  /// [sendToStaff]: the student overrides "no repair needed", so a person checks it.
  Future<Report> create(String description, String area, String location, {bool sendToStaff = false}) async =>
      Report.fromJson(await _send(_http.post(Uri.parse('$apiUrl/api/reports'),
          headers: _json, body: jsonEncode(_body(description, area, location, sendToStaff: sendToStaff)))));

  Future<List<Report>> myReports() async {
    final list = await _send(_http.get(
        Uri.parse('$apiUrl/api/reports/mine?reporterId=${DemoStudent.studentNumber}')));
    return (list as List).map((j) => Report.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<Report> report(int id) async =>
      Report.fromJson(await _send(_http.get(Uri.parse('$apiUrl/api/reports/$id'))));
}

final api = CampusFixApi();
