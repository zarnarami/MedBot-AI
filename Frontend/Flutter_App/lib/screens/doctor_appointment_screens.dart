import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../navigation/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/common_widgets.dart';

/// 16. Doctor Search
class DoctorSearchScreen extends StatefulWidget {
  const DoctorSearchScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends State<DoctorSearchScreen> {
  String _query = '';
  String _selectedSpec = 'All';
  String _selectedLocation = 'All';

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    final filtered = state.sampleDoctors.where((doc) {
      final matchesQuery = _query.isEmpty ||
          doc.name.toLowerCase().contains(_query.toLowerCase()) ||
          doc.specialization.toLowerCase().contains(_query.toLowerCase());
      final matchesSpec =
          _selectedSpec == 'All' || doc.specialization == _selectedSpec;
      final matchesLoc =
          _selectedLocation == 'All' || doc.location == _selectedLocation;
      return matchesQuery && matchesSpec && matchesLoc;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: Text(loc.tr('find_doctors')),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    const DemoBanner(
                      text: 'SAMPLE DOCTORS ONLY • Not verified real doctors.',
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      decoration: InputDecoration(
                        hintText: loc.tr('search_doctors'),
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedSpec,
                            decoration: const InputDecoration(
                              labelText: 'Specialization',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            items: const [
                              'All',
                              'General Physician',
                              'Cardiologist',
                              'Dermatologist',
                              'Pediatrician',
                            ]
                                .map((s) =>
                                    DropdownMenuItem(value: s, child: Text(s)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedSpec = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedLocation,
                            decoration: const InputDecoration(
                              labelText: 'Location',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            items: const [
                              'All',
                              'Ahmedabad',
                              'Surat',
                              'Vadodara',
                              'Mumbai',
                            ]
                                .map((l) =>
                                    DropdownMenuItem(value: l, child: Text(l)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _selectedLocation = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (_, idx) {
                    final doc = filtered[idx];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 24,
                                    backgroundColor: AppTheme.softBlueCard,
                                    child: Icon(
                                      Icons.person,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          doc.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          '${doc.specialization} • ${doc.location}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppTheme.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${doc.qualification} • ${doc.experienceYears} yrs exp • ${doc.consultationFee}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => Navigator.pushNamed(
                                        context,
                                        AppRoutes.doctorProfile,
                                        arguments: doc,
                                      ),
                                      child: Text(loc.tr('view_profile')),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => Navigator.pushNamed(
                                        context,
                                        AppRoutes.appointmentBooking,
                                        arguments: doc,
                                      ),
                                      child: Text(loc.tr('book_appointment')),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 17. Doctor Profile
class DoctorProfileScreen extends StatelessWidget {
  const DoctorProfileScreen({super.key, this.doctor});

  final Doctor? doctor;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);
    final doc = doctor ?? state.sampleDoctors.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Doctor Profile (SAMPLE)')),
      body: SafeArea(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DemoBanner(
                  text: 'SAMPLE DOCTOR PROFILE • Demonstration data only.',
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        InfoRow(label: 'Name', value: doc.name),
                        InfoRow(
                          label: 'Specialization',
                          value: doc.specialization,
                        ),
                        InfoRow(
                          label: 'Qualification',
                          value: doc.qualification,
                        ),
                        InfoRow(
                          label: 'Experience',
                          value: '${doc.experienceYears} years',
                        ),
                        InfoRow(label: 'Location', value: doc.location),
                        InfoRow(
                          label: 'Consultation',
                          value: doc.consultationFee,
                        ),
                        InfoRow(
                          label: 'Availability',
                          value: doc.availability,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(doc.about),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.appointmentBooking,
                    arguments: doc,
                  ),
                  child: Text(loc.tr('book_appointment')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 18. Appointment Booking
class AppointmentBookingScreen extends StatefulWidget {
  const AppointmentBookingScreen({super.key, this.doctor});

  final Doctor? doctor;

  @override
  State<AppointmentBookingScreen> createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateCtrl = TextEditingController(text: '2026-12-20');
  final _notesCtrl = TextEditingController();
  late final TextEditingController _patientCtrl;
  String _selectedSlot = '10:00 AM';
  Doctor? _selectedDoctor;

  static const _demoSlots = [
    '10:00 AM',
    '11:30 AM',
    '02:00 PM',
    '04:30 PM',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDoctor = widget.doctor;
    _patientCtrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = StateScope.of(context);
    _selectedDoctor ??= state.sampleDoctors.first;
    if (_patientCtrl.text.isEmpty) {
      _patientCtrl.text = state.userProfile.fullName;
    }
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _notesCtrl.dispose();
    _patientCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      _dateCtrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  void _confirm() {
    if (_formKey.currentState?.validate() ?? false) {
      final state = StateScope.of(context);
      final appt = state.addAppointment(
        doctor: _selectedDoctor!,
        date: _dateCtrl.text.trim(),
        timeSlot: _selectedSlot,
        patientName: _patientCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.appointmentConfirmation,
        arguments: appt,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final loc = AppLocalizations.of(context, state.language);

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('book_appointment'))),
      body: SafeArea(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const DemoBanner(
                    text: 'DEMO BOOKING ONLY • No real appointment is created.',
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Doctor>(
                    initialValue: _selectedDoctor,
                    decoration: const InputDecoration(labelText: 'Select Doctor'),
                    items: state.sampleDoctors
                        .map((d) => DropdownMenuItem(value: d, child: Text(d.name)))
                        .toList(),
                    onChanged: (d) {
                      if (d != null) setState(() => _selectedDoctor = d);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _dateCtrl,
                    readOnly: true,
                    onTap: _pickDate,
                    decoration: const InputDecoration(
                      labelText: 'Appointment Date',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Date'),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Available Time Slots (Demo Only)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _demoSlots.map((slot) {
                      final selected = _selectedSlot == slot;
                      return ChoiceChip(
                        label: Text(slot),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedSlot = slot),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _patientCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Patient Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Patient Name'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes (Optional)',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _confirm,
                    child: Text(loc.tr('confirm_booking')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 19. Appointment Confirmation
class AppointmentConfirmationScreen extends StatelessWidget {
  const AppointmentConfirmationScreen({super.key, this.appointment});

  final Appointment? appointment;

  @override
  Widget build(BuildContext context) {
    final state = StateScope.of(context);
    final appt = appointment ?? state.appointments.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Appointment Confirmation')),
      body: SafeArea(
        child: ResponsiveContainer(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppTheme.successGreen,
                  size: 64,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Demo Appointment Confirmed',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const DemoBanner(
                  text: 'Demonstration data only. No real booking occurred.',
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        InfoRow(label: 'Booking ID', value: appt.id),
                        InfoRow(label: 'Doctor', value: appt.doctor.name),
                        InfoRow(label: 'Date', value: appt.date),
                        InfoRow(label: 'Time Slot', value: appt.timeSlot),
                        InfoRow(label: 'Patient', value: appt.patientName),
                        InfoRow(label: 'Status', value: appt.status),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.mainShell,
                    (route) => false,
                  ),
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
