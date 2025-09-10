import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:chat_me/Model/User.dart';

class UserService {
  Future<List<Users>> GetAllusers() async {
    final uri = "http://10.0.2.2:8000/user";
    try {
      final response = await http.get(Uri.parse(uri), headers: {
        "Content-Type": "application/json",
      });
      if (response.statusCode == 200) {
        print(response.statusCode);
        final data = jsonDecode(response.body);
        final userdata = UserModel.fromJson(data);
        return userdata.users ?? [];
      } else {
        print("Error: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print(e.toString());
      return [];
    }
  }
}
