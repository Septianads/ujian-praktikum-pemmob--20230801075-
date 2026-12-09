import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../widgets/ticket_card.dart';

class HomeScreen extends StatelessWidget {
  final List<Ticket> tickets;
  final Function(Ticket) onDetail;
  final Function(Ticket) onDelete;

  const HomeScreen({
    super.key,
    required this.tickets,
    required this.onDetail,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final lang = AppLocalizations.of(context)!;

    return Scaffold(
      body: tickets.isEmpty
          ? Center(child: Text(lang.noTickets))
          : ListView.builder(
        padding: const EdgeInsets.only(top: 10, bottom: 20),
        itemCount: tickets.length,
        itemBuilder: (context, index) {
          final ticket = tickets[index];

          return TicketCard(
            ticket: ticket,
            onTap: () => onDetail(ticket),
            onDelete: () => onDelete(ticket),
          );
        },
      ),
    );
  }
}