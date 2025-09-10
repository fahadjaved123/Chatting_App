import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  Future<Map<String, dynamic>> signup(String email, password, username) async {
    print(email);
    print(password);
    print(username);
    final uri = "http://10.0.2.2:8000/user/sigup";
    try {
      final respone = await http.post(Uri.parse(uri),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode(
              {"username": username, "email": email, "password": password}));
      if (respone.statusCode == 200) {
        final data = jsonDecode(respone.body);
        print(data["user"]);

        return {"success": data['Status']};
      } else {
        final Error = jsonDecode(respone.body);
        print("Error $Error");
        return {"Error": "email is duplicate"};
      }
    } catch (e) {
      return {"msg": e.toString()};
    }
  }

  Future<Map<String, dynamic>> Signin(String email, password) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final uri = "http://10.0.2.2:8000/user/login";
    try {
      final response = await http.post(Uri.parse(uri),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({"email": email, "password": password}));
      if (response.statusCode == 200) {
        final token = jsonDecode(response.body);
        print(token['token']);
        prefs.setString("token", token['token']);
        return {"success": true, "token": token};
      } else {
        final Error = jsonDecode(response.body);
        print("Error $Error");
        return {"Error": Error ?? "login failed"};
      }
    } catch (e) {
      print(e.toString());
      return {"msg": e.toString()};
    }
  }

  Future<String?> gettoken() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    final token = pref.getString('token');
    return token;
  }

  Future<String> tokenDecoder() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    final token = pref.getString('token');
    Map<String, dynamic> decodedToken = JwtDecoder.decode(token!);
    return decodedToken['_id'] ?? 'No user id found';
  }

  String getUserIdFromToken(String token) {
    Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
    String userId = decodedToken["_id"];
    String username = decodedToken['name'];
    print("User ID name from token: $userId $username");
    final String tokendecode = "$userId";
    return tokendecode;
  }
}
