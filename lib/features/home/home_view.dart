import 'package:flutter/material.dart';
import 'package:group_chat/features/group/view/group_view.dart';
import 'package:uuid/uuid.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final nameController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  final uuid = Uuid();

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Group Chat"), centerTitle: true),
      body: Center(
        child: TextButton(
          onPressed: () => showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text("Enter your name"),
              content: Form(
                key: _formKey,
                child: TextFormField(
                  controller: nameController,
                  validator: (value) {
                    if (value == null || value.length < 3) {
                      return "Provide a valid name";
                    } else {
                      return null;
                    }
                  },
                ),
              ),
              actions: [
                //cancel button
                TextButton(
                  onPressed: () {
                    nameController.clear();
                    Navigator.pop(context);
                  },
                  child: Text(
                    "Cancel",
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  ),
                ),
                //enter button
                TextButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final name = nameController.text;
                      nameController.clear();
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              GroupView(name: name, userId: uuid.v1()),
                        ),
                      );
                    }
                  },
                  child: Text(
                    "Enter",
                    style: TextStyle(color: Colors.orange, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
          child: Text(
            "Join Group Chat",
            style: TextStyle(color: Colors.teal, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
