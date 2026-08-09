/// TransactionModel represents a financial transaction record in PayPulse.
class TransactionModel {
  final String id;
  final String senderId;
  final String senderName;
  final String senderEmail;
  final String receiverId;
  final String receiverName;
  final String receiverEmail;
  final double amount;
  final String type; // 'transfer', 'topup', 'withdrawal'
  final String status; // 'success', 'pending', 'failed'
  final String note;
  final DateTime timestamp;
  final String referenceCode;

  TransactionModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderEmail,
    required this.receiverId,
    required this.receiverName,
    required this.receiverEmail,
    required this.amount,
    required this.type,
    required this.status,
    required this.note,
    required this.timestamp,
    required this.referenceCode,
  });

  /// Factory constructor to parse Firestore map
  factory TransactionModel.fromMap(Map<String, dynamic> map, String docId) {
    return TransactionModel(
      id: docId,
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? 'Unknown Sender',
      senderEmail: map['senderEmail'] ?? '',
      receiverId: map['receiverId'] ?? '',
      receiverName: map['receiverName'] ?? 'Unknown Receiver',
      receiverEmail: map['receiverEmail'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] ?? 'transfer',
      status: map['status'] ?? 'pending',
      note: map['note'] ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['timestamp'])
          : DateTime.now(),
      referenceCode: map['referenceCode'] ?? '',
    );
  }

  /// Convert TransactionModel to Map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'senderEmail': senderEmail,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'receiverEmail': receiverEmail,
      'amount': amount,
      'type': type,
      'status': status,
      'note': note,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'referenceCode': referenceCode,
    };
  }
}
