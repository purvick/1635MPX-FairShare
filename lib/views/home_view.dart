import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/chore.dart';
import '../viewmodels/chore_viewmodel.dart';
import 'chore_list_body.dart';
import 'leaderboard_view.dart';
import 'wheel_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChoreViewModel>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
            title: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.casino_rounded,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            const Text(
              'FAIR SHARE',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
          ]),
          actions: [
            IconButton(
              tooltip: 'Add roommate',
              icon: const Icon(Icons.person_add),
              onPressed: () => _addMember(context, vm),
            ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'Chores'), Tab(text: 'Leaderboard')]),
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Add chore',
          onPressed: () => _addChore(context, vm),
          child: const Icon(Icons.add),
        ),
        body: TabBarView(children: [
          ChoreListBody(
            state: vm.state,
            onSpin: (c) {
              if (vm.state.members.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Add roommates first!')));
                return;
              }
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => WheelView(chore: c)));
            },
            onComplete: (c) => _complete(context, vm, c),
            onToggleProgress: (c) => vm.toggleInProgress(c),
          ),
          LeaderboardView(state: vm.state),
        ]),
      ),
    );
  }

  Future<void> _complete(BuildContext context, ChoreViewModel vm, Chore c) async {
    final quote = await vm.complete(c);
    if (!context.mounted) return;
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('+${c.points} points! 🎉'),
        content: Text(
            '"${quote.text}"\n\n— ${quote.author}${quote.offline ? '\n\n(offline quote)' : ''}'),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Nice'))],
      ),
    );
  }

  void _addMember(BuildContext context, ChoreViewModel vm) {
    final name = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New roommate'),
        content: TextField(controller: name, autofocus: true,
            decoration: const InputDecoration(labelText: 'Name')),
        actions: [
          TextButton(
            onPressed: () {
              if (name.text.trim().isNotEmpty) vm.addMember(name.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addChore(BuildContext context, ChoreViewModel vm) {
    final title = TextEditingController();
    final pts = TextEditingController(text: '10');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New chore'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
          TextField(controller: pts, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Points')),
        ]),
        actions: [
          TextButton(
            onPressed: () {
              if (title.text.trim().isNotEmpty) {
                vm.addChore(title.text.trim(), int.tryParse(pts.text) ?? 10);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}