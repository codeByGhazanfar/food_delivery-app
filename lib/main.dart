import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const LoChefApp());
}

// Launch Google Maps search for a given query/address
Future<void> _launchMaps(String query) async {
  final Uri uri = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}',
  );
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  }
}

class AddressEditScreen extends StatefulWidget {
  final String initialAddress;
  const AddressEditScreen({super.key, required this.initialAddress});

  @override
  State<AddressEditScreen> createState() => _AddressEditScreenState();
}

class _AddressEditScreenState extends State<AddressEditScreen> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialAddress);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Address'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF3E2723)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, _controller.text);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD84315),
                  ),
                  child: const Text('Save'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => _launchMaps(_controller.text),
                  child: const Text('Open in Google Maps'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(color: Color(0xFF3E2723)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'LOCHEF Restaurant',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3E2723),
              ),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<String>(
              valueListenable: globalDeliveryAddress,
              builder: (context, address, _) {
                return Text(
                  address,
                  style: const TextStyle(color: Colors.grey),
                );
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => _launchMaps(globalDeliveryAddress.value),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD84315),
                  ),
                  child: const Text('View on Map'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddressEditScreen(
                          initialAddress: globalDeliveryAddress.value,
                        ),
                      ),
                    );
                    if (result != null && result is String) {
                      globalDeliveryAddress.value = result;
                    }
                  },
                  child: const Text('Edit Address'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LoChefApp extends StatelessWidget {
  const LoChefApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LO CHEF',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF9F2), // Light skin base
        primaryColor: const Color(0xFF3E2723), // Dark Brown
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3E2723),
          primary: const Color(0xFF3E2723),
          secondary: const Color(0xFFF5E6D3), // Skin tone surface
          tertiary: const Color(0xFFD84315), // Premium Action Amber
        ),
      ),
      home: const MainNavigationShell(),
    );
  }
}

// Global Cart State Manager
ValueNotifier<List<Map<String, dynamic>>> globalCart = ValueNotifier([
  {
    'name': 'Chicken Burger',
    'price': 16.80,
    'qty': 1,
    'image': 'assets/images/chicken_burger.png',
    'size': 'small',
  },
  {
    'name': 'Humber Che...',
    'price': 14.20,
    'qty': 1,
    'image': 'assets/images/humber_che.png',
    'size': 'small',
  },
  {
    'name': 'Italian Pizza',
    'price': 18.60,
    'qty': 1,
    'image': 'assets/images/italian_pizza.png',
    'size': 'small',
  },
]);

// Global delivery address state
ValueNotifier<String> globalDeliveryAddress = ValueNotifier<String>(
  'LoChef Restaurant',
);

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CheckoutScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: const Color(0xFFD84315),
        unselectedItemColor: const Color(0xFF8D6E63),
        backgroundColor: const Color(0xFFF5E6D3),
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'My Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  String selectedCategory = 'Burgers';
  String searchQuery = '';
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<int> notificationCount = ValueNotifier<int>(1);

  final List<Map<String, dynamic>> categories = [
    {'name': 'Burgers', 'icon': Icons.lunch_dining},
    {'name': 'Pizza', 'icon': Icons.local_pizza},
    {'name': 'Biryani', 'icon': Icons.rice_bowl},
  ];

  final List<Map<String, dynamic>> allProducts = [
    {
      'name': 'Chicken Burger',
      'image': 'assets/images/chicken_burger.png',
      'price': 16.80,
      'rating': '4.5',
      'category': 'Burgers',
      'isHotDeal': true,
    },
    {
      'name': 'Humber Burger',
      'image': 'assets/images/humber_che.png',
      'price': 14.20,
      'rating': '4.2',
      'category': 'Burgers',
      'isHotDeal': false,
    },
    {
      'name': 'Italian Pizza',
      'image': 'assets/images/italian_pizza.png',
      'price': 18.60,
      'rating': '4.8',
      'category': 'Pizza',
      'isHotDeal': true,
    },
    {
      'name': 'Spicy Biryani',
      'image': 'assets/images/biryani.png',
      'price': 12.50,
      'rating': '4.9',
      'category': 'Biryani',
      'isHotDeal': false,
    },
    {
      'name': 'Mango Shake',
      'image': 'assets/images/mango shake.png',
      'price': 5.50,
      'rating': '4.6',
      'category': 'Drinks',
      'isHotDeal': false,
    },
    {
      'name': 'Cold Coffee',
      'image': 'assets/images/cold coffee.png',
      'price': 4.80,
      'rating': '4.4',
      'category': 'Drinks',
      'isHotDeal': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
          ),
        );

    _animationController.forward();
  }

  void _onCategorySelected(String category) {
    if (selectedCategory != category) {
      setState(() {
        selectedCategory = category;
        searchQuery = '';
        _searchController.clear();
      });
      _animationController.reset();
      _animationController.forward();
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      searchQuery = value;
      if (value.toLowerCase().contains('drink')) {
        selectedCategory = 'Drinks';
      } else if (value.toLowerCase().contains('all')) {
        selectedCategory = 'All Items';
      }
      _animationController.reset();
      _animationController.forward();
    });
  }

  List<Map<String, dynamic>> _filteredProducts() {
    final query = searchQuery.toLowerCase().trim();
    final baseItems = allProducts.where((item) {
      if (selectedCategory == 'All Items') return true;
      if (selectedCategory == 'Drinks') return item['category'] == 'Drinks';
      if (selectedCategory == 'Hot Deals') return item['isHotDeal'] == true;
      return item['category'] == selectedCategory;
    }).toList();

    if (query.isEmpty) {
      return baseItems;
    }

    if (query.contains('drink')) {
      return allProducts.where((item) => item['category'] == 'Drinks').toList();
    }

    if (query.contains('all')) {
      return allProducts;
    }

    return allProducts.where((item) {
      final text = '${item['name']} ${item['category']}'.toLowerCase();
      return text.contains(query);
    }).toList();
  }

  void _onQuickSectionSelected(String section) {
    setState(() {
      selectedCategory = section;
      searchQuery = '';
      _searchController.clear();
    });
    _animationController.reset();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    notificationCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Deliver to',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            ValueListenableBuilder<String>(
              valueListenable: globalDeliveryAddress,
              builder: (context, address, _) {
                return Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Color(0xFFD84315),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      address,
                      style: const TextStyle(
                        color: Color(0xFF3E2723),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: Color(0xFF3E2723),
                      size: 16,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        actions: [
          ValueListenableBuilder<List<Map<String, dynamic>>>(
            valueListenable: globalCart,
            builder: (context, cartItems, _) {
              return IconButton(
                icon: Badge(
                  label: Text(
                    '${cartItems.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                  isLabelVisible: cartItems.isNotEmpty,
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Color(0xFF3E2723),
                  ),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                ),
              );
            },
          ),
          ValueListenableBuilder<int>(
            valueListenable: notificationCount,
            builder: (context, count, _) {
              return IconButton(
                icon: Badge(
                  label: Text(
                    '$count',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                  isLabelVisible: count > 0,
                  child: const Icon(
                    Icons.notifications_none,
                    color: Color(0xFF3E2723),
                  ),
                ),
                onPressed: () {
                  if (count > 0) {
                    notificationCount.value = 0;
                  }
                },
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            _buildPromoCard(),
            const SizedBox(height: 20),
            _buildSearchBar(),
            const SizedBox(height: 16),
            _buildQuickActionRow(),
            const SizedBox(height: 20),
            _buildCategoryRow(),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  searchQuery.isEmpty
                      ? 'Recent Deals 🔥'
                      : selectedCategory == 'All Items'
                      ? 'All Items'
                      : selectedCategory == 'Drinks'
                      ? 'Drinks'
                      : selectedCategory == 'Hot Deals'
                      ? 'Hot Deals'
                      : 'Search Results',
                  style: const TextStyle(
                    color: Color(0xFF3E2723),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      selectedCategory = 'All Items';
                      searchQuery = '';
                      _searchController.clear();
                    });
                  },
                  child: const Text(
                    'View All',
                    style: TextStyle(color: Color(0xFFD84315)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedBuilder(
              animation: _slideAnimation,
              builder: (context, child) {
                return SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _animationController,
                    child: child,
                  ),
                );
              },
              child: _buildDynamicProductGrid(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF3E2723),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 24,
            top: 80,
            child: Text(
              'LO CHEF',
              style: TextStyle(
                color: Colors.white.withOpacity(0.12),
                fontSize: 64,
                fontWeight: FontWeight.bold,
                letterSpacing: 6,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Up to 40% OFF\non First Order',
                  style: TextStyle(
                    color: Color(0xFFFFF3E0),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'LO CHEF',
                    style: TextStyle(
                      color: Color(0xFFFFF3E0),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Use code: FIRST40',
                  style: TextStyle(color: Colors.grey[300], fontSize: 12),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD84315),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    'Order Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: -20,
            bottom: -10,
            top: -10,
            child: Image.asset(
              'assets/images/banner_burger.png',
              width: 180,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 150,
                color: const Color(0xFFF5E6D3).withOpacity(0.2),
                child: const Icon(
                  Icons.fastfood,
                  color: Colors.white,
                  size: 50,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5E6D3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                icon: Icon(Icons.search, color: Colors.grey[600]),
                hintText: 'Search food, drink, etc...',
                hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF3E2723),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.tune, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildQuickActionRow() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _onQuickSectionSelected('Drinks'),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selectedCategory == 'Drinks'
                    ? const Color(0xFFD84315)
                    : const Color(0xFFF5E6D3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: const [
                  Icon(Icons.local_drink, color: Color(0xFF3E2723)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Drinks',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3E2723),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => _onQuickSectionSelected('Hot Deals'),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selectedCategory == 'Hot Deals'
                    ? const Color(0xFFD84315)
                    : const Color(0xFFF5E6D3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: const [
                  Icon(Icons.local_fire_department, color: Color(0xFF3E2723)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Hot Deals',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3E2723),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryRow() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = selectedCategory == cat['name'];
          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: () => _onCategorySelected(cat['name']),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFD84315)
                      : const Color(0xFFF5E6D3),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Icon(
                      cat['icon'],
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF3E2723),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      cat['name'],
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF3E2723),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDynamicProductGrid() {
    final products = _filteredProducts();

    if (products.isEmpty) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'No items found for "$searchQuery"',
            style: const TextStyle(color: Color(0xFF3E2723), fontSize: 14),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.78,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildItemCard(
          product['name'],
          product['image'],
          product['price'],
          product['rating'],
        );
      },
    );
  }

  Widget _buildItemCard(
    String name,
    String imagePath,
    double price,
    String rating,
  ) {
    return GestureDetector(
      onTap: () =>
          _showProductDetailsSheet(context, name, imagePath, price, rating),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF5E6D3),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: Container(
                  width: double.infinity,
                  color: Colors.white10,
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.fastfood,
                      size: 50,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Color(0xFF3E2723),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$$price',
                        style: const TextStyle(
                          color: Color(0xFFD84315),
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 2),
                          Text(
                            rating,
                            style: const TextStyle(
                              color: Color(0xFF3E2723),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '10-20 min delivery',
                    style: TextStyle(color: Colors.grey[600], fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showProductDetailsSheet(
  BuildContext context,
  String name,
  String imagePath,
  double price,
  String rating,
) {
  int sheetQty = 1;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.88,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF9F2),
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: double.infinity,
                      color: const Color(0xFFF5E6D3),
                      child: Image.asset(
                        imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.fastfood,
                              size: 100,
                              color: Color(0xFF3E2723),
                            ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3E2723),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      rating,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3E2723),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '\$$price',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.w800, // Fixed here from extrabold to w800
                    color: Color(0xFFD84315),
                  ),
                ),
                const SizedBox(height: 24),
                // Quantity selector and add-to-cart row
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5E6D3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              setSheetState(() {
                                if (sheetQty > 1) sheetQty -= 1;
                              });
                            },
                            icon: const Icon(Icons.remove),
                          ),
                          Text(
                            '$sheetQty',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setSheetState(() {
                                sheetQty += 1;
                              });
                            },
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: () {
                            // Merge into global cart: if exists, update qty
                            final currentCart = List<Map<String, dynamic>>.from(
                              globalCart.value,
                            );
                            final existingIndex = currentCart.indexWhere(
                              (e) => e['name'] == name && e['size'] == 'small',
                            );
                            if (existingIndex >= 0) {
                              currentCart[existingIndex]['qty'] =
                                  (currentCart[existingIndex]['qty'] as int) +
                                  sheetQty;
                            } else {
                              currentCart.add({
                                'name': name,
                                'price': price,
                                'qty': sheetQty,
                                'image': imagePath,
                                'size': 'small',
                              });
                            }
                            globalCart.value = currentCart;
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '$name (x${sheetQty}) added to cart',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3E2723),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'Add to Cart • \$${(price * sheetQty).toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

// Temporary placeholder for CheckoutScreen to prevent compilation errors
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  double _calculateTotal(List<Map<String, dynamic>> items) {
    return items.fold(0.0, (sum, item) {
      final price = (item['price'] as num).toDouble();
      final qty = (item['qty'] as int);
      return sum + price * qty;
    });
  }

  void _updateQty(int index, int delta) {
    final current = List<Map<String, dynamic>>.from(globalCart.value);
    final newQty = (current[index]['qty'] as int) + delta;
    if (newQty <= 0) {
      current.removeAt(index);
    } else {
      current[index]['qty'] = newQty;
    }
    globalCart.value = current;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF3E2723)),
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: globalCart,
        builder: (context, cartItems, _) {
          if (cartItems.isEmpty) {
            return Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(color: Colors.grey[700]),
              ),
            );
          }

          final total = _calculateTotal(cartItems);

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5E6D3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              item['image'],
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => Container(
                                width: 64,
                                height: 64,
                                color: Colors.white,
                                child: const Icon(Icons.fastfood),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '\$${(item['price'] as num).toDouble().toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: Color(0xFFD84315),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => _updateQty(index, -1),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text(
                                '${item['qty']}',
                                style: const TextStyle(fontSize: 16),
                              ),
                              IconButton(
                                onPressed: () => _updateQty(index, 1),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                color: const Color(0xFFF5E6D3),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD84315),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        // Placeholder checkout action
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Proceeding to checkout...'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD84315),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Checkout',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
