import 'package:flutter/material.dart';
import '../models/ticket.dart';

class SummaryScreen extends StatelessWidget {
  final List<Ticket> tickets;
  final Locale locale;
  final Function(Locale) onLanguageChanged;

  const SummaryScreen({
    super.key,
    required this.tickets,
    required this.locale,
    required this.onLanguageChanged,
  });

  int countStatus(String status) {
    return tickets.where((t) => t.status == status).length;
  }

  Widget summaryCard(
      BuildContext context,
      String title,
      int count,
      Color color,
      IconData icon,
      ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withAlpha(30),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppLocalizations.of(context)!;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            lang.reportSummary,
            style: Theme.of(context).textTheme.headlineSmall,
          ),

          const SizedBox(height: 15),

          summaryCard(
            context,
            lang.totalTickets,
            tickets.length,
            Colors.teal,
            Icons.confirmation_number,
          ),

          summaryCard(
            context,
            lang.summaryOpen,
            countStatus('Open'),
            Colors.red,
            Icons.lock_open,
          ),

          summaryCard(
            context,
            lang.summaryProgress,
            countStatus('In Progress'),
            Colors.orange,
            Icons.pending_actions,
          ),

          summaryCard(
            context,
            lang.summaryResolved,
            countStatus('Resolved'),
            Colors.green,
            Icons.check_circle,
          ),

          const SizedBox(height: 25),

          Text(
            lang.profile,
            style: Theme.of(context).textTheme.titleLarge,
          ),

          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: const Text('Student'),
              subtitle: const Text('NIM: 20230801075'),
            ),
          ),

          const SizedBox(height: 25),

          Text(
            lang.settings,
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: 10),

          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(lang.language),
              trailing: DropdownButton<Locale>(
                value: locale,
                underline: const SizedBox(),
                items: [
                  DropdownMenuItem(
                    value: const Locale('en'),
                    child: Text(lang.english),
                  ),
                  DropdownMenuItem(
                    value: const Locale('id'),
                    child: Text(lang.indonesian),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    onLanguageChanged(value);
                  }
                },
              ),
            ),
          ),

          const SizedBox(height: 15),

          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(lang.appTitle),
              subtitle: const Text(
                'Version 1.0.0\nStudent NIM: 20230801075',
              ),
            ),
          ),
        ],
      ),
    );
  }
}