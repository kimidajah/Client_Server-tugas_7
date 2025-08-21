import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class Produk {
  final String nama;
  final int harga;
  final int stok;

  Produk({required this.nama, required this.harga, required this.stok});

  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      nama: json['nama_produk'],
      harga: int.parse(json['harga']),
      stok: int.parse(json['stok']),
    );
  }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daftar Produk',
      home: ProdukList(),
    );
  }
}

class ProdukList extends StatefulWidget {
  @override
  _ProdukListState createState() => _ProdukListState();
}

class _ProdukListState extends State<ProdukList> {
  late Future<List<Produk>> produkFuture;

  Future<List<Produk>> fetchProduk() async {
    final response = await http.get(
      Uri.parse('http://192.168.100.46//2025/Semester_6/client_server/api_produk.php'), // Ubah ke IP lokal jika pakai HP
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      List list = data['data'];
      return list.map((e) => Produk.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat data produk');
    }
  }

  @override
  void initState() {
    super.initState();
    produkFuture = fetchProduk();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Produk')),
      body: FutureBuilder<List<Produk>>(
        future: produkFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Center(child: Text('Error: ${snapshot.error}'));

          final produkList = snapshot.data!;
          return ListView.builder(
            itemCount: produkList.length,
            itemBuilder: (context, index) {
              final p = produkList[index];
              return ListTile(
                title: Text(p.nama),
                subtitle: Text('Harga: Rp ${p.harga} | Stok: ${p.stok}'),
              );
            },
          );
        },
      ),
    );
  }
}
