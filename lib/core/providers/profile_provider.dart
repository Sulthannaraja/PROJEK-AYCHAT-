
import 'package:flutter/material.dart';
import 'package:myapp/data/models/user_model.dart';

class ProfileProvider with ChangeNotifier {
  UserModel _user = UserModel(name: 'Guest', email: 'guest@example.com');

  UserModel get user => _user;

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  void updateUser(String name, String email) {
    _user = UserModel(name: name, email: email);
    notifyListeners();
  }
}
