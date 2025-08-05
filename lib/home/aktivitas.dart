import 'package:flutter/material.dart';

class AktivitasPage extends StatefulWidget {
  const AktivitasPage({super.key});

  @override
  State<AktivitasPage> createState() => _AktivitasPageState();
}

class _AktivitasPageState extends State<AktivitasPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aktifitas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Berjalan'),
            Tab(text: 'Gangguan'),
            Tab(text: 'Selesai'),
          ],
          indicatorColor: Colors.white,
          labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          labelColor: Colors.white, // Warna teks tab yang aktif
          unselectedLabelColor: Colors.white.withOpacity(0.7),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab Berjalan
          _buildInfusList(
            status: 'Berjalan',
            infusData: [
              {
                'nama': 'Yakuta Mafal',
                'jenis': 'Visklu',
                'volume': '500 ml',
                'dosis': '10 ml/menit',
                'waktu': 'Dimulai 10:30',
                'catatan': 'Pantau tekanan darah',
              },
              {
                'nama': 'Ahmad Fauzi',
                'jenis': 'Ringer Laktat',
                'volume': '1000 ml',
                'dosis': '15 ml/menit',
                'waktu': 'Dimulai 09:15',
                'catatan': 'Pasien diabetes',
              },
            ],
            color: const Color.fromARGB(255, 255, 255, 255),
          ),

          // Tab Gangguan
          _buildInfusList(
            status: 'Gangguan',
            infusData: [
              {
                'nama': 'Siti Rahma',
                'jenis': 'NaCl 0.9%',
                'volume': '250 ml',
                'dosis': '5 ml/menit',
                'waktu': 'Terhenti 11:45',
                'catatan': 'Infus tersumbat',
              },
            ],
            color: const Color.fromARGB(255, 255, 255, 255),
          ),

          // Tab Selesai
          _buildInfusList(
            status: 'Selesai',
            infusData: [
              {
                'nama': 'Budi Santoso',
                'jenis': 'Dextrose 5%',
                'volume': '500 ml',
                'dosis': '12 ml/menit',
                'waktu': 'Selesai 08:20',
                'catatan': 'Infus selesai normal',
              },
              {
                'nama': 'Dewi Anggraeni',
                'jenis': 'Visklu',
                'volume': '500 ml',
                'dosis': '10 ml/menit',
                'waktu': 'Selesai 13:10',
                'catatan': 'Pasien sudah pulang',
              },
            ],
            color: const Color.fromARGB(255, 255, 255, 255),
          ),
        ],
      ),
    );
  }

  Widget _buildInfusList({
    required String status,
    required List<Map<String, String>> infusData,
    required Color? color,
  }) {
    return Container(
      color: color,
      child: infusData.isEmpty
          ? Center(
              child: Text(
                'Tidak ada infus $status',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: infusData.length,
              itemBuilder: (context, index) {
                final data = infusData[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              data['nama']!,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(status),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                status,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow('Jenis Infus', data['jenis']!),
                        _buildInfoRow('Volume', data['volume']!),
                        _buildInfoRow('Dosis', data['dosis']!),
                        _buildInfoRow('Waktu', data['waktu']!),
                        if (data['catatan']!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Catatan: ${data['catatan']!}',
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        if (status == 'Berjalan')
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  // Aksi gangguan
                                },
                                child: const Text(
                                  'Laporkan Gangguan',
                                  style: TextStyle(color: Colors.orange),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () {
                                  // Aksi selesai
                                },
                                child: const Text('Selesai'),
                              ),
                            ],
                          ),
                        if (status == 'Gangguan')
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  // Aksi perbaiki
                                },
                                child: const Text(
                                  'Perbaiki',
                                  style: TextStyle(color: Colors.blue),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(color: Colors.grey[600])),
          ),
          Text(value),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Berjalan':
        return Colors.blue;
      case 'Gangguan':
        return Colors.orange;
      case 'Selesai':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
