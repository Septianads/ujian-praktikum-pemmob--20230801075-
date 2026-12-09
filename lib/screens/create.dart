



Siap. Kita langsung buat **seluruh isi file project IT Support Ticketing**, jadi kamu tidak perlu menulis kode sedikit demi sedikit.

Saya susun source code berdasarkan NIM **20230801075 (GANJIL)** dengan ketentuan:

- AppBar: `20230801075 - IT Support Tickets`
- Layout: ListView.
- Tema: Hijau/Teal.
- Bahasa awal: Inggris.
- Bahasa tambahan: Indonesia.
- POST wajib mencantumkan NIM pada deskripsi.
- Database: Local JSON menggunakan `path_provider`.
- REST API: GET, POST, DELETE.
- GPS: Geolocator dengan koordinat fallback.
- 5 halaman inti.
- Light Mode dan Dark Mode.
- Unit Test dan Widget Test.

**Catatan:** Kita menggunakan Flutter Localization dengan generated class `AppLocalizations`, bukan menerjemahkan teks secara manual di setiap halaman.

# **1. Struktur akhir project**

Pastikan struktur project kamu menjadi seperti ini:

```
it_support_ticketing/
│
├── android/
│   └── app/src/main/AndroidManifest.xml
│
├── lib/
│   ├── main.dart
│   │
│   ├── models/
│   │   └── ticket.dart
│   │
│   ├── services/
│   │   ├── api_service.dart
│   │   ├── storage_service.dart
│   │   └── location_service.dart
│   │
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── home_screen.dart
│   │   ├── create_ticket_screen.dart
│   │   ├── detail_ticket_screen.dart
│   │   └── summary_screen.dart
│   │
│   ├── widgets/
│   │   └── ticket_card.dart
│   │
│   ├── theme/
│   │   └── app_theme.dart
│   │
│   └── l10n/
│       ├── app_en.arb
│       └── app_id.arb
│
├── test/
│   ├── ticket_test.dart
│   ├── summary_test.dart
│   └── widget_test.dart
│
├── l10n.yaml
└── pubspec.yaml
```

# **2. File konfigurasi**

## **A. pubspec.yaml**

Buka `pubspec.yaml`, ganti isinya menjadi:

```

name: it_support_ticketing
description: IT Support Ticketing Application for Campus
publish_to: 'none'

version: 1.0.0+1

environment:
sdk: '>=3.3.0 <4.0.0'

dependencies:
flutter:
sdk: flutter

flutter_localizations:
sdk: flutter

cupertino_icons: ^1.0.8
http: ^1.2.2
path_provider: ^2.1.4
geolocator: ^13.0.2
intl: ^0.19.0

dev_dependencies:
flutter_test:
sdk: flutter
flutter_lints: ^4.0.0

flutter:
generate: true
uses-material-design: true

```

## **B. l10n.yaml**

Buat file `l10n.yaml` di luar folder lib, sejajar dengan `pubspec.yaml`.

```

arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
output-class: AppLocalizations

```

## **C. AndroidManifest.xml**

Lokasi:

`android/app/src/main/AndroidManifest.xml`

Tambahkan izin internet dan GPS:

```

<manifest xmlns:android="http://schemas.android.com/apk/res/android">

<uses-permission android:name="android.permission.INTERNET" />

<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />

<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

<application
android:label="IT Support Tickets"
android:name="${applicationName}"
android:icon="@mipmap/ic_launcher">

<activity
android:name=".MainActivity"
android:exported="true"
android:launchMode="singleTop"
android:theme="@style/LaunchTheme"
android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
android:hardwareAccelerated="true"
android:windowSoftInputMode="adjustResize">

<meta-data
android:name="io.flutter.embedding.android.NormalTheme"
android:resource="@style/NormalTheme" />

<intent-filter>
<action android:name="android.intent.action.MAIN"/>
<category android:name="android.intent.category.LAUNCHER"/>
</intent-filter>

</activity>

<meta-data
android:name="flutterEmbedding"
android:value="2" />

</application>

</manifest>

```

# **3. Model data**

## **A. lib/models/ticket.dart**

```

class Ticket {
final int id;
final String title;
final String description;
final String category;
final String status;
final double latitude;
final double longitude;

Ticket({
required this.id,
required this.title,
required this.description,
required this.category,
required this.status,
required this.latitude,
required this.longitude,
});

factory Ticket.fromJson(Map<String, dynamic> json) {
return Ticket(
id: (json['id'] as num?)?.toInt() ?? 0,
title: json['title'] ?? '',
description: json['description'] ?? json['body'] ?? '',
category: json['category'] ?? 'Software',
status: json['status'] ?? 'Open',
latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
);
}

Map<String, dynamic> toJson() {
return {
'id': id,
'title': title,
'description': description,
'category': category,
'status': status,
'latitude': latitude,
'longitude': longitude,
};
}

Ticket copyWith({
int? id,
String? title,
String? description,
String? category,
String? status,
double? latitude,
double? longitude,
}) {
return Ticket(
id: id ?? this.id,
title: title ?? this.title,
description: description ?? this.description,
category: category ?? this.category,
status: status ?? this.status,
latitude: latitude ?? this.latitude,
longitude: longitude ?? this.longitude,
);
}
}

```

# **4. Services**

## **A. lib/services/api_service.dart**

File ini bertanggung jawab menghubungkan aplikasi ke REST API JSONPlaceholder.

```

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ticket.dart';

class ApiService {
static const String baseUrl =
'https://jsonplaceholder.typicode.com/posts';

Future<List<Ticket>> getTickets() async {
final response = await http.get(
Uri.parse('$baseUrl?_limit=5'),
);

if (response.statusCode == 200) {
final List data = jsonDecode(response.body);

return data.asMap().entries.map((entry) {
final index = entry.key;
final item = entry.value;

final categories = [
'Hardware',
'Software',
'Network',
];

return Ticket(
id: item['id'],
title: item['title'],
description: item['body'],
category: categories[index % 3],
status: 'Open',
latitude: -6.1754,
longitude: 106.8272,
);
}).toList();
}

throw Exception('Failed to load tickets');
}

Future<void> createTicket(Ticket ticket) async {
final response = await http.post(
Uri.parse(baseUrl),
headers: {
'Content-Type': 'application/json; charset=UTF-8',
},
body: jsonEncode({
'title': ticket.title,
'body':
'${ticket.description}\nReported by student NIM 20230801075.',
'category': ticket.category,
'status': ticket.status,
'latitude': ticket.latitude,
'longitude': ticket.longitude,
'userId': 1,
}),
);

if (response.statusCode != 201) {
throw Exception('Failed to create ticket');
}
}

Future<void> deleteTicket(int id) async {
final response = await http.delete(
Uri.parse('$baseUrl/$id'),
);

if (response.statusCode != 200 &&
response.statusCode != 204) {
throw Exception('Failed to delete ticket');
}
}
}

```

## **B. lib/services/storage_service.dart**

Untuk menyimpan daftar tiket secara persisten dalam file JSON lokal.

```

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import '../models/ticket.dart';

class StorageService {
Future<File> get _file async {
final directory = await getApplicationDocumentsDirectory();

return File('${directory.path}/tickets.json');
}

Future<List<Ticket>> loadTickets() async {
try {
final file = await _file;

if (!await file.exists()) {
return [];
}

final content = await file.readAsString();

if (content.isEmpty) return [];

final List data = jsonDecode(content);

return data
    .map((item) => Ticket.fromJson(item))
    .toList();
} catch (e) {
return [];
}
}

Future<void> saveTickets(List<Ticket> tickets) async {
final file = await _file;

final data = tickets
    .map((ticket) => ticket.toJson())
    .toList();

await file.writeAsString(
jsonEncode(data),
flush: true,
);
}
}

```

## **C. lib/services/location_service.dart**

Mengambil koordinat GPS dengan fallback apabila izin ditolak atau GPS tidak tersedia.

```

import 'package:geolocator/geolocator.dart';

class LocationService {
static const double fallbackLatitude = -6.1754;
static const double fallbackLongitude = 106.8272;

Future<Map<String, double>> getCurrentLocation() async {
try {
bool enabled =
await Geolocator.isLocationServiceEnabled();

if (!enabled) {
return _fallback();
}

LocationPermission permission =
await Geolocator.checkPermission();

if (permission == LocationPermission.denied) {
permission = await Geolocator.requestPermission();
}

if (permission == LocationPermission.denied ||
permission == LocationPermission.deniedForever) {
return _fallback();
}

final position = await Geolocator.getCurrentPosition(
locationSettings: const LocationSettings(
accuracy: LocationAccuracy.high,
timeLimit: Duration(seconds: 15),
),
);

return {
'latitude': position.latitude,
'longitude': position.longitude,
};
} catch (e) {
return _fallback();
}
}

Map<String, double> _fallback() {
return {
'latitude': fallbackLatitude,
'longitude': fallbackLongitude,
};
}
}

```

Catatan: koordinat fallback di atas adalah koordinat contoh Jakarta, bukan koordinat kampus yang sudah diverifikasi. Nanti kamu bisa menggantinya dengan koordinat kampusmu.

# **5. Pengaturan tema aplikasi**

## **lib/theme/app_theme.dart**

Mengatur warna utama hijau/teal untuk NIM ganjil, serta Light Mode dan Dark Mode.

```

import 'package:flutter/material.dart';

class AppTheme {
static ThemeData get lightTheme {
return ThemeData(
useMaterial3: true,
colorScheme: ColorScheme.fromSeed(
seedColor: Colors.teal,
brightness: Brightness.light,
),
scaffoldBackgroundColor: const Color(0xFFF4F8F7),
appBarTheme: const AppBarTheme(
backgroundColor: Colors.teal,
foregroundColor: Colors.white,
centerTitle: true,
),
cardTheme: CardThemeData(
elevation: 2,
color: Colors.white,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(16),
),
),
inputDecorationTheme: InputDecorationTheme(
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
),
),
);
}

static ThemeData get darkTheme {
return ThemeData(
useMaterial3: true,
colorScheme: ColorScheme.fromSeed(
seedColor: Colors.teal,
brightness: Brightness.dark,
),
appBarTheme: const AppBarTheme(
backgroundColor: Color(0xFF004D40),
foregroundColor: Colors.white,
centerTitle: true,
),
cardTheme: CardThemeData(
elevation: 2,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(16),
),
),
);
}
}

```

# **6. File bahasa aplikasi**

## **A. lib/l10n/app_en.arb**

Bahasa default Inggris.

```

{
"@@locale": "en",
"appTitle": "IT Support Tickets",
"welcome": "Welcome to IT Support",
"studentNim": "Student ID: 20230801075",
"enterService": "Enter IT Support",
"home": "Home",
"createReport": "Create Report",
"issueTitle": "Issue Title",
"description": "Description",
"category": "Category",
"hardware": "Hardware",
"software": "Software",
"network": "Network",
"open": "Open",
"inProgress": "In Progress",
"resolved": "Resolved",
"delete": "Delete",
"detail": "Ticket Detail",
"location": "Location",
"takeLocation": "Get Current Location",
"saveReport": "Submit Report",
"reportSummary": "Report Summary",
"settings": "Settings",
"language": "Language",
"english": "English",
"indonesian": "Indonesian",
"darkMode": "Dark Mode",
"lightMode": "Light Mode",
"profile": "Reporter Profile",
"totalTickets": "Total Tickets",
"noTickets": "No tickets available",
"updateStatus": "Update Status",
"cancel": "Cancel",
"save": "Save",
"ticketCreated": "Ticket created successfully",
"ticketDeleted": "Ticket deleted successfully",
"statusUpdated": "Status updated successfully",
"requiredField": "This field cannot be empty",
"loading": "Loading...",
"latitude": "Latitude",
"longitude": "Longitude",
"selectCategory": "Select Category",
"confirmDelete": "Are you sure you want to delete this ticket?",
"yes": "Yes",
"no": "No",
"summaryOpen": "Open Tickets",
"summaryProgress": "In Progress Tickets",
"summaryResolved": "Resolved Tickets",
"noDescription": "No description",
"campusLocation": "Campus / Laboratory Location"
}

```

## **B. lib/l10n/app_id.arb**

Bahasa Indonesia.

```

{
"@@locale": "id",
"appTitle": "Tiket IT Support",
"welcome": "Selamat Datang di IT Support",
"studentNim": "NIM Mahasiswa: 20230801075",
"enterService": "Masuk Layanan IT Support",
"home": "Beranda",
"createReport": "Buat Laporan",
"issueTitle": "Judul Kendala",
"description": "Deskripsi",
"category": "Kategori",
"hardware": "Perangkat Keras",
"software": "Perangkat Lunak",
"network": "Jaringan",
"open": "Terbuka",
"inProgress": "Sedang Diproses",
"resolved": "Selesai",
"delete": "Hapus",
"detail": "Detail Tiket",
"location": "Lokasi",
"takeLocation": "Ambil Lokasi Sekarang",
"saveReport": "Kirim Laporan",
"reportSummary": "Ringkasan Laporan",
"settings": "Pengaturan",
"language": "Bahasa",
"english": "Inggris",
"indonesian": "Indonesia",
"darkMode": "Mode Gelap",
"lightMode": "Mode Terang",
"profile": "Profil Pelapor",
"totalTickets": "Total Tiket",
"noTickets": "Belum ada tiket",
"updateStatus": "Ubah Status",
"cancel": "Batal",
"save": "Simpan",
"ticketCreated": "Tiket berhasil dibuat",
"ticketDeleted": "Tiket berhasil dihapus",
"statusUpdated": "Status berhasil diperbarui",
"requiredField": "Kolom ini tidak boleh kosong",
"loading": "Memuat...",
"latitude": "Garis Lintang",
"longitude": "Garis Bujur",
"selectCategory": "Pilih Kategori",
"confirmDelete": "Apakah kamu yakin ingin menghapus tiket ini?",
"yes": "Ya",
"no": "Tidak",
"summaryOpen": "Tiket Terbuka",
"summaryProgress": "Tiket Diproses",
"summaryResolved": "Tiket Selesai",
"noDescription": "Tidak ada deskripsi",
"campusLocation": "Lokasi Kampus / Laboratorium"
}

```

# **7. Widget kartu tiket**

## **lib/widgets/ticket_card.dart**

Widget ini menampilkan tiket dalam bentuk ListView dengan badge status dan tombol hapus.

```

import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../l10n/app_localizations.dart';

class TicketCard extends StatelessWidget {
final Ticket ticket;
final VoidCallback onTap;
final VoidCallback onDelete;

const TicketCard({
super.key,
required this.ticket,
required this.onTap,
required this.onDelete,
});

Color get statusColor {
switch (ticket.status) {
case 'In Progress':
return Colors.orange;
case 'Resolved':
return Colors.green;
default:
return Colors.red;
}
}

@override
Widget build(BuildContext context) {
final lang = AppLocalizations.of(context)!;

String statusText;

switch (ticket.status) {
case 'In Progress':
statusText = lang.inProgress;
break;
case 'Resolved':
statusText = lang.resolved;
break;
default:
statusText = lang.open;
}

return Card(
margin: const EdgeInsets.symmetric(
horizontal: 12,
vertical: 7,
),
child: InkWell(
onTap: onTap,
borderRadius: BorderRadius.circular(16),
child: Padding(
padding: const EdgeInsets.all(15),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Expanded(
child: Text(
ticket.title,
maxLines: 2,
overflow: TextOverflow.ellipsis,
style: Theme.of(context)
    .textTheme
    .titleMedium
    ?.copyWith(fontWeight: FontWeight.bold),
),
),
IconButton(
onPressed: onDelete,
tooltip: lang.delete,
icon: const Icon(
Icons.delete_outline,
color: Colors.red,
),
),
],
),
const SizedBox(height: 8),
Text(
ticket.description,
maxLines: 2,
overflow: TextOverflow.ellipsis,
),
const SizedBox(height: 12),
Row(
children: [
Chip(
label: Text(ticket.category),
avatar: const Icon(
Icons.category,
size: 16,
),
),
const Spacer(),
Container(
padding: const EdgeInsets.symmetric(
horizontal: 12,
vertical: 6,
),
decoration: BoxDecoration(
color: statusColor.withAlpha(30),
borderRadius: BorderRadius.circular(20),
),
child: Text(
statusText,
style: TextStyle(
color: statusColor,
fontWeight: FontWeight.bold,
),
),
),
],
),
Text(
'Ticket ID: ${ticket.id}',
style: Theme.of(context).textTheme.bodySmall,
),
],
),
),
),
);
}
}

```

# **8. Halaman Splash / Onboarding**

## **lib/screens/splash_screen.dart**

Halaman pertama yang muncul saat aplikasi dibuka.

```

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class SplashScreen extends StatelessWidget {
final VoidCallback onEnter;

const SplashScreen({
super.key,
required this.onEnter,
});

@override
Widget build(BuildContext context) {
final lang = AppLocalizations.of(context)!;

return Scaffold(
body: Container(
width: double.infinity,
decoration: const BoxDecoration(
gradient: LinearGradient(
colors: [
Color(0xFF009688),
Color(0xFF004D40),
],
begin: Alignment.topCenter,
end: Alignment.bottomCenter,
),
),
child: SafeArea(
child: Center(
child: Padding(
padding: const EdgeInsets.all(28),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Icon(
Icons.support_agent,
size: 110,
color: Colors.white,
),
const SizedBox(height: 25),
const Text(
'IT SUPPORT TICKETING',
textAlign: TextAlign.center,
style: TextStyle(
color: Colors.white,
fontSize: 27,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 12),
Text(
lang.welcome,
style: const TextStyle(
color: Colors.white,
fontSize: 17,
),
),
const SizedBox(height: 25),
Text(
lang.studentNim,
style: const TextStyle(
color: Colors.white,
fontSize: 16,
),
),
const SizedBox(height: 45),
SizedBox(
width: double.infinity,
height: 52,
child: ElevatedButton(
onPressed: onEnter,
style: ElevatedButton.styleFrom(
backgroundColor: Colors.white,
foregroundColor: Colors.teal,
),
child: Text(
lang.enterService,
style: const TextStyle(
fontWeight: FontWeight.bold,
),
),
),
),
],
),
),
),
),
),
);
}
}

```

# **9. Halaman utama daftar tiket**

## **lib/screens/home_screen.dart**

Menampilkan semua tiket menggunakan ListView, termasuk tombol detail dan hapus.

```

import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../widgets/ticket_card.dart';
import '../l10n/app_localizations.dart';

class HomeScreen extends StatelessWidget {
final List<Ticket> tickets;
final Function(Ticket) onDetail;
final Function(Ticket) onDelete;

const HomeScreen({
super.key,
required this.tickets,
required this.onDetail,
required this.onDelete,
});

@override
Widget build(BuildContext context) {
final lang = AppLocalizations.of(context)!;

return Scaffold(
body: tickets.isEmpty
? Center(child: Text(lang.noTickets))
    : ListView.builder(
padding: const EdgeInsets.only(top: 10, bottom: 20),
itemCount: tickets.length,
itemBuilder: (context, index) {
final ticket = tickets[index];

return TicketCard(
ticket: ticket,
onTap: () => onDetail(ticket),
onDelete: () => onDelete(ticket),
);
},
),
);
}
}

```

# **10. Halaman buat laporan baru**

## **lib/screens/create_ticket_screen.dart**

Halaman ini mempunyai:

- Input judul masalah.
- Input deskripsi.
- Pilihan Hardware, Software, Network.
- Tombol mengambil lokasi GPS.
- Validasi input.
- Tombol submit.

```

import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../services/location_service.dart';
import '../l10n/app_localizations.dart';

class CreateTicketScreen extends StatefulWidget {
final Function(Ticket) onSubmit;

const CreateTicketScreen({
super.key,
required this.onSubmit,
});

@override
State<CreateTicketScreen> createState() =>
_CreateTicketScreenState();
}

class _CreateTicketScreenState
extends State<CreateTicketScreen> {
final _formKey = GlobalKey<FormState>();

final _titleController = TextEditingController();
final _descriptionController = TextEditingController();

String _category = 'Hardware';

double _latitude = LocationService.fallbackLatitude;
double _longitude = LocationService.fallbackLongitude;

bool _locationLoading = false;
bool _submitting = false;
bool _locationTaken = false;

final LocationService _locationService = LocationService();

Future<void> _getLocation() async {
setState(() => _locationLoading = true);

final result =
await _locationService.getCurrentLocation();

if (!mounted) return;

setState(() {
_latitude = result['latitude']!;
_longitude = result['longitude']!;
_locationLoading = false;
_locationTaken = true;
});

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Location obtained')),
);
}

Future<void> _submit() async {
if (!_formKey.currentState!.validate()) return;

setState(() => _submitting = true);

final ticket = Ticket(
id: 0,
title: _titleController.text.trim(),
description:
'${_descriptionController.text.trim()}\nReported by student NIM 20230801075.',
category: _category,
status: 'Open',
latitude: _latitude,
longitude: _longitude,
);

try {
await widget.onSubmit(ticket);

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
AppLocalizations.of(context)!.ticketCreated,
),
),
);

_titleController.clear();
_descriptionController.clear();

setState(() {
_category = 'Hardware';
_locationTaken = false;
_latitude = LocationService.fallbackLatitude;
_longitude = LocationService.fallbackLongitude;
});
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Error: $e')),
);
} finally {
if (mounted) {
setState(() => _submitting = false);
}
}
}

@override
void dispose() {
_titleController.dispose();
_descriptionController.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
final lang = AppLocalizations.of(context)!;

return Scaffold(
body: SingleChildScrollView(
padding: const EdgeInsets.all(18),
child: Form(
key: _formKey,
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
lang.createReport,
style: Theme.of(context).textTheme.headlineSmall,
),
const SizedBox(height: 20),

TextFormField(
controller: _titleController,
decoration: InputDecoration(
labelText: lang.issueTitle,
prefixIcon: const Icon(Icons.title),
),
validator: (value) {
if (value == null || value.trim().isEmpty) {
return lang.requiredField;
}
return null;
},
),

const SizedBox(height: 18),

TextFormField(
controller: _descriptionController,
maxLines: 4,
decoration: InputDecoration(
labelText: lang.description,
prefixIcon: const Icon(Icons.description),
alignLabelWithHint: true,
),
validator: (value) {
if (value == null || value.trim().isEmpty) {
return lang.requiredField;
}
return null;
},
),

const SizedBox(height: 18),

DropdownButtonFormField<String>(
value: _category,
decoration: InputDecoration(
labelText: lang.category,
prefixIcon: const Icon(Icons.category),
),
items: [
DropdownMenuItem(
value: 'Hardware',
child: Text(lang.hardware),
),
DropdownMenuItem(
value: 'Software',
child: Text(lang.software),
),
DropdownMenuItem(
value: 'Network',
child: Text(lang.network),
),
],
onChanged: (value) {
if (value != null) {
setState(() => _category = value);
}
},
),

const SizedBox(height: 20),

SizedBox(
width: double.infinity,
child: OutlinedButton.icon(
onPressed:
_locationLoading ? null : _getLocation,
icon: const Icon(Icons.location_on),
label: Text(
_locationLoading
? lang.loading
    : lang.takeLocation,
),
),
),

const SizedBox(height: 12),

Card(
child: Padding(
padding: const EdgeInsets.all(14),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(lang.location),
const SizedBox(height: 8),
Text(
'${lang.latitude}: $_latitude',
),
Text(
'${lang.longitude}: $_longitude',
),
const SizedBox(height: 5),
Text(
_locationTaken
? 'GPS location obtained'
    : 'Fallback / default location',
style: Theme.of(context)
    .textTheme.bodySmall,
),
],
),
),
),

const SizedBox(height: 24),

SizedBox(
width: double.infinity,
height: 50,
child: ElevatedButton.icon(
onPressed: _submitting ? null : _submit,
icon: const Icon(Icons.send),
label: Text(
_submitting
? lang.loading
    : lang.saveReport,
),
),
),
],
),
),
),
);
}
}

```

# **11. Halaman detail dan update status**

## **lib/screens/detail_ticket_screen.dart**

```

import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../l10n/app_localizations.dart';

class DetailTicketScreen extends StatefulWidget {
final Ticket ticket;
final Function(String) onUpdateStatus;

const DetailTicketScreen({
super.key,
required this.ticket,
required this.onUpdateStatus,
});

@override
State<DetailTicketScreen> createState() =>
_DetailTicketScreenState();
}

class _DetailTicketScreenState
extends State<DetailTicketScreen> {
late String _status;
bool _updating = false;

@override
void initState() {
super.initState();
_status = widget.ticket.status;
}

String _statusLabel(AppLocalizations lang) {
switch (_status) {
case 'In Progress':
return lang.inProgress;
case 'Resolved':
return lang.resolved;
default:
return lang.open;
}
}

Color _statusColor() {
switch (_status) {
case 'In Progress':
return Colors.orange;
case 'Resolved':
return Colors.green;
default:
return Colors.red;
}
}

Future<void> _update() async {
setState(() => _updating = true);

try {
await widget.onUpdateStatus(_status);

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
AppLocalizations.of(context)!.statusUpdated,
),
),
);

Navigator.pop(context);
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Error: $e')),
);
} finally {
if (mounted) {
setState(() => _updating = false);
}
}
}

@override
Widget build(BuildContext context) {
final lang = AppLocalizations.of(context)!;
final ticket = widget.ticket;

return Scaffold(
appBar: AppBar(
title: Text(lang.detail),
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(18),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
ticket.title,
style: Theme.of(context).textTheme.headlineSmall,
),

const SizedBox(height: 15),

Chip(
label: Text(ticket.category),
avatar: const Icon(Icons.category),
),

const SizedBox(height: 15),

Text(
lang.description,
style: const TextStyle(
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 8),

Text(ticket.description),

const SizedBox(height: 25),

Text(
lang.location,
style: const TextStyle(
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 10),

Card(
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('${lang.latitude}: ${ticket.latitude}'),
const SizedBox(height: 8),
Text('${lang.longitude}: ${ticket.longitude}'),
],
),
),
),

const SizedBox(height: 25),

Text(
lang.updateStatus,
style: const TextStyle(
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 12),

Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: _statusColor().withAlpha(25),
borderRadius: BorderRadius.circular(12),
),
child: Row(
children: [
Icon(
Icons.circle,
color: _statusColor(),
size: 14,
),
const SizedBox(width: 10),
Text(
_statusLabel(lang),
style: TextStyle(
color: _statusColor(),
fontWeight: FontWeight.bold,
),
),
],
),
),

const SizedBox(height: 15),

DropdownButtonFormField<String>(
value: _status,
decoration: InputDecoration(
labelText: lang.updateStatus,
),
items: [
DropdownMenuItem(
value: 'Open',
child: Text(lang.open),
),
DropdownMenuItem(
value: 'In Progress',
child: Text(lang.inProgress),
),
DropdownMenuItem(
value: 'Resolved',
child: Text(lang.resolved),
),
],
onChanged: (value) {
if (value != null) {
setState(() => _status = value);
}
},
),

const SizedBox(height: 25),

SizedBox(
width: double.infinity,
height: 50,
child: ElevatedButton(
onPressed: _updating ? null : _update,
child: Text(
_updating ? lang.loading : lang.save,
),
),
),
],
),
),
);
}
}

```

# **12. Halaman ringkasan dan pengaturan**

## **lib/screens/summary_screen.dart**

Halaman ini menampilkan jumlah tiket berdasarkan status, profil mahasiswa, dan pengaturan bahasa.

```

import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../l10n/app_localizations.dart';

class SummaryScreen extends StatelessWidget {
final List<Ticket> tickets;
final Locale locale;
final Function(Locale) onLanguageChanged;

const SummaryScreen({
super.key,
required this.tickets,
required this.locale,
required this.onLanguageChanged,
});

int countStatus(String status) {
return tickets.where((t) => t.status == status).length;
}

Widget summaryCard(
BuildContext context,
String title,
int count,
Color color,
IconData icon,
) {
return Card(
child: Padding(
padding: const EdgeInsets.all(18),
child: Row(
children: [
CircleAvatar(
backgroundColor: color.withAlpha(30),
child: Icon(icon, color: color),
),
const SizedBox(width: 16),
Expanded(
child: Text(
title,
style: const TextStyle(
fontWeight: FontWeight.w600,
),
),
),
Text(
'$count',
style: TextStyle(
color: color,
fontSize: 25,
fontWeight: FontWeight.bold,
),
),
],
),
),
);
}

@override
Widget build(BuildContext context) {
final lang = AppLocalizations.of(context)!;

return Scaffold(
body: ListView(
padding: const EdgeInsets.all(16),
children: [
Text(
lang.reportSummary,
style: Theme.of(context).textTheme.headlineSmall,
),

const SizedBox(height: 15),

summaryCard(
context,
lang.totalTickets,
tickets.length,
Colors.teal,
Icons.confirmation_number,
),

summaryCard(
context,
lang.summaryOpen,
countStatus('Open'),
Colors.red,
Icons.lock_open,
),

summaryCard(
context,
lang.summaryProgress,
countStatus('In Progress'),
Colors.orange,
Icons.pending_actions,
),

summaryCard(
context,
lang.summaryResolved,
countStatus('Resolved'),
Colors.green,
Icons.check_circle,
),

const SizedBox(height: 25),

Text(
lang.profile,
style: Theme.of(context).textTheme.titleLarge,
),

Card(
child: ListTile(
leading: const CircleAvatar(
child: Icon(Icons.person),
),
title: const Text('Student'),
subtitle: const Text('NIM: 20230801075'),
),
),

const SizedBox(height: 25),

Text(
lang.settings,
style: Theme.of(context).textTheme.titleLarge,
),

const SizedBox(height: 10),

Card(
child: ListTile(
leading: const Icon(Icons.language),
title: Text(lang.language),
trailing: DropdownButton<Locale>(
value: locale,
underline: const SizedBox(),
items: [
DropdownMenuItem(
value: const Locale('en'),
child: Text(lang.english),
),
DropdownMenuItem(
value: const Locale('id'),
child: Text(lang.indonesian),
),
],
onChanged: (value) {
if (value != null) {
onLanguageChanged(value);
}
},
),
),
),

const SizedBox(height: 15),

Card(
child: ListTile(
leading: const Icon(Icons.info_outline),
title: Text(lang.appTitle),
subtitle: const Text(
'Version 1.0.0\nStudent NIM: 20230801075',
),
),
),
],
),
);
}
}

```

# **13. Halaman navigasi dan pengelolaan tiket**

## **lib/screens/ticket_shell.dart**

Buat file baru bernama `ticket_shell.dart` di folder `screens`.

File ini menghubungkan Home, Create Report, Summary, Detail, serta pengelolaan data.

```

import 'package:flutter/material.dart';

import '../models/ticket.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../l10n/app_localizations.dart';

import 'home_screen.dart';
import 'create_ticket_screen.dart';
import 'detail_ticket_screen.dart';
import 'summary_screen.dart';

class TicketShell extends StatefulWidget {
final List<Ticket> initialTickets;
final Locale locale;
final Function(Locale) onLanguageChanged;
final bool isDark;
final VoidCallback onThemeChanged;

const TicketShell({
super.key,
required this.initialTickets,
required this.locale,
required this.onLanguageChanged,
required this.isDark,
required this.onThemeChanged,
});

@override
State<TicketShell> createState() => _TicketShellState();
}

class _TicketShellState extends State<TicketShell> {
late List<Ticket> _tickets;

final ApiService _api = ApiService();
final StorageService _storage = StorageService();

int _currentIndex = 0;

@override
void initState() {
super.initState();
_tickets = List.from(widget.initialTickets);
}

Future<void> _save() async {
await _storage.saveTickets(_tickets);
}

Future<void> _createTicket(Ticket ticket) async {
final newId = _tickets.isEmpty
? 6
    : _tickets.map((t) => t.id).reduce(
(a, b) => a > b ? a : b,
) + 1;

final newTicket = ticket.copyWith(id: newId);

await _api.createTicket(newTicket);

if (!mounted) return;

setState(() {
_tickets.insert(0, newTicket);
});

await _save();
}

Future<void> _deleteTicket(Ticket ticket) async {
final lang = AppLocalizations.of(context)!;

final confirmed = await showDialog<bool>(
context: context,
builder: (dialogContext) {
return AlertDialog(
title: Text(lang.delete),
content: Text(lang.confirmDelete),
actions: [
TextButton(
onPressed: () =>
Navigator.pop(dialogContext, false),
child: Text(lang.no),
),
TextButton(
onPressed: () =>
Navigator.pop(dialogContext, true),
child: Text(lang.yes),
),
],
);
},
);

if (confirmed != true) return;

try {
await _api.deleteTicket(ticket.id);

if (!mounted) return;

setState(() {
_tickets.removeWhere((t) => t.id == ticket.id);
});

await _save();

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text(lang.ticketDeleted)),
);
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Delete failed: $e')),
);
}
}

Future<void> _updateStatus(
Ticket ticket,
String status,
) async {
final index = _tickets.indexWhere(
(t) => t.id == ticket.id,
);

if (index == -1) return;

setState(() {
_tickets[index] = ticket.copyWith(status: status);
});

await _save();
}

void _openDetail(Ticket ticket) {
Navigator.push(
context,
MaterialPageRoute(
builder: (_) => DetailTicketScreen(
ticket: ticket,
onUpdateStatus: (status) async {
await _updateStatus(ticket, status);
},
),
),
);
}

@override
Widget build(BuildContext context) {
final lang = AppLocalizations.of(context)!;

final pages = [
HomeScreen(
tickets: _tickets,
onDetail: _openDetail,
onDelete: _deleteTicket,
),

CreateTicketScreen(
onSubmit: _createTicket,
),

SummaryScreen(
tickets: _tickets,
locale: widget.locale,
onLanguageChanged: widget.onLanguageChanged,
),
];

return Scaffold(
appBar: AppBar(
title: Text('20230801075 - ${lang.appTitle}'),
actions: [
IconButton(
tooltip: widget.isDark
? lang.lightMode
    : lang.darkMode,
onPressed: widget.onThemeChanged,
icon: Icon(
widget.isDark
? Icons.light_mode
    : Icons.dark_mode,
),
),
],
),

body: IndexedStack(
index: _currentIndex,
children: pages,
),

bottomNavigationBar: NavigationBar(
selectedIndex: _currentIndex,
onDestinationSelected: (index) {
setState(() => _currentIndex = index);
},
destinations: [
NavigationDestination(
icon: const Icon(Icons.home_outlined),
selectedIcon: const Icon(Icons.home),
label: lang.home,
),
NavigationDestination(
icon: const Icon(Icons.add_circle_outline),
selectedIcon: const Icon(Icons.add_circle),
label: lang.createReport,
),
NavigationDestination(
icon: const Icon(Icons.analytics_outlined),
selectedIcon: const Icon(Icons.analytics),
label: lang.reportSummary,
),
],
),
);
}
}

```

# **14. Program utama aplikasi**

## **lib/main.dart**

Ini adalah file utama yang menghubungkan semua komponen aplikasi.

Fungsinya:

- Memuat data lokal terlebih dahulu.
- Jika data lokal kosong, mengambil data dari API.
- Mengatur bahasa Inggris sebagai default.
- Mengatur Light/Dark Mode.
- Menampilkan Splash Screen.
- Membuka halaman utama.

```

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'models/ticket.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';

import 'screens/splash_screen.dart';
import 'screens/ticket_shell.dart';

import 'theme/app_theme.dart';
import 'l10n/app_localizations.dart';

void main() {
WidgetsFlutterBinding.ensureInitialized();
runApp(const MyApp());
}

class MyApp extends StatefulWidget {
const MyApp({super.key});

@override
State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
Locale _locale = const Locale('en');
bool _isDark = false;
bool _loading = true;

List<Ticket> _tickets = [];

final ApiService _api = ApiService();
final StorageService _storage = StorageService();

@override
void initState() {
super.initState();
_loadInitialData();
}

Future<void> _loadInitialData() async {
List<Ticket> data = await _storage.loadTickets();

if (data.isEmpty) {
try {
data = await _api.getTickets();
await _storage.saveTickets(data);
} catch (e) {
debugPrint('API error: $e');
}
}

if (!mounted) return;

setState(() {
_tickets = data;
_loading = false;
});
}

void _changeLanguage(Locale locale) {
setState(() {
_locale = locale;
});
}

void _toggleTheme() {
setState(() {
_isDark = !_isDark;
});
}

@override
Widget build(BuildContext context) {
return MaterialApp(
debugShowCheckedModeBanner: false,

title: 'IT Support Tickets',

theme: AppTheme.lightTheme,
darkTheme: AppTheme.darkTheme,

themeMode: _isDark
? ThemeMode.dark
    : ThemeMode.light,

locale: _locale,

supportedLocales:
AppLocalizations.supportedLocales,

localizationsDelegates: const [
AppLocalizations.delegate,
GlobalMaterialLocalizations.delegate,
GlobalWidgetsLocalizations.delegate,
GlobalCupertinoLocalizations.delegate,
],

home: Builder(
builder: (context) {
return SplashScreen(
onEnter: () {
if (_loading) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Loading tickets, please wait...'),
),
);
return;
}

Navigator.push(
context,
MaterialPageRoute(
builder: (_) => TicketShell(
initialTickets: _tickets,
locale: _locale,
onLanguageChanged: _changeLanguage,
isDark: _isDark,
onThemeChanged: _toggleTheme,
),
),
);
},
);
},
),
);
}
}

```

**Catatan implementasi:** JSONPlaceholder merupakan API simulasi. Data POST tidak benar-benar tersimpan di server, sehingga data lokal tetap menjadi sumber penyimpanan utama. Perubahan status juga disimpan di Local JSON.

# **15. Generate file localization**

Setelah file ARB selesai dibuat, jalankan:

```
flutter pub get
```

Kemudian:

```
flutter gen-l10n
```

Flutter akan membuat generated localization class secara otomatis.

Jangan membuat `app_localizations.dart` secara manual.

# **16. Perbaikan kecil pada TicketShell**

Sebelum pengujian, ada penyesuaian agar ikon tema dan pilihan bahasa langsung berubah saat tombol ditekan.

Di `ticket_shell.dart`, tambahkan dua variabel berikut di dalam `_TicketShellState`:

```
late Locale _locale;
late bool _isDark;
```

Kemudian ubah `initState()` menjadi:

```
@override
void initState() {
super.initState();
_tickets = List.from(widget.initialTickets);
_locale = widget.locale;
_isDark = widget.isDark;
}
```

Pada `SummaryScreen` yang dipanggil di dalam `pages`, ubah menjadi:

```
SummaryScreen(
tickets: _tickets,
locale: _locale,
onLanguageChanged: (locale) {
setState(() => _locale = locale);
widget.onLanguageChanged(locale);
},
),
```

Pada `IconButton` di AppBar, gunakan:

```
onPressed: () {
setState(() => _isDark = !_isDark);
widget.onThemeChanged();
},
icon: Icon(
_isDark ? Icons.light_mode : Icons.dark_mode,
),
```

Dengan begitu, tampilan tombol dan pilihan bahasa ikut diperbarui.

**Satu penyesuaian lagi:** pada `api_service.dart`, ubah bagian:

```
'body':
'${ticket.description}\nReported by student NIM 20230801075.',
```

Menjadi:

```
'body': ticket.description,
```

Karena NIM sudah ditambahkan pada deskripsi tiket di halaman Create Report. Jadi NIM tidak perlu ditulis dua kali.

# **17. Pengujian aplikasi**

Sekarang kita buat tiga file pengujian sesuai ketentuan tugas.

## **A. test/ticket_test.dart**

Pengujian Unit Test Model `Ticket.fromJson()`.

```

import 'package:flutter_test/flutter_test.dart';
import 'package:it_support_ticketing/models/ticket.dart';

void main() {
group('Ticket Model Test', () {
test('Ticket.fromJson converts JSON correctly', () {
final json = {
'id': 1,
'title': 'Computer Cannot Turn On',
'body': 'Computer in Lab 2 is broken',
'category': 'Hardware',
'status': 'Open',
'latitude': -6.1754,
'longitude': 106.8272,
};

final ticket = Ticket.fromJson(json);

expect(ticket.id, 1);
expect(ticket.title, 'Computer Cannot Turn On');
expect(ticket.description, 'Computer in Lab 2 is broken');
expect(ticket.category, 'Hardware');
expect(ticket.status, 'Open');
expect(ticket.latitude, -6.1754);
expect(ticket.longitude, 106.8272);
});

test('Ticket.toJson converts object correctly', () {
final ticket = Ticket(
id: 2,
title: 'Internet Problem',
description: 'WiFi disconnected',
category: 'Network',
status: 'In Progress',
latitude: -6.2,
longitude: 106.8,
);

final json = ticket.toJson();

expect(json['id'], 2);
expect(json['title'], 'Internet Problem');
expect(json['category'], 'Network');
expect(json['status'], 'In Progress');
});
});
}

```

## **B. Tambahkan fungsi rekap status**

Agar fungsi rekap dapat diuji secara terpisah, tambahkan kode berikut di bagian paling bawah `lib/models/ticket.dart`:

```
int countTicketsByStatus(
List<Ticket> tickets,
String status,
) {
return tickets.where((ticket) => ticket.status == status).length;
}
```

Lalu di `summary_screen.dart`, ubah fungsi `countStatus` menjadi:

```
int countStatus(String status) {
return countTicketsByStatus(tickets, status);
}
```

## **C. test/summary_test.dart**

Pengujian jumlah tiket berdasarkan masing-masing status.

```

import 'package:flutter_test/flutter_test.dart';
import 'package:it_support_ticketing/models/ticket.dart';

void main() {
group('Ticket Summary Test', () {
final tickets = [
Ticket(
id: 1,
title: 'PC Error',
description: 'Broken PC',
category: 'Hardware',
status: 'Open',
latitude: 0,
longitude: 0,
),
Ticket(
id: 2,
title: 'WiFi Error',
description: 'No Internet',
category: 'Network',
status: 'In Progress',
latitude: 0,
longitude: 0,
),
Ticket(
id: 3,
title: 'App Error',
description: 'Application fixed',
category: 'Software',
status: 'Resolved',
latitude: 0,
longitude: 0,
),
Ticket(
id: 4,
title: 'Printer Error',
description: 'Printer not working',
category: 'Hardware',
status: 'Open',
latitude: 0,
longitude: 0,
),
];

test('Count Open tickets', () {
expect(countTicketsByStatus(tickets, 'Open'), 2);
});

test('Count In Progress tickets', () {
expect(
countTicketsByStatus(tickets, 'In Progress'),
1,
);
});

test('Count Resolved tickets', () {
expect(
countTicketsByStatus(tickets, 'Resolved'),
1,
);
});

test('Count all tickets', () {
expect(tickets.length, 4);
});
});
}

```

## **D. test/widget_test.dart**

Pengujian Widget untuk memastikan:

- Judul AppBar memuat NIM.
- Badge status Open muncul.
- Badge status In Progress muncul.
- Badge status Resolved muncul.

```

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:it_support_ticketing/models/ticket.dart';
import 'package:it_support_ticketing/screens/ticket_shell.dart';
import 'package:it_support_ticketing/l10n/app_localizations.dart';

void main() {
testWidgets('AppBar contains student NIM', (tester) async {
await tester.pumpWidget(
MaterialApp(
locale: const Locale('en'),
supportedLocales: AppLocalizations.supportedLocales,
localizationsDelegates: const [
AppLocalizations.delegate,
GlobalMaterialLocalizations.delegate,
GlobalWidgetsLocalizations.delegate,
GlobalCupertinoLocalizations.delegate,
],
home: TicketShell(
initialTickets: [
Ticket(
id: 1,
title: 'Computer Error',
description: 'Computer is broken',
category: 'Hardware',
status: 'Open',
latitude: 0,
longitude: 0,
),
],
locale: const Locale('en'),
onLanguageChanged: (_) {},
isDark: false,
onThemeChanged: () {},
),
),
);

await tester.pumpAndSettle();

expect(
find.text('20230801075 - IT Support Tickets'),
findsOneWidget,
);
});

testWidgets('Ticket status badges are displayed', (tester) async {
final tickets = [
Ticket(
id: 1,
title: 'Hardware Problem',
description: 'PC problem',
category: 'Hardware',
status: 'Open',
latitude: 0,
longitude: 0,
),
Ticket(
id: 2,
title: 'Network Problem',
description: 'WiFi problem',
category: 'Network',
status: 'In Progress',
latitude: 0,
longitude: 0,
),
Ticket(
id: 3,
title: 'Software Problem',
description: 'Application problem',
category: 'Software',
status: 'Resolved',
latitude: 0,
longitude: 0,
),
];

await tester.pumpWidget(
MaterialApp(
locale: const Locale('en'),
supportedLocales: AppLocalizations.supportedLocales,
localizationsDelegates: const [
AppLocalizations.delegate,
GlobalMaterialLocalizations.delegate,
GlobalWidgetsLocalizations.delegate,
GlobalCupertinoLocalizations.delegate,
],
home: TicketShell(
initialTickets: tickets,
locale: const Locale('en'),
onLanguageChanged: (_) {},
isDark: false,
onThemeChanged: () {},
),
),
);

await tester.pumpAndSettle();

expect(find.text('Open'), findsOneWidget);

expect(find.text('In Progress'), findsOneWidget);

expect(find.text('Resolved'), findsOneWidget);
});
}

```

# **18. Tambahan indikator loading pada Splash Screen**

Supaya pengguna mengetahui bahwa data laporan sedang dimuat, kita tambahkan indikator loading.

Di `splash_screen.dart`, tambahkan properti:

```
final bool isLoading;
```

Di constructor tambahkan:

```
this.isLoading = false,
```

Kemudian di dalam `Column`, setelah bagian NIM, tambahkan:

```
if (isLoading) ...[
const SizedBox(height: 20),
const CircularProgressIndicator(
color: Colors.white,
),
const SizedBox(height: 10),
Text(
lang.loading,
style: const TextStyle(color: Colors.white),
),
],
```

Ubah tombol menjadi:

```
onPressed: isLoading ? null : onEnter,
```

Terakhir, pada pemanggilan `SplashScreen` di `main.dart`, tambahkan:

```
isLoading: _loading,
```

Dengan begitu, aplikasi menampilkan loading saat mengambil data awal dari API.

# **19. Menjalankan aplikasi**

Setelah semua file selesai dimasukkan, ikuti urutan perintah berikut.

Buka Terminal Android Studio.

**Langkah 1 — Instal dependencies**

```
flutter pub get
```

**Langkah 2 — Generate localization**

```
flutter gen-l10n
```

**Langkah 3 — Periksa konfigurasi Flutter**

```
flutter doctor
```

**Langkah 4 — Periksa perangkat**

```
flutter devices
```

Pastikan emulator Android muncul.

**Langkah 5 — Jalankan aplikasi**

```
flutter run
```

Hasil yang diharapkan

Aplikasi menampilkan halaman Splash dengan identitas NIM 20230801075.

# **20. Menjalankan seluruh pengujian**

Jalankan:

```
flutter test
```

Hasil yang diharapkan kurang lebih:

```
00:00 +1: Ticket Model Test
00:00 +2: Ticket.toJson converts object correctly
00:00 +3: Count Open tickets
00:00 +4: Count In Progress tickets
00:00 +5: Count Resolved tickets
00:00 +6: AppBar contains student NIM
00:00 +7: Ticket status badges are displayed

All tests passed!
```

Itu merupakan contoh format hasil yang diharapkan, bukan hasil pengujian yang sudah dijalankan.

Ambil screenshot terminal setelah pengujian benar-benar berhasil untuk dimasukkan ke README.

# **21. Build APK release**

Jika aplikasi sudah berjalan dan pengujian lolos, jalankan:

```
flutter build apk --release
```

Tunggu sampai proses selesai.

Output APK

File APK akan berada di:

```
build/app/outputs/flutter-apk/app-release.apk
```

Kamu bisa menyalin APK tersebut ke folder `release/` di project.

Contoh struktur:

```
it_support_ticketing/
│
├── release/
│   └── app-release.apk
│
├── lib/
├── test/
├── android/
└── pubspec.yaml
```

Untuk memasang APK di HP, pindahkan file tersebut ke HP Android kemudian instal. Jika diminta, izinkan instalasi dari sumber tidak dikenal.

# **22. README.md untuk laporan GitHub**

Buat file `README.md` di folder utama project.

Isi dengan:

````

# IT Support Ticketing Application

## Student Information

- Student NIM: 20230801075
- NIM Category: Odd
- Application: IT Support Ticketing
- Framework: Flutter
- Programming Language: Dart

## Application Description

IT Support Ticketing is a mobile application
for reporting IT problems in a campus environment.

The application supports three categories:
- Hardware
- Software
- Network

## Main Features

1. Splash / Onboarding
2. Ticket List
3. Create New Report
4. Ticket Detail and Status Update
5. Report Summary and Settings

## Technical Features

- REST API GET, POST, DELETE
- Local JSON Storage
- Geolocator / GPS
- English and Indonesian Localization
- Light and Dark Mode
- ListView Layout
- Material Design 3

## API Endpoints

GET:
https://jsonplaceholder.typicode.com/posts?_limit=5

POST:
https://jsonplaceholder.typicode.com/posts

DELETE:
https://jsonplaceholder.typicode.com/posts/1

## Student NIM Requirement

Student NIM: 20230801075

NIM is included in the POST report description.

## Installation

Run:

```bash
flutter pub get
flutter gen-l10n
flutter run
```

## Testing

Execute:

```bash
flutter test
```

### Testing Screenshot

Insert terminal screenshot here:

![Flutter Test Result](screenshots/flutter_test.png)

## Build APK

Execute:

```bash
flutter build apk --release
```

APK Location:

build/app/outputs/flutter-apk/app-release.apk

## Developer

Student NIM: 20230801075

````

Buat folder `screenshots/` dan masukkan screenshot hasil `flutter test` dengan nama `flutter_test.png`.

# **23. Checklist akhir tugas**

Berikut daftar fitur yang harus kamu pastikan sebelum mengumpulkan tugas.

**Progres penyelesaian tugas**

# **0/18**

**Fitur aplikasi**

Splash Screen dengan NIM

Home menggunakan ListView

Form laporan baru

Detail tiket dan update status

Summary dan pengaturan

Light Mode dan Dark Mode

Bahasa Inggris dan Indonesia

**Integrasi**

API GET 5 laporan awal

API POST laporan baru dengan NIM

API DELETE laporan

Local JSON persisten

GPS dengan fallback koordinat

**Pengujian dan deployment**

Unit Test Ticket.fromJson

Unit Test rekap status

Widget Test AppBar dan badge

Screenshot flutter test di README

Build APK release

APK dimasukkan ke folder release

**Penting:** kode di atas merupakan implementasi awal yang terintegrasi, tetapi belum dijalankan di komputer kamu. Pastikan seluruh file sudah dibuat, lalu jalankan `flutter pub get`, `flutter gen-l10n`, dan `flutter test`. Jika muncul error, kirim pesan error atau screenshot-nya agar bisa kita perbaiki.

Setelah semua berhasil, kita lanjut memastikan APK release dapat dipasang di HP Android dan menyiapkan bukti untuk pengumpulan tugas.