import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _userId;
  String? _username;
  String? _email;
  String? _phone;
  String? _profileImagePath; // Tambahan variabel untuk path foto profil

  bool get isLoading => _isLoading;
  String? get userId => _userId;
  String? get username => _username;
  String? get email => _email;
  String? get phone => _phone;
  String? get profileImagePath => _profileImagePath; // Getter untuk foto profil

  // FUNGSI BARU: Untuk memperbarui nama dan foto profil secara lokal di aplikasi
  void updateProfile({String? newUsername, String? newImagePath}) {
    if (newUsername != null && newUsername.isNotEmpty) {
      _username = newUsername;
    }
    if (newImagePath != null) {
      _profileImagePath = newImagePath;
    }
    notifyListeners(); // Memicu UI di screen lain untuk auto-refresh
  }

  Future<Map<String, dynamic>> login(
    String usernameInput,
    String passwordInput,
  ) async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.parse('${AppConstants.baseUrl}/login.php');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': usernameInput,
          'password': passwordInput,
        }),
      );

      final responseData = jsonDecode(response.body);

      // CEK VALIDASI RESPON UNTUK MENGHINDARI EROR NULL METHOD
      if (response.statusCode == 200 &&
          responseData['status'] == 'success' &&
          responseData['user'] != null) {
        // Parsing data user dengan aman
        var userData = responseData['user'];
        _userId = userData['id'].toString(); // Konversi ke String aman
        _username = userData['username'];
        _email = userData['email'];
        _phone = userData['phone'];
        _profileImagePath = null; // Reset foto profil lama saat login baru

        _isLoading = false;
        notifyListeners();

        return {
          'success': true,
          'role': responseData['role'] ?? 'user', // Ambil role dari luar objek
          'message': responseData['message'],
        };
      } else {
        _isLoading = false;
        notifyListeners();
        return {
          'success': false,
          'message': responseData['message'] ?? 'Username atau Password salah!',
        };
      }
    } catch (error) {
      _isLoading = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Gagal terhubung ke server backend: $error',
      };
    }
  }

  void logout() {
    _userId = null;
    _username = null;
    _email = null;
    _phone = null;
    _profileImagePath = null; // Ikut di-clear saat logout
    notifyListeners();
  }
}
