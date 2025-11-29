import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

class TuyaApi {
  final String accessId = "eyctaksqvc4yyykg75v";
  final String accessSecret = "f06584ca86bd40399c60f678c59b7fdc";

  String? _token;

  /// =========================================================
  /// 1) TOKEN ALMA
  /// =========================================================
  Future<String> getToken() async {
    // Tuya: timestamp saniye bazlı olmalıdır!
    final timestamp = (DateTime.now().millisecondsSinceEpoch ~/ 1000)
        .toString();

    // SIGN = HMAC_SHA256( clientId + timestamp , accessSecret )
    final String message = accessId + timestamp;

    final hmacSha256 = Hmac(sha256, utf8.encode(accessSecret));
    final digest = hmacSha256.convert(utf8.encode(message));
    final sign = digest.bytes
        .map((e) => e.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();

    print("➡ SIGN: $sign");
    print("➡ TIMESTAMP: $timestamp");

    final dio = Dio();

    final response = await dio.get(
      "https://openapi.tuyaeu.com/v1.0/token?grant_type=1",
      options: Options(
        headers: {
          "client_id": accessId,
          "t": timestamp,
          "sign": sign,
          "sign_method": "HMAC-SHA256",
        },
      ),
    );

    print("TOKEN RESPONSE ---> ${response.data}");

    if (response.data != null &&
        response.data["success"] == true &&
        response.data["result"] != null) {
      _token = response.data["result"]["access_token"];
      print("🎉 TOKEN ALINDI: $_token");
      return _token!;
    } else {
      throw Exception("❌ TOKEN ALINAMADI: ${response.data}");
    }
  }

  /// =========================================================
  /// 2) CİHAZ AÇ / KAPA (switch_1)
  /// =========================================================
  Future<void> controlDevice(bool status) async {
    if (_token == null) {
      await getToken();
    }

    final timestamp = (DateTime.now().millisecondsSinceEpoch ~/ 1000)
        .toString();

    // SIGN = HMAC(clientId + accessToken + timestamp)
    final String message = accessId + _token! + timestamp;

    final hmacSha256 = Hmac(sha256, utf8.encode(accessSecret));
    final digest = hmacSha256.convert(utf8.encode(message));
    final sign = digest.bytes
        .map((e) => e.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();

    print("➡ CONTROL SIGN: $sign");

    final dio = Dio();

    const deviceId = "bfe344c95a3c42d6c024dh"; // Smart Plug ID

    final body = {
      "commands": [
        {"code": "switch_1", "value": status},
      ],
    };

    final response = await dio.post(
      "https://openapi.tuyaeu.com/v1.0/devices/$deviceId/commands",
      data: body,
      options: Options(
        headers: {
          "client_id": accessId,
          "access_token": _token!,
          "t": timestamp,
          "sign": sign,
          "sign_method": "HMAC-SHA256",
        },
      ),
    );

    print("DEVICE RESPONSE ---> ${response.data}");
  }
}
