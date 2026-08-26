// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:frontend/provider/room_data_provider.dart';
import 'package:frontend/resources/game_methods.dart';
import 'package:frontend/resources/socket_client.dart';
import 'package:frontend/screens/game_screen.dart';
import 'package:frontend/utils/utils.dart';
import 'package:provider/provider.dart';
import 'package:socket_io_client/socket_io_client.dart';

class SocketMethods {
  final _socketClient = SocketClient.instance.socket!;

  Socket get socketClient => _socketClient;

  void createRoom(String nickname) {
    // EMIT EVENT TO CREATE NEW ROOM!
    if (nickname.isNotEmpty) {
      _socketClient.emit('createRoom', {'nickname': nickname});
    }
  }

  void joinRoom(String nickname, String roomId) {
    if (nickname.isNotEmpty && roomId.isNotEmpty) {
      _socketClient.emit('joinRoom', {'nickname': nickname, 'roomId': roomId});
    }
  }

  void createRoomSuccessListener(BuildContext context) {
    _socketClient.on('createRoomSuccess', (room) {
      // UPDATE THE DATA WHEN EVER RECIEVE!
      Provider.of<RoomDataProvider>(
        context,
        listen: false,
      ).updateRoomData(room);

      // PUSHED TO GAME SCREEN!
      Navigator.pushNamed(context, GameScreen.routeName);
    });
  }

  void joinRoomSuccessListener(BuildContext context) {
    _socketClient.on("joinRoomSuccess", (room) {
      // UPDATE THE DATA WHEN EVER RECIEVE!
      Provider.of<RoomDataProvider>(
        context,
        listen: false,
      ).updateRoomData(room);

      // PUSHED TO GAME SCREEN!
      Navigator.pushNamed(context, GameScreen.routeName);
    });
  }

  void ErrorOccuredListener(BuildContext context) {
    _socketClient.on('errorOccurred', (data) => {ShowSnackBar(context, data)});
  }

  void updatePlayersStateListener(BuildContext context) {
    _socketClient.on('updatePlayers', (playerData) {
      Provider.of<RoomDataProvider>(
        context,
        listen: false,
      ).updatePlayer1(playerData[0]);

      Provider.of<RoomDataProvider>(
        context,
        listen: false,
      ).updatePlayer2(playerData[1]);
    });
  }

  void updateRoomListener(BuildContext context) {
    _socketClient.on('updateRoom', (room) {
      Provider.of<RoomDataProvider>(
        context,
        listen: false,
      ).updateRoomData(room);
    });
  }

  void tapGrid(int index, String roomId, List<String> displayElements) {
    if (displayElements[index] == '') {
      _socketClient.emit('tap', {'index': index, 'roomId': roomId});
    }
  }

  void tappedListener(BuildContext context) {
    _socketClient.on('tapped', (data) {
      print(data.toString());
      Provider.of<RoomDataProvider>(
        context,
        listen: false,
      ).updateDisplayElements(data["index"], data["choice"]);

      Provider.of<RoomDataProvider>(
        context,
        listen: false,
      ).updateRoomData(data["room"]);

      GameMethods().checkWinner(context, _socketClient);
    });
  }

  void pointIncreaseListener(BuildContext context) {
    _socketClient.on('pointIncrease', (playerData) {
      var roomDataProvider = Provider.of<RoomDataProvider>(
        context,
        listen: false,
      );
      if (playerData['socketID'] == roomDataProvider.getPlayer1.socketID) {
        roomDataProvider.updatePlayer1(playerData);
      } else {
        roomDataProvider.updatePlayer2(playerData);
      }
    });
  }

  void endGameListener(BuildContext context) {
    _socketClient.on('endGame', (playerData) {
      showGameDialog(context, '${playerData['nickname']} won the game!');
      Navigator.popUntil(context, (route) => false);
    });
  }
}
