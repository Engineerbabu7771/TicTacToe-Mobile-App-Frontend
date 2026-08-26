import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketClient {
  IO.Socket? socket;
  static SocketClient? _instance;

  SocketClient._internal() {
    socket = IO.io('http://localhost:3000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket!.connect();
  }

  static SocketClient get instance {
    _instance ??= SocketClient._internal();
    return _instance!;
  }


}


// as IO → library alias
// IO.Socket? → nullable Socket
// static → belongs to the class
// _instance → private shared instance
// _internal() → private named constructor
// IO.io() → creates Socket.IO client
// transports → use WebSocket transport
// autoConnect: false → don't connect automatically
// ! → assert non-null
// connect() → establish connection
// get instance → property-style getter
// ??= → assign only if null
// Singleton → keep one shared SocketClient/connection.