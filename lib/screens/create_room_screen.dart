import 'package:flutter/material.dart';
import 'package:frontend/resources/socket_methods.dart';
import 'package:frontend/responsive/responsive.dart';
import 'package:frontend/widgets/custom_button.dart';
import 'package:frontend/widgets/custom_text.dart';
import 'package:frontend/widgets/custom_textfield.dart';

class CreateRoomScreen extends StatefulWidget {
  static String routeName = '/create-room';
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final TextEditingController _nameController = TextEditingController();
  final socketMethods = SocketMethods();

  @override
  void initState() {
    socketMethods.createRoomSuccessListener(context);
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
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
              CustomTextField(controller: _nameController, hintText: "Babu"),
              SizedBox(height: size.height * 0.045),
              CustomButton(
                onTap: () {
                  socketMethods.createRoom(_nameController.text.trim());
                },
                text: "Create Room",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
