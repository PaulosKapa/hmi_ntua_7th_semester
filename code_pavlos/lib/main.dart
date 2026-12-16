import 'package:flutter/material.dart';
import 'services/QrScannerPage.dart';
import 'services/NFCScanPage.dart';
import 'screens/gym.dart';
void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
          children: [
            
            Builder(builder:(context) => TextButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(builder: (context) => const QrScannerPage(),
            ),
          );

          },
          child: Text("Scan"),
          ),
          ),
          ElevatedButton(
  onPressed: () async {
    bool success = await Nfcscanpage().startNFC();
    if (!context.mounted) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Gym(error: success)),
    );
  },
  child: const Text('Scan NFC'),
)

          ]
        ),
        )
      ),
    );
  }
}
