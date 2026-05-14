import 'package:flutter/material.dart';
import '../models/product_model.dart';

class DetailScreen extends StatelessWidget {
  final ProductModel product;
  const DetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0500),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFF1A0800),
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF3D1500), Color(0xFF1A0800)],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8531A).withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFFE8531A).withOpacity(0.5),
                              width: 2),
                        ),
                        child: Icon(
                          _getKategoriIcon(product.kategori),
                          color: const Color(0xFFE8531A),
                          size: 38,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        product.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8531A).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFE8531A).withOpacity(0.4)),
                        ),
                        child: Text(
                          product.kategori,
                          style: const TextStyle(
                              color: Color(0xFFE8531A),
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rating big display
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2D1000), Color(0xFF1A0800)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: const Color(0xFFFFB236).withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Color(0xFFFFB236),
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (i) {
                            return Icon(
                              i < product.rating.floor()
                                  ? Icons.star_rounded
                                  : (i < product.rating
                                      ? Icons.star_half_rounded
                                      : Icons.star_outline_rounded),
                              color: const Color(0xFFFFB236),
                              size: 28,
                            );
                          }),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _getRatingLabel(product.rating),
                          style: const TextStyle(
                            color: Color(0xFFFFB236),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Info Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.payments_outlined,
                          label: 'Harga/Orang',
                          value: '~${product.hargaFormat}',
                          color: const Color(0xFF4CAF50),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.calendar_today_outlined,
                          label: 'Ditambahkan',
                          value: _formatDate(product.createdAt),
                          color: const Color(0xFF2196F3),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Ulasan
                  const Text(
                    'Ulasan',
                    style: TextStyle(
                      color: Color(0xFFD4A07A),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A0800),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF4A2800)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.format_quote_rounded,
                            color: Color(0xFFE8531A), size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            product.ulasan.isNotEmpty
                                ? product.ulasan
                                : 'Tidak ada ulasan.',
                            style: const TextStyle(
                              color: Color(0xFFD4A07A),
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(label,
              style: const TextStyle(
                  color: Color(0xFF9E7E6B), fontSize: 11)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
        ],
      ),
    );
  }

  IconData _getKategoriIcon(String kategori) {
    switch (kategori) {
      case 'Warteg': return Icons.rice_bowl_rounded;
      case 'Restoran': return Icons.restaurant_rounded;
      case 'Café': return Icons.local_cafe_rounded;
      case 'Street Food': return Icons.outdoor_grill_rounded;
      case 'Bakso & Mie': return Icons.ramen_dining_rounded;
      case 'Seafood': return Icons.set_meal_rounded;
      case 'Ayam': return Icons.egg_alt_rounded;
      default: return Icons.fastfood_rounded;
    }
  }

  String _getRatingLabel(double r) {
    if (r >= 4.5) return '🤩 Luar Biasa!';
    if (r >= 4.0) return '😄 Sangat Enak!';
    if (r >= 3.5) return '😊 Enak!';
    if (r >= 3.0) return '🙂 Lumayan';
    if (r >= 2.0) return '😐 Biasa Aja';
    return '😞 Kurang Memuaskan';
  }

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return '-';
    try {
      final d = DateTime.parse(dateStr);
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return '-';
    }
  }
}