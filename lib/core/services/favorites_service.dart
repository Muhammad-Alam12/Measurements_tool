import 'package:get/get.dart';

import 'storage_service.dart';

class FavoritesService extends GetxService {
  FavoritesService(this._storage);

  final StorageService _storage;
  final ids = <String>{}.obs;

  FavoritesService init() {
    final saved = _storage.read<List>(StorageKeys.favorites);
    ids.assignAll(
      saved?.cast<String>() ??
          const ['ruler', 'level', 'compass', 'protractor'],
    );
    return this;
  }

  bool isFavorite(String id) => ids.contains(id);

  void toggle(String id) {
    if (!ids.remove(id)) ids.add(id);
    _storage.write(StorageKeys.favorites, ids.toList());
  }
}
