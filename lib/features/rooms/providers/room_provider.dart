import 'dart:math';
import 'package:flutter/material.dart';
import '../data/room_repository.dart';

class RoomProvider extends ChangeNotifier {
  final RoomRepository _roomRepository = RoomRepository();

  bool _isLoading = false;
  String? _errorMessage;
  String _generatedCode = "";

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get generatedCode => _generatedCode;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void generateRoomCode() {
    final random = Random();
    _generatedCode = (100000 + random.nextInt(900000)).toString();
    notifyListeners();
  }

  Future<bool> createRoom(String roomName) async {
    if (roomName.isEmpty) {
      _errorMessage = "Nama keluarga tidak boleh kosong";
      return false;
    }

    _setLoading(true);
    try {
      await _roomRepository.createRoom(
        roomName: roomName,
        roomCode: _generatedCode,
      );
      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = "Gagal membuat ruang keluarga. Coba lagi.";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> joinRoom(String roomCode) async {
    if (roomCode.length < 6) {
      _errorMessage = "Kode harus 6 digit";
      return false;
    }

    _setLoading(true);
    try {
      await _roomRepository.joinRoom(roomCode: roomCode);
      _errorMessage = null;
      return true;
    } catch (e) {

      final msg = e.toString();
      if (msg.contains('tidak ditemukan')) {
        _errorMessage = "Kode keluarga tidak ditemukan!";
      } else if (msg.contains('sudah memiliki pasangan')) {
        _errorMessage = "Room ini sudah memiliki pasangan terhubung!";
      } else if (msg.contains('milikmu sendiri')) {
        _errorMessage = "Kamu tidak bisa bergabung ke room milikmu sendiri!";
      } else {
        _errorMessage = "Gagal bergabung. Coba lagi.";
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
