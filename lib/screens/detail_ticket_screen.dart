import 'package:flutter/material.dart';
import '../models/ticket.dart';

class DetailTicketScreen extends StatefulWidget {
  final Ticket ticket;
  final Function(String) onUpdateStatus;

  const DetailTicketScreen({
    super.key,
    required this.ticket,
    required this.onUpdateStatus,
  });

  @override
  State<DetailTicketScreen> createState() =>
      _DetailTicketScreenState();
}

class _DetailTicketScreenState
    extends State<DetailTicketScreen> {
  late String _status;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _status = widget.ticket.status;
  }

  String _statusLabel(AppLocalizations lang) {
    switch (_status) {
      case 'In Progress':
        return lang.inProgress;
      case 'Resolved':
        return lang.resolved;
      default:
        return lang.open;
    }
  }

  Color _statusColor() {
    switch (_status) {
      case 'In Progress':
        return Colors.orange;
      case 'Resolved':
        return Colors.green;
      default:
        return Colors.red;
    }
  }

  Future<void> _update() async {
    setState(() => _updating = true);

    try {
      await widget.onUpdateStatus(_status);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.statusUpdated,
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _updating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppLocalizations.of(context)!;
    final ticket = widget.ticket;

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.detail),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ticket.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),

            const SizedBox(height: 15),

            Chip(
              label: Text(ticket.category),
              avatar: const Icon(Icons.category),
            ),

            const SizedBox(height: 15),

            Text(
              lang.description,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(ticket.description),

            const SizedBox(height: 25),

            Text(
              lang.location,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${lang.latitude}: ${ticket.latitude}'),
                    const SizedBox(height: 8),
                    Text('${lang.longitude}: ${ticket.longitude}'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              lang.updateStatus,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _statusColor().withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.circle,
                    color: _statusColor(),
                    size: 14,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _statusLabel(lang),
                    style: TextStyle(
                      color: _statusColor(),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: _status,
              decoration: InputDecoration(
                labelText: lang.updateStatus,
              ),
              items: [
                DropdownMenuItem(
                  value: 'Open',
                  child: Text(lang.open),
                ),
                DropdownMenuItem(
                  value: 'In Progress',
                  child: Text(lang.inProgress),
                ),
                DropdownMenuItem(
                  value: 'Resolved',
                  child: Text(lang.resolved),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _status = value);
                }
              },
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _updating ? null : _update,
                child: Text(
                  _updating ? lang.loading : lang.save,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}