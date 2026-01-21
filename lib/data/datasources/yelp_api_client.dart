import 'dart:convert';
import 'package:http/http.dart' as http;

class YelpApiClient {
  static const String _apiKey = 'Need to set your Yelp API key here';

  Future<Map<String, dynamic>> searchBusinesses(
    Map<String, dynamic> variables,
  ) async {
    final queryParameters = <String, String>{};
    variables.forEach((key, value) {
      if (value != null) {
        queryParameters[key] = value.toString();
      }
    });

    final uri = Uri.https(
      'api.yelp.com',
      '/v3/businesses/search',
      queryParameters,
    );
    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception(
        'REST request failed: HTTP ${response.statusCode}: ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Malformed REST response for search');
    }

    final businesses = decoded['businesses'] as List<dynamic>? ?? [];
    return {
      'search': {
        'total': decoded['total'] ?? (businesses.length),
        'business': businesses,
      },
    };
  }

  Future<Map<String, dynamic>> getBusinessDetails(String businessId) async {
    if (businessId.isEmpty) {
      throw Exception('Missing business id for details request');
    }

    final uri = Uri.https('api.yelp.com', '/v3/businesses/$businessId');
    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 404) {
      throw Exception('Business not found');
    }

    if (response.statusCode != 200) {
      throw Exception(
        'REST request failed: HTTP ${response.statusCode}: ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Malformed REST response for business details');
    }

    return decoded;
  }
}
