import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../services/location_service.dart';

class CreateTicketScreen extends StatefulWidget {
  final Function(Ticket) onSubmit;

  const CreateTicketScreen({
    super.key,
    required this.onSubmit,
  });

  @override
  State<CreateTicketScreen> createState() =>
      _CreateTicketScreenState();
}

class _CreateTicketScreenState
    extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _category = 'Hardware';

  double _latitude = LocationService.fallbackLatitude;
  double _longitude = LocationService.fallbackLongitude;

  bool _locationLoading = false;
  bool _submitting = false;
  bool _locationTaken = false;

  final LocationService _locationService = LocationService();

  Future<void> _getLocation() async {
    setState(() => _locationLoading = true);

    final result =
    await _locationService.getCurrentLocation();

    if (!mounted) return;

    setState(() {
      _latitude = result['latitude']!;
      _longitude = result['longitude']!;
      _locationLoading = false;
      _locationTaken = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Location obtained')),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    final ticket = Ticket(
      id: 0,
      title: _titleController.text.trim(),
      description:
      '${_descriptionController.text.trim()}\nReported by student NIM 20230801075.',
      category: _category,
      status: 'Open',
      latitude: _latitude,
      longitude: _longitude,
    );

    try {
      await widget.onSubmit(ticket);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.ticketCreated,
          ),
        ),
      );

      _titleController.clear();
      _descriptionController.clear();

      setState(() {
        _category = 'Hardware';
        _locationTaken = false;
        _latitude = LocationService.fallbackLatitude;
        _longitude = LocationService.fallbackLongitude;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppLocalizations.of(context)!;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lang.createReport,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: lang.issueTitle,
                  prefixIcon: const Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return lang.requiredField;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: lang.description,
                  prefixIcon: const Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return lang.requiredField;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              DropdownButtonFormField<String>(
                value: _category,
                decoration: InputDecoration(
                  labelText: lang.category,
                  prefixIcon: const Icon(Icons.category),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'Hardware',
                    child: Text(lang.hardware),
                  ),
                  DropdownMenuItem(
                    value: 'Software',
                    child: Text(lang.software),
                  ),
                  DropdownMenuItem(
                    value: 'Network',
                    child: Text(lang.network),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed:
                  _locationLoading ? null : _getLocation,
                  icon: const Icon(Icons.location_on),
                  label: Text(
                    _locationLoading
                        ? lang.loading
                        : lang.takeLocation,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lang.location),
                      const SizedBox(height: 8),
                      Text(
                        '${lang.latitude}: $_latitude',
                      ),
                      Text(
                        '${lang.longitude}: $_longitude',
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _locationTaken
                            ? 'GPS location obtained'
                            : 'Fallback / default location',
                        style: Theme.of(context)
                            .textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: const Icon(Icons.send),
                  label: Text(
                    _submitting
                        ? lang.loading
                        : lang.saveReport,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}