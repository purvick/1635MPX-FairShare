import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:provider/provider.dart';
import '../models/member.dart';
import '../viewmodels/chore_viewmodel.dart';

class LeaderboardView extends StatelessWidget {
  const LeaderboardView({super.key, required this.state});
  final ChoreState state;

  /// The pet evolves as a roommate earns points.
  static (String emoji, String name) _pet(int points) {
    if (points >= 200) return ('🐉', 'Dragon');
    if (points >= 100) return ('🦁', 'Lion');
    if (points >= 50) return ('🦊', 'Fox');
    if (points >= 20) return ('🐱', 'Kitten');
    if (points >= 10) return ('🐣', 'Chick');
    return ('🥚', 'Egg');
  }

  static const _trophies = ['🏆', '🥈', '🥉'];

  Future<void> _confirmRemove(BuildContext context, Member member) async {
    final vm = context.read<ChoreViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final view = View.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${member.name}?'),
        content: const Text(
          'Their unfinished chores will move to the other roommates. '
          'Their points will be removed from the leaderboard.',
        ),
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

    await vm.removeMember(member.id);
    SemanticsService.sendAnnouncement(
      view,
      '${member.name} removed',
      TextDirection.ltr,
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${member.name} removed'),
          action: SnackBarAction(label: 'Undo', onPressed: vm.undoRemoveMember),
        ),
      );
  }

  Widget _rankBadge(BuildContext context, int i) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Rank ${i + 1}',
      child: ExcludeSemantics(
        child: SizedBox(
          width: 44,
          child: Center(
            child: i < _trophies.length
                ? Text(_trophies[i], style: const TextStyle(fontSize: 30))
                : CircleAvatar(
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                    child: Text('${i + 1}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sorted = [...state.members]
      ..sort((a, b) => b.points.compareTo(a.points));
    if (sorted.isEmpty) {
      return const Center(
          child: Text('No roommates yet. Tap the person icon to add one.'));
    }
    return ListView(padding: const EdgeInsets.only(top: 8, bottom: 96), children: [
      for (var i = 0; i < sorted.length; i++)
        MergeSemantics(
          child: Semantics(
            customSemanticsActions: {
              const CustomSemanticsAction(label: 'Remove roommate'): () =>
                  _confirmRemove(context, sorted[i]),
            },
            child: Dismissible(
              key: ValueKey(sorted[i].id),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) async {
                await _confirmRemove(context, sorted[i]);
                return false; // the ViewModel updates the list, not the widget
              },
              background: Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                decoration: BoxDecoration(
                  color: scheme.error,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.person_remove, color: scheme.onError),
              ),
              child: Card(
                color: i == 0 && sorted[i].points > 0
                    ? scheme.primaryContainer
                    : null,
                child: ListTile(
                  onLongPress: () => _confirmRemove(context, sorted[i]),
                  leading: _rankBadge(context, i),
                  title: Row(children: [
                    Flexible(
                      child: Text(
                        sorted[i].name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ExcludeSemantics(
                      child: Text(_pet(sorted[i].points).$1,
                          style: const TextStyle(fontSize: 22)),
                    ),
                  ]),
                  subtitle: Text(
                      '${sorted[i].points} pts  •  ${_pet(sorted[i].points).$2}'),
                  trailing: IconButton(
                    tooltip: 'Remove ${sorted[i].name}',
                    icon: const Icon(Icons.person_remove_outlined),
                    onPressed: () => _confirmRemove(context, sorted[i]),
                  ),
                ),
              ),
            ),
          ),
        ),
    ]);
  }
}