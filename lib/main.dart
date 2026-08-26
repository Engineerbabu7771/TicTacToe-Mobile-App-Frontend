import 'package:flutter/material.dart';
import 'package:frontend/provider/room_data_provider.dart';
import 'package:frontend/resources/socket_client.dart';
import 'package:frontend/screens/create_room_screen.dart';
import 'package:frontend/screens/game_screen.dart';
import 'package:frontend/screens/join_room_screen.dart';
import 'package:frontend/screens/main_menu_screen.dart';
import 'package:frontend/utils/color.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SocketClient.instance;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RoomDataProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: bgColor),
        home: const MainMenuScreen(),
        routes: {
          MainMenuScreen.routeName: (context) => const MainMenuScreen(),
          CreateRoomScreen.routeName: (context) => const CreateRoomScreen(),
          JoinRoomScreen.routeName: (context) => const JoinRoomScreen(),
          GameScreen.routeName: (context) => const GameScreen(),
        },
        initialRoute: MainMenuScreen.routeName,
      ),
    );
  }
}
