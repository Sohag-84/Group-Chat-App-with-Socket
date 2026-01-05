import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:group_chat/features/group/model/message_model.dart';
import 'package:group_chat/features/group/widgets/other_msg_card.dart';
import 'package:group_chat/features/group/widgets/own_msg_card.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class GroupView extends StatefulWidget {
  final String name;
  final String userId;
  const GroupView({super.key, required this.name, required this.userId});

  @override
  State<GroupView> createState() => _GroupViewState();
}

class _GroupViewState extends State<GroupView> {
  IO.Socket? socket;
  final messageController = TextEditingController();

  List<MessageModel> msgList = [];

  @override
  void initState() {
    super.initState();
    connect();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  //1.emit means send message
  //2.on means received message

  void connect() {
    socket = IO.io(
      dotenv.env['BASE_URL'],
      IO.OptionBuilder()
          .setTransports(['websocket']) // for Flutter or Dart VM
          .disableAutoConnect() // disable auto-connection
          .setExtraHeaders({'foo': 'bar'}) // optional
          .build(),
    );

    socket!.connect();

    socket!.onConnect((_) {
      print("App is connected with socket");

      socket!.on("sendMsgServer", (msg) {
        print("message: $msg");
        if (msg['userId'] != widget.userId) {
          setState(() {
            msgList.add(
              MessageModel(
                type: msg['type'],
                msg: msg['msg'],
                sender: msg['sender'],
              ),
            );
          });
        }
      });
    });
  }

  void sendMsg({required String msg, required String sender}) {
    MessageModel messageModel = MessageModel(
      type: "ownMsg",
      msg: msg,
      sender: sender,
    );

    setState(() {
      msgList.add(messageModel);
    });

    socket!.emit("sendMsg", {
      "userId": widget.userId,
      "type": "ownMsg",
      "msg": msg,
      "sender": sender,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Anonymous Group")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: msgList.length,
              itemBuilder: (BuildContext context, int index) {
                MessageModel msg = msgList[index];
                return msg.type == "ownMsg"
                    ? OwnMsgCard(sender: msg.sender, message: msg.msg)
                    : OtherMsgCard(sender: msg.sender, message: msg.msg);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: messageController,
                    decoration: InputDecoration(
                      hintText: "Type here.....",
                      border: OutlineInputBorder(
                        borderSide: BorderSide(width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          if (messageController.text.trim().isNotEmpty) {
                            sendMsg(
                              msg: messageController.text,
                              sender: widget.name,
                            );
                            messageController.clear();
                          }
                        },
                        icon: Icon(Icons.send, color: Colors.teal),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
