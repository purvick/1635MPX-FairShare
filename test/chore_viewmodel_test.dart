import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/chore.dart';
import 'package:flutter_application_1/models/member.dart';
import 'package:flutter_application_1/services/storage_service.dart';
import 'package:flutter_application_1/viewmodels/chore_viewmodel.dart';

/// In-memory stand-in for StorageService so tests don't touch the disk.
class FakeStorage implements StorageService {
  List<Member> members = [];
  List<Chore> chores = [];

  @override
  Future<(List<Member>, List<Chore>)> load() async => (members, chores);

  @override
  Future<void> save(List<Member> m, List<Chore> c) async {
    members = m;
    chores = c;
  }
}

void main() {
  late FakeStorage storage;
  late ChoreViewModel vm;
  late Member a;
  late Member b;

  setUp(() async {
    storage = FakeStorage();
    vm = ChoreViewModel(storage);
    await vm.start();

    // addMember builds ids from the clock, so pause briefly to keep them unique.
    await vm.addMember('A');
    await Future.delayed(const Duration(milliseconds: 2));
    await vm.addMember('B');
    a = vm.state.members[0];
    b = vm.state.members[1];

    await vm.addChore('Dishes', 5);
    await vm.assign(vm.state.chores.first, a); // chore is now pending, assigned to A
  });

  test('removeMember moves open chores to the remaining member', () async {
    await vm.removeMember(a.id);

    expect(vm.state.members.map((m) => m.id), [b.id]);
    expect(vm.state.chores.first.assignedTo, b.id);
  });

  test('removeMember saves to storage', () async {
    await vm.removeMember(a.id);

    expect(storage.members.map((m) => m.id), [b.id]);
  });

  test('undoRemoveMember restores the member and the chore', () async {
    await vm.removeMember(a.id);
    await vm.undoRemoveMember();

    expect(vm.state.members.length, 2);
    expect(vm.state.chores.first.assignedTo, a.id);
  });

  test('removeMember with an unknown id changes nothing', () async {
    final result = await vm.removeMember('nope');

    expect(result, false);
    expect(vm.state.members.length, 2);
  });

  test('state lists cannot be modified from outside', () {
    expect(() => vm.state.chores.add(const Chore(id: 'x', title: 'x')),
        throwsUnsupportedError);
    expect(() => vm.state.members.clear(), throwsUnsupportedError);
  });

  test('removeChore deletes the chore and undo restores it', () async {
    final id = vm.state.chores.first.id;

    expect(await vm.removeChore(id), true);
    expect(vm.state.chores, isEmpty);
    expect(vm.state.status, ViewStatus.empty);

    await vm.undoRemoveChore();
    expect(vm.state.chores.length, 1);
  });

  test('removeChore with an unknown id changes nothing', () async {
    expect(await vm.removeChore('nope'), false);
    expect(vm.state.chores.length, 1);
  });
}