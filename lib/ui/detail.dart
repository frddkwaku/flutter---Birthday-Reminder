// lib/screens/details_screen.dart
import 'dart:io';
import 'package:birthday_app/providers_Model/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers_Model/BirthdayModel.dart';
import 'package:go_router/go_router.dart';

class DetailsScreen extends ConsumerWidget {
  final int? id;
  const DetailsScreen({Key? key, this.id}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) return const Scaffold(body: Center(child: Text('No id')));

    final b = ref
        .watch(birthdayListProvider)
        .firstWhere(
          (e) => e.id == id,
          orElse: () => Birthday(
            id: id,
            name: 'Unknown',
            birthdate: DateTime.now().millisecondsSinceEpoch,
          ),
        );

    final dob = DateTime.fromMillisecondsSinceEpoch(b.birthdate);
    final now = DateTime.now();
    var age = now.year - dob.year;
    final next = DateTime(now.year, dob.month, dob.day);
    if (next.isBefore(now) || next.isAtSameMomentAs(now)) {
      age += 1;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Details')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            if (b.imagePath != null) Image.file(File(b.imagePath!)),
            const SizedBox(height: 8),
            Text(
              b.name ?? 'No name',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text('DOB: ${dob.month}/${dob.day}/${dob.year}'),
            if ((b.position ?? '').isNotEmpty) Text('Position: ${b.position}'),
            const SizedBox(height: 12),
            Text('Next age: $age'),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/edit/${b.id}'),
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete?'),
                          content: const Text('Delete this birthday?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await ref
                            .read(birthdayListProvider.notifier)
                            .deleteBirthday(b.id!);
                        context.go('/');
                      }
                    },
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
