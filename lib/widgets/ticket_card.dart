import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../l10n/app_localizations.dart';

class TicketCard extends StatelessWidget {
final Ticket ticket;
final VoidCallback onTap;
final VoidCallback onDelete;

const TicketCard({
super.key,
required this.ticket,
required this.onTap,
required this.onDelete,
});

Color get statusColor {
switch (ticket.status) {
case 'In Progress':
return Colors.orange;
case 'Resolved':
return Colors.green;
default:
return Colors.red;
}
}

@override
Widget build(BuildContext context) {
final lang = AppLocalizations.of(context)!;

String statusText;

switch (ticket.status) {
case 'In Progress':
statusText = lang.inProgress;
break;
case 'Resolved':
statusText = lang.resolved;
break;
default:
statusText = lang.open;
}
return Card(
  margin: const EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 7,
  ),
  child: InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: lang.delete,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ticket.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Chip(
                label: Text(ticket.category),
                avatar: const Icon(
                  Icons.category,
                  size: 16,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Text(
            'Ticket ID: ${ticket.id}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  ),
);
}
}