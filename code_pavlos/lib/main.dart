import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/QrScannerPage.dart';
import 'screens/check_in_flow.dart';
import 'models/user_progress.dart';
import 'theme/app_theme.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Οι οθόνες είναι σχεδιασμένες μόνο για όρθιο κινητό.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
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
  onPressed: () => CheckInFlow(user: UserProgress.instance).start(context),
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
