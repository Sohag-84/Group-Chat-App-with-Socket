import 'package:flutter/material.dart';

class GroupView extends StatefulWidget {
  final String name;
  const GroupView({super.key,required this.name});

  @override
  State<GroupView> createState() => _GroupViewState();
}

class _GroupViewState extends State<GroupView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Anomynous Group")));
  }
}
