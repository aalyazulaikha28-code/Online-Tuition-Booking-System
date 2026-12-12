
import 'package:flutter/material.dart';
import '../../models/payment_model.dart';
import 'update_payment_status_screen.dart';
import '../../services/api_service.dart';

class PaymentRecordsScreen extends StatefulWidget {
  final int adminID;
  final String adminName;
  final VoidCallback? onOpenProfile;

  const PaymentRecordsScreen({
    super.key,
    required this.adminID,
    required this.adminName,
    this.onOpenProfile,
  });

  @override
  State<PaymentRecordsScreen> createState() =>
      _PaymentRecordsScreenState();
}

class _PaymentRecordsScreenState extends State<PaymentRecordsScreen> {
  final List<String> _filters = [
    'All',
    'Paid',
    'Pending',
    'Rejected',
  ];

  List<PaymentRecord> _payments = [];
  String _selectedFilter = 'All';
  int _expandedIndex = 0;

  static const Color bgApp = Color(0xFFDCE9F5);
  static const Color primaryIndigo = Color(0xFF4846E6);
  static const Color inkDark = Color(0xFF0F172A);

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    try {
      final data = await ApiService.getAdminPayments();

      if (!mounted) return;

      setState(() {
        _payments = data.map((p) {
          final id = p['paymentID'].toString();

          return PaymentRecord(
            recordTitle: 'PAY$id',
            paymentId: id,
            studentName: (p['studentName'] ?? '-').toString(),
            bookingId: '-',
            amountText: 'RM ${p['amount']}',
            method: '-',
            dateText: (p['paymentDate'] ?? '-').toString(),
            status: (p['paymentStatus'] ?? 'Pending').toString(),
          );
        }).toList();

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  List<PaymentRecord> get _visiblePayments {
    if (_selectedFilter == 'All') return _payments;

    return _payments
        .where((p) => p.status == _selectedFilter)
        .toList();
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

  Widget _detailLine(
    String label,
    String value, {
    Widget? badge,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: inkDark,
              ),
            ),
          ),
          const Text(
            ':',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: inkDark,
            ),
          ),
          const SizedBox(width: 4),
          if (badge != null)
            badge
          else
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: inkDark,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openUpdateScreen(PaymentRecord payment) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => UpdatePaymentStatusScreen(
          payment: payment,
          onOpenProfile: () {
            Navigator.pop(context);
            widget.onOpenProfile?.call();
          },
        ),
      ),
    );

    if (!mounted) return;

    if (result == 'updated') {
      await _loadPayments();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Status updated to ${payment.status}.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _visiblePayments;

    return Scaffold(
      backgroundColor: bgApp,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // PAYMENT RECORDS BANNER
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF9EB3C6),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'PAYMENT RECORDS',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: inkDark,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'All tuition payment records in the system',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 4,
                            child: Container(
                              height: 76,
                              decoration: BoxDecoration(
                                color: const Color(0xFFCBD5E1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.calendar_month_outlined,
                                size: 38,
                                color: primaryIndigo,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // FILTER PILLS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: _filters.map((filter) {
                        final active = _selectedFilter == filter;

                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () {
                                setState(() {
                                  _selectedFilter = filter;
                                  _expandedIndex = 0;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? const Color(0xFF475B6F)
                                      : Colors.white.withValues(alpha: 0.75),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: active
                                        ? const Color(0xFF475B6F)
                                        : const Color(0xFF94A3B8),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  filter,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? Colors.white
                                        : inkDark,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 14),

                    // PAYMENT RECORDS
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (list.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30),
                          child: Text(
                            'No payment records found.',
                            style: TextStyle(
                              fontSize: 13,
                              color: inkDark,
                            ),
                          ),
                        ),
                      )
                    else
                      ...List.generate(list.length, (idx) {
                        final item = list[idx];
                        final isExpanded = idx == _expandedIndex;

                        final (stBg, stFg, stBorder) =
                            _statusStyle(item.status);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: isExpanded
                                  ? Border.all(
                                      color: const Color(0xFF2563EB),
                                      width: 1.5,
                                    )
                                  : null,
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x100F172A),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _expandedIndex = idx;
                                        });
                                      },
                                      child: Text(
                                        item.recordTitle,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: inkDark,
                                        ),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: stBg,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: stBorder,
                                            ),
                                          ),
                                          child: Text(
                                            item.status,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: stFg,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        InkWell(
                                          onTap: () =>
                                              _openUpdateScreen(item),
                                          child: const Icon(
                                            Icons.chevron_right,
                                            color: Color(0xFF475569),
                                            size: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 10),

                                if (isExpanded)
                                  GestureDetector(
                                    onTap: () =>
                                        _openUpdateScreen(item),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD6D8DC),
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: const [
                                              Icon(
                                                Icons.event_note,
                                                size: 16,
                                                color: inkDark,
                                              ),
                                              SizedBox(width: 5),
                                              Text(
                                                'Payment Details',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight:
                                                      FontWeight.w800,
                                                  color: inkDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),

                                          _detailLine(
                                            'Payment ID',
                                            item.paymentId,
                                          ),
                                          _detailLine(
                                            'Student',
                                            item.studentName,
                                          ),
                                          _detailLine(
                                            'Booking ID',
                                            item.bookingId,
                                          ),
                                          _detailLine(
                                            'Amount',
                                            item.amountText,
                                          ),
                                          _detailLine(
                                            'Method',
                                            item.method,
                                          ),
                                          _detailLine(
                                            'Date',
                                            item.dateText,
                                          ),
                                          _detailLine(
                                            'Status',
                                            item.status,
                                            badge: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 1,
                                              ),
                                              decoration: BoxDecoration(
                                                color: stBg,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  999,
                                                ),
                                                border: Border.all(
                                                  color: stBorder,
                                                ),
                                              ),
                                              child: Text(
                                                item.status,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight:
                                                      FontWeight.w700,
                                                  color: stFg,
                                                ),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(height: 8),

                                          const Text(
                                            'Tap to update payment status',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: inkDark,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  Row(
                                    children: [
                                      InkWell(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                        onTap: () {
                                          setState(() {
                                            _expandedIndex = idx;
                                          });
                                        },
                                        child: Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFD6D8DC),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.paymentId,
                                                style: const TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight:
                                                      FontWeight.w800,
                                                  color: inkDark,
                                                ),
                                              ),
                                              Text(
                                                item.amountText,
                                                style: const TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight:
                                                      FontWeight.w700,
                                                  color: inkDark,
                                                ),
                                              ),
                                              Text(
                                                item.dateText,
                                                style: const TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight:
                                                      FontWeight.w700,
                                                  color: inkDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
