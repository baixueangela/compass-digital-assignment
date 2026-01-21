import '../datasources/yelp_api_client.dart';
import '../models/restaurant_model.dart';

class RestaurantSearchResult {
  final List<Restaurant> restaurants;
  final int total;

  RestaurantSearchResult({required this.restaurants, required this.total});
}

class YelpRepository {
  final YelpApiClient apiClient;

  YelpRepository(this.apiClient);

  Future<RestaurantSearchResult> searchRestaurants({
    required int limit,
    required int offset,
    double? latitude,
    double? longitude,
    String? location,
  }) async {
    final variables = <String, dynamic>{
      'term': 'restaurants',
      'limit': limit,
      'offset': offset,
      'latitude': latitude,
      'longitude': longitude,
    };

    if (latitude == null || longitude == null) {
      variables['location'] = location;
    }

    final data = await apiClient.searchBusinesses(variables);
    final search = data['search'] as Map<String, dynamic>?;
    if (search == null) {
      throw Exception('Missing search data');
    }

    final businesses = (search['business'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final restaurants = businesses.map((b) => Restaurant.fromJson(b)).toList();

    final total = search['total'] is int ? search['total'] as int : 0;

    return RestaurantSearchResult(restaurants: restaurants, total: total);
  }

  Future<Restaurant> getBusinessDetails(String businessId) async {
    final data = await apiClient.getBusinessDetails(businessId);
    return Restaurant.fromJson(data);
  }
}
