import 'entity/official_deck.dart';

/// 官方牌组清单(只读),顺序 = 清单里的顺序。
abstract class OfficialDeckRepository {
  Future<List<OfficialDeck>> getOfficialDecks();
}
