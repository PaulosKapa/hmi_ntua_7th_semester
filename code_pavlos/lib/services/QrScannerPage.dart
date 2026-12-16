import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'parser.dart';
import '../screens/results.dart';


class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

//the class that handles the qr code scanner
class _QrScannerPageState extends State<QrScannerPage> {
  //this variable is to check whether or not we already use the scanner
  bool isProcessing = false;
  MobileScannerController controller = MobileScannerController();
  //method to stop the camera
  @override
  void dispose() {
    controller.dispose(); 
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MobileScanner(
        controller: controller,
        onDetect: (result) async {
          if (isProcessing) return;
          //get the value from the scanner and cast it as a string
          final String? rawValue = result.barcodes.first.rawValue;
          if (rawValue != null) {
            //use the parse function to get the mac address
            Parser? data = Parser.parseDetails(rawValue);
        
            //when we get the mac address the qr code scanner stops
            if (data != null) {
              setState(() => isProcessing = true);
              await controller.stop();
                if (!mounted) return;
              await Navigator.push(context, MaterialPageRoute(builder: (context) =>  Results(details: data),
              ),
              );
                // 3. Όταν επιστρέψει ο χρήστης πίσω, ξανανοίγει η κάμερα
              if (mounted) {
                setState(() => isProcessing = false);
                await controller.start();
            }
          }
        }
        },
      ),
    );
  }
}