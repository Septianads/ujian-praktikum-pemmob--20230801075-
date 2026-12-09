import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import '../models/ticket.dart';

class StorageService {
  Future<File> get _file async {
    final directory = await getApplicationDocumentsDirectory();

    return File('${directory.path}/tickets.json');
  }

  Future<List<Ticket>> loadTickets() async {
    try {
      final file = await _file;

      if (!await file.exists()) {
        return [];
      }

      final content = await file.readAsString();

      if (content.isEmpty) return [];

      final List data = jsonDecode(content);

      return data
          .map((item) => Ticket.fromJson(item))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveTickets(List<Ticket> tickets) async {
    final file = await _file;

    final data = tickets
        .map((ticket) => ticket.toJson())
        .toList();

    await file.writeAsString(
      jsonEncode(data),
      flush: true,
    );
  }
}