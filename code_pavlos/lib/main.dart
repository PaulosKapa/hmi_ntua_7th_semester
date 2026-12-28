import 'package:flutter/material.dart';
import 'services/QrScannerPage.dart';
import 'services/NFCScanPage.dart';
import 'screens/gym.dart';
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
  onPressed: () async {
    bool success = await Nfcscanpage().startNFC();
    if (!context.mounted) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Gym(error: success)),
    );
  },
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
