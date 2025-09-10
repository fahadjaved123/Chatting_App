import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

// ignore: must_be_immutable
class Home extends StatefulWidget {
  String currentUserid;
  String reciveruserid;
  String reciveruseruser;
  String userproimage;

  Home(
      {super.key,
      required this.currentUserid,
      required this.reciveruserid,
      required this.reciveruseruser,
      required this.userproimage});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late IO.Socket socket;
  List<Map<String, String>> messages = [];
  final TextEditingController controller = TextEditingController();
  String userStatus = '';
  bool isTyping = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    connect();
  }

  // Future<void> _loadToken() async {
  //   AuthService authService = AuthService();
  //   final token = await authService.gettoken();
  //   print(token);
  // }

  void connect() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var sessionid = await prefs.getString('sessionId');

    print(sessionid);
    socket = IO.io(
        'http://10.0.2.2:8000',
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .setAuth({"sessionid": sessionid})
            .disableAutoConnect()
            .setExtraHeaders({
              'id': widget.currentUserid, // yahan bhejna zaroori hai
              'name': 'username',
            })
            .build());
    socket.connect();
    socket.onConnect((_) {
      print("connect ${socket.id}");
    });
    socket.on("sessionid", (data) {
      print("session id  ${data}");
      prefs.setString("sessionId", data);
    });

    /// for user status
    socket.on("Status", (data) {
      print("user status: $data");
      if (data['userid'] == widget.reciveruserid) {
        setState(() {
          userStatus = data['status'];
        });
      }
    });

    // for one person wo online see other person to online status
    socket.on("onlineUsers", (data) {
      print(data);
      if (data[widget.reciveruserid] != null) {
        setState(() {
          userStatus = data[widget.reciveruserid]['status'];
        });
      }
    });

    // for user typing
    socket.on("typing", (data) {
      print("typing ${data}");
      if (data != null && data['userid'] == widget.reciveruserid) {
        setState(() {
          isTyping = true;
        });

        // Typing ko auto hide karne ke liye
        Future.delayed(Duration(seconds: 5), () {
          if (mounted) {
            setState(() {
              isTyping = false;
            });
          }
        });
      }
    });

    /// for unseen msg
    ///
    socket.on("unseen-msg", (data) {
      print("unseen-msg: $data");
      for (var msg in data) {
        setState(() {
          messages.add({
            "from": msg["senderid"],
            "text": msg["text"],
          });
        });
      }
    });

    // for listion on scoket for msg

    socket.on("msg", (data) {
      DateTime utcTime = DateTime.parse(data['createdAt']); // from DB
      DateTime localTime = utcTime.toLocal();
      final formattedTime =
          DateFormat('hh:mm a').format(localTime); // e.g. 04:24 AM
      print(data);
      setState(() {
        messages.add({
          "from": data["senderid"],
          "text": data["text"],
          "time": formattedTime,
        });
      });
    });
    socket.onDisconnect((_) => print('disconnected'));
    socket.on('fromserver', (_) => print(""));
  }

  //for send the msg
  
  void sendmsg(String msg) {
    socket.emit("msg", {
      "senderid": widget.currentUserid,
      "receiverId": widget.reciveruserid,
      "text": msg,
    });
    setState(() {
      messages.add({"from": widget.currentUserid, "text": msg});
    });
  }
  // for show user typing

  void typing() {
    socket.emit("user-typing", {
      'userid': widget.currentUserid,
      'receiverId': widget.reciveruserid,
    });
  }

  @override
  void dispose() {
    socket.disconnect();
    socket.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, // default arrow ko disable karo
          title: Row(
            children: [
              // Back Button
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(Icons.arrow_back_ios),
              ),
              const SizedBox(width: 8),

              // User Image
              ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Image.network(
                  "http://10.0.2.2:8000${widget.userproimage}",
                  width: 45,
                  height: 45,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),

              // Username + Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // left align
                  mainAxisAlignment:
                      MainAxisAlignment.center, // center vertically
                  children: [
                    Text(
                      widget.reciveruseruser,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      userStatus,
                      style: TextStyle(
                        fontSize: 14,
                        color: userStatus == "online"
                            ? Colors.black
                            : Colors.black,
                      ),
                    ),
                    if (isTyping)
                      Text(
                        "typing...",
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            // Messages list
            Expanded(
              child: ListView.builder(
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  final isMe = msg["from"] == widget.currentUserid;
                  return Align(
                    alignment:
                        isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      padding: EdgeInsets.all(10),
                      margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                      decoration: BoxDecoration(
                        color: isMe ? Colors.blue : Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Show receiver name if not me
                          if (!isMe)
                            Text(
                              widget.reciveruseruser,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          SizedBox(height: 5),

                          // Message + Time
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Flexible(
                                child: Text(
                                  msg["text"] ?? "",
                                  style: TextStyle(
                                      color:
                                          isMe ? Colors.white : Colors.black),
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                msg["time"] ?? "",
                                style: TextStyle(
                                  fontSize: 15,
                                  color: isMe ? Colors.white70 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Message input bar
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  // Text field expands to take available width
                  Expanded(
                    child: TextField(
                      // onChanged: (val) {
                      //   socket.emit("typing", {
                      //     "userid": myUserId,

                      //   });
                      // },
                      onTap: () {
                        print('tap');
                        typing();
                      },
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: "Enter message",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8), // space before send button
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      if (controller.text.isNotEmpty) {
                        sendmsg(controller.text);
                        controller.clear();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Please Type message..")),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ));
  }
}
