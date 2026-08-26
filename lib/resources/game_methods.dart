import 'package:flutter/material.dart';
import 'package:frontend/provider/room_data_provider.dart';
import 'package:frontend/utils/utils.dart';
import 'package:provider/provider.dart';
import 'package:socket_io_client/socket_io_client.dart';

class GameMethods {
   void checkWinner(BuildContext context, Socket socketClient) {
    RoomDataProvider roomDataProvider = Provider.of<RoomDataProvider>(
      context,
      listen: false,
    );

    String winner = '';

    // Checking rows
    if (roomDataProvider.getDisplayElements[0] ==
            roomDataProvider.getDisplayElements[1] &&
        roomDataProvider.getDisplayElements[0] ==
            roomDataProvider.getDisplayElements[2] &&
        roomDataProvider.getDisplayElements[0] != '') {
      winner = roomDataProvider.getDisplayElements[0];
    }
    if (roomDataProvider.getDisplayElements[3] ==
            roomDataProvider.getDisplayElements[4] &&
        roomDataProvider.getDisplayElements[3] ==
            roomDataProvider.getDisplayElements[5] &&
        roomDataProvider.getDisplayElements[3] != '') {
      winner = roomDataProvider.getDisplayElements[3];
    }
    if (roomDataProvider.getDisplayElements[6] ==
            roomDataProvider.getDisplayElements[7] &&
        roomDataProvider.getDisplayElements[6] ==
            roomDataProvider.getDisplayElements[8] &&
        roomDataProvider.getDisplayElements[6] != '') {
      winner = roomDataProvider.getDisplayElements[6];
    }

    // Checking Column
    if (roomDataProvider.getDisplayElements[0] ==
            roomDataProvider.getDisplayElements[3] &&
        roomDataProvider.getDisplayElements[0] ==
            roomDataProvider.getDisplayElements[6] &&
        roomDataProvider.getDisplayElements[0] != '') {
      winner = roomDataProvider.getDisplayElements[0];
    }
    if (roomDataProvider.getDisplayElements[1] ==
            roomDataProvider.getDisplayElements[4] &&
        roomDataProvider.getDisplayElements[1] ==
            roomDataProvider.getDisplayElements[7] &&
        roomDataProvider.getDisplayElements[1] != '') {
      winner = roomDataProvider.getDisplayElements[1];
    }
    if (roomDataProvider.getDisplayElements[2] ==
            roomDataProvider.getDisplayElements[5] &&
        roomDataProvider.getDisplayElements[2] ==
            roomDataProvider.getDisplayElements[8] &&
        roomDataProvider.getDisplayElements[2] != '') {
      winner = roomDataProvider.getDisplayElements[2];
    }

    // Checking Diagonal
    if (roomDataProvider.getDisplayElements[0] ==
            roomDataProvider.getDisplayElements[4] &&
        roomDataProvider.getDisplayElements[0] ==
            roomDataProvider.getDisplayElements[8] &&
        roomDataProvider.getDisplayElements[0] != '') {
      winner = roomDataProvider.getDisplayElements[0];
    }
    if (roomDataProvider.getDisplayElements[2] ==
            roomDataProvider.getDisplayElements[4] &&
        roomDataProvider.getDisplayElements[2] ==
            roomDataProvider.getDisplayElements[6] &&
        roomDataProvider.getDisplayElements[2] != '') {
      winner = roomDataProvider.getDisplayElements[2];
    } else if (roomDataProvider.getFilledBoxes == 9) {
      winner = '';
      showGameDialog(context, 'Draw');
    }

    if (winner != '') {
      if (roomDataProvider.getPlayer1.playerType == winner) {
        showGameDialog(context, '${roomDataProvider.getPlayer1.nickname} won!');
        socketClient.emit('winner', {
          'winnerSocketId': roomDataProvider.getPlayer1.socketID,
          'roomId': roomDataProvider.roomData['_id'],
        });
      } else {
        showGameDialog(context, '${roomDataProvider.getPlayer2.nickname} won!');
        socketClient.emit('winner', {
          'winnerSocketId': roomDataProvider.getPlayer2.socketID,
          'roomId': roomDataProvider.roomData['_id'],
        });
      }
    }
  }

  void clearBoard(BuildContext context) {
    RoomDataProvider roomDataProvider = Provider.of<RoomDataProvider>(
      context,
      listen: false,
    );

    for (int i = 0; i < roomDataProvider.getDisplayElements.length; i++) {
      roomDataProvider.updateDisplayElements(i, '');
    }
    roomDataProvider.setFilledBoxesTo0();
  }
}
