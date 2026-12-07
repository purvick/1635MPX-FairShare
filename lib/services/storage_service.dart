import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chore.dart';
import '../models/member.dart';

class StorageService {
  static const _key = 'chore_wheel_v1';

  Future<(List<Member>, List<Chore>)> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return (<Member>[], <Chore>[]);
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return (
      (j['members'] as List).map((e) => Member.fromJson(e)).toList(),
      (j['chores'] as List).map((e) => Chore.fromJson(e)).toList(),
    );
  }

  Future<void> save(List<Member> members, List<Chore> chores) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'members': members.map((m) => m.toJson()).toList(),
        'chores': chores.map((c) => c.toJson()).toList(),
      }),
    );
  }
}