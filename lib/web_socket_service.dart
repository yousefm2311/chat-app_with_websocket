import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();

  late WebSocketChannel _channel;

  void connect() {
    _channel = IOWebSocketChannel.connect('ws://localhost:5001');
  }

  void sendMessage(String message) {
    _channel.sink.add(message);
  }

  Stream get messages => _channel.stream;

  void disconnect() {
    _channel.sink.close();
  }
}
