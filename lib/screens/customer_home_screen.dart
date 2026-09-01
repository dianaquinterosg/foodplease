import 'package:flutter/material.dart';

import '../models/restaurant.dart';
import '../services/api_service.dart';
import '../services/session_controller.dart';
import '../widgets/async_state_views.dart';
import '../widgets/restaurant_card.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'restaurant_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key, required this.session});

  final SessionController session;

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  static const categories = [
    (Icons.lunch_dining_rounded, 'Hamburguesas'),
    (Icons.local_pizza_rounded, 'Pizza'),
    (Icons.set_meal_rounded, 'Sushi'),
    (Icons.more_horiz_rounded, 'Otros'),
  ];

  int _selectedIndex = 0;
  final _ordersKey = GlobalKey<OrdersScreenState>();
  bool _isLoading = true;
  String? _errorMessage;
  List<Restaurant> _restaurants = const [];

  @override
  void initState() {
    super.initState();
    _loadRestaurants();
  }

  Future<void> _loadRestaurants() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final restaurants = await widget.session.apiService.getRestaurants(
        token: widget.session.token,
      );
      if (mounted) setState(() => _restaurants = restaurants);
    } on ApiException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } on Object {
      if (mounted) {
        setState(
          () => _errorMessage = 'No fue posible conectar con FoodPlease.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _logout() {
    widget.session.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(session: widget.session),
      ),
      (_) => false,
    );
  }

  void _openRestaurant(Restaurant restaurant) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            RestaurantScreen(restaurant: restaurant, session: widget.session),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildHome(),
            OrdersScreen(
              key: _ordersKey,
              session: widget.session,
              embedded: true,
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
          if (index == 1) _ordersKey.currentState?.loadOrders();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Pedidos',
          ),
        ],
      ),
    );
  }

  Widget _buildHome() {
    final colorScheme = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hola, ${widget.session.currentUser?.name.isNotEmpty == true ? widget.session.currentUser!.name : 'Cliente'} 👋',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '¿Qué quieres comer hoy?',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    key: const Key('customer-logout-button'),
                    onPressed: _logout,
                    tooltip: 'Cerrar sesión',
                    icon: const Icon(Icons.logout_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFF1E7E1)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: colorScheme.primary),
                    const SizedBox(width: 11),
                    Text(
                      'Buscar restaurantes',
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return Container(
                      width: 92,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: index == 0
                            ? colorScheme.primaryContainer
                            : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFF1E7E1)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            category.$1,
                            color: index == 0
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 7),
                          Text(
                            category.$2,
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Restaurantes populares',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              if (_isLoading)
                const SizedBox(
                  height: 260,
                  child: LoadingView(message: 'Buscando restaurantes...'),
                )
              else if (_errorMessage != null)
                SizedBox(
                  height: 280,
                  child: ApiErrorView(
                    message: _errorMessage!,
                    onRetry: _loadRestaurants,
                  ),
                )
              else if (_restaurants.isEmpty)
                const SizedBox(
                  height: 250,
                  child: EmptyStateView(
                    icon: Icons.storefront_outlined,
                    title: 'No hay restaurantes disponibles',
                    message: 'Vuelve a intentarlo más tarde.',
                  ),
                )
              else
                for (final restaurant in _restaurants) ...[
                  RestaurantCard(
                    restaurant: restaurant,
                    onTap: () => _openRestaurant(restaurant),
                  ),
                  const SizedBox(height: 16),
                ],
            ],
          ),
        ),
      ],
    );
  }
}
