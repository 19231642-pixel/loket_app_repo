import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tiket_model.dart';

class ApiService {
  // Base URL API Anda
  static const String baseUrl = "http://192.168.12.18/api_services_loket";

  // GET: Mengambil semua data tiket
  Future<List<TiketModel>> getTikets() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/get_tikets.php'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          List<TiketModel> tikets = [];
          for (var item in data['data']) {
            tikets.add(TiketModel.fromJson(item));
          }
          return tikets;
        } else {
          throw Exception(data['message'] ?? 'Failed to load data');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // POST: Menambahkan tiket baru
  Future<Map<String, dynamic>> createTiket(TiketModel tiket) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/create_tiket.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(tiket.toJson()),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // PUT: Mengupdate tiket
  Future<Map<String, dynamic>> updateTiket(TiketModel tiket) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update_tiket.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(tiket.toJson()),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // DELETE: Menghapus tiket
  Future<Map<String, dynamic>> deleteTiket(String id) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete_tiket.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'id': id}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}