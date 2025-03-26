import 'dart:developer';

import 'package:chat_ap_with_websocket/chat_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final Dio dio;
  final String baseUrl =
      "http://localhost:5001/api/auth"; // or 10.0.2.2 for Android emulator

  bool isLoading = false;

  AuthProvider() : dio = Dio() {
    dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {"Content-Type": "application/json"},
      validateStatus:
          (status) => status! < 500, // Allow 400 errors to be handled manually
    );
  }

  Future<void> login(
    String username,
    String password,
    BuildContext context,
  ) async {
    try {
      isLoading = true;
      notifyListeners();

      log("Sending login request to $baseUrl/login");

      final response = await dio.post(
        "/login",
        data: {"username": username.trim(), "password": password.trim()},
      );

      if (response.statusCode == 200) {
        final token = response.data['token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);


        log('Login successful! Token: $token');
        _showSnackBar(context, "Login Successful", Colors.green);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ChatScreen()),
        );
      } else if (response.statusCode == 400) {
        // Handle bad request (wrong credentials / missing fields)
        final errorMsg =
            response.data['message'] ?? "Invalid username or password";
        _showSnackBar(context, errorMsg, Colors.red);
      }
    } on DioException catch (e) {
      log("Dio Error: ${e.response?.data ?? e.message}");
      _showSnackBar(
        context,
        e.response?.data['message'] ?? "Login failed. Check connection.",
        Colors.red,
      );
    } catch (e) {
      log("Unexpected Error: $e");
      _showSnackBar(context, "An unexpected error occurred", Colors.red);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }
}
