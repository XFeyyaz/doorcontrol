import 'package:flutter/material.dart';
import 'package:giriscikisapp/tuya_api.dart';

class DoorControlPage extends StatefulWidget {
  @override
  _DoorControlPageState createState() => _DoorControlPageState();
}

class _DoorControlPageState extends State<DoorControlPage> {
  final tuya = TuyaApi();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Smart Plug Kontrolü")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                await tuya.controlDevice(true); // AÇ
              },
              child: Text("Aç"),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                await tuya.controlDevice(false); // KAPAT
              },
              child: Text("Kapat"),
            ),
          ],
        ),
      ),
    );
  }
}
