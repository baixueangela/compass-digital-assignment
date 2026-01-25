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
  RestaurantLoaded? _lastLoadedState;
  String? _lastCity;
  String _sortOption = 'none'; // 'none', 'low_to_high', 'high_to_low'
  String _categorySearch = '';
  bool _showSearchBar = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<RestaurantBloc>().add(FetchRestaurants());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  List<Restaurant> _filterByCategory(List<Restaurant> restaurants) {
    if (_categorySearch.isEmpty) {
      return restaurants;
    }
    return restaurants.where((restaurant) {
      return restaurant.categories.any(
        (category) =>
            category.toLowerCase().contains(_categorySearch.toLowerCase()),
      );
    }).toList();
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

  Widget _buildRestaurantListWithButton(RestaurantLoaded state) {
    final filteredRestaurants = _filterByCategory(state.restaurants);
    final sortedRestaurants = _sortRestaurants(filteredRestaurants);

    if (filteredRestaurants.isEmpty && _categorySearch.isNotEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'No restaurants found for category "$_categorySearch"',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      itemCount: sortedRestaurants.length + 1,
      itemBuilder: (context, index) {
        if (index == sortedRestaurants.length) {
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
                IconButton(
                  icon: Icon(_showSearchBar ? Icons.close : Icons.search),
                  tooltip: 'Search by category',
                  onPressed: () {
                    setState(() {
                      _showSearchBar = !_showSearchBar;
                      if (!_showSearchBar) {
                        _categorySearch = '';
                        _searchController.clear();
                      }
                    });
                  },
                ),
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
            body: Column(
              children: [
                if (_showSearchBar)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search by category (e.g., Italian, Sushi)',
                        prefixIcon: const Icon(Icons.category),
                        suffixIcon: _categorySearch.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  setState(() {
                                    _categorySearch = '';
                                    _searchController.clear();
                                  });
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _categorySearch = value;
                        });
                      },
                    ),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<RestaurantBloc>().add(FetchRestaurants());
                    },
                    child: _buildBody(state),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(RestaurantState state) {
    if (state is RestaurantInitial) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Loading...'),
            ),
          ),
        ],
      );
    } else if (state is RestaurantLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          ),
        ],
      );
    } else if (state is RestaurantLoaded) {
      _lastLoadedState = state;
      return _buildRestaurantListWithButton(state);
    } else if (state is RestaurantError) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: constraints.maxHeight,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(state.message, textAlign: TextAlign.center),
                  ),
                ),
              ),
            ],
          );
        },
      );
    }

    return _lastLoadedState != null
        ? _buildRestaurantListWithButton(_lastLoadedState!)
        : ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Loading...'),
                ),
              ),
            ],
          );
  }
}
