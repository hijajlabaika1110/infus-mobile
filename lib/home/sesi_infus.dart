import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SesiInfus extends StatefulWidget {
  const SesiInfus({super.key});

  @override
  State<SesiInfus> createState() => _SesiInfusState();
}

class _SesiInfusState extends State<SesiInfus> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _noRmController = TextEditingController();
  final TextEditingController _jenisInfusController = TextEditingController();
  final TextEditingController _volumeAwalController = TextEditingController();
  final TextEditingController _dosisController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();
  DateTime? _waktuMulai;
  DateTime? _waktuSelesai;
  String? _status;

  List<dynamic> _searchResults = [];
  bool _isSearching = false;
  dynamic _selectedPatient;

  @override
  void dispose() {
    _searchController.dispose();
    _noRmController.dispose();
    _jenisInfusController.dispose();
    _volumeAwalController.dispose();
    _dosisController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _searchPatients(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        // Uri.parse('http://127.0.0.1:8000/api/data-pasien?search=$query'),
        Uri.parse('http://10.0.2.2:8000/api/data-pasien?search=$query'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        if (decoded['data'] is List) {
          setState(() {
            _searchResults = List<Map<String, dynamic>>.from(decoded['data']);
          });
        } else {
          throw Exception('Data tidak dalam format List');
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  void _selectPatient(dynamic patient) {
    setState(() {
      _selectedPatient = patient;
      _searchController.text = patient['nama'];
      _noRmController.text = patient['kode_patients'];
      _searchResults = [];
    });
  }

  Future<void> _resetForm() async {
    await Future.delayed(const Duration(milliseconds: 300)); // animasi refresh

    setState(() {
      _formKey.currentState?.reset();
      _searchController.clear();
      _noRmController.clear();
      _jenisInfusController.clear();
      _volumeAwalController.clear();
      _dosisController.clear();
      _catatanController.clear();
      _waktuMulai = null;
      _searchResults = [];
      _isSearching = false;
      _selectedPatient = null;
    });
  }

  Future<void> _selectWaktu(BuildContext context, bool isMulai) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Colors.blueAccent),
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        final now = DateTime.now();
        final selectedDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          picked.hour,
          picked.minute,
        );
        if (isMulai) {
          _waktuMulai = selectedDateTime;
        } else {
          _waktuSelesai = selectedDateTime;
        }
      });
    }
  }

  void resetForm() {
    _formKey.currentState?.reset();
    _searchController.clear();
    _noRmController.clear();
    _jenisInfusController.clear();
    _volumeAwalController.clear();
    _dosisController.clear();
    _catatanController.clear();
    _waktuMulai = null;
    _searchResults = [];
    _isSearching = false;
    _selectedPatient = null;
  }

  void showResponseDialog(
    BuildContext context,
    bool isSuccess,
    String message,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSuccess ? Icons.check_circle : Icons.cancel,
                  color: isSuccess ? Colors.green : Colors.red,
                  size: 80,
                ),
                const SizedBox(height: 16),
                Text(
                  isSuccess ? 'Success' : 'Failed',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSuccess
                        ? Colors.blueAccent
                        : Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(); // Tutup dialog
                    if (isSuccess) {
                      resetForm(); // Reset form hanya kalau berhasil
                    }
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 12,
                    ),
                    child: Text('Okay', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> simpanDataSesiInfus() async {
    final url = Uri.parse('http://10.0.2.2:8000/api/sesi-infus');
    // final url = Uri.parse('http://127.0.0.1:8000/api/sesi-infus');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final perawatId = prefs.getInt('id');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'patient_id': _selectedPatient['id'],
          'perawat_id': perawatId,
          'waktu_pasang': _waktuMulai?.toIso8601String(),
          'jenis_infus': _jenisInfusController.text,
          'volume_awal': int.tryParse(_volumeAwalController.text),
          'target_tpm': int.tryParse(_dosisController.text),
          'catatan': _catatanController.text.isEmpty
              ? null
              : _catatanController.text,
        }),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        showResponseDialog(
          context,
          true,
          responseData['message'] ?? 'Data sesi infus berhasil disimpan!',
        );
      } else {
        final errorData = jsonDecode(response.body);
        showResponseDialog(
          context,
          false,
          errorData['message'] ?? 'Gagal menyimpan data.',
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 4,
        centerTitle: false, // supaya teks tidak berada di tengah
        title: Row(
          children: const [
            Icon(Icons.local_hospital, color: Colors.white, size: 26),
            SizedBox(width: 8),
            Text(
              'Klinik Hayatul Barkah',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF42A5F5), Color(0xFF1976D2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _resetForm,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search Field untuk Pasien
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cari Pasien',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Masukkan nama pasien...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.blueAccent,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  setState(() {
                                    _searchController.clear();
                                    _searchResults = [];
                                    _selectedPatient = null;
                                    _noRmController.clear();
                                  });
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onChanged: (value) {
                        if (value.length > 2) {
                          _searchPatients(value);
                        } else {
                          setState(() {
                            _searchResults = [];
                          });
                        }
                      },
                    ),
                    if (_isSearching) const LinearProgressIndicator(),
                    if (_searchResults.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _searchResults.length,
                          itemBuilder: (context, index) {
                            final patient = _searchResults[index];
                            return ListTile(
                              title: Text(patient['nama']),
                              subtitle: Text(
                                'No. RM: ${patient['kode_patients']}',
                              ),
                              onTap: () => _selectPatient(patient),
                            );
                          },
                        ),
                      ),
                    if (_selectedPatient != null)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedPatient['nama'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Field No. RM
                TextFormField(
                  controller: _noRmController,
                  decoration: InputDecoration(
                    labelText: 'No. Rekam Medis',
                    prefixIcon: const Icon(
                      Icons.medical_services,
                      color: Colors.blueAccent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    enabled: false,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nomor rekam medis harus diisi';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Field Jenis Infus
                TextFormField(
                  controller: _jenisInfusController,
                  decoration: InputDecoration(
                    labelText: 'Jenis Infus',
                    prefixIcon: const Icon(
                      Icons.medication_liquid,
                      color: Colors.blueAccent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Jenis infus harus diisi';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _volumeAwalController,
                  decoration: InputDecoration(
                    labelText: 'Volume Awal',
                    prefixIcon: const Icon(
                      Icons.water_drop,
                      color: Colors.blueAccent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Volume Awal harus diisi';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Field Dosis
                TextFormField(
                  controller: _dosisController,
                  decoration: InputDecoration(
                    labelText: 'Dosis (ml/menit)',
                    prefixIcon: const Icon(
                      Icons.speed,
                      color: Colors.blueAccent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Dosis harus diisi';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Masukkan angka yang valid';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Waktu Mulai
                InkWell(
                  onTap: () => _selectWaktu(context, true),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Waktu Mulai',
                      prefixIcon: const Icon(
                        Icons.access_time,
                        color: Colors.blueAccent,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _waktuMulai != null
                              ? DateFormat('HH:mm').format(_waktuMulai!)
                              : 'Pilih Waktu',
                          style: TextStyle(
                            color: _waktuMulai != null
                                ? Colors.black
                                : Colors.grey,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.blueAccent,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _catatanController,
                  decoration: InputDecoration(
                    labelText: 'Catatan',
                    prefixIcon: const Icon(
                      Icons.note_alt,
                      color: Colors.blueAccent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  maxLines: 3,
                ),

                const SizedBox(height: 24),

                // Tombol Simpan
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate() &&
                        _selectedPatient != null) {
                      simpanDataSesiInfus();
                    } else if (_selectedPatient == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Silakan pilih pasien terlebih dahulu'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'SIMPAN DATA',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
