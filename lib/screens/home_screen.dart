import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/restaurant_bloc.dart';
import '../bloc/restaurant_event.dart';
import '../bloc/restaurant_state.dart';
import '../bloc/city_cubit.dart';
import '../data/models/restaurant_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Restaurant>? _cachedRestaurants;
  String? _lastCity;
  String _sortOption = 'none'; // 'none', 'low_to_high', 'high_to_low'

  @override
  void initState() {
    super.initState();
    context.read<RestaurantBloc>().add(FetchRestaurants());
  }

  List<Restaurant> _sortRestaurants(List<Restaurant> restaurants) {
    final sorted = List<Restaurant>.from(restaurants);
    if (_sortOption == 'low_to_high') {
      sorted.sort((a, b) => a.rating.compareTo(b.rating));
    } else if (_sortOption == 'high_to_low') {
      sorted.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return sorted;
  }

  Widget _buildRestaurantItem(Restaurant restaurant) {
    return ListTile(
      onTap: () {
        context.goNamed(
          'business_details',
          pathParameters: {'restaurantId': restaurant.id},
          queryParameters: {'name': restaurant.name},
        );
      },
      leading: restaurant.imageUrl.isNotEmpty
          ? Image.network(
              restaurant.imageUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
            )
          : Icon(Icons.restaurant),
      title: Text(restaurant.name),
      subtitle: Text(restaurant.address),
      trailing: Text('${restaurant.rating}'),
    );
  }

  Widget _buildRestaurantList(List<Restaurant> restaurants) {
    final sortedRestaurants = _sortRestaurants(restaurants);
    return ListView.builder(
      itemCount: sortedRestaurants.length,
      itemBuilder: (context, index) =>
          _buildRestaurantItem(sortedRestaurants[index]),
    );
  }

  Widget _buildRestaurantListWithButton(RestaurantLoaded state) {
    final sortedRestaurants = _sortRestaurants(state.restaurants);
    return ListView.builder(
      itemCount: sortedRestaurants.length + 1,
      itemBuilder: (context, index) {
        if (index == state.restaurants.length) {
          if (state.restaurants.length >= 25) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Hit the page limit of displaying 25 restaurants'),
              ),
            );
          } else if (state.isLoadingMore) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            );
          } else if (state.hasMore) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    context.read<RestaurantBloc>().add(
                      FetchRestaurants(offset: state.currentOffset),
                    );
                  },
                  child: Text('View More'),
                ),
              ),
            );
          } else {
            return SizedBox.shrink();
          }
        }
        return _buildRestaurantItem(sortedRestaurants[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cityName = context.watch<CityCubit>().state;
    return BlocListener<CityCubit, String>(
      listener: (context, city) {
        // Refetch restaurants when city changes
        if (_lastCity != null && _lastCity != city && city.isNotEmpty) {
          context.read<RestaurantBloc>().add(FetchRestaurants());
        }
        _lastCity = city;
      },
      child: BlocBuilder<RestaurantBloc, RestaurantState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              centerTitle: false,
              title: Text(cityName.isEmpty ? 'City Name' : cityName),
              actions: [
                PopupMenuButton<String>(
                  icon: const Icon(Icons.sort),
                  tooltip: 'Sort by rating',
                  onSelected: (value) {
                    setState(() {
                      _sortOption = value;
                    });
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'none',
                      child: Text('No sorting'),
                    ),
                    const PopupMenuItem(
                      value: 'high_to_low',
                      child: Text('Rating: High to Low'),
                    ),
                    const PopupMenuItem(
                      value: 'low_to_high',
                      child: Text('Rating: Low to High'),
                    ),
                  ],
                ),
              ],
            ),
            body: RefreshIndicator(
              onRefresh: () async {
                context.read<RestaurantBloc>().add(FetchRestaurants());
              },
              child: _buildBody(state),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(RestaurantState state) {
    if (state is RestaurantInitial) {
      return Center(child: Text('Loading...'));
    } else if (state is RestaurantLoading) {
      return Center(child: CircularProgressIndicator());
    } else if (state is RestaurantLoaded) {
      _cachedRestaurants = state.restaurants;
      return _buildRestaurantListWithButton(state);
    } else if (state is RestaurantError) {
      return Center(child: Text(state.message));
    }
    return _cachedRestaurants != null
        ? _buildRestaurantList(_cachedRestaurants!)
        : Center(child: Text('Loading...'));
  }
}
