class ProductModel {
  final int id;
  final String name;
  final double price;
  final String description;
  final String createdAt;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      description: json['description'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }

  // Ambil rating dari deskripsi (format: "RATING:4.5|...")
  double get rating {
    if (description.startsWith('RATING:')) {
      final parts = description.split('|');
      return double.tryParse(parts[0].replaceFirst('RATING:', '')) ?? 0.0;
    }
    return 0.0;
  }

  // Ambil kategori dari deskripsi (format: "RATING:4.5|KATEGORI:Warteg|ULASAN:...")
  String get kategori {
    if (description.contains('KATEGORI:')) {
      final parts = description.split('|');
      for (final p in parts) {
        if (p.startsWith('KATEGORI:')) return p.replaceFirst('KATEGORI:', '');
      }
    }
    return 'Lainnya';
  }

  // Ambil ulasan dari deskripsi
  String get ulasan {
    if (description.contains('ULASAN:')) {
      final parts = description.split('|');
      for (final p in parts) {
        if (p.startsWith('ULASAN:')) return p.replaceFirst('ULASAN:', '');
      }
    }
    return description;
  }

  // Harga sebagai representasi "harga rata-rata per orang"
  String get hargaFormat {
    final h = price.toInt();
    if (h < 20000) return 'Rp ${_formatAngka(h)}';
    if (h < 50000) return 'Rp ${_formatAngka(h)}';
    return 'Rp ${_formatAngka(h)}';
  }

  String _formatAngka(int angka) {
    return angka.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }
}