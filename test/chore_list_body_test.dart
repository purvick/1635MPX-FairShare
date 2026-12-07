import 'package:flutter_application_1/models/chore.dart';
import 'package:flutter_application_1/viewmodels/chore_viewmodel.dart';
import 'package:flutter_application_1/views/chore_list_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(ChoreState s) =>
    MaterialApp(home: Scaffold(body: ChoreListBody(state: s)));

void main() {
  testWidgets('loading shows spinner', (t) async {
    await t.pumpWidget(wrap(const ChoreState()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('empty shows message', (t) async {
    await t.pumpWidget(wrap(const ChoreState(status: ViewStatus.empty)));
    expect(find.textContaining('No chores yet'), findsOneWidget);
  });

  testWidgets('error shows message and Retry button', (t) async {
    await t.pumpWidget(wrap(const ChoreState(
        status: ViewStatus.error, error: 'boom')));
    expect(find.textContaining('boom'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('ready shows chore title and points', (t) async {
    await t.pumpWidget(wrap(const ChoreState(
      status: ViewStatus.ready,
      chores: [Chore(id: '1', title: 'Dishes', points: 15)],
    )));
    expect(find.text('Dishes'), findsOneWidget);
    expect(find.text('15 pts'), findsOneWidget);
  });

  testWidgets('ready shows a remove button for each chore', (t) async {
    await t.pumpWidget(wrap(const ChoreState(
      status: ViewStatus.ready,
      chores: [Chore(id: '1', title: 'Dishes', points: 15)],
    )));
    expect(find.byTooltip('Remove Dishes'), findsOneWidget);
  });
}