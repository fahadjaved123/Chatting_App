import 'package:chat_me/Model/User.dart';
import 'package:chat_me/Service/Auth.dart';
import 'package:chat_me/Service/User_Service.dart';
import 'package:chat_me/views/Home.dart';
import 'package:flutter/material.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  String Token = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    AuthService authService = AuthService();
    final token = await authService.gettoken();
    print(token);
    setState(() {
      Token = token!;
    });
  }

  @override
  Widget build(BuildContext context) {
    UserService userService = UserService();
    AuthService authService = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: Text("All users"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          FutureBuilder<List<Users>>(
            future: userService.GetAllusers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text("No users found"));
              }

              final users = snapshot.data!;
              final currentuser = (authService.getUserIdFromToken(Token));
              final filterlist =
                  users.where((u) => u.id != currentuser).toList();

              return Expanded(
                child: ListView.builder(
                  itemCount: filterlist.length,
                  itemBuilder: (context, index) {
                    final user = filterlist[index]; // 👈 ab object milega
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => Home(
                                      currentUserid: currentuser,
                                      reciveruserid: user.id!,
                                      reciveruseruser: user.username!,
                                      userproimage:user.profileImageUrl!,
                                    )));
                      },
                      child: ListTile(
                          title:
                              Text(user.username ?? ''), // 👈 property use karo
                          subtitle: Text(user.email ?? ''),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(25),
                            clipBehavior: Clip.antiAlias,
                            child: Image.network(
                              "http://10.0.2.2:8000${user.profileImageUrl!}",
                            ),
                          )
                          ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
