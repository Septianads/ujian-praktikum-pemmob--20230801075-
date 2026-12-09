import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ticket.dart';

class ApiService {
static const String baseUrl =
'https://jsonplaceholder.typicode.com/posts';

Future<List<Ticket>> getTickets() async {
final response = await http.get(
Uri.parse('$baseUrl?_limit=5'),
);

if (response.statusCode == 200) {
final List data = jsonDecode(response.body);

return data.asMap().entries.map((entry) {
final index = entry.key;
final item = entry.value;

final categories = [
'Hardware',
'Software',
'Network',
];

return Ticket(
  id: item['id'],
  title: item['title'],
  description: item['body'],
  category: categories[index % 3],
  status: 'Open',
  latitude: -6.1754,
  longitude: 106.8272,
);
}).toList();
}

throw Exception('Failed to load tickets');
}

Future<void> createTicket(Ticket ticket) async {
  final response = await http.post(
    Uri.parse(baseUrl),
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode({
      'title': ticket.title,
      'body':
      '${ticket.description}\nReported by student NIM 20230801075.',
      'category': ticket.category,
      'status': ticket.status,
      'latitude': ticket.latitude,
      'longitude': ticket.longitude,
      'userId': 1,
    }),
  );

  if (response.statusCode != 201) {
    throw Exception('Failed to create ticket');
  }
}

Future<void> deleteTicket(int id) async {
  final response = await http.delete(
    Uri.parse('$baseUrl/$id'),
  );

  if (response.statusCode != 200 &&
      response.statusCode != 204) {
    throw Exception('Failed to delete ticket');
  }
}
}