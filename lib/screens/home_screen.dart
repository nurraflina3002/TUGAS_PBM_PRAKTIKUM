import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import 'submit_screen.dart';
import 'add_product_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  bool _isLoading = false;
  String _selectedKategori = 'Semua';
  late TabController _tabController;

  final List<String> _kategoriList = [
    'Semua', 'Warteg', 'Restoran', 'Café', 'Street Food', 'Bakso & Mie',
    'Seafood', 'Ayam', 'Lainnya'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _kategoriList.length, vsync: this);
    _loadProducts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    final products = await ApiService.getProducts();
    setState(() {
      _allProducts = products;
      _filterByKategori(_selectedKategori);
      _isLoading = false;
    });
  }

  void _filterByKategori(String kategori) {
    setState(() {
      _selectedKategori = kategori;
      if (kategori == 'Semua') {
        _filteredProducts = List.from(_allProducts);
      } else {
        _filteredProducts =
            _allProducts.where((p) => p.kategori == kategori).toList();
      }
      // Sort by rating descending
      _filteredProducts.sort((a, b) => b.rating.compareTo(a.rating));
    });
  }

  double get _avgRating {
    if (_allProducts.isEmpty) return 0;
    final sum = _allProducts.fold(0.0, (a, b) => a + b.rating);
    return sum / _allProducts.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0500),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF1A0800),
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2D1000), Color(0xFF1A0800)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Halo, ${widget.userName.split(' ').first} 👋',
                                  style: const TextStyle(
                                    color: Color(0xFF9E7E6B),
                                    fontSize: 13,
                                  ),
                                ),
                                const Text(
                                  'FoodRate 🍽️',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SubmitScreen(),
                                ),
                              ).then((_) => _loadProducts()),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFE8531A),
                                      Color(0xFFFF8C42)
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFE8531A)
                                          .withOpacity(0.4),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.upload_rounded,
                                        size: 16, color: Colors.white),
                                    SizedBox(width: 4),
                                    Text(
                                      'Submit',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Stats Row
                        Row(
                          children: [
                            _buildStatChip(
                                '${_allProducts.length}', 'Tempat', Icons.place),
                            const SizedBox(width: 10),
                            _buildStatChip(
                              _avgRating > 0
                                  ? _avgRating.toStringAsFixed(1)
                                  : '-',
                              'Avg Rating',
                              Icons.star_rounded,
                              highlight: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(44),
              child: Container(
                color: const Color(0xFF1A0800),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: const Color(0xFFE8531A),
                  unselectedLabelColor: const Color(0xFF7A5A4A),
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                  unselectedLabelStyle: const TextStyle(fontSize: 13),
                  indicatorColor: const Color(0xFFE8531A),
                  indicatorWeight: 2.5,
                  dividerColor: Colors.transparent,
                  tabs: _kategoriList.map((k) => Tab(text: k)).toList(),
                  onTap: (i) => _filterByKategori(_kategoriList[i]),
                ),
              ),
            ),
          ),
        ],
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFFE8531A)),
              )
            : RefreshIndicator(
                onRefresh: _loadProducts,
                color: const Color(0xFFE8531A),
                backgroundColor: const Color(0xFF2A1200),
                child: _filteredProducts.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredProducts.length,
                        itemBuilder: (_, i) =>
                            _buildProductCard(_filteredProducts[i], i),
                      ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddProductScreen()),
        ).then((_) => _loadProducts()),
        backgroundColor: const Color(0xFFE8531A),
        icon: const Icon(Icons.add_location_alt_rounded, color: Colors.white),
        label: const Text(
          'Tambah Tempat',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 4,
      ),
    );
  }

  Widget _buildStatChip(String value, String label, IconData icon,
      {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: highlight
            ? const Color(0xFFE8531A).withOpacity(0.15)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight
              ? const Color(0xFFE8531A).withOpacity(0.4)
              : Colors.white.withOpacity(0.08),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 16,
              color: highlight
                  ? const Color(0xFFFFB236)
                  : const Color(0xFFE8531A)),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: highlight ? const Color(0xFFFFB236) : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(label,
                  style: const TextStyle(
                      color: Color(0xFF9E7E6B), fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductModel product, int index) {
    final colors = [
      const Color(0xFFE8531A),
      const Color(0xFFFF8C42),
      const Color(0xFFFFB236),
      const Color(0xFFE84343),
    ];
    final cardColor = colors[index % colors.length];

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailScreen(product: product),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E0A00),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: cardColor.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Color accent sisi kiri
            Container(
              width: 6,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [cardColor, cardColor.withOpacity(0.3)],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                ),
              ),
            ),
            // Icon
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: cardColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _getKategoriIcon(product.kategori),
                color: cardColor,
                size: 26,
              ),
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: cardColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            product.kategori,
                            style: TextStyle(
                              color: cardColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '~${product.hargaFormat}/org',
                          style: const TextStyle(
                            color: Color(0xFF9E7E6B),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      product.ulasan,
                      style: const TextStyle(
                        color: Color(0xFF7A5A4A),
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            // Rating
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [cardColor, cardColor.withOpacity(0.7)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 14, color: Colors.white),
                        const SizedBox(width: 3),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF4A2A1A), size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFE8531A).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.restaurant_outlined,
                size: 40, color: Color(0xFFE8531A)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada tempat makan',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambah tempat makan favoritmu\ndan berikan rating!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF7A5A4A), fontSize: 13),
          ),
        ],
      ),
    );
  }

  IconData _getKategoriIcon(String kategori) {
    switch (kategori) {
      case 'Warteg':
        return Icons.rice_bowl_rounded;
      case 'Restoran':
        return Icons.restaurant_rounded;
      case 'Café':
        return Icons.local_cafe_rounded;
      case 'Street Food':
        return Icons.outdoor_grill_rounded;
      case 'Bakso & Mie':
        return Icons.ramen_dining_rounded;
      case 'Seafood':
        return Icons.set_meal_rounded;
      case 'Ayam':
        return Icons.egg_alt_rounded;
      default:
        return Icons.fastfood_rounded;
    }
  }
}