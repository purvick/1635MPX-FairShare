import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/chore.dart';
import '../models/member.dart';
import '../services/quote_service.dart';
import '../services/storage_service.dart';

enum ViewStatus { loading, error, empty, ready }

/// Immutable snapshot of everything the views render.
@immutable
class ChoreState {
  final ViewStatus status;
  final List<Chore> chores;
  final List<Member> members;
  final String? error;
  const ChoreState({
    this.status = ViewStatus.loading,
    this.chores = const [],
    this.members = const [],
    this.error,
  });

  ChoreState copyWith({ViewStatus? status, List<Chore>? chores,
          List<Member>? members, String? error}) =>
      ChoreState(
        status: status ?? this.status,
        chores: chores ?? this.chores,
        members: members ?? this.members,
        error: error,
      );
}

class ChoreViewModel extends ChangeNotifier {
  ChoreViewModel(this._storage, {Random? rng, QuoteService? quotes})
      : _rng = rng ?? Random(),
        _quotes = quotes ?? QuoteService();

  final StorageService _storage;
  final QuoteService _quotes;
  final Random _rng;

  ChoreState _state = const ChoreState();
  ChoreState get state => _state;

  /// Every state change goes through here, so the lists the views see
  /// can never be modified from outside the ViewModel.
  void _set(ChoreState s) {
    _state = ChoreState(
      status: s.status,
      chores: List.unmodifiable(s.chores),
      members: List.unmodifiable(s.members),
      error: s.error,
    );
    notifyListeners();
  }

  ViewStatus _statusFor(List<Chore> c) => c.isEmpty ? ViewStatus.empty : ViewStatus.ready;

  Future<void> start() async {
    _set(const ChoreState(status: ViewStatus.loading));
    try {
      final (members, chores) = await _storage.load();
      _set(ChoreState(members: members, chores: chores, status: _statusFor(chores)));
    } catch (e) {
      _set(ChoreState(status: ViewStatus.error, error: e.toString()));
    }
  }

  /// Used by the error screen's Retry button. The short pause lets the
  /// loading spinner show instead of flashing past.
  Future<void> retry() async {
    _set(const ChoreState(status: ViewStatus.loading));
    await Future.delayed(const Duration(milliseconds: 600));
    await start();
  }

  /// Demo helper: puts the app into its error state on demand.
  void showError(String message) =>
      _set(_state.copyWith(status: ViewStatus.error, error: message));

  Future<void> _commit(List<Member> members, List<Chore> chores) async {
    _set(_state.copyWith(members: members, chores: chores, status: _statusFor(chores)));
    try {
      await _storage.save(members, chores);
    } catch (e) {
      _set(_state.copyWith(status: ViewStatus.error, error: e.toString()));
    }
  }

  String _id() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> addMember(String name) => _commit(
      [..._state.members, Member(id: _id(), name: name)], _state.chores);

  Future<void> addChore(String title, int points) => _commit(
      _state.members, [..._state.chores, Chore(id: _id(), title: title, points: points)]);

  List<Member>? _undoMembers;
  List<Chore>? _undoChores;

  /// An assigned chore that isn't done yet: "pending" (Not done) or "in_progress".
  bool _isOpen(Chore c) => c.status == 'pending' || c.status == 'in_progress';

  /// Removes a member. Their unfinished chores move to whoever has the
  /// fewest open chores. Returns false if the id wasn't found.
  Future<bool> removeMember(String memberId) {
    final exists = _state.members.any((m) => m.id == memberId);
    if (!exists) return Future.value(false);

    _undoMembers = _state.members;
    _undoChores = _state.chores;

    final remaining = _state.members.where((m) => m.id != memberId).toList();

    int openCount(List<Chore> chores, String id) =>
        chores.where((c) => c.assignedTo == id && _isOpen(c)).length;

    var chores = _state.chores;
    if (remaining.isNotEmpty) {
      for (final c in _state.chores) {
        if (c.assignedTo != memberId || !_isOpen(c)) continue;
        final next = remaining.reduce((a, b) =>
            openCount(chores, a.id) <= openCount(chores, b.id) ? a : b);
        chores = [
          for (final x in chores)
            if (x.id == c.id)
              x.copyWith(assignedTo: next.id, lastAssignedTo: next.id)
            else
              x,
        ];
      }
    }
    return _commit(remaining, chores).then((_) => true);
  }

  Future<void> undoRemoveMember() async {
    final members = _undoMembers;
    final chores = _undoChores;
    if (members == null || chores == null) return;
    _undoMembers = null;
    _undoChores = null;
    await _commit(members, chores);
  }

  /// Deletes a chore. Returns false if the id wasn't found.
  Future<bool> removeChore(String choreId) async {
    if (!_state.chores.any((c) => c.id == choreId)) return false;
    _undoMembers = _state.members;
    _undoChores = _state.chores;
    await _commit(
      _state.members,
      _state.chores.where((c) => c.id != choreId).toList(),
    );
    return true;
  }

  Future<void> undoRemoveChore() => undoRemoveMember();

  /// Pure logic, so it's unit-testable. Avoids repeating the last person.
  static Member pickRoommate(List<Member> members, String? lastAssigned, Random rng) {
    final pool = members.length > 1
        ? members.where((m) => m.id != lastAssigned).toList()
        : members;
    return pool[rng.nextInt(pool.length)];
  }

  Member? pickFor(Chore c) =>
      _state.members.isEmpty ? null : pickRoommate(_state.members, c.lastAssignedTo, _rng);

  Future<void> assign(Chore c, Member m) => _commit(
        _state.members,
        [for (final x in _state.chores)
          if (x.id == c.id) x.copyWith(status: 'pending', assignedTo: m.id, lastAssignedTo: m.id) else x],
      );

  /// Flips an assigned chore between "Not done" (pending) and "In progress".
  Future<void> toggleInProgress(Chore c) => _commit(
        _state.members,
        [
          for (final x in _state.chores)
            if (x.id == c.id && _isOpen(x))
              x.copyWith(status: x.status == 'pending' ? 'in_progress' : 'pending')
            else
              x,
        ],
      );

  /// Marks done, awards points, then fetches a quote from the API.
  Future<Quote> complete(Chore c) async {
    await _commit(
      [for (final m in _state.members)
        if (m.id == c.assignedTo) m.copyWith(points: m.points + c.points) else m],
      [for (final x in _state.chores)
        if (x.id == c.id) x.copyWith(status: 'done') else x],
    );
    return _quotes.fetch();
  }
}