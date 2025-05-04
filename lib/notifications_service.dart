import 'dart:convert';
import 'package:http/http.dart' as http;
//     _initFCM();
Future<void> sendNotification(String title, String body, List<String> tokens) async {
  const String serverKey = 'BIY6xCARVtEwkUi0wTF5Z9axi9eUdYqw_2Ur7vFTvXw9ahjXNJroJ9all5uHcKfs68zWi_RlHr4kn_FF_3u8kmI	'; // Remplacez par votre clé serveur FCM
  const String fcmUrl = 'https://fcm.googleapis.com/fcm/send';

  for (String token in tokens) {
    final response = await http.post(
      Uri.parse(fcmUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'key=$serverKey',
      },
      body: jsonEncode({
        'to': token,
        'notification': {
          'title': title,
          'body': body,
        },
      }),
    );

    if (response.statusCode != 200) {
      print('Erreur lors de l\'envoi de la notification : ${response.body}');
    }
  }
}