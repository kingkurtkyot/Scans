import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';

class AIWalletData {
  final String? refNo;
  final String? mobileNo;
  final String senderRecipient;
  final double amount;
  final double fee;
  final String type;
  final String mop;

  AIWalletData({
    this.refNo,
    this.mobileNo,
    required this.senderRecipient,
    required this.amount,
    required this.fee,
    required this.type,
    required this.mop,
  });

  factory AIWalletData.fromJson(Map<String, dynamic> json) => AIWalletData(
    refNo: json['refNo']?.toString(),
    mobileNo: json['mobileNo']?.toString(),
    senderRecipient: json['senderRecipient'] ?? 'Unknown',
    amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    fee: (json['fee'] as num?)?.toDouble() ?? 0.0,
    type: json['type'] ?? 'Cash In',
    mop: json['mop'] ?? 'GCash',
  );
}

class WalletAIService {
  final String apiKey;
  final String modelName;

  WalletAIService({required this.apiKey, required this.modelName});

  GenerativeModel get _model => GenerativeModel(model: modelName, apiKey: apiKey);

  Future<AIWalletData> analyzeReceipt(XFile imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final prompt = Content.multi([
      TextPart('Analyze this transaction receipt or system notification (e.g. GCash, Maya, Bank). '
          'Extract the Reference Number, Mobile Number, Sender/Recipient Name, Amount, Fee, Transaction Type (Cash In, Cash Out, Load, etc.), and Mode of Payment. '
          'Return ONLY valid JSON: {"refNo": "...", "mobileNo": "...", "senderRecipient": "...", "amount": 0.0, "fee": 0.0, "type": "...", "mop": "..."}'),
      DataPart('image/jpeg', bytes),
    ]);

    final response = await _model.generateContent([prompt]);
    final text = response.text ?? '{}';
    final jsonStr = _extractJson(text);
    return AIWalletData.fromJson(json.decode(jsonStr));
  }

  String _extractJson(String text) {
    var cleaned = text.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'^```\w*\n?'), '').replaceFirst(RegExp(r'\n?```$'), '');
    }
    return cleaned.trim();
  }
}
