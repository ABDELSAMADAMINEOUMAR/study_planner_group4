import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient get supabase => Supabase.instance.client;

Future<int> insertGoal(Map<String, dynamic> goal) async {
  final row = await supabase
      .from('goals')
      .insert({
        'subject': goal['subject'],
        'hours': goal['hours'],
        'done': goal['done'],
      })
      .select()
      .single();
  return row['id'] as int;
}


Future<List<Map<String, dynamic>>> getGoals() async {
  final rows = await supabase.from('goals').select().order('id');
  return List<Map<String, dynamic>>.from(rows);
}

Future<void> updateGoal(int id, bool done) async {
  await supabase.from('goals').update({'done': done}).eq('id', id);
}

Future<void> deleteGoal(int id) async {
  await supabase.from('goals').delete().eq('id', id);
}
