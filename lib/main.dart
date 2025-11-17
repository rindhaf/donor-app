// ============================================
// DONOR APP - FULL DOCUMENTED SOURCE CODE
// ============================================
// Aplikasi Flutter sederhana dengan fitur:
// - Tab Navigation (Home & History)
// - Form input data donor
// - Menyimpan data secara lokal dalam runtime
// - Image pada Home Screen
// ============================================

// Perintah import dibawah ini dalam bahasa pemrograman Dart
// yang digunakan dalam Flutter untuk menggunakan library Material Design
// sehingga memudahkan dalam membuat UI modern khas Android dan aplikasi terlihat profesional
import 'package:flutter/material.dart';

// Program dibawah ini merupakan entry point atau titik awal dari aplikasi Flutter
// Setiap program Dart harus memiliki fungsi main() dan fungsi itulah yang pertama kali dijalankan
// saat dilakukan eksekusi.
void main() {
  runApp(const MyApp());
}

// ROOT APP ------------------------------------------------------------
// Kode program root app ini adalah pondasi utama aplikasi Flutter yang mana kelas ini diberi nama MyApp
// dengan widget StatelessWidget yang tidak memiliki data yang berubah dan dapat menampung widget lain.
class MyApp extends StatelessWidget {
  // const dibawah ini merupakan constructur widget yang berguna untuk menghemat memori dan immutable
  // serta dapat membantu Flutter mengoptimasi performa.
  const MyApp({super.key});
  // Widget build adalah method yang dapat menentukan tampilan UI dari widget tersebut dan setiap widget akan
  // menampilkan UI melalui method tersebut.
  @override
  Widget build(BuildContext context) {
    // return di sini merupakan kerangka utama aplikasi Flutter yang berguna untuk mengatur tema, mengatur navigasi, menentukan halaman (home),
    // dan mengaktifkan fitur Material Design.
    return MaterialApp(
      // Ini menghilangkan banner DEBUG yang biasanya ada di ujung kanan atas saat running.
      debugShowCheckedModeBanner: false,
      // Ini menentukan halaman pertama saat aplikasi dibuka.
      home: const MainTabScreen(),
    );
  }
}

// MAIN SCREEN WITH TABBAR --------------------------------------------
// Halaman utama aplikasi yang menggunakan TabBar dan TabBarView yang berguna untuk
// navigasi antara HomeScreen dan HistoryScreen.
// Pada halaman ini menggunakan StatefulWidget karena dapat menampung data history yang dapat berubah.
class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});
  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

// State dari MainTabScreen dibawah ini yang menangani:
// - TabController untuk animasi dan pergantian tab
// - historyList untuk menyimpan data donor
// - Pembaruan UI menggunakan setState()
class _MainTabScreenState extends State<MainTabScreen>
    with SingleTickerProviderStateMixin {
  // Controller berguna untuk mengatur navigasi dan animasi tab
  late TabController _tabController;
  // Menyimpan daftar data donor secara runtime dan tidak permanen
  final List<Map<String, dynamic>> historyList = [];

  @override
  void initState() {
    // length: jumlah tab
    // vsync : sinkronisasi animasi tab
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  // Pada program dibawah ini berguna untuk membangun UI utama
  // digunakan untuk penyettingan color, nama label aplikasi, dan tab menu.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: const Text("Donor App"),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: const Color(0xFFFFCFCF),
          tabs: const [
            Tab(icon: Icon(Icons.home), text: "Home"),
            Tab(icon: Icon(Icons.history), text: "History"),
          ],
        ),
      ),
      // TabBar menjadi bagian bawah AppBar
      body: TabBarView(
        controller: _tabController,
        children: [
          // Halaman HomeScreen berguna untuk input data donor
          HomeScreen(onAdd: _addHistory),
          // Halaman HistoryScreen berguna untuk riwayat data donor
          HistoryScreen(history: historyList),
        ],
      ),
    );
  }

  // Program dibawah ini berguna untuk menambahkan data donor ke dalam list dan memperbarui UI
  void _addHistory(Map<String, dynamic> data) {
    setState(() => historyList.add(data));
  }
}

// HOME SCREEN ---------------------------------------------------------
// Halaman beranda aplikasi yang menampilkan gambar dan tombol untuk
// menambahkan data donor. Halaman ini bersifat Stateless karena tidak
// memiliki state internal dan hanya memanggil callback untuk mengirim
// data kembali ke MainTabScreen.
//
// Parameter:
// - onAdd merupakan fungsi callback yang menerima Map<String, dynamic> untuk
//          mengirimkan data donor ke halaman utama.
class HomeScreen extends StatelessWidget {
  final Function(Map<String, dynamic>) onAdd;
  // Constructor dibawah ini dengan parameter onAdd yang wajib diisi
  const HomeScreen({super.key, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      // Konten utama halaman dan berada di tengah layar
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Program dibawah ini berguna menampilkan gambar darah dari folder assets dan mengatur ukuran gambar
            Image.asset('assets/blood_image.png', height: 120),
            const SizedBox(height: 20),
            // Tombol ElevatedButton untuk membuka halaman form input donor
            ElevatedButton(
              child: const Text('Add Donor Data'),
              onPressed: () async {
                // Navigasi ke halaman AddDonorScreen dan menunggu hasil (data donor)
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddDonorScreen()),
                );

                // Jika data tidak null maka dikirim kembali ke MainTabScreen
                if (result != null) {
                  onAdd(result);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// HISTORY SCREEN ------------------------------------------------------
// Halaman ini untuk menampilkan daftar riwayat donor darah yang sudah
// ditambahkan melalui form. Halaman ini menggunakan StatelessWidget
// karena tidak menyimpan state internal; data dikirim melalui parameter.
//
// Parameter:
// - history: List berisi Map<String, dynamic> yang menyimpan detail
//            setiap data donor (lokasi, tanggal, hemoglobin, status, dll).
class HistoryScreen extends StatelessWidget {
  final List<Map<String, dynamic>> history;
  // Constructor inilah yang menerima list history dari MainTabScreen
  const HistoryScreen({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      // Jika list kosong maka tampilkan pesan
      body: history.isEmpty
          ? const Center(child: Text("No donor history yet."))
          // Jika ada data maka tampilkan dalam bentuk ListView
          : ListView.builder(
        itemCount: history.length,
        itemBuilder: (context, index) {
          final item = history[index];
          // Widget card untuk tiap data donor
          return Card(
            color: const Color(0xFFFFE5E5),
            margin: const EdgeInsets.all(12),
            child: ListTile(
              iconColor: const Color(0xFF8A0303),
              // Program ini menandakan Lokasi donor (judul)
              title: Text(item['location']),
              // Pada program subtitle berguna untuk memberikan informasi donor lainnya
              subtitle: Text(
                "Date: ${item['date']}\n"
                    "Status: ${item['status']}\n"
                    "HGB: ${item['hgb']} | Weight: ${item['weight']} kg | BP: ${item['bp']}",
              ),
            ),
          );
        },
      ),
    );
  }
}

// ADD DONOR FORM ------------------------------------------------------
// Halaman untuk mengisi dan menambahkan data donor baru. Menggunakan
// StatefulWidget karena halaman ini memiliki input yang berubah-ubah
// seperti teks, tanggal, status (radio button), dan deskripsi.
//
// Halaman ini akan mengembalikan (return) data donor dalam bentuk
// Map<String, dynamic> ke halaman pemanggil (HomeScreen/MainTabScreen)
// melalui Navigator.pop().
class AddDonorScreen extends StatefulWidget {
  const AddDonorScreen({super.key});
  @override
  State<AddDonorScreen> createState() => _AddDonorScreenState();
}

// State utama untuk halaman AddDonorScreen. State ini menangani
// penyimpanan input form, validasi, pemilihan tanggal, status donor,
// dan pengiriman data kembali ke halaman pemanggil.
//
// State ini mengelola berbagai input controller, perubahan status
// dengan setState(), dan membangun seluruh UI form donor.
class _AddDonorScreenState extends State<AddDonorScreen> {

  // Program controller untuk mengambil input teks dari field
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController hgbCtrl = TextEditingController();
  final TextEditingController weightCtrl = TextEditingController();
  final TextEditingController bpCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();

  // Nilai default status donor adalah passed dengan menggunakan radio button
  String status = 'Passed';
  // Tanggal donor yang dipilih user
  DateTime? selectedDate;

  @override
  void dispose() {
    // Program dibawah ini digunakan untuk embersihkan controller untuk mencegah memory leak
    nameCtrl.dispose();
    hgbCtrl.dispose();
    weightCtrl.dispose();
    bpCtrl.dispose();
    descCtrl.dispose();
    super.dispose();
  }

  // Widget radio button untuk memilih status donor: Passed atau Not Passed
  // Jika status berubah, UI akan di-update dengan setState().
  Widget _statusRadio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Status', style: TextStyle(fontSize: 16)),
        RadioListTile<String>(
          value: 'Passed',
          groupValue: status,
          title: const Text('Passed'),
          onChanged: (v) => setState(() => status = v ?? 'Passed'),
        ),
        RadioListTile<String>(
          value: 'Not Passed',
          groupValue: status,
          title: const Text('Not Passed'),
          onChanged: (v) => setState(() => status = v ?? 'Not Passed'),
        ),
      ],
    );
  }

  // Widget yang berguna untuk membuat field input standar untuk form donor menggunakan
  // controller untuk mengambil nilai dari TextField.
  Widget _inputField(TextEditingController ctrl, String label,
      {TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // Field deskripsi yang muncul hanya jika status adalah 'Not Passed'.
  // Digunakan untuk menjelaskan alasan kegagalan donor.
  Widget _descriptionField() {
    return TextField(
      controller: descCtrl,
      maxLines: 4,
      decoration: InputDecoration(
        labelText: 'Description',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // Widget _datePickerField() untuk memilih tanggal donor menggunakan showDatePicker.
  // Tanggal yang dipilih ditampilkan dalam container styled.
  Widget _datePickerField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        onTap: _pickDate,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                selectedDate == null
                    ? 'Select Donor Date'
                    : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                style: const TextStyle(fontSize: 16),
              ),
              const Icon(Icons.calendar_month),
            ],
          ),
        ),
      ),
    );
  }

  // Digunakan untuk membuka dialog date picker lalu menyimpan tanggal yang dipilih.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  // _submitData() berguna untuk memvalidasi form dan mengirim data donor kembali ke halaman sebelumnya.
  // Jika field wajib (lokasi atau tanggal) kosong maka tampilkan SnackBar.
  void _submitData() {
    if (nameCtrl.text.isEmpty || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields.")),
      );
      return;
    }

    final data = {
      'location': nameCtrl.text.trim(),
      'date': '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
      'hgb': hgbCtrl.text.trim(),
      'weight': weightCtrl.text.trim(),
      'bp': bpCtrl.text.trim(),
      'status': status,
      'description': descCtrl.text.trim(),
    };

    Navigator.pop(context, data);
  }

  // Program List berisi seluruh form input yang ditampilkan di halaman.
  List<Widget> _buildFormWidgets() {
    return [
      _inputField(nameCtrl, 'Location Name'),
      _datePickerField(),
      _inputField(hgbCtrl, 'Hemoglobin (g/dL)', type: TextInputType.number),
      _inputField(weightCtrl, 'Weight (kg)', type: TextInputType.number),
      _inputField(bpCtrl, 'Blood Pressure (e.g. 120/80)'),
      const SizedBox(height: 16),
      _statusRadio(),
      if (status == 'Not Passed') ...[
        const SizedBox(height: 16),
        _descriptionField(),
      ],
      const SizedBox(height: 24),
      ElevatedButton(
        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
        child: const Text('Submit', style: TextStyle(fontSize: 18)),
        onPressed: _submitData,
      ),
    ];
  }

  // Program dibawah ini digunakan untuk build UI halaman
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: const Text('Donor Form'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: _buildFormWidgets()),
      ),
    );
  }
}