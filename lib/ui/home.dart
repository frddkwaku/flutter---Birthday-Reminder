import 'dart:io';
import 'package:birthday_app/providers_Model/BirthdayModel.dart';
import 'package:birthday_app/providers_Model/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  int daysUntilNext(DateTime dob) {
    final now = DateTime.now();
    var next = DateTime(now.year, dob.month, dob.day);
    if (!next.isAfter(now)) next = DateTime(now.year + 1, dob.month, dob.day);
    return next.difference(now).inDays;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Birthday = ref.watch(birthdayListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Birthdays')),
      body: Birthday.isEmpty
          ? const Center(
              child: Text('Birthday list is empty!. Tap + to add one'),
            )
          : ListView.builder(
              itemCount: Birthday.length,
              itemBuilder: (context, i) {
                final b = Birthday[i];
                final dob = DateTime.fromMillisecondsSinceEpoch(b.birthdate);
                final days = daysUntilNext(dob);
                final subtitle = '${dob.month}/${dob.day} .${days}d';

                Widget leading;
                if (b.imagePath != null && b.imagePath!.isNotEmpty) {
                  final file = File(b.imagePath!);
                  leading = CircleAvatar(
                    backgroundImage: file.existsSync() ? FileImage(file) : null,
                    child: file.existsSync()
                        ? null
                        : Text(b.name?.substring(0, 1) ?? '?'),
                  );
                } else {
                  leading = CircleAvatar(
                    child: Text(b.name?.substring(0, 1) ?? '?'),
                  );
                }

                return ListTile(
                  leading: leading,
                  title: Text(b.name ?? 'No name'),
                  subtitle: Text(subtitle),
                  trailing: Text('${days}d'),
                  onTap: () => context.go('/details/${b.id}'),
                  onLongPress: () => context.go('/edit/${b.id}'),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
