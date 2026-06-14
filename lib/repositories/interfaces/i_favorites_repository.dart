import '../../models/channel.dart';
import '../../models/favorite_entry.dart';

abstract interface class IFavoritesRepository {
  List<FavoriteEntry> getAll();
  Future<void> add(Channel channel);
  Future<void> remove(String channelId);
  bool isFavorite(String channelId);
  Stream<List<FavoriteEntry>> watch();
}
