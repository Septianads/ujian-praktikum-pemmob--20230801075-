import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'home_screen.dart';
import 'create_ticket_screen.dart';
import 'detail_ticket_screen.dart';
import 'summary_screen.dart';

class TicketShell extends StatefulWidget {
  final List<Ticket> initialTickets;
  final Locale locale;
  final Function(Locale) onLanguageChanged;
  final bool isDark;
  final VoidCallback onThemeChanged;

  const TicketShell({
    super.key,
    required this.initialTickets,
    required this.locale,
    required this.onLanguageChanged,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  State<TicketShell> createState() => _TicketShellState();
}

class _TicketShellState extends State<TicketShell> {
  late List<Ticket> _tickets;
  late Locale _locale;
  late bool _isDark;

  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tickets = List.from(widget.initialTickets);
    _locale = widget.locale;
    _isDark = widget.isDark;
  }

  Future<void> _save() async {
    await _storage.saveTickets(_tickets);
  }

  Future<void> _createTicket(Ticket ticket) async {
    final newId = _tickets.isEmpty
        ? 6
        : _tickets.map((t) => t.id).reduce(
          (a, b) => a > b ? a : b,
    ) + 1;

    final newTicket = ticket.copyWith(id: newId);

    await _api.createTicket(newTicket);

    if (!mounted) return;

    setState(() {
      _tickets.insert(0, newTicket);
    });

    await _save();
  }

  Future<void> _deleteTicket(Ticket ticket) async {
    final lang = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(lang.delete),
          content: Text(lang.confirmDelete),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: Text(lang.no),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: Text(lang.yes),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _api.deleteTicket(ticket.id);

      if (!mounted) return;

      setState(() {
        _tickets.removeWhere((t) => t.id == ticket.id);
      });

      await _save();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(lang.ticketDeleted)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  Future<void> _updateStatus(
      Ticket ticket,
      String status,
      ) async {
    final index = _tickets.indexWhere(
          (t) => t.id == ticket.id,
    );

    if (index == -1) return;

    setState(() {
      _tickets[index] = ticket.copyWith(status: status);
    });

    await _save();
  }

  void _openDetail(Ticket ticket) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailTicketScreen(
          ticket: ticket,
          onUpdateStatus: (status) async {
            await _updateStatus(ticket, status);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppLocalizations.of(context)!;

    final pages = [
      HomeScreen(
        tickets: _tickets,
        onDetail: _openDetail,
        onDelete: _deleteTicket,
      ),

      CreateTicketScreen(
        onSubmit: _createTicket,
      ),

      SummaryScreen(
        tickets: _tickets,
        locale: _locale,
        onLanguageChanged: (locale) {
          setState(() => _locale = locale);
          widget.onLanguageChanged(locale);
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('20230801075 - ${lang.appTitle}'),
        actions: [
          IconButton(
            tooltip: widget.isDark
                ? lang.lightMode
                : lang.darkMode,
            onPressed: () {
              setState(() => _isDark = !_isDark);
              widget.onThemeChanged();
            },
            icon: Icon(
              _isDark ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),

      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: lang.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_circle_outline),
            selectedIcon: const Icon(Icons.add_circle),
            label: lang.createReport,
          ),
          NavigationDestination(
            icon: const Icon(Icons.analytics_outlined),
            selectedIcon: const Icon(Icons.analytics),
            label: lang.reportSummary,
          ),
        ],
      ),
    );
  }
}