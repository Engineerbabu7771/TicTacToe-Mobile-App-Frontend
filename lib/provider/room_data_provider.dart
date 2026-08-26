// ignore_for_file: prefer_final_fields

import 'package:flutter/material.dart';
import 'package:frontend/models/player.dart';

class RoomDataProvider extends ChangeNotifier {
  Map<String, dynamic> _roomData = {};
  Player _player1 = Player(
    nickname: '',
    socketID: '',
    points: 0,
    playerType: 'X',
  );
  Player _player2 = Player(
    nickname: '',
    socketID: '',
    points: 0,
    playerType: 'O',
  );
  List<String> _displayElements = ['', '', '', '', '', '', '', '', ''];
  int _filledBoxes = 0;

  Map<String, dynamic> get roomData => _roomData;
  Player get getPlayer1 => _player1;
  Player get getPlayer2 => _player2;
  List<String> get getDisplayElements => _displayElements;
  int get getFilledBoxes => _filledBoxes;

  void updateRoomData(Map<String, dynamic> data) {
    _roomData = data;
    notifyListeners();
  }

  void updatePlayer1(Map<String, dynamic> plaer1Data) {
    _player1 = Player.fromMap(plaer1Data);
    notifyListeners();
  }

  void updatePlayer2(Map<String, dynamic> plaer2Data) {
    _player2 = Player.fromMap(plaer2Data);
    notifyListeners();
  }

  void updateDisplayElements(int index, String choice) {
    _displayElements[index] = choice;
    _filledBoxes += 1;
    notifyListeners();
  }

  void setFilledBoxesTo0() {
    _filledBoxes = 0;
  }
}
