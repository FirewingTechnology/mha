import 'user_model.dart';

class Payment {
  final String? id;
  final String userId;
  final String? appointmentId;
  final double amount;
  final String currency;
  final String paymentMethod; // razorpay, wallet, cash
  final String status; // pending, completed, failed, refunded
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String? razorpaySignature;
  final String? transactionId;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional data
  User? user;

  Payment({
    this.id,
    required this.userId,
    this.appointmentId,
    required this.amount,
    this.currency = 'INR',
    this.paymentMethod = 'razorpay',
    this.status = 'pending',
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.razorpaySignature,
    this.transactionId,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id']?.toString(),
      userId: json['user_id']?.toString() ?? json['userId']?.toString() ?? '',
      appointmentId: json['appointment_id']?.toString() ?? json['appointmentId']?.toString(),
      amount: json['amount']?.toDouble() ?? 0.0,
      currency: json['currency'] ?? 'INR',
      paymentMethod: json['payment_method'] ?? json['paymentMethod'] ?? 'razorpay',
      status: json['status'] ?? 'pending',
      razorpayOrderId: json['razorpay_order_id'] ?? json['razorpayOrderId'],
      razorpayPaymentId: json['razorpay_payment_id'] ?? json['razorpayPaymentId'],
      razorpaySignature: json['razorpay_signature'] ?? json['razorpaySignature'],
      transactionId: json['transaction_id'] ?? json['transactionId'],
      description: json['description'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      if (appointmentId != null) 'appointment_id': appointmentId,
      'amount': amount,
      'currency': currency,
      'payment_method': paymentMethod,
      'status': status,
      if (razorpayOrderId != null) 'razorpay_order_id': razorpayOrderId,
      if (razorpayPaymentId != null) 'razorpay_payment_id': razorpayPaymentId,
      if (razorpaySignature != null) 'razorpay_signature': razorpaySignature,
      if (transactionId != null) 'transaction_id': transactionId,
      if (description != null) 'description': description,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (user != null) 'user': user!.toJson(),
    };
  }
}

class Wallet {
  final String? id;
  final String userId;
  final double balance;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional data
  User? user;
  List<WalletTransaction>? transactions;

  Wallet({
    this.id,
    required this.userId,
    this.balance = 0.0,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.transactions,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id']?.toString(),
      userId: json['user_id']?.toString() ?? json['userId']?.toString() ?? '',
      balance: json['balance']?.toDouble() ?? 0.0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      transactions: json['transactions'] != null 
          ? List<WalletTransaction>.from(json['transactions'].map((x) => WalletTransaction.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'balance': balance,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (user != null) 'user': user!.toJson(),
      if (transactions != null) 'transactions': transactions!.map((x) => x.toJson()).toList(),
    };
  }
}

class WalletTransaction {
  final String? id;
  final String walletId;
  final String type; // credit, debit
  final double amount;
  final String? description;
  final String? referenceId;
  final double balanceAfter;
  final DateTime? createdAt;

  WalletTransaction({
    this.id,
    required this.walletId,
    required this.type,
    required this.amount,
    this.description,
    this.referenceId,
    required this.balanceAfter,
    this.createdAt,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id']?.toString(),
      walletId: json['wallet_id']?.toString() ?? json['walletId']?.toString() ?? '',
      type: json['type'] ?? 'credit',
      amount: json['amount']?.toDouble() ?? 0.0,
      description: json['description'],
      referenceId: json['reference_id']?.toString() ?? json['referenceId']?.toString(),
      balanceAfter: json['balance_after']?.toDouble() ?? json['balanceAfter']?.toDouble() ?? 0.0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'wallet_id': walletId,
      'type': type,
      'amount': amount,
      if (description != null) 'description': description,
      if (referenceId != null) 'reference_id': referenceId,
      'balance_after': balanceAfter,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}

class Review {
  final String? id;
  final String? patientId;
  final String? patientName;
  final String? doctorId;
  final String? counselorId;
  final String? psychiatristId;
  final String? appointmentId;
  final int rating; // 1-5
  final String? comment;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional data
  Patient? patient;
  Doctor? doctor;
  Counselor? counselor;

  Review({
    this.id,
    this.patientId,
    this.patientName,
    this.doctorId,
    this.counselorId,
    this.psychiatristId,
    this.appointmentId,
    required this.rating,
    this.comment,
    this.createdAt,
    this.updatedAt,
    this.patient,
    this.doctor,
    this.counselor,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id']?.toString(),
      patientId: json['patient_id']?.toString() ?? json['patientId']?.toString(),
      patientName: json['patientName'] ?? json['patient_name'],
      doctorId: json['doctor_id']?.toString() ?? json['doctorId']?.toString(),
      counselorId: json['counselor_id']?.toString() ?? json['counselorId']?.toString(),
      psychiatristId: json['psychiatrist_id']?.toString() ?? json['psychiatristId']?.toString(),
      appointmentId: json['appointment_id']?.toString() ?? json['appointmentId']?.toString(),
      rating: json['rating'] ?? 5,
      comment: json['comment'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      patient: json['patient'] != null ? Patient.fromJson(json['patient']) : null,
      doctor: json['doctor'] != null ? Doctor.fromJson(json['doctor']) : null,
      counselor: json['counselor'] != null ? Counselor.fromJson(json['counselor']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (patientId != null) 'patient_id': patientId,
      if (patientName != null) 'patient_name': patientName,
      if (doctorId != null) 'doctor_id': doctorId,
      if (counselorId != null) 'counselor_id': counselorId,
      if (psychiatristId != null) 'psychiatrist_id': psychiatristId,
      if (appointmentId != null) 'appointment_id': appointmentId,
      'rating': rating,
      if (comment != null) 'comment': comment,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (patient != null) 'patient': patient!.toJson(),
      if (doctor != null) 'doctor': doctor!.toJson(),
      if (counselor != null) 'counselor': counselor!.toJson(),
    };
  }
}

class Prescription {
  final String? id;
  final String appointmentId;
  final String patientId;
  final String doctorId;
  final String medications;
  final String? diagnosis;
  final String? instructions;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional data
  Patient? patient;
  Doctor? doctor;

  Prescription({
    this.id,
    required this.appointmentId,
    required this.patientId,
    required this.doctorId,
    required this.medications,
    this.diagnosis,
    this.instructions,
    this.createdAt,
    this.updatedAt,
    this.patient,
    this.doctor,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    return Prescription(
      id: json['id']?.toString(),
      appointmentId: json['appointment_id']?.toString() ?? json['appointmentId']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? json['patientId']?.toString() ?? '',
      doctorId: json['doctor_id']?.toString() ?? json['doctorId']?.toString() ?? '',
      medications: json['medications'] ?? '',
      diagnosis: json['diagnosis'],
      instructions: json['instructions'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      patient: json['patient'] != null ? Patient.fromJson(json['patient']) : null,
      doctor: json['doctor'] != null ? Doctor.fromJson(json['doctor']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'appointment_id': appointmentId,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'medications': medications,
      if (diagnosis != null) 'diagnosis': diagnosis,
      if (instructions != null) 'instructions': instructions,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (patient != null) 'patient': patient!.toJson(),
      if (doctor != null) 'doctor': doctor!.toJson(),
    };
  }
}

class Call {
  final String? id;
  final String callerId;
  final String receiverId;
  final String? appointmentId;
  final String callType; // video, audio
  final int duration; // in seconds
  final String status; // initiated, ongoing, completed, missed, rejected
  final DateTime? startedAt;
  final DateTime? endedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional data
  User? caller;
  User? receiver;

  Call({
    this.id,
    required this.callerId,
    required this.receiverId,
    this.appointmentId,
    this.callType = 'video',
    this.duration = 0,
    this.status = 'initiated',
    this.startedAt,
    this.endedAt,
    this.createdAt,
    this.updatedAt,
    this.caller,
    this.receiver,
  });

  factory Call.fromJson(Map<String, dynamic> json) {
    return Call(
      id: json['id']?.toString(),
      callerId: json['caller_id']?.toString() ?? json['callerId']?.toString() ?? '',
      receiverId: json['receiver_id']?.toString() ?? json['receiverId']?.toString() ?? '',
      appointmentId: json['appointment_id']?.toString() ?? json['appointmentId']?.toString(),
      callType: json['call_type'] ?? json['callType'] ?? 'video',
      duration: json['duration'] ?? 0,
      status: json['status'] ?? 'initiated',
      startedAt: json['started_at'] != null ? DateTime.parse(json['started_at']) : 
                 json['startedAt'] != null ? DateTime.parse(json['startedAt']) : null,
      endedAt: json['ended_at'] != null ? DateTime.parse(json['ended_at']) : 
               json['endedAt'] != null ? DateTime.parse(json['endedAt']) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      caller: json['caller'] != null ? User.fromJson(json['caller']) : null,
      receiver: json['receiver'] != null ? User.fromJson(json['receiver']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'caller_id': callerId,
      'receiver_id': receiverId,
      if (appointmentId != null) 'appointment_id': appointmentId,
      'call_type': callType,
      'duration': duration,
      'status': status,
      if (startedAt != null) 'started_at': startedAt!.toIso8601String(),
      if (endedAt != null) 'ended_at': endedAt!.toIso8601String(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (caller != null) 'caller': caller!.toJson(),
      if (receiver != null) 'receiver': receiver!.toJson(),
    };
  }
}
