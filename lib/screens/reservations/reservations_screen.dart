import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../models/reservation_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 19, minute: 0);
  int _guestCount = 2;
  String _selectedOccasion = '';
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Table Reservation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildDatePicker(),
              const SizedBox(height: 16),
              _buildTimePicker(),
              const SizedBox(height: 16),
              _buildGuestCounter(),
              const SizedBox(height: 24),
              _buildOccasionSelector(),
              const SizedBox(height: 24),
              _buildContactInfo(),
              const SizedBox(height: 24),
              _buildSpecialRequests(),
              const SizedBox(height: 32),
              CustomButton(text: 'Confirm Reservation', isLoading: _isSubmitting, onPressed: _submitReservation),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: AppTheme.royalGradient, borderRadius: BorderRadius.circular(16)),
      child: const Row(
        children: [
          Icon(Icons.table_bar, color: Colors.white, size: 40),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reserve Your Table', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Experience royal dining', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Date', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 30)),
            );
            if (date != null) setState(() => _selectedDate = date);
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: AppTheme.primaryGold),
                const SizedBox(width: 12),
                Text(DateFormat('EEEE, MMM d, yyyy').format(_selectedDate), style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Time', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final time = await showTimePicker(context: context, initialTime: _selectedTime);
            if (time != null) setState(() => _selectedTime = time);
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.access_time, color: AppTheme.primaryGold),
                const SizedBox(width: 12),
                Text(_selectedTime.format(context), style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGuestCounter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Number of Guests', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              const Icon(Icons.people, color: AppTheme.primaryGold),
              const SizedBox(width: 12),
              const Text('Guests:', style: TextStyle(fontSize: 16)),
              const Spacer(),
              IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: _guestCount > 1 ? () => setState(() => _guestCount--) : null),
              Text('$_guestCount', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: _guestCount < 20 ? () => setState(() => _guestCount++) : null),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOccasionSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Occasion (Optional)', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: Reservation.occasionOptions.map((occasion) {
            final isSelected = _selectedOccasion == occasion;
            return ChoiceChip(label: Text(occasion), selected: isSelected, selectedColor: AppTheme.primaryGold, onSelected: (selected) => setState(() => _selectedOccasion = selected ? occasion : ''));
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildContactInfo() {
    final user = context.read<AuthProvider>().user;
    _nameController.text = user?.name ?? '';
    _phoneController.text = user?.phoneNumber ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Contact Information', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        CustomTextField(controller: _nameController, label: 'Name', prefixIcon: Icons.person, validator: (v) => v?.isEmpty ?? true ? 'Required' : null),
        const SizedBox(height: 12),
        CustomTextField(controller: _phoneController, label: 'Phone', prefixIcon: Icons.phone, keyboardType: TextInputType.phone, validator: (v) => v?.isEmpty ?? true ? 'Required' : null),
      ],
    );
  }

  Widget _buildSpecialRequests() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Special Requests', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        CustomTextField(controller: _notesController, label: 'Any special requirements?', maxLines: 3),
      ],
    );
  }

  Future<void> _submitReservation() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final auth = context.read<AuthProvider>();
      final reservation = Reservation(
        id: '', userId: auth.user?.id ?? 'guest',
        userName: _nameController.text, userPhone: _phoneController.text,
        date: _selectedDate, time: '${_selectedTime.hour}:${_selectedTime.minute.toString().padLeft(2, '0')}',
        partySize: _guestCount, occasion: _selectedOccasion.isNotEmpty ? _selectedOccasion : null,
        specialRequests: _notesController.text.isNotEmpty ? _notesController.text : null,
        status: ReservationStatus.pending, createdAt: DateTime.now(),
      );

      await FirestoreService().createReservation(reservation);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reservation request submitted!'), backgroundColor: AppTheme.success));
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
