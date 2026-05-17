import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';

/// Parsed product data from AI image analysis
class AIProductData {
  final String name;
  final String? category;
  final double? price;
  final String? expiry;

  AIProductData({required this.name, this.category, this.price, this.expiry});

  factory AIProductData.fromJson(Map<String, dynamic> json) => AIProductData(
    name: json['name'] ?? 'Unknown',
    category: json['category'],
    price: (json['price'] as num?)?.toDouble(),
    expiry: json['expiry'],
  );
}

/// Parsed restock item from receipt scan
class AIRestockItem {
  final String name;
  final int quantity;

  AIRestockItem({required this.name, required this.quantity});

  factory AIRestockItem.fromJson(Map<String, dynamic> json) => AIRestockItem(
    name: json['name'] ?? 'Unknown',
    quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  );
}

/// AI service wrapping Gemini API for image analysis
class AIService {
  final String apiKey;
  final String modelName;

  AIService({required this.apiKey, required this.modelName});

  GenerativeModel get _model => GenerativeModel(model: modelName, apiKey: apiKey);

  /// Analyze a product image and extract name, category, price, expiry
  Future<AIProductData> analyzeProductImage(XFile imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final prompt = Content.multi([
      TextPart('Analyze this product image. Extract the product name, suggested category, price if visible, and expiry date if visible. '
          'Return ONLY valid JSON in this format: {"name": "...", "category": "...", "price": 0.0, "expiry": "YYYY-MM-DD"} '
          'If a field is not visible, set it to null.'),
      DataPart('image/jpeg', bytes),
    ]);
    final response = await _model.generateContent([prompt]);
    final text = response.text ?? '{}';
    final jsonStr = _extractJson(text);
    return AIProductData.fromJson(json.decode(jsonStr));
  }

  /// Scan a receipt image and extract items with quantities
  Future<List<AIRestockItem>> scanReceipt(XFile imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final prompt = Content.multi([
      TextPart('Analyze this receipt/grocery list image. Extract all product items with their quantities. '
          'Return ONLY a valid JSON array: [{"name": "...", "quantity": 1}, ...] '
          'If quantity is not clear, default to 1.'),
      DataPart('image/jpeg', bytes),
    ]);
    final response = await _model.generateContent([prompt]);
    final text = response.text ?? '[]';
    final jsonStr = _extractJson(text);
    final list = json.decode(jsonStr) as List;
    return list.map((e) => AIRestockItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Test connection with a micro-ping
  Future<bool> testConnection() async {
    final response = await _model.generateContent([Content.text('Reply with only: OK')]);
    return response.text != null && response.text!.isNotEmpty;
  }

  /// Get strategic restock advice for low stock items
  Future<String> getRestockAdvice(String storeName, List<String> items) async {
    if (items.isEmpty) return 'Your inventory looks healthy! All items are well-stocked.';
    
    final prompt = 'You are a retail inventory expert advising a local store named "$storeName". '
        'The following items are low in stock or out of stock: ${items.join(", ")}. '
        'Provide a concise (max 3-4 sentences), strategic restock advice. Suggest what to prioritize '
        'based on typical high-demand retail items and how much to order (e.g., "order 2 cases of...") '
        'to maintain optimal inventory flow.';
        
    final response = await _model.generateContent([Content.text(prompt)]);
    return response.text ?? 'No advice available at this time.';
  }

  /// Extract JSON from markdown-wrapped responses
  String _extractJson(String text) {
    // Remove markdown code fences if present
    var cleaned = text.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'^```\w*\n?'), '').replaceFirst(RegExp(r'\n?```$'), '');
    }
    return cleaned.trim();
  }

  /// Analyze a schedule image and extract events
  Future<List<Map<String, dynamic>>> extractScheduleFromImage(XFile imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final prompt = Content.multi([
      TextPart('Analyze this schedule image (e.g., a barangay calendar, meeting list). '
          'Extract all events including: date (MM/DD/YYYY), time (HH:MM AM/PM), dayOfWeek, theme (title), location, and fullDescription. '
          'Return ONLY a valid JSON array: [{"date": "...", "time": "...", "dayOfWeek": "...", "theme": "...", "location": "...", "fullDescription": "..."}]'),
      DataPart('image/jpeg', bytes),
    ]);
    final response = await _model.generateContent([prompt]);
    final text = response.text ?? '[]';
    final jsonStr = _extractJson(text);
    return List<Map<String, dynamic>>.from(json.decode(jsonStr));
  }

  /// Analyze a schedule text and extract events
  Future<List<Map<String, dynamic>>> extractScheduleFromText(String inputText) async {
    final prompt = 'Analyze this text and extract schedule events. '
        'Text: "$inputText". '
        'Extract: date (MM/DD/YYYY), time (HH:MM AM/PM), dayOfWeek, theme (title), location, and fullDescription. '
        'Return ONLY a valid JSON array: [{"date": "...", "time": "...", "dayOfWeek": "...", "theme": "...", "location": "...", "fullDescription": "..."}]';
    final response = await _model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '[]';
    final jsonStr = _extractJson(text);
    return List<Map<String, dynamic>>.from(json.decode(jsonStr));
  }
}
