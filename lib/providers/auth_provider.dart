import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

/// Usuarios de demostración precargados
final List<Map<String, String>> _seedUsers = [
  {
    'id': 'user-001',
    'name': 'Demo Usuario',
    'email': 'demo@DimensionaPro.com',
    'password': '123456',
    'role': 'contractor',
  },
];

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  // Registro en memoria (se pierde al reiniciar la app)
  final List<Map<String, String>> _users = List.from(_seedUsers);

  UserModel? get user => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  String? get error => _error;

  /// Iniciar sesión
  Future<String?> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulamos un pequeño delay de red
    await Future.delayed(const Duration(milliseconds: 500));

    final match = _users.where(
      (u) =>
          u['email']?.toLowerCase() == email.toLowerCase() &&
          u['password'] == password,
    );

    if (match.isEmpty) {
      _error = 'Correo o contraseña incorrectos.';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    final u = match.first;
    _currentUser = UserModel(
      id: u['id']!,
      name: u['name']!,
      email: u['email']!,
      role: u['role'] ?? 'other',
    );

    _isLoading = false;
    notifyListeners();
    return null;
  }

  /// Registro de nuevo usuario
  Future<String?> register(
      String name, String email, String password, String role) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final exists = _users.any(
        (u) => u['email']?.toLowerCase() == email.toLowerCase());
    if (exists) {
      _error = 'El correo ya está registrado.';
      _isLoading = false;
      notifyListeners();
      return _error;
    }

    final newUser = {
      'id': const Uuid().v4(),
      'name': name,
      'email': email,
      'password': password,
      'role': role,
    };
    _users.add(newUser);

    _currentUser = UserModel(
      id: newUser['id']!,
      name: name,
      email: email,
      role: role,
    );

    _isLoading = false;
    notifyListeners();
    return null;
  }

  /// Actualizar perfil del usuario actual
  Future<void> updateProfile(String name, String role) async {
    if (_currentUser == null) return;
    _currentUser!.name = name;
    _currentUser!.role = role;
    // También actualizar en la lista interna
    final idx = _users.indexWhere((u) => u['id'] == _currentUser!.id);
    if (idx != -1) {
      _users[idx]['name'] = name;
      _users[idx]['role'] = role;
    }
    notifyListeners();
  }

  /// Cerrar sesión
  void signOut() {
    _currentUser = null;
    notifyListeners();
  }
}

