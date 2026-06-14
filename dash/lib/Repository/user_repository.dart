import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/user_model.dart';

class UserRepository {
  final String baseUrl = 'http://192.168.1.5:8000/api';


  Future<List<User>> fetchPendingUsers() async {
    final prefs=await SharedPreferences.getInstance();
    final token=prefs.getString('token')??"";
print('token:$token');
    final response = await http.get(Uri.parse('$baseUrl/admin/users/pending'),
     headers:{
  'Accept':'application/json',
  'Authorization': 'Bearer $token',
    },
    );
print('Status:${response.statusCode}');
print('Body:${response.body}');
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception('something wrong!:${response.statusCode}');
    }
  }
  Future<void> approveUser(String id) async {
    final prefs=await SharedPreferences.getInstance();
    final token=prefs.getString('token')??"";
    print('token:$token');
    final response = await http.post(Uri.parse('$baseUrl/admin/users/$id/approve'),
    headers:{
      'Accept':'application/json',
    'Authorization':'Bearer $token',
  },
    );
    print('Status:${response.statusCode}');
    print('Body:${response.body}');
    if (response.statusCode != 200) {
      throw Exception('Admission Failure');
    }
  }
  Future<void> rejectUser(String id) async {
    final prefs=await SharedPreferences.getInstance();
    final token=prefs.getString('token')??"";
    print('token:$token');
    final response = await http.post(Uri.parse('$baseUrl/admin/users/$id/reject'),
    headers:{
      'Accept':'application/json',
    'Authorization':'Bearer $token',
  },
    );
    if (response.statusCode != 200) {
      throw Exception('Reject Failure');
    }
  }
  Future<void> deleteUser(String id) async {
    final prefs=await SharedPreferences.getInstance();
    final token=prefs.getString('token')??"";
    print('token:$token');
    final response = await http.delete(Uri.parse('$baseUrl/admin/users/$id'),
    headers:{
      'Accept':'application/json',
    'Authorization':'Bearer $token',
  },
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Delete Failure');
    }
  }
  Future<http.Response> logoutUser(String token) async {
    print('token:$token');
    final response = await http.post(
      Uri.parse('$baseUrl/admin/logout'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print('Status:${response.statusCode}');
    print('Body:${response.body}');
    if (response.statusCode != 200) {
      throw Exception('Failure logout');
    }
    return response;
  }
}