import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Spills extends ConsumerStatefulWidget {
  const Spills({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SpillsState();
}

class _SpillsState extends ConsumerState<Spills> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Spills",
          style: TextStyle(fontWeight: .w900, fontSize: 30),
        ),
        centerTitle: true,
      ),
    );
  }
}
