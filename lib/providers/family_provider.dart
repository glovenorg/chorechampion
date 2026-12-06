import 'package:flutter/material.dart';
import '../models/kid.dart';
import '../models/chore.dart';

class FamilyProvider with ChangeNotifier {
  final List<Kid> _kids = [
    // Mock Data for MVP
    Kid(id: '1', nickname: 'Leo', avatar: '🦁', stars: 5),
    Kid(id: '2', nickname: 'Mia', avatar: '🐱', stars: 12),
  ];

  final List<Chore> _chores = [
    Chore(id: '101', title: 'Clean Room', assignedKidId: '1', value: 5),
    Chore(id: '102', title: 'Brush Teeth', assignedKidId: '1', value: 2),
    Chore(id: '103', title: 'Feed Dog', assignedKidId: '2', value: 3, isDone: true),
  ];

  List<Kid> get kids => _kids;
  List<Chore> get chores => _chores;

  void addKid(String name, String emoji) {
    _kids.add(Kid(id: DateTime.now().toString(), nickname: name, avatar: emoji));
    notifyListeners();
  }

  void addChore(String title, String kidId, int value) {
    _chores.add(Chore(id: DateTime.now().toString(), title: title, assignedKidId: kidId, value: value));
    notifyListeners();
  }

  void toggleChore(String choreId) {
    final chore = _chores.firstWhere((c) => c.id == choreId);
    chore.isDone = !chore.isDone;
    
    // Update stars
    final kid = _kids.firstWhere((k) => k.id == chore.assignedKidId);
    if (chore.isDone) {
      kid.stars += chore.value;
    } else {
      kid.stars -= chore.value;
    }
    notifyListeners();
  }

  void clearCompletedChores() {
    _chores.removeWhere((chore) => chore.isDone);
    notifyListeners();
  }

  void resetAllStars() {
    for (var kid in _kids) {
      kid.stars = 0;
    }
    notifyListeners();
  }

  void resetAllData() {
    _chores.clear();
    for (var kid in _kids) {
      kid.stars = 0;
    }
    notifyListeners();
  }
}
