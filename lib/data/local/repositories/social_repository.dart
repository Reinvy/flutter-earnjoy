import 'package:earnjoy/data/local/objectbox_database.dart';
import 'package:earnjoy/data/models/accountability_partner.dart';
import 'package:earnjoy/data/models/duel.dart';
import 'package:earnjoy/data/models/group_challenge.dart';
import 'package:earnjoy/objectbox.g.dart';

abstract class SocialRepository {
  List<AccountabilityPartner> getAllPartners();
  int savePartner(AccountabilityPartner partner);
  bool deletePartner(int id);

  List<Duel> getAllDuels();
  Duel? getActiveDuel();
  List<Duel> getCompletedDuels();
  int saveDuel(Duel duel);
  bool deleteDuel(int id);

  List<GroupChallenge> getAllGroupChallenges();
  GroupChallenge? getActiveGroupChallenge();
  int saveGroupChallenge(GroupChallenge challenge);
  bool deleteGroupChallenge(int id);
}

class ObjectBoxSocialRepository implements SocialRepository {
  final ObjectBoxDatabase _db;

  ObjectBoxSocialRepository(this._db);

  Box<AccountabilityPartner> get _partnerBox =>
      _db.store.box<AccountabilityPartner>();
  Box<Duel> get _duelBox => _db.store.box<Duel>();
  Box<GroupChallenge> get _challengeBox => _db.store.box<GroupChallenge>();

  @override
  List<AccountabilityPartner> getAllPartners() => _partnerBox.getAll();

  @override
  int savePartner(AccountabilityPartner partner) => _partnerBox.put(partner);

  @override
  bool deletePartner(int id) => _partnerBox.remove(id);

  @override
  List<Duel> getAllDuels() {
    final query = _duelBox
        .query()
        .order(Duel_.startAt, flags: Order.descending)
        .build();
    try {
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  Duel? getActiveDuel() {
    final query =
        _duelBox.query(Duel_.status.equals(DuelStatus.active)).build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }

  @override
  List<Duel> getCompletedDuels() {
    final query = _duelBox
        .query(Duel_.status.notEquals(DuelStatus.active))
        .order(Duel_.endAt, flags: Order.descending)
        .build();
    try {
      return query.find();
    } finally {
      query.close();
    }
  }

  @override
  int saveDuel(Duel duel) => _duelBox.put(duel);

  @override
  bool deleteDuel(int id) => _duelBox.remove(id);

  @override
  List<GroupChallenge> getAllGroupChallenges() => _challengeBox.getAll();

  @override
  GroupChallenge? getActiveGroupChallenge() {
    final query = _challengeBox
        .query(GroupChallenge_.status.equals(GroupChallengeStatus.active))
        .build();
    try {
      return query.findFirst();
    } finally {
      query.close();
    }
  }

  @override
  int saveGroupChallenge(GroupChallenge challenge) =>
      _challengeBox.put(challenge);

  @override
  bool deleteGroupChallenge(int id) => _challengeBox.remove(id);
}
