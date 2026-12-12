import 'package:flutter/material.dart';
import '../../models/payment_model.dart';

class UpdatePaymentStatusScreen extends StatefulWidget {
  final PaymentRecord payment;
  final VoidCallback? onOpenProfile;

  const UpdatePaymentStatusScreen({
    super.key,
    required this.payment,
    this.onOpenProfile,
  });

  @override
  State<UpdatePaymentStatusScreen> createState() =>
      _UpdatePaymentStatusScreenState();
}

class _UpdatePaymentStatusScreenState
    extends State<UpdatePaymentStatusScreen> {
  late String _selectedStatus;

  static const Color bgApp = Color(0xFFDCE9F5);
  static const Color primaryIndigo = Color(0xFF4846E6);
  static const Color inkDark = Color(0xFF0F172A);

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.payment.status;
  }

  (Color bg, Color fg, Color border) _statusStyle(String status) {
    switch (status) {
      case 'Pending':
        return (
          const Color(0xFFFEF9C3),
          const Color(0xFFA16207),
          const Color(0xFFEAB308),
        );
      case 'Rejected':
        return (
          const Color(0xFFFEE2E2),
          const Color(0xFFDC2626),
          const Color(0xFFF87171),
        );
      default:
        return (
          const Color(0xFFDCFCE7),
          const Color(0xFF16A34A),
          const Color(0xFF4ADE80),
        );
    }
  }

  Widget _detailRow(String label, String value, {Widget? trailingBadge}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: inkDark,
              ),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: inkDark,
            ),
          ),
          if (trailingBadge != null)
            trailingBadge
          else
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: inkDark,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    final items = [
      (Icons.home_outlined, 'Home'),
      (Icons.search, 'Booking'),
      (Icons.menu_book_outlined, 'Class'),
      (Icons.credit_card_outlined, 'Payment'),
      (Icons.person_outline, 'Profile'),
    ];

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F6FA),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final isPayment = index == 3;
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                if (index == 4) {
                  Navigator.pop(context);
                  widget.onOpenProfile?.call();
                } else if (index == 3) {
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${items[index].$2} tab selected.')),
                  );
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isPayment
                      ? const Color(0xFFC7D3DF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      items[index].$1,
                      size: 20,
                      color: inkDark,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      items[index].$2,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight:
                            isPayment ? FontWeight.w700 : FontWeight.w500,
                        color: inkDark,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.payment;
    final (stBg, stFg, stBorder) = _statusStyle(p.status);

    return Scaffold(
      backgroundColor: bgApp,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFFB8C7D6),
                        child: IconButton(
                          icon: const Icon(
                            Icons.chevron_left,
                            color: Color(0xFF4B5563),
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Update Payment Status',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: inkDark,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Ilustrasi carian pada komputer riba
                    SizedBox(
                      height: 125,
                      child: Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 175,
                              height: 92,
                              decoration: BoxDecoration(
                                color: const Color(0xFF334155),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.all(8),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 14,
                              child: Container(
                                width: 205,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF64748B),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            const Positioned(
                              right: 52,
                              top: 12,
                              child: CircleAvatar(
                                radius: 22,
                                backgroundColor: Color(0xFFA855F7),
                                child: Icon(
                                  Icons.search,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Kad Payment Details
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x120F172A),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.event_note, size: 18, color: inkDark),
                              SizedBox(width: 6),
                              Text(
                                'Payment Details',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: inkDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _detailRow('Payment ID', p.paymentId),
                          _detailRow('Student', p.studentName),
                          _detailRow('Booking ID', p.bookingId),
                          _detailRow('Amount', p.amountText),
                          _detailRow('Method', p.method),
                          _detailRow('Date', p.dateText),
                          _detailRow(
                            'Status',
                            p.status,
                            trailingBadge: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: stBg,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: stBorder),
                              ),
                              child: Text(
                                p.status,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: stFg,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Dropdown New Status
                    const Text(
                      'New Status',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: inkDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedStatus,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: inkDark,
                          ),
                          items: const ['Paid', 'Pending', 'Rejected']
                              .map(
                                (st) => DropdownMenuItem(
                                  value: st,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        size: 18,
                                        color: inkDark,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        st,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: inkDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedStatus = val);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Butang Cancel & Update
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: inkDark,
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () => Navigator.pop(context),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryIndigo,
                                foregroundColor: Colors.white,
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                widget.payment.status = _selectedStatus;
                                Navigator.pop(context, 'updated');
                              },
                              child: const Text(
                                'Update',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }
}