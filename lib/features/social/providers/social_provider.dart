import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:earnjoy/app/app_coordinator.dart';
import 'package:earnjoy/core/utils/id_generator.dart';
import 'package:earnjoy/data/models/accountability_partner.dart';
import 'package:earnjoy/data/models/duel.dart';
import 'package:earnjoy/data/models/group_challenge.dart';

class SocialProvider extends ChangeNotifier {
  final AppCoordinator _coordinator;
  StreamSubscription<AppDomainEvent>? _sub;

  List<AccountabilityPartner> _partners = [];
  Duel? _activeDuel;
  List<Duel> _completedDuels = [];
  GroupChallenge? _activeGroupChallenge;

  SocialProvider(this._coordinator) {
    _load();
    _sub = _coordinator.domainEvents.listen((event) {
      if (event is SocialChangedEvent ||
          event is ActivityChangedEvent ||
          event is FullRefreshEvent) {
        _load();
        notifyListeners();
      }
    });
  }

  List<AccountabilityPartner> get partners => List.unmodifiable(_partners);
  Duel? get activeDuel => _activeDuel;
  List<Duel> get completedDuels => List.unmodifiable(_completedDuels);
  GroupChallenge? get activeGroupChallenge => _activeGroupChallenge;

  void _load() {
    _partners = _coordinator.socialRepo.getAllPartners();
    _activeDuel = _coordinator.socialRepo.getActiveDuel();
    _activeGroupChallenge = _coordinator.socialRepo.getActiveGroupChallenge();
    _checkExpiredDuel();
    _checkExpiredGroupChallenge();
    _completedDuels = _coordinator.socialRepo.getCompletedDuels();
  }

  // ─── Social Mode ───────────────────────────────────────────────────────────

  void enableSocial() {
    final user = _coordinator.userRepo.getUser();
    final code =
        user.inviteCode.isEmpty ? IdGenerator.inviteCode() : user.inviteCode;
    _coordinator.userRepo.saveUser(
      user.copyWith(socialEnabled: true, inviteCode: code),
    );
    _coordinator.emitDomain(const UserChangedEvent());
    notifyListeners();
  }

  void disableSocial() {
    final user = _coordinator.userRepo.getUser();
    _coordinator.userRepo.saveUser(user.copyWith(socialEnabled: false));
    _coordinator.emitDomain(const UserChangedEvent());
    notifyListeners();
  }

  // ─── Partners ──────────────────────────────────────────────────────────────

  bool addPartner({
    required String name,
    required String inviteCode,
  }) {
    final trimmedName = name.trim();
    final normalizedCode = inviteCode.trim().toUpperCase();
    if (trimmedName.isEmpty || normalizedCode.isEmpty) return false;
    if (_partners.any((p) => p.inviteCode.toUpperCase() == normalizedCode)) {
      return false;
    }

    _coordinator.socialRepo.savePartner(
      AccountabilityPartner(
        name: trimmedName,
        inviteCode: normalizedCode,
        weeklyPoints: 0,
        streakDays: 0,
      ),
    );
    _load();
    notifyListeners();
    return true;
  }

  void removePartner(int id) {
    _coordinator.socialRepo.deletePartner(id);
    _load();
    notifyListeners();
  }

  // ─── Duel ──────────────────────────────────────────────────────────────────

  bool createDuel({required int partnerId, required String partnerName}) {
    if (_activeDuel != null) return false;
    final myWeekly = _coordinator.txRepo.getWeeklyEarnedPoints();
    final duel = Duel(
      partnerId: partnerId,
      partnerName: partnerName,
      myPoints: myWeekly,
      partnerPoints: 0,
      startAt: DateTime.now(),
      endAt: DateTime.now().add(const Duration(days: 7)),
    );
    _coordinator.socialRepo.saveDuel(duel);
    _load();
    notifyListeners();
    return true;
  }

  void syncDuelProgress() {
    final duel = _activeDuel;
    if (duel == null) return;
    final weeklyPoints = _coordinator.txRepo.getWeeklyEarnedPoints();
    _coordinator.socialRepo.saveDuel(duel.copyWith(myPoints: weeklyPoints));
    _load();
    notifyListeners();
  }

  void updatePartnerDuelPoints(double points) {
    final duel = _activeDuel;
    if (duel == null) return;
    _coordinator.socialRepo
        .saveDuel(duel.copyWith(partnerPoints: points.clamp(0.0, double.infinity)));
    _load();
    notifyListeners();
  }

  void resolveDuel() {
    final duel = _activeDuel;
    if (duel == null) return;

    final String newStatus;
    if (duel.myPoints > duel.partnerPoints) {
      newStatus = DuelStatus.userWon;
      _coordinator.notifyDuelWon();
    } else if (duel.myPoints < duel.partnerPoints) {
      newStatus = DuelStatus.partnerWon;
    } else {
      newStatus = DuelStatus.draw;
    }

    _coordinator.socialRepo.saveDuel(duel.copyWith(status: newStatus));
    _load();
    notifyListeners();
  }

  void deleteDuel(int duelId) {
    _coordinator.socialRepo.deleteDuel(duelId);
    _load();
    notifyListeners();
  }

  void _checkExpiredDuel() {
    final duel = _activeDuel;
    if (duel != null && duel.isExpired) {
      final newStatus = duel.myPoints > duel.partnerPoints
          ? DuelStatus.userWon
          : duel.myPoints < duel.partnerPoints
              ? DuelStatus.partnerWon
              : DuelStatus.draw;
      _coordinator.socialRepo.saveDuel(duel.copyWith(status: newStatus));
      if (newStatus == DuelStatus.userWon) {
        _coordinator.notifyDuelWon();
      }
      _activeDuel = null;
    }
  }

  // ─── Group Challenge ───────────────────────────────────────────────────────

  bool createGroupChallenge({
    required String name,
    required String description,
    required double targetPoints,
    required int durationDays,
    required List<String> memberNames,
  }) {
    if (_activeGroupChallenge != null) return false;
    final challenge = GroupChallenge(
      name: name.trim(),
      description: description.trim(),
      targetPoints: targetPoints,
      membersJson: jsonEncode(memberNames),
      startAt: DateTime.now(),
      endAt: DateTime.now().add(Duration(days: durationDays)),
    );
    _coordinator.socialRepo.saveGroupChallenge(challenge);
    _load();
    notifyListeners();
    return true;
  }

  void syncGroupChallengeProgress() {
    final challenge = _activeGroupChallenge;
    if (challenge == null) return;
    final earned = _coordinator.txRepo.getEarnedSince(challenge.startAt);
    final updated = challenge.copyWith(
      currentPoints: earned,
      status: earned >= challenge.targetPoints
          ? GroupChallengeStatus.completed
          : GroupChallengeStatus.active,
    );
    _coordinator.socialRepo.saveGroupChallenge(updated);
    _load();
    notifyListeners();
  }

  void dismissGroupChallenge() {
    final challenge = _activeGroupChallenge;
    if (challenge == null) return;
    _coordinator.socialRepo.deleteGroupChallenge(challenge.id);
    _load();
    notifyListeners();
  }

  void _checkExpiredGroupChallenge() {
    final c = _activeGroupChallenge;
    if (c != null && c.isActive && DateTime.now().isAfter(c.endAt)) {
      final status = c.currentPoints >= c.targetPoints
          ? GroupChallengeStatus.completed
          : GroupChallengeStatus.failed;
      final resolved = c.copyWith(status: status);
      _coordinator.socialRepo.saveGroupChallenge(resolved);
      _activeGroupChallenge = resolved;
    }
  }

  List<String> getMembersFromChallenge(GroupChallenge challenge) {
    try {
      final list = jsonDecode(challenge.membersJson) as List<dynamic>;
      return list.cast<String>();
    } catch (_) {
      return const [];
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
