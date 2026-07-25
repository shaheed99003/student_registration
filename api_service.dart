import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Use 127.0.0.1 for desktop/web browsing
  static const String baseUrl = "http://127.0.0.1:8000/api/students/";

  // Fetch all students
  static Future<List<dynamic>> getStudents() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load students');
      }
    } catch (e) {
      throw Exception('Error fetching students: $e');
    }
  }

  // Add a new student
  static Future<bool> addStudent(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode(data),
      );
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Update an existing student
  static Future<bool> updateStudent(int id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl$id/"),
        headers: {"Content-Type": "application/json"},
        body: json.encode(data),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Delete a student
  static Future<bool> deleteStudent(int id) async {
    try {
      final response = await http.delete(Uri.parse("$baseUrl$id/"));
      return response.statusCode == 204 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}