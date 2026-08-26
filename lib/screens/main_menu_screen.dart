import 'package:flutter/material.dart';
import 'package:frontend/responsive/responsive.dart';
import 'package:frontend/screens/create_room_screen.dart';
import 'package:frontend/screens/join_room_screen.dart';
import 'package:frontend/widgets/custom_button.dart';

class MainMenuScreen extends StatelessWidget {
  static String routeName = '/main-menu';

  static MaterialPageRoute route() =>
      MaterialPageRoute(builder: (context) => const MainMenuScreen());

  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Responsive(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomButton(
              onTap: () {
                Navigator.pushNamed(context, CreateRoomScreen.routeName);
              },
              text: "Create Room",
            ),
            SizedBox(height: 20),
            CustomButton(
              onTap: () {
                Navigator.pushNamed(context, JoinRoomScreen.routeName);
              },
              text: "Join Room",
            ),
          ],
        ),
      ),
    );
  }
}
