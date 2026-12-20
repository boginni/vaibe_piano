import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

import '../../domain/failures/online_failure.dart';

class FirebaseAccountDatasource {
  const FirebaseAccountDatasource(this.client, {required this.apiKey});

  final http.Client client;
  final String apiKey;

  /// QUIRK: Identity Toolkit checks the token for us, revoked ones too.
  Future<Map<String, dynamic>> lookUp(String idToken) async {
    final lookUpUrl = Uri.https(
      'identitytoolkit.googleapis.com',
      '/v1/accounts:lookup',
      {'key': apiKey},
    );
    final response = await client.post(
      lookUpUrl,
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );

    if (response.statusCode == 400) {
      throw const OnlineFailure(OnlineErrorReasonEnum.signedOut);
    }

    if (response.statusCode != 200) {
      throw OnlineFailure(
        OnlineErrorReasonEnum.unexpected,
        'Identity Toolkit answered ${response.statusCode}: ${response.body}',
      );
    }

    final lookUpJson = jsonDecode(response.body) as Map<String, dynamic>;
    final users = lookUpJson['users'] as List? ?? const [];

    if (users.isEmpty) {
      throw const OnlineFailure(OnlineErrorReasonEnum.signedOut);
    }

    return users.first as Map<String, dynamic>;
  }
}
