import 'package:flutter/material.dart';
import '../services/loader.dart';

class Gym extends StatefulWidget {
  final bool error;

  const Gym({super.key, required this.error});
  @override
  State<Gym> createState() => _GymState();
}
class _GymState extends State<Gym> {
  double? points;

  @override
  void initState() {
    super.initState();
    if(!widget.error){
      _calculatePoints();
    }
  }

  Future<void> _calculatePoints() async {
    final currentPoints = await Loader.loadPoints();

    final newPoints = currentPoints + 10;
    await Loader.savePoints(newPoints);
    if (!mounted) return;
    setState(() {
      points = newPoints;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: Center(
        child: widget.error
        ? Text("error")
        :points == null
            ? Text("wait")
            : Text('Points: $points'),
      ),
    );
  }
}

  