import 'package:flutter/material.dart';
import 'package:frontend/provider/room_data_provider.dart';
import 'package:frontend/resources/socket_methods.dart';
import 'package:provider/provider.dart';

class TicTacToeBoard extends StatefulWidget {
  const TicTacToeBoard({super.key});

  @override
  State<TicTacToeBoard> createState() => _TicTacToeBoardState();
}

class _TicTacToeBoardState extends State<TicTacToeBoard> {
  SocketMethods socketmethods = SocketMethods();

  @override
  void initState() {
    socketmethods.tappedListener(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    RoomDataProvider roomDataProvider = Provider.of<RoomDataProvider>(context);

    final size = MediaQuery.of(context).size;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: size.height * 0.7, maxWidth: 500),
      child: AbsorbPointer(
        absorbing:
            roomDataProvider.roomData['turn']['socketID'] !=
            socketmethods.socketClient.id,
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
          ),
          itemCount: 9,
          itemBuilder: (BuildContext context, int index) {
            final String val = roomDataProvider.getDisplayElements[index];
            return GestureDetector(
              onTap: () {
                final roomId = roomDataProvider.roomData['_id'];

                if (roomId == null) {
                  return;
                }

                print("${roomDataProvider.roomData.toString()} , $index");
                socketmethods.tapGrid(
                  index,
                  roomDataProvider.roomData['_id'],
                  roomDataProvider.getDisplayElements,
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white24),
                ),
                child: Center(
                  child: AnimatedSize(
                    duration: const Duration(microseconds: 200),
                    child: Text(
                      val,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 100,
                        shadows: [
                          Shadow(
                            blurRadius: 40,
                            color: val == 'X' ? Colors.red : Colors.blue,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
