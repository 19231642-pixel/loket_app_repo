import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/tiket_model.dart';
import '../services/api_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';
import '../utils/constants.dart';

class FormTiketScreen extends StatefulWidget {
  final TiketModel? tiket;

  const FormTiketScreen({super.key, this.tiket});

  @override
  State<FormTiketScreen> createState() => _FormTiketScreenState();
}

class _FormTiketScreenState extends State<FormTiketScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  
  // Text Controllers
  late TextEditingController _namaController;
  late TextEditingController _tanggalLahirController;
  late TextEditingController _hargaTiketController;
  late TextEditingController _jumlahTiketController;
  late TextEditingController _totalHargaController;
  
  // State Variables
  String? _selectedJenisTiket;
  bool _isLoading = false;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    
    // Initialize controllers dengan data dari tiket (jika edit mode)
    _namaController = TextEditingController(
      text: widget.tiket?.namaPenonton ?? '',
    );
    _tanggalLahirController = TextEditingController(
      text: widget.tiket?.tanggalLahir ?? '',
    );
    _hargaTiketController = TextEditingController(
      text: widget.tiket?.hargaTiket ?? '',
    );
    _jumlahTiketController = TextEditingController(
      text: widget.tiket?.jumlahTiket ?? '',
    );
    _totalHargaController = TextEditingController(
      text: widget.tiket?.totalHarga ?? '',
    );
    
    // Set selected jenis tiket jika edit mode
    _selectedJenisTiket = widget.tiket?.jenisTiket;
    
    // Parse tanggal lahir jika ada
    if (widget.tiket?.tanggalLahir != null && 
        widget.tiket!.tanggalLahir.isNotEmpty) {
      try {
        _selectedDate = DateFormat('yyyy-MM-dd').parse(widget.tiket!.tanggalLahir);
      } catch (e) {
        // Jika gagal parse, ignore
        debugPrint('Error parsing date: $e');
      }
    }
  }

  @override
  void dispose() {
    // Dispose semua controllers untuk mencegah memory leak
    _namaController.dispose();
    _tanggalLahirController.dispose();
    _hargaTiketController.dispose();
    _jumlahTiketController.dispose();
    _totalHargaController.dispose();
    super.dispose();
  }

  /// FITUR AUTO-CALCULATE TOTAL HARGA
  /// Method ini akan otomatis menghitung total_harga = harga_tiket * jumlah_tiket
  /// Dipanggil setiap kali user mengetik di field jumlah tiket
  void _calculateTotalHarga() {
    // Ambil harga tiket (buang semua karakter non-digit)
    final hargaText = _hargaTiketController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final jumlahText = _jumlahTiketController.text;
    
    // Jika kedua field terisi
    if (hargaText.isNotEmpty && jumlahText.isNotEmpty) {
      final harga = int.tryParse(hargaText) ?? 0;
      final jumlah = int.tryParse(jumlahText) ?? 0;
      
      // Hitung total
      final total = harga * jumlah;
      
      // Set ke field total harga dengan format currency
      _totalHargaController.text = AppConstants.formatCurrency(total);
    } else {
      // Jika salah satu kosong, kosongkan total
      _totalHargaController.text = '';
    }
  }

  /// Method untuk memilih tanggal lahir
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.black,
            ), dialogTheme: DialogThemeData(backgroundColor: AppColors.white),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _tanggalLahirController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  /// Method untuk submit form (create atau update)
  Future<void> _submitForm() async {
    // Validasi form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validasi jenis tiket harus dipilih
    if (_selectedJenisTiket == null || _selectedJenisTiket!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih jenis tiket terlebih dahulu'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // Set loading state
    setState(() {
      _isLoading = true;
    });

    try {
      // Buat object TiketModel
      final tiket = TiketModel(
        id: widget.tiket?.id,
        namaPenonton: _namaController.text.trim(),
        tanggalLahir: _tanggalLahirController.text.trim(),
        jenisTiket: _selectedJenisTiket!,
        hargaTiket: _hargaTiketController.text.trim(),
        jumlahTiket: _jumlahTiketController.text.trim(),
        totalHarga: _totalHargaController.text.trim(),
      );

      // Call API (create atau update)
      final result = widget.tiket == null
          ? await _apiService.createTiket(tiket)
          : await _apiService.updateTiket(tiket);

      // Cek response
      if (result['success'] == true) {
        // Tampilkan success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.tiket == null
                    ? 'Tiket berhasil dipesan!'
                    : 'Tiket berhasil diupdate!',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        
        // Kembali ke halaman sebelumnya dengan result true
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        // Jika gagal, throw exception
        throw Exception(result['message'] ?? 'Terjadi kesalahan');
      }
    } catch (e) {
      // Tampilkan error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      // Reset loading state
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.tiket == null ? 'Pesan Tiket' : 'Edit Tiket',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ========== HEADER CARD ==========
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(0.3),
                      AppColors.secondary.withValues(0.3),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.confirmation_number,
                      size: 48,
                      color: AppColors.accent,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Waterboom Festival 2024',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '18 Juni 2024',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ========== FORM FIELDS ==========
            
            // Nama Lengkap
            CustomTextField(
              controller: _namaController,
              label: 'Nama Lengkap',
              hint: 'Masukkan nama lengkap',
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama tidak boleh kosong';
                }
                if (value.trim().length < 3) {
                  return 'Nama minimal 3 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Tanggal Lahir
            CustomTextField(
              controller: _tanggalLahirController,
              label: 'Tanggal Lahir',
              hint: 'Pilih tanggal lahir',
              readOnly: true,
              suffixIcon: IconButton(
                icon: const Icon(Icons.calendar_today, color: AppColors.primary),
                onPressed: _selectDate,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Tanggal lahir tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Jenis Tiket (Dropdown)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Jenis Tiket',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedJenisTiket,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: InputBorder.none,
                    ),
                    hint: const Text('Pilih jenis tiket'),
                    isExpanded: true,
                    items: AppConstants.jenisTiketList.map((String value) {
                      final harga = AppConstants.getHargaTiket(value);
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              value,
                              style: const TextStyle(fontSize: 15),
                            ),
                            Text(
                              AppConstants.formatCurrency(harga),
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedJenisTiket = newValue;
                        if (newValue != null) {
                          // Auto-fill harga tiket
                          final harga = AppConstants.getHargaTiket(newValue);
                          _hargaTiketController.text = 
                              AppConstants.formatCurrency(harga);
                          
                          // Auto-calculate total harga
                          _calculateTotalHarga();
                        }
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Pilih jenis tiket';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Harga Tiket (Read-only)
            CustomTextField(
              controller: _hargaTiketController,
              label: 'Harga Tiket',
              hint: 'Harga tiket',
              readOnly: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Jumlah Tiket (dengan auto-calculate)
            CustomTextField(
              controller: _jumlahTiketController,
              label: 'Jumlah Tiket',
              hint: 'Masukkan jumlah tiket',
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              onChanged: (value) {
                // AUTO-CALCULATE TOTAL HARGA saat user mengetik
                _calculateTotalHarga();
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Jumlah tiket tidak boleh kosong';
                }
                final jumlah = int.tryParse(value.trim());
                if (jumlah == null || jumlah < 1) {
                  return 'Jumlah tiket minimal 1';
                }
                if (jumlah > 10) {
                  return 'Jumlah tiket maksimal 10';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Total Harga (Read-only, auto-calculated)
            CustomTextField(
              controller: _totalHargaController,
              label: 'Total Harga',
              hint: 'Total harga',
              readOnly: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),

            // Info Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Total harga akan otomatis dihitung saat Anda memasukkan jumlah tiket',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            CustomButton(
              text: widget.tiket == null ? 'Pesan Tiket Sekarang' : 'Update Tiket',
              onPressed: _submitForm,
              isLoading: _isLoading,
              backgroundColor: AppColors.accent,
              icon: widget.tiket == null ? Icons.shopping_cart : Icons.save,
            ),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}