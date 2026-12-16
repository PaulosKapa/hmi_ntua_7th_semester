import 'package:flutter/material.dart';
import '../services/parser.dart';
import '../services/loader.dart';

class Results extends StatefulWidget {
  final Parser details; // Εδώ αποθηκεύονται τα δεδομένα που έστειλε το scanner

  const Results({super.key, required this.details});
  @override
  State<Results> createState() => _ResultsState();
}
class _ResultsState extends State<Results> {
  double? points;

  @override
  void initState() {
    super.initState();
    _calculatePoints();
  }

  Future<void> _calculatePoints() async {
    final currentPoints = await Loader.loadPoints();
    final  newPoints = currentPoints + widget.details.calories + widget.details.fats;
    Loader.savePoints(newPoints);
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
        child: points == null
            ? Text("Wait")
            : Text('Points: $points'),
      ),
    );
  }
}

  