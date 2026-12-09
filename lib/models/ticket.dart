import 'package:flutter/material.dart';
class Ticket {
final int id;
final String title;
final String description;
final String category;
final String status;
final double latitude;
final double longitude;

Ticket({
required this.id,
required this.title,
required this.description,
required this.category,
required this.status,
required this.latitude,
required this.longitude,
});

factory Ticket.fromJson(Map<String, dynamic> json) {
return Ticket(
id: json['id'] ?? 0,
title: json['title'] ?? '',
description: json['description'] ?? json['body'] ?? '',
category: json['category'] ?? 'Software',
status: json['status'] ?? 'Open',
latitude: (json['latitude'] ?? 0).toDouble(),
longitude: (json['longitude'] ?? 0).toDouble(),
);
}

Map<String, dynamic> toJson() {
return {
'id': id,
'title': title,
'description': description,
'category': category,
'status': status,
'latitude': latitude,
'longitude': longitude,
};
}

Ticket copyWith({
  int? id,
  String? title,
  String? description,
  String? category,
  String? status,
  double? latitude,
  double? longitude,
}) {
  return Ticket(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    status: status ?? this.status,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
  );
}
}