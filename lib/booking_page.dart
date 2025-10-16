import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// NEW: Enum to manage the selected payment method
enum PaymentMethod { card, upi }

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _cvvController = TextEditingController();
  final _upiController = TextEditingController(); // NEW: Controller for UPI ID

  // NEW: State variable for the payment method
  PaymentMethod _selectedPaymentMethod = PaymentMethod.card;

  int _ticketCount = 1;
  DateTime _selectedDate = DateTime.now();

  final List<String> _imageUrls = [
    'https://images.unsplash.com/photo-1549488344-cbb6c14cf08b?auto=format&fit=crop&w=1374&q=80',
    'https://images.unsplash.com/photo-1590303216803-169131656839?auto=format&fit=crop&w=1470&q=80',
    'https://images.unsplash.com/photo-1506813561347-cbb22a34737a?auto=format&fit=crop&w=1471&q=80',
  ];

  @override
  void dispose() {
    // Dispose all controllers to free up resources
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    _upiController.dispose(); // NEW: Dispose the UPI controller
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _confirmBooking() {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("🎉 Booking Confirmed!"),
          content: Text("Thank you, ${_nameController.text}! You have successfully booked $_ticketCount ticket(s) for ${_selectedDate.toLocal().toString().split(' ')[0]}."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Book Your Tickets"),
        elevation: 4,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageSlider(),
                const SizedBox(height: 24),
                _buildBookingDetailsCard(),
                const SizedBox(height: 24),
                // UPDATED: The payment card now includes the UPI option
                _buildPaymentInfoCard(),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    onPressed: _confirmBooking,
                    child: const Text("Confirm Booking"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSlider() {
    return SizedBox(
      height: 200,
      child: PageView.builder(
        itemCount: _imageUrls.length,
        itemBuilder: (context, index) {
          return Card(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Image.network(_imageUrls[index], fit: BoxFit.cover),
          );
        },
      ),
    );
  }

  Widget _buildBookingDetailsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Your Details", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: "Full Name", prefixIcon: Icon(Icons.person)), validator: (value) => value == null || value.isEmpty ? 'Please enter your name' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: "Email Address", prefixIcon: Icon(Icons.email)), keyboardType: TextInputType.emailAddress, validator: (value) => value == null || !RegExp(r'\S+@\S+\.\S+').hasMatch(value) ? 'Enter a valid email' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: "Phone Number", prefixIcon: Icon(Icons.phone)), keyboardType: TextInputType.phone, validator: (value) => value == null || value.isEmpty ? 'Enter your phone number' : null),
            const SizedBox(height: 16),
            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.calendar_today), title: const Text("Select Date"), trailing: TextButton(onPressed: () => _selectDate(context), child: Text("${_selectedDate.toLocal()}".split(' ')[0], style: const TextStyle(fontSize: 16)))),
            ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.confirmation_number), title: const Text("Number of Tickets"), trailing: DropdownButton<int>(value: _ticketCount, onChanged: (int? newValue) => setState(() => _ticketCount = newValue!), items: List.generate(5, (index) => index + 1).map<DropdownMenuItem<int>>((int value) => DropdownMenuItem<int>(value: value, child: Text(value.toString()))).toList())),
          ],
        ),
      ),
    );
  }

  // --- WIDGET UPDATED TO INCLUDE UPI OPTION ---
  Widget _buildPaymentInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text("Payment Information", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            // NEW: Radio buttons to select payment method
            RadioListTile<PaymentMethod>(
              title: const Text('Credit/Debit Card'),
              value: PaymentMethod.card,
              groupValue: _selectedPaymentMethod,
              onChanged: (value) => setState(() => _selectedPaymentMethod = value!),
            ),
            RadioListTile<PaymentMethod>(
              title: const Text('UPI'),
              value: PaymentMethod.upi,
              groupValue: _selectedPaymentMethod,
              onChanged: (value) => setState(() => _selectedPaymentMethod = value!),
            ),
            const Divider(height: 1),
            // NEW: Conditionally display the correct input fields
            if (_selectedPaymentMethod == PaymentMethod.card)
              _buildCardFields()
            else
              _buildUpiField(),
          ],
        ),
      ),
    );
  }

  // --- NEW: Helper widget for Card input fields ---
  Widget _buildCardFields() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        children: [
          TextFormField(
            controller: _cardNumberController,
            decoration: const InputDecoration(labelText: "Card Number", prefixIcon: Icon(Icons.credit_card)),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)],
            validator: (value) {
              if (_selectedPaymentMethod == PaymentMethod.card && (value == null || value.length != 16)) {
                return 'Enter a valid 16-digit card number';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiryDateController,
                  decoration: const InputDecoration(labelText: "Expiry (MM/YY)"),
                  keyboardType: TextInputType.datetime,
                  validator: (value) {
                    if (_selectedPaymentMethod == PaymentMethod.card && (value == null || !RegExp(r'^(0[1-9]|1[0-2])\/?([0-9]{2})$').hasMatch(value))) {
                      return 'Enter MM/YY';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _cvvController,
                  decoration: const InputDecoration(labelText: "CVV"),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                  validator: (value) {
                    if (_selectedPaymentMethod == PaymentMethod.card && (value == null || value.length != 3)) {
                      return 'Enter a 3-digit CVV';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- NEW: Helper widget for UPI input field ---
  Widget _buildUpiField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: TextFormField(
        controller: _upiController,
        decoration: const InputDecoration(
          labelText: 'UPI ID (e.g., yourname@oksbi)',
          prefixIcon: Icon(Icons.account_balance_wallet_outlined),
        ),
        validator: (value) {
          if (_selectedPaymentMethod == PaymentMethod.upi && (value == null || !value.contains('@'))) {
            return 'Please enter a valid UPI ID';
          }
          return null;
        },
      ),
    );
  }
}