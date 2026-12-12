class PaymentRecord {
  final String recordTitle;
  final String paymentId;
  final String studentName;
  final String bookingId;
  final String amountText;
  final String method;
  final String dateText;
  String status;

  PaymentRecord({
    required this.recordTitle,
    required this.paymentId,
    required this.studentName,
    required this.bookingId,
    required this.amountText,
    required this.method,
    required this.dateText,
    required this.status,
  });
}