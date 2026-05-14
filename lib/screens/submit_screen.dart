import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SubmitScreen extends StatefulWidget {
  const SubmitScreen({super.key});

  @override
  State<SubmitScreen> createState() => _SubmitScreenState();
}

class _SubmitScreenState extends State<SubmitScreen> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _githubCtrl = TextEditingController();
  bool _isLoading = false;
  bool _isSubmitted = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    _githubCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.isEmpty || _priceCtrl.text.isEmpty ||
        _descCtrl.text.isEmpty || _githubCtrl.text.isEmpty) {
      _showSnack('Semua field wajib diisi!', isError: true);
      return;
    }

    if (!_githubCtrl.text.startsWith('https://github.com/')) {
      _showSnack('GitHub URL harus diawali https://github.com/', isError: true);
      return;
    }

    // Konfirmasi
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2A1200),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFFFB236)),
            SizedBox(width: 8),
            Text('Konfirmasi Submit',
                style: TextStyle(color: Colors.white, fontSize: 17)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pastikan data sudah benar!\nSetelah submit, data tidak bisa diubah.',
              style: TextStyle(color: Color(0xFF9E7E6B), fontSize: 13),
            ),
            const SizedBox(height: 16),
            _buildConfirmRow('Nama', _nameCtrl.text),
            _buildConfirmRow('Harga', 'Rp ${_priceCtrl.text}'),
            _buildConfirmRow('Deskripsi', _descCtrl.text),
            _buildConfirmRow('GitHub', _githubCtrl.text),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Periksa Lagi',
                style: TextStyle(color: Color(0xFF9E7E6B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE8531A),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Submit!',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    final result = await ApiService.submitTugas(
      name: _nameCtrl.text.trim(),
      price: int.tryParse(_priceCtrl.text.trim()) ?? 0,
      description: _descCtrl.text.trim(),
      githubUrl: _githubCtrl.text.trim(),
    );

    setState(() => _isLoading = false);

    if (result['success'] == true && mounted) {
      setState(() => _isSubmitted = true);
    } else {
      _showSnack(result['message'] ?? 'Gagal submit. Coba lagi.', isError: true);
    }
  }

  Widget _buildConfirmRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text('$label:',
                style: const TextStyle(
                    color: Color(0xFF9E7E6B), fontSize: 12)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? const Color(0xFFD94F2B) : const Color(0xFF4CAF50),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isSubmitted) return _buildSuccessScreen();

    return Scaffold(
      backgroundColor: const Color(0xFF0F0500),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A0800),
        title: const Text(
          'Submit Tugas',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warning banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8531A).withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: const Color(0xFFE8531A).withOpacity(0.4)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: Color(0xFFE8531A), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Isi data dengan benar & serius!\nData dapat dicek oleh asisten praktikum.',
                      style: TextStyle(
                          color: Color(0xFFFFB236),
                          fontSize: 12,
                          height: 1.5),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _buildLabel('Nama Produk / Tempat Makan'),
            const SizedBox(height: 8),
            _buildTextField(_nameCtrl, 'Masukkan nama yang sesuai',
                Icons.storefront_rounded),

            const SizedBox(height: 16),

            _buildLabel('Harga (Rp)'),
            const SizedBox(height: 8),
            _buildTextField(
                _priceCtrl, 'Contoh: 25000', Icons.payments_outlined,
                isNumber: true),

            const SizedBox(height: 16),

            _buildLabel('Deskripsi'),
            const SizedBox(height: 8),
            TextField(
              controller: _descCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              maxLines: 3,
              decoration: _inputDecoration(
                  'Deskripsi singkat tempat makan / produk',
                  Icons.description_outlined),
            ),

            const SizedBox(height: 16),

            _buildLabel('GitHub Repository URL'),
            const SizedBox(height: 8),
            _buildTextField(
              _githubCtrl,
              'https://github.com/username/repo',
              Icons.link_rounded,
            ),

            const SizedBox(height: 8),
            const Text(
              '* Pastikan repository bisa diakses dan sudah berisi screenshot',
              style: TextStyle(color: Color(0xFF7A5A4A), fontSize: 11),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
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
                          Icon(Icons.send_rounded, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Submit Tugas Sekarang',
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

  Widget _buildSuccessScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0500),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withOpacity(0.4),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(Icons.check_rounded,
                    size: 54, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text(
                'Tugas Berhasil\nDisubmit! 🎉',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Data kamu sudah tercatat di sistem.\nWaktu submit sudah terekam otomatis.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9E7E6B), fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                'Jangan lupa push screenshot ke GitHub!',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Color(0xFFFFB236),
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE8531A),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    'Kembali ke Home',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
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
          fontWeight: FontWeight.w600),
    );
  }

  Widget _buildTextField(
      TextEditingController ctrl, String hint, IconData icon,
      {bool isNumber = false}) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: _inputDecoration(hint, icon),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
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
        borderSide: const BorderSide(color: Color(0xFFE8531A), width: 1.5),
      ),
      contentPadding:
          const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    );
  }
}