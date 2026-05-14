import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameCtrl = TextEditingController();
  final _hargaCtrl = TextEditingController();
  final _ulasanCtrl = TextEditingController();
  String _selectedKategori = 'Warteg';
  double _rating = 4.0;
  bool _isLoading = false;

  final List<String> _kategoriList = [
    'Warteg', 'Restoran', 'Café', 'Street Food',
    'Bakso & Mie', 'Seafood', 'Ayam', 'Lainnya'
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _hargaCtrl.dispose();
    _ulasanCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_nameCtrl.text.trim().isEmpty || _hargaCtrl.text.trim().isEmpty) {
      _showSnack('Nama dan harga wajib diisi!', isError: true);
      return;
    }
    if (_ulasanCtrl.text.trim().isEmpty) {
      _showSnack('Tulis ulasanmu dulu!', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final result = await ApiService.addProduct(
      name: _nameCtrl.text.trim(),
      harga: int.tryParse(_hargaCtrl.text.trim()) ?? 0,
      rating: _rating,
      kategori: _selectedKategori,
      ulasan: _ulasanCtrl.text.trim(),
    );

    setState(() => _isLoading = false);

    if (result['success'] == true && mounted) {
      _showSnack('Tempat makan berhasil ditambahkan!');
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) Navigator.pop(context);
    } else {
      _showSnack(result['message'] ?? 'Gagal menyimpan', isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? const Color(0xFFD94F2B) : const Color(0xFF4CAF50),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0500),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A0800),
        title: const Text(
          'Tambah Tempat Makan',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
              height: 1,
              color: const Color(0xFFE8531A).withOpacity(0.2)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rating Section - paling menonjol
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2D1000), Color(0xFF1A0800)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: const Color(0xFFE8531A).withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const Text(
                    'Rating Tempat Ini',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final starVal = i + 1;
                      final isHalf =
                          _rating >= starVal - 0.5 && _rating < starVal;
                      final isFull = _rating >= starVal;
                      return GestureDetector(
                        onTap: () => setState(() => _rating = starVal.toDouble()),
                        onHorizontalDragUpdate: (d) {
                          // Tap setengah bintang di sisi kiri
                          // For simplicity, just set full star
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            isFull
                                ? Icons.star_rounded
                                : isHalf
                                    ? Icons.star_half_rounded
                                    : Icons.star_outline_rounded,
                            color: isFull || isHalf
                                ? const Color(0xFFFFB236)
                                : const Color(0xFF4A2800),
                            size: 40,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getRatingLabel(_rating),
                    style: const TextStyle(
                      color: Color(0xFFFFB236),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Slider
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: const Color(0xFFE8531A),
                      inactiveTrackColor: const Color(0xFF4A2800),
                      thumbColor: const Color(0xFFFFB236),
                      overlayColor: const Color(0xFFE8531A).withOpacity(0.2),
                      trackHeight: 4,
                    ),
                    child: Slider(
                      value: _rating,
                      min: 1.0,
                      max: 5.0,
                      divisions: 8,
                      onChanged: (v) => setState(() => _rating = v),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('1.0',
                          style: TextStyle(
                              color: Color(0xFF7A5A4A), fontSize: 11)),
                      Text(
                        '★ ${_rating.toStringAsFixed(1)}',
                        style: const TextStyle(
                          color: Color(0xFFFFB236),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const Text('5.0',
                          style: TextStyle(
                              color: Color(0xFF7A5A4A), fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Nama
            _buildLabel('Nama Tempat Makan'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _nameCtrl,
              hint: 'Contoh: Warung Makan Pak Budi',
              icon: Icons.storefront_rounded,
            ),

            const SizedBox(height: 16),

            // Kategori
            _buildLabel('Kategori'),
            const SizedBox(height: 8),
            _buildKategoriPicker(),

            const SizedBox(height: 16),

            // Harga
            _buildLabel('Harga Rata-rata per Orang (Rp)'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _hargaCtrl,
              hint: 'Contoh: 15000',
              icon: Icons.payments_outlined,
              isNumber: true,
            ),

            const SizedBox(height: 16),

            // Ulasan
            _buildLabel('Ulasanmu'),
            const SizedBox(height: 8),
            TextField(
              controller: _ulasanCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              maxLines: 4,
              maxLength: 200,
              decoration: InputDecoration(
                hintText: 'Ceritakan pengalamanmu di tempat ini...',
                hintStyle:
                    const TextStyle(color: Color(0xFF5A3A2A), fontSize: 13),
                filled: true,
                fillColor: const Color(0xFF1A0800),
                counterStyle: const TextStyle(color: Color(0xFF7A5A4A)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: Color(0xFF4A2800), width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: Color(0xFF4A2800), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                      color: Color(0xFFE8531A), width: 1.5),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),

            const SizedBox(height: 28),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE8531A),
                  disabledBackgroundColor:
                      const Color(0xFFE8531A).withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bookmark_add_rounded,
                              color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Simpan Tempat Makan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFD4A07A),
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      keyboardType:
          isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF5A3A2A), fontSize: 13),
        prefixIcon: Icon(icon, color: const Color(0xFFE8531A), size: 20),
        filled: true,
        fillColor: const Color(0xFF1A0800),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF4A2800), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF4A2800), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: Color(0xFFE8531A), width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      ),
    );
  }

  Widget _buildKategoriPicker() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _kategoriList.map((k) {
        final isSelected = k == _selectedKategori;
        return GestureDetector(
          onTap: () => setState(() => _selectedKategori = k),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFE8531A)
                  : const Color(0xFF1A0800),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFE8531A)
                    : const Color(0xFF4A2800),
              ),
            ),
            child: Text(
              k,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF9E7E6B),
                fontSize: 12,
                fontWeight: isSelected
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  String _getRatingLabel(double r) {
    if (r >= 4.5) return '🤩 Luar Biasa!';
    if (r >= 4.0) return '😄 Sangat Enak!';
    if (r >= 3.5) return '😊 Enak!';
    if (r >= 3.0) return '🙂 Lumayan';
    if (r >= 2.0) return '😐 Biasa Aja';
    return '😞 Kurang Memuaskan';
  }
}