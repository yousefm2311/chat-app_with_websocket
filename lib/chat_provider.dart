import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'message_model.dart';

class ChatProvider extends ChangeNotifier {
  WebSocketChannel? _channel;
  List<MessageModel> _messages = [];
  bool _isConnecting = false;
  bool _isDisposed = false;

  List<MessageModel> get messages => List.unmodifiable(_messages);
  bool get isConnected => _channel != null;
  bool get isConnecting => _isConnecting;

  Future<void> connect() async {
    if (_channel != null || _isConnecting) return;

    _isConnecting = true;
    _safeNotify();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        debugPrint("No token found");
        return;
      }

      _channel = WebSocketChannel.connect(
        Uri.parse("ws://localhost:5001/chat?token=$token"),
      );

      _channel!.stream.listen(
        (message) => _handleSocketMessage(message),
        onDone: () => _handleDisconnection(),
        onError: (error) => _handleDisconnection(error: error.toString()),
      );
    } catch (e) {
      _handleDisconnection(error: e.toString());
    } finally {
      _isConnecting = false;
      _safeNotify();
    }
  }

  void _handleSocketMessage(dynamic message) {
    if (_isDisposed) return;

    try {
      final messageStr =
          message is List<int> ? utf8.decode(message) : message.toString();
      final decoded = jsonDecode(messageStr);

      if (decoded['type'] == 'INIT_MESSAGES') {
        _messages =
            (decoded['data'] as List)
                .map((msg) => MessageModel.fromJson(msg))
                .toList();
      } else if (decoded['type'] == 'NEW_MESSAGE') {
        _messages.add(MessageModel.fromJson(decoded['data']));
      }

      _safeNotify();
      debugPrint('Message processed. Total messages: ${_messages.length}');
    } catch (e) {
      debugPrint("Error processing message: $e\nRaw message: $message");
    }
  }

  void _handleDisconnection({String? error}) {
    if (_isDisposed) return;
    if (error != null) debugPrint("WebSocket error: $error");
    _channel = null;
    _isConnecting = false;
    _safeNotify();
  }

  Future<void> sendMessage(String text) async {
    if (_channel == null) await connect();
    if (_channel == null) return;

    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username') ?? 'Unknown';

    final message = MessageModel(
      sender: username,
      content: text,
      timestamp: DateTime.now(),
    );

    _channel!.sink.add(jsonEncode(message.toJson()));
    debugPrint('Message sent: ${message.toJson()}');
  }

  void _safeNotify() {
    if (!_isDisposed) {
      Future.microtask(() {
        if (!_isDisposed) notifyListeners();
      });
    }
  }

  void disconnect() {
    _isDisposed = true;
    _channel?.sink.close();
    _channel = null;
  }
}
