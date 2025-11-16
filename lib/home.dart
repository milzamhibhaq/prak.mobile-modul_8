import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'screen_arguments.dart';
import 'tujuan.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  // Fungsi ambil data dari API
  Future<Map<String, dynamic>> getGame(String gameid) async {
    final response = await http.get(
      Uri.parse('https://www.freetogame.com/api/game?id=$gameid'),
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      print("✅ Data berhasil diambil: $data"); // debug log
      return data;
    } else {
      throw Exception("Gagal ambil data: ${response.statusCode}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0081c9),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: getGame("475"), // ambil 1 game default
          builder: (context, snapshot) {
            // Masih loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            // Kalau error
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  "❌ Error: ${snapshot.error}",
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              );
            }

            // Kalau data kosong
            if (!snapshot.hasData || snapshot.data == null) {
              return const Center(
                child: Text(
                  "⚠️ Tidak ada data dari API",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              );
            }

            // Data berhasil diambil
            var results = snapshot.data!;

            return Center(
              child: GestureDetector(
                child: Container(
                  padding: const EdgeInsets.all(15),
                  margin: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.network(
                        results['thumbnail'] ?? "",
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.broken_image,
                            size: 100,
                            color: Colors.grey,
                          );
                        },
                      ),
                      const SizedBox(height: 15),
                      Text(
                        results['title'] ?? "No Title",
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Genre: ${results['genre'] ?? '-'}"),
                              Text("Platform: ${results['platform'] ?? '-'}"),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Publisher: ${results['publisher'] ?? '-'}"),
                              Text(
                                "Release: ${results['release_date'] ?? '-'}",
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    Tujuan.routeName,
                    arguments: ScreenArguments(
                      results['screenshots'] != null &&
                              results['screenshots'].isNotEmpty
                          ? results['screenshots'][0]['image']
                          : "",
                      results['title'] ?? "",
                      results['description'] ?? "",
                      results['short_description'] ?? "",
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
