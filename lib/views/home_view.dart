import 'package:flutter/foundation.dart';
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
          title: const Text('Fair Share'),
          actions: [
            if (kDebugMode)
              PopupMenuButton<String>(
                tooltip: 'Demo tools',
                icon: const Icon(Icons.bug_report_outlined),
                onSelected: (v) {
                  if (v == 'error') vm.showError('Simulated storage failure');
                  if (v == 'reload') vm.retry();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'error', child: Text('Simulate error')),
                  PopupMenuItem(value: 'reload', child: Text('Reload data')),
                ],
              ),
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
            onRemove: (c) => _removeChore(context, vm, c),
            onRetry: vm.retry,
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

  Future<void> _removeChore(BuildContext context, ChoreViewModel vm, Chore c) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove "${c.title}"?'),
        content: Text(c.status == 'done'
            ? 'Points already earned will stay on the leaderboard.'
            : 'This chore will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await vm.removeChore(c.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${c.title}" removed'),
          action: SnackBarAction(label: 'Undo', onPressed: vm.undoRemoveChore),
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