import 'package:flutter/material.dart';
import 'package:frontend/provider/room_data_provider.dart';
import 'package:frontend/widgets/custom_textfield.dart';
import 'package:provider/provider.dart';

class WaitingLobby extends StatefulWidget {
  const WaitingLobby({super.key});

  @override
  State<WaitingLobby> createState() => _WaitingLobbyState();
}

class _WaitingLobbyState extends State<WaitingLobby> {
  late TextEditingController roomIdController;

  @override
  void initState() {
    super.initState();

    roomIdController = TextEditingController(
      text: Provider.of<RoomDataProvider>(
        context,
        listen: false,
      ).roomData['_id'],
    );
  }

  @override
  void dispose() {
    roomIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('Waiting for a player to join...'),
        SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CustomTextField(
            controller: roomIdController,
            hintText: '',
            isReadOnly: true,
          ),
        ),
      ],
    );
  }
}
