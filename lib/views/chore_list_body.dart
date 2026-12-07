import 'package:flutter/material.dart';
import '../models/chore.dart';
import '../viewmodels/chore_viewmodel.dart';

class ChoreListBody extends StatelessWidget {
  const ChoreListBody({
    super.key,
    required this.state,
    this.onComplete,
    this.onSpin,
    this.onToggleProgress,
    this.onRemove,
    this.onRetry,
  });
  final ChoreState state;
  final void Function(Chore)? onComplete, onSpin, onToggleProgress, onRemove;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case ViewStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case ViewStatus.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.error_outline,
                  size: 48, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 12),
              Text('Something went wrong: ${state.error}',
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ]),
          ),
        );
      case ViewStatus.empty:
        return const Center(child: Text('No chores yet. Tap + to add one!'));
      case ViewStatus.ready:
        return ListView(children: [for (final c in state.chores) _card(context, c)]);
    }
  }

  Widget _trailing(Chore c) {
    final Widget? action = switch (c.status) {
      'unassigned' => IconButton(
          tooltip: 'Spin the wheel',
          icon: const Icon(Icons.casino),
          onPressed: () => onSpin?.call(c)),
      'pending' => IconButton(
          tooltip: 'Mark in progress',
          icon: const Icon(Icons.play_circle_outline),
          onPressed: () => onToggleProgress?.call(c)),
      'in_progress' => IconButton(
          tooltip: 'Mark not done',
          icon: const Icon(Icons.pause_circle_outline),
          onPressed: () => onToggleProgress?.call(c)),
      _ => null,
    };
    return Row(mainAxisSize: MainAxisSize.min, children: [
      ?action,
      IconButton(
        tooltip: 'Remove ${c.title}',
        icon: const Icon(Icons.delete_outline),
        onPressed: () => onRemove?.call(c),
      ),
    ]);
  }

  Widget _card(BuildContext context, Chore c) {
    final who = state.members.where((m) => m.id == c.assignedTo).firstOrNull?.name;
    final isOpen = c.status == 'pending' || c.status == 'in_progress';
    final scheme = Theme.of(context).colorScheme;

    final deleteBackground = Container(
      color: scheme.error,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Icon(Icons.delete, color: scheme.onError),
    );

    final card = Card(
      child: ListTile(
        isThreeLine: isOpen,
        title: Text(c.title),
        subtitle: Text(switch (c.status) {
          'pending' =>
            'Assigned to ${who ?? '?'}  •  Not done\nSwipe right to complete',
          'in_progress' =>
            'Assigned to ${who ?? '?'}  •  In progress\nSwipe right to complete',
          'done' => 'Done by ${who ?? '?'}',
          _ => 'Not assigned yet',
        }),
        leading: Chip(label: Text('${c.points} pts')),
        trailing: _trailing(c),
      ),
    );

    return Dismissible(
      key: ValueKey(c.id),
      // Open chores: swipe right = complete, swipe left = remove.
      // Other chores: swipe left = remove.
      direction: isOpen ? DismissDirection.horizontal : DismissDirection.endToStart,
      background: isOpen
          ? Container(
              color: Colors.green.shade800,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 24),
              child: const Icon(Icons.check, color: Colors.white),
            )
          : deleteBackground,
      secondaryBackground: isOpen ? deleteBackground : null,
      confirmDismiss: (dir) async {
        if (dir == DismissDirection.startToEnd) {
          onComplete?.call(c);
        } else {
          onRemove?.call(c);
        }
        return false; // the ViewModel updates the list, not the widget
      },
      child: card,
    );
  }
}