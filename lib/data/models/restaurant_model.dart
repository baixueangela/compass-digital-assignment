class Restaurant {
  final String id;
  final String name;
  final String imageUrl;
  final double rating;
  final String address;
  final String phone;
  final List<String> categories;
  final List<String> hours;
  final List<String> transactions;
  final String price;

  Restaurant({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.address,
    this.phone = '',
    this.categories = const [],
    this.hours = const [],
    this.transactions = const [],
    this.price = '',
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    final location = json['location'];
    String displayAddress = 'Address not available';
    if (location is Map<String, dynamic>) {
      if (location['display_address'] is List) {
        displayAddress = (location['display_address'] as List<dynamic>).join(
          ', ',
        );
      } else if (location['formatted_address'] is String) {
        displayAddress = location['formatted_address'] as String;
      }
    }

    String resolvedImage = '';
    if (json['image_url'] is String) {
      resolvedImage = json['image_url'] as String;
    } else if (json['photos'] is List && (json['photos'] as List).isNotEmpty) {
      final firstPhoto = (json['photos'] as List).first;
      if (firstPhoto is String) {
        resolvedImage = firstPhoto;
      }
    }

    // Extract categories
    List<String> categories = [];
    if (json['categories'] is List) {
      categories = (json['categories'] as List)
          .map((c) => c is Map ? (c['title'] ?? '').toString() : '')
          .where((s) => s.isNotEmpty)
          .toList();
    }

    // Extract hours
    List<String> hours = [];
    if (json['hours'] is List && (json['hours'] as List).isNotEmpty) {
      final hoursData = (json['hours'] as List).first;
      if (hoursData is Map && hoursData['open'] is List) {
        hours = (hoursData['open'] as List)
            .map((h) {
              if (h is Map) {
                final day = h['day'];
                final start = h['start'] ?? '';
                final end = h['end'] ?? '';
                final dayNames = [
                  'Mon',
                  'Tue',
                  'Wed',
                  'Thu',
                  'Fri',
                  'Sat',
                  'Sun',
                ];
                final dayName = day is int && day >= 0 && day < 7
                    ? dayNames[day]
                    : '';
                // Format time with colons (e.g., 0800 -> 08:00)
                String formatTime(String time) {
                  if (time.length == 4) {
                    return '${time.substring(0, 2)}:${time.substring(2)}';
                  }
                  return time;
                }

                final formattedStart = formatTime(start);
                final formattedEnd = formatTime(end);
                return '$dayName: $formattedStart-$formattedEnd';
              }
              return '';
            })
            .where((s) => s.isNotEmpty)
            .toList();
      }
    }

    // Extract transactions
    List<String> transactions = [];
    if (json['transactions'] is List) {
      transactions = (json['transactions'] as List)
          .map((t) => t.toString())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    return Restaurant(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown',
      imageUrl: resolvedImage,
      rating: json['rating'] is num ? (json['rating'] as num).toDouble() : 0.0,
      address: displayAddress,
      phone: json['phone'] ?? json['display_phone'] ?? '',
      categories: categories,
      hours: hours,
      transactions: transactions,
      price: json['price'] ?? '',
    );
  }
}
