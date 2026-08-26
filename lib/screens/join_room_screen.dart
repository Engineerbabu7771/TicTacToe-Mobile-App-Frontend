import 'package:flutter/material.dart';
import 'package:frontend/resources/socket_methods.dart';
import 'package:frontend/responsive/responsive.dart';
import 'package:frontend/widgets/custom_button.dart';
import 'package:frontend/widgets/custom_text.dart';
import 'package:frontend/widgets/custom_textfield.dart';

class JoinRoomScreen extends StatefulWidget {
  static String routeName = '/join-room';

  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final TextEditingController _nickNameController = TextEditingController();
  final TextEditingController _gameIdController = TextEditingController();
  final SocketMethods _socketMethods = SocketMethods();

  @override
  void initState() {
    _socketMethods.joinRoomSuccessListener(context);
    _socketMethods.ErrorOccuredListener(context);
    _socketMethods.updatePlayersStateListener(context);

    super.initState();
  }

  @override
  void dispose() {
    _nickNameController.dispose();
    _gameIdController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Responsive(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CustomText(
                shadows: [Shadow(blurRadius: 40, color: Colors.blue)],
                text: "Create Room",
                fontSize: 70,
              ),
              SizedBox(height: size.height * 0.08),
              CustomTextField(
                controller: _nickNameController,
                hintText: "Enter Nick name",
              ),
              SizedBox(height: size.height * 0.03),

              CustomTextField(
                controller: _gameIdController,
                hintText: "Enter Game Id",
              ),

              SizedBox(height: size.height * 0.045),
              CustomButton(
                onTap: () {
                  _socketMethods.joinRoom(
                    _nickNameController.text.trim(),
                    _gameIdController.text.trim(),
                  );
                },
                text: "Join Room",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
