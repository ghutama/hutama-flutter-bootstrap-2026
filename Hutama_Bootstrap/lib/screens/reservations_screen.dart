import 'package:flutter/material.dart';

import '../models/reservation.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({
    super.key,
    required this.reservations,
    required this.onBook,
    required this.onCancel,
  });

  final List<Reservation> reservations;
  final void Function(String name, DateTime date, String time, int guests) onBook;
  final void Function(Reservation reservation) onCancel;

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  static const _charcoal = Color(0xFF1A1A1A);
  static const _gold = Color(0xFFD4AF37);
  static const _goldDark = Color(0xFFB8960C);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String _selectedTime = reservationTimes[4];
  int _guests = 2;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _gold,
              onPrimary: _charcoal,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onBook(
      _nameController.text.trim(),
      _selectedDate,
      _selectedTime,
      _guests,
    );
    _nameController.clear();
    setState(() {
      _selectedDate = DateTime.now().add(const Duration(days: 1));
      _selectedTime = reservationTimes[4];
      _guests = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = [...widget.reservations]
      ..sort((a, b) => a.date.compareTo(b.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: _charcoal,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reservations',
                style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text('予約', style: TextStyle(color: Color(0xB3D4AF37), fontSize: 13)),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildBookingForm(),
              if (upcoming.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  'Your Reservations',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _charcoal),
                ),
                const SizedBox(height: 12),
                ...upcoming.map(_buildReservationCard),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBookingForm() {
    return Form(
      key: _formKey,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Book a Table',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _charcoal),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: _inputDecoration('Name', Icons.person_outline),
              validator: (v) => v == null || v.trim().isEmpty ? 'Enter your name' : null,
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: _inputDecoration('Date', Icons.calendar_today),
                child: Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedTime,
              decoration: _inputDecoration('Time', Icons.access_time),
              items: reservationTimes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedTime = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _guests,
              decoration: _inputDecoration('Guests', Icons.people_outline),
              items: List.generate(
                8,
                (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1} guest${i == 0 ? '' : 's'}')),
              ),
              onChanged: (v) => setState(() => _guests = v!),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _charcoal,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Confirm Reservation', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _gold),
      filled: true,
      fillColor: const Color(0xFFFFF8F0),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _gold, width: 2),
      ),
    );
  }

  Widget _buildReservationCard(Reservation reservation) {
    final date =
        '${reservation.date.day}/${reservation.date.month}/${reservation.date.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _gold.withValues(alpha: 0.3)),
      ),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _gold.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.table_restaurant, color: _goldDark),
        ),
        title: Text(reservation.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('$date · ${reservation.time} · ${reservation.guests} guests'),
        trailing: IconButton(
          icon: const Icon(Icons.close, color: Colors.grey),
          onPressed: () => widget.onCancel(reservation),
        ),
      ),
    );
  }
}
