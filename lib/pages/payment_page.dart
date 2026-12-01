import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/post.dart';
import '../services/api_service.dart';
import '../services/video_player.dart';

enum PaymentMethod { paypal, debitCard, creditCard }

class PaymentPage extends StatefulWidget {
  final String pinTitle;
  final int mediaCount;
  final bool hasVideo;
  final String? previewUrl;
  final Uint8List? previewBytes;
  final double amount;

  const PaymentPage({
    super.key,
    required this.pinTitle,
    required this.mediaCount,
    required this.hasVideo,
    this.previewUrl,
    this.previewBytes,
    required this.amount,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _formKey = GlobalKey<FormState>();

  PaymentMethod _selectedMethod = PaymentMethod.creditCard;
  bool _isProcessing = false;
  bool _savePaymentInfo = false;

  // PayPal controller
  final _paypalEmailController = TextEditingController();

  // Card controllers (shared between Debit & Credit Card)
  final _cardHolderController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  void dispose() {
    _paypalEmailController.dispose();
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  String get _methodDisplayName {
    switch (_selectedMethod) {
      case PaymentMethod.paypal:
        return 'PayPal';
      case PaymentMethod.debitCard:
        return 'Debit Card';
      case PaymentMethod.creditCard:
        return 'Credit Card';
    }
  }

  Future<void> _submitPayment() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text('Please complete all required payment details.'),
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);

    // Simulate payment gateway authorization
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;

    setState(() => _isProcessing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        content: Row(
          children: [
            const Icon(Icons.verified_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Payment of \$${widget.amount.toStringAsFixed(2)} via $_methodDisplayName approved!',
              ),
            ),
          ],
        ),
      ),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: _isProcessing ? null : () => Navigator.pop(context, false),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFFE60023),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.push_pin_rounded, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              'Sponsored Pin Checkout',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_rounded, size: 13, color: Color(0xFF059669)),
                    const SizedBox(width: 4),
                    Text(
                      'Secure',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildOrderSummaryCard(),
                    const SizedBox(height: 20),
                    _buildPaymentMethodCard(),
                    const SizedBox(height: 20),
                    _buildPayButton(),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _isProcessing ? null : () => Navigator.pop(context, false),
                      child: Text(
                        'Cancel and return to Create Pin',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Order Summary Card ────────────────────────────────────────────────────

  Widget _buildOrderSummaryCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: const Icon(Icons.campaign_rounded, color: Color(0xFFD97706), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ads & Marketing Placement',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        'Featured in the Sponsored showcase',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '@${ApiService().currentUser}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6366F1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 16),

          // Pin Preview Row
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 72,
                  height: 72,
                  color: const Color(0xFF0F172A),
                  child: _buildPreviewThumbnail(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.pinTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.hasVideo ? 'Video' : 'Image'} • ${widget.mediaCount} ${widget.mediaCount == 1 ? 'file' : 'files'}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Total',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  Text(
                    '\$${widget.amount.toStringAsFixed(2)}',
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFE60023),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewThumbnail() {
    if (widget.hasVideo) {
      return buildVideoThumbnail(videoUrl: widget.previewUrl);
    }
    if (widget.previewBytes != null) {
      return Image.memory(widget.previewBytes!, fit: BoxFit.cover);
    }
    if (widget.previewUrl != null && widget.previewUrl!.isNotEmpty) {
      if (widget.previewUrl!.startsWith('data:')) {
        try {
          final base64Str = widget.previewUrl!.contains(',')
              ? widget.previewUrl!.split(',').last
              : widget.previewUrl!;
          return Image.memory(base64Decode(base64Str), fit: BoxFit.cover);
        } catch (_) {}
      }
      return buildSafeImage(widget.previewUrl!, fit: BoxFit.cover);
    }
    return const Icon(Icons.campaign_rounded, color: Colors.white54, size: 28);
  }

  // ─── Payment Method Card ───────────────────────────────────────────────────

  Widget _buildPaymentMethodCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Payment Method',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose PayPal, Debit Card, or Credit Card to publish your ad',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 16),

          // 3 Payment Method Selector Tiles
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 500;
              if (isNarrow) {
                return Column(
                  children: [
                    _buildMethodTile(
                      method: PaymentMethod.paypal,
                      title: 'PayPal',
                      subtitle: 'PayPal account',
                      icon: Icons.account_balance_wallet_rounded,
                      accentColor: const Color(0xFF0070BA),
                    ),
                    const SizedBox(height: 10),
                    _buildMethodTile(
                      method: PaymentMethod.debitCard,
                      title: 'Debit Card',
                      subtitle: 'Bank debit card',
                      icon: Icons.credit_score_rounded,
                      accentColor: const Color(0xFF059669),
                    ),
                    const SizedBox(height: 10),
                    _buildMethodTile(
                      method: PaymentMethod.creditCard,
                      title: 'Credit Card',
                      subtitle: 'Visa / Mastercard',
                      icon: Icons.credit_card_rounded,
                      accentColor: const Color(0xFF6366F1),
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: _buildMethodTile(
                      method: PaymentMethod.paypal,
                      title: 'PayPal',
                      subtitle: 'PayPal account',
                      icon: Icons.account_balance_wallet_rounded,
                      accentColor: const Color(0xFF0070BA),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMethodTile(
                      method: PaymentMethod.debitCard,
                      title: 'Debit Card',
                      subtitle: 'Bank debit card',
                      icon: Icons.credit_score_rounded,
                      accentColor: const Color(0xFF059669),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMethodTile(
                      method: PaymentMethod.creditCard,
                      title: 'Credit Card',
                      subtitle: 'Visa / Mastercard',
                      icon: Icons.credit_card_rounded,
                      accentColor: const Color(0xFF6366F1),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),

          // Method-specific form fields
          if (_selectedMethod == PaymentMethod.paypal)
            _buildPayPalForm()
          else
            _buildCardForm(),
        ],
      ),
    );
  }

  Widget _buildMethodTile({
    required PaymentMethod method,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
  }) {
    final isSelected = _selectedMethod == method;
    return InkWell(
      onTap: () => setState(() => _selectedMethod = method),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFEF2F2) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFFE60023) : const Color(0xFFE2E8F0),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFE60023).withValues(alpha: 0.12)
                    : accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isSelected ? const Color(0xFFE60023) : accentColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? const Color(0xFF991B1B) : const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFFE60023)),
          ],
        ),
      ),
    );
  }

  // ─── PayPal Form ───────────────────────────────────────────────────────────

  Widget _buildPayPalForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: Color(0xFF1D4ED8), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Enter your PayPal email address to authorize the \$${widget.amount.toStringAsFixed(2)} Sponsored Pin payment.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF1E3A8A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _fieldLabel('PayPal Email *'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _paypalEmailController,
          keyboardType: TextInputType.emailAddress,
          style: GoogleFonts.inter(
            color: const Color(0xFF0F172A),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          decoration: _fieldDecoration(
            'name@example.com',
            prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF0070BA)),
          ),
          validator: (val) {
            if (_selectedMethod != PaymentMethod.paypal) return null;
            final email = val?.trim() ?? '';
            if (email.isEmpty) return 'PayPal email is required';
            if (!email.contains('@') || !email.contains('.')) {
              return 'Please enter a valid PayPal email address';
            }
            return null;
          },
        ),
      ],
    );
  }

  // ─── Debit / Credit Card Form ──────────────────────────────────────────────

  Widget _buildCardForm() {
    final isDebit = _selectedMethod == PaymentMethod.debitCard;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('${isDebit ? 'Debit' : 'Credit'} Cardholder Name *'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _cardHolderController,
          textCapitalization: TextCapitalization.words,
          style: GoogleFonts.inter(
            color: const Color(0xFF0F172A),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          decoration: _fieldDecoration(
            'Full name on card',
            prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF64748B)),
          ),
          validator: (val) {
            if (_selectedMethod == PaymentMethod.paypal) return null;
            if (val == null || val.trim().length < 2) {
              return 'Cardholder name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        _fieldLabel('Card Number *'),
        const SizedBox(height: 8),
        TextFormField(
          controller: _cardNumberController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(16),
            _CardNumberInputFormatter(),
          ],
          style: GoogleFonts.inter(
            color: const Color(0xFF0F172A),
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
          decoration: _fieldDecoration(
            '0000 0000 0000 0000',
            prefixIcon: Icon(
              isDebit ? Icons.credit_score_rounded : Icons.credit_card_rounded,
              color: isDebit ? const Color(0xFF059669) : const Color(0xFF6366F1),
            ),
          ),
          validator: (val) {
            if (_selectedMethod == PaymentMethod.paypal) return null;
            final digits = (val ?? '').replaceAll(RegExp(r'\D'), '');
            if (digits.length < 13 || digits.length > 16) {
              return 'Enter a valid 13-16 digit card number';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Expiry Date *'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _expiryController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                      _ExpiryDateInputFormatter(),
                    ],
                    style: GoogleFonts.inter(
                      color: const Color(0xFF0F172A),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: _fieldDecoration('MM/YY'),
                    validator: (val) {
                      if (_selectedMethod == PaymentMethod.paypal) return null;
                      final text = val?.trim() ?? '';
                      if (!RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(text)) {
                        return 'Use MM/YY format';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('CVV *'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _cvvController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    style: GoogleFonts.inter(
                      color: const Color(0xFF0F172A),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: _fieldDecoration('123'),
                    validator: (val) {
                      if (_selectedMethod == PaymentMethod.paypal) return null;
                      final digits = val?.trim() ?? '';
                      if (digits.length < 3 || digits.length > 4) {
                        return 'Enter 3 or 4 digits';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            Checkbox(
              value: _savePaymentInfo,
              activeColor: const Color(0xFFE60023),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              onChanged: (val) => setState(() => _savePaymentInfo = val ?? false),
            ),
            Expanded(
              child: Text(
                'Save payment method for future Ads & Marketing campaigns',
                style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF475569)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF334155),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint, {Widget? prefixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
      prefixIcon: prefixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  // ─── Pay & Publish Button ──────────────────────────────────────────────────

  Widget _buildPayButton() {
    return ElevatedButton.icon(
      onPressed: _isProcessing ? null : _submitPayment,
      icon: _isProcessing
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : const Icon(Icons.lock_open_rounded, size: 20),
      label: Text(
        _isProcessing
            ? 'Processing Payment...'
            : 'Pay \$${widget.amount.toStringAsFixed(2)} & Publish Ad',
        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE60023),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18),
        elevation: 2,
        shadowColor: const Color(0xFFE60023).withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    String formatted;
    if (digits.length >= 3) {
      formatted = '${digits.substring(0, 2)}/${digits.substring(2)}';
    } else {
      formatted = digits;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
