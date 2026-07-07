import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BatStateU Facility Request System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // White and Red color theme
        primaryColor: Colors.red[800],
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red[800]!,
          primary: Colors.red[800],
          secondary: Colors.red[400],
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.red[800],
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[800],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.red[800]!, width: 2),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Key used to validate the form
  final _formKey = GlobalKey<FormState>();

  // Text controllers for the form fields
  final TextEditingController _requesterController = TextEditingController();
  final TextEditingController _officeController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();

  // Holds the actual selected date (used by the date picker)
  DateTime? _selectedDate;

  // Dropdown value for the facility being requested
  String? _selectedFacility;
  final List<String> _facilities = [
    'Gymnasium',
    'Covered Court',
    'Audio Visual Room (AVR)',
    'Function Hall',
    'University Grounds',
  ];

  // Radio value for the type of request (the two "angles")
  String _requestType = 'Reservation';

  // ---------------- Gesture demo variables ----------------
  double _logoSize = 90; // changes on tap
  bool _showAltLogo = false; // changes on double tap (swaps logo image)

  @override
  void dispose() {
    _requesterController.dispose();
    _officeController.dispose();
    _dateController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  // Formats a DateTime as MM/DD/YYYY without needing the intl package
  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$month/$day/${date.year}';
  }

  // Opens the calendar date picker and updates the text field on selection
  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime initialDate = _selectedDate ?? now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now, // can't request a date in the past
      lastDate: DateTime(now.year + 2),
      helpText: 'Select Date Needed',
      builder: (context, child) {
        // Apply the red/white theme to the picker dialog
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: Colors.red[800],
                  onPrimary: Colors.white,
                  onSurface: Colors.black87,
                ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Colors.red[800]),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  // Called when the Submit button is pressed
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Simple confirmation using AlertDialog (no backend, just UI)
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.red),
                SizedBox(width: 8),
                Text('Request Submitted'),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Type: $_requestType'),
                  Text('Facility: ${_selectedFacility ?? '-'}'),
                  Text('Requested by: ${_requesterController.text}'),
                  Text('Office/Org: ${_officeController.text}'),
                  Text('Date Needed: ${_dateController.text}'),
                  const SizedBox(height: 6),
                  Text('Details: ${_detailsController.text}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK', style: TextStyle(color: Colors.red)),
              ),
            ],
          );
        },
      );

      // Also show a SnackBar as a quick confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your request has been recorded!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // Called when the Clear button is pressed
  void _clearForm() {
    _formKey.currentState!.reset();
    _requesterController.clear();
    _officeController.clear();
    _dateController.clear();
    _detailsController.clear();
    setState(() {
      _selectedFacility = null;
      _requestType = 'Reservation';
      _selectedDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BatStateU Alangilan Facility System'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // ---------------- App-wide Background Image ----------------
          // NOTE: Add your background file to: assets/images/bg.png
          // and declare it in pubspec.yaml:
          //   flutter:
          //     assets:
          //       - assets/images/bg.png
          Positioned.fill(
            child: Opacity(
              opacity: 0.5, // ~50% opacity / "transparent" look
              child: Image.asset(
                'assets/images/bg.png',
                fit: BoxFit.cover,
                // Avoids a crash if the asset hasn't been added yet.
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
          // ---------------- Foreground content ----------------
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            // ---------------- Header Section ----------------
            // NOTE on the logo image:
            // 1. Add your logo file to: assets/images/logo.png
            // 2. Declare it in pubspec.yaml:
            //      flutter:
            //        assets:
            //          - assets/images/logo.png
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Column(
                children: [
                  // Spartan logo (PNG image)
                  GestureDetector(
                    onTap: () {
                      // Tap: change the size of the logo
                      setState(() {
                        _logoSize = _logoSize == 90 ? 120 : 90;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Go Spartans! 🛡️'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    onDoubleTap: () {
                      // Double tap: swap to a different logo image
                      setState(() {
                        _showAltLogo = !_showAltLogo;
                      });
                    },
                    onLongPress: () {
                      // Long press: show student/app information
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('About This App'),
                          content: const Text(
                            'BatStateU Alangilan Facility Reservation '
                            'and Maintenance Request System.\n\n'
                            'A student project built with Flutter created by:\n\n'
                            'Bathan, Mar Jerome S.\n'
                            'Dela Cruz, Chester Paul D.\n'
                            'Dimaano, Marcus Maximus A.\n'
                            'Valida, Keil Rizher R.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: ClipOval(
                      child: Image.asset(
                        _showAltLogo
                            ? 'assets/images/logo2.png'
                            : 'assets/images/logo.png',
                        height: _logoSize,
                        width: _logoSize,
                        fit: BoxFit.cover,
                        // Falls back to a placeholder icon if the asset
                        // hasn't been added to the project yet, so the app
                        // doesn't crash while you're wiring up the images.
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.sports_football,
                          size: _logoSize,
                          color: Colors.red[800],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'BatStateU Alangilan',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    'Facility Reservation & Maintenance Request',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.red[800],
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ---------------- Request Type Section ----------------
            const Text(
              'Type of Request',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    activeColor: Colors.red[800],
                    title: const Text('Reservation'),
                    value: 'Reservation',
                    groupValue: _requestType,
                    onChanged: (value) {
                      setState(() => _requestType = value!);
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    activeColor: Colors.red[800],
                    title: const Text('Maintenance'),
                    value: 'Maintenance',
                    groupValue: _requestType,
                    onChanged: (value) {
                      setState(() => _requestType = value!);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ---------------- Form Section ----------------
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Facility dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedFacility,
                    decoration: const InputDecoration(
                      labelText: 'Facility / Venue',
                      prefixIcon: Icon(Icons.location_city),
                    ),
                    items: _facilities
                        .map((facility) => DropdownMenuItem(
                              value: facility,
                              child: Text(facility),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() => _selectedFacility = value);
                    },
                    validator: (value) =>
                        value == null ? 'Please select a facility' : null,
                  ),
                  const SizedBox(height: 14),

                  // Requester name
                  TextFormField(
                    controller: _requesterController,
                    decoration: const InputDecoration(
                      labelText: 'Requested By (Name)',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'This field must not be empty'
                            : null,
                  ),
                  const SizedBox(height: 14),

                  // Office / Organization
                  TextFormField(
                    controller: _officeController,
                    decoration: const InputDecoration(
                      labelText: 'Office / Department / Organization',
                      prefixIcon: Icon(Icons.apartment),
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'This field must not be empty'
                            : null,
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    onTap: _pickDate,
                    decoration: InputDecoration(
                      labelText: 'Date Needed',
                      hintText: 'Tap to select a date',
                      prefixIcon: const Icon(Icons.calendar_today),
                      suffixIcon: _selectedDate != null
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _selectedDate = null;
                                  _dateController.clear();
                                });
                              },
                            )
                          : null,
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Please select a date'
                            : null,
                  ),
                  const SizedBox(height: 14),

                  // Details / Transaction / Issue description
                  TextFormField(
                    controller: _detailsController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: _requestType == 'Reservation'
                          ? 'Purpose of Reservation'
                          : 'Describe the Issue (e.g. broken light)',
                      prefixIcon: const Icon(Icons.notes),
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'This field must not be empty'
                            : null,
                  ),
                  const SizedBox(height: 20),

                  // ---------------- Action Buttons ----------------
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _submitForm,
                          icon: const Icon(Icons.send),
                          label: const Text('Submit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _clearForm,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red[800],
                            side: BorderSide(color: Colors.red[800]!),
                          ),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Clear'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (_requestType == 'Maintenance') ...[
              const Text(
                'Maintenance Request Status Flow',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  _StatusChip(label: 'Pending', color: Colors.grey),
                  Icon(Icons.arrow_forward, size: 16),
                  _StatusChip(label: 'Assigned', color: Colors.orange),
                  Icon(Icons.arrow_forward, size: 16),
                  _StatusChip(label: 'In Progress', color: Colors.blue),
                  Icon(Icons.arrow_forward, size: 16),
                  _StatusChip(label: 'Resolved', color: Colors.green),
                ],
              ),
              const SizedBox(height: 20),
            ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// A small reusable status chip widget used in the status flow above.
class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}