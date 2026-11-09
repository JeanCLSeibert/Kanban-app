import 'package:flutter/foundation.dart';

import '../domain/entities/profile.dart';
import '../domain/repositories/profile_repository.dart';

class ProfileController extends ChangeNotifier {
  ProfileController(this._repository);

  final ProfileRepository _repository;

  Profile _profile = Profile.empty;
  bool _isLoaded = false;
  Future<void>? _loading;

  Profile get profile => _profile;
  bool get isLoaded => _isLoaded;

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      _profile = await _repository.load();
    } catch (error) {
      // O perfil melhora o app, mas não pode impedir que ele abra.
      debugPrint('Não foi possível carregar o perfil: $error');
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> save(Profile profile) async {
    await _repository.save(profile);
    _profile = profile;
    _isLoaded = true;
    notifyListeners();
  }
}
