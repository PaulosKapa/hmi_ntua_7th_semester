import 'package:flutter/material.dart';
import 'services/QrScannerPage.dart';
import 'services/gym_check_in.dart';
import 'screens/gym.dart';
import 'screens/nfc_waiting_screen.dart';
import 'models/user_progress.dart';
import 'theme/app_theme.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UserProgress.instance.load();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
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
          Builder(builder: (context) => ElevatedButton(
  onPressed: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => NfcWaitingScreen(
        onResult: (result) => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Gym(error: result != CheckInResult.success)),
        ),
      ),
    ),
  ),
  child: const Text('Scan NFC'),
),
)

          ]
        ),
        )
      ),
    );
  }
}
