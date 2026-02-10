import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'camera_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  List<CameraDescription> cameras = [];

  try {
    cameras = await availableCameras();
    print("Kamera sayısı: ${cameras.length}");
  } catch (e) {
    print("Kamera başlatma hatası: $e");
  }

  runApp(MyApp(cameras: cameras));
}

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;

  const MyApp({super.key, required this.cameras});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NamePhoto',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: cameras.isEmpty
          ? const Scaffold(
              body: Center(
                child: Text("Kamera bulunamadı veya izin verilmedi"),
              ),
            )
          : CameraScreen(cameras: cameras),
    );
  }
}
