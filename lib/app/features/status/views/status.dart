import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Status extends ConsumerStatefulWidget {
  const Status({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _StatusState();
}

class _StatusState extends ConsumerState<Status> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text("Status")));
  }
}
