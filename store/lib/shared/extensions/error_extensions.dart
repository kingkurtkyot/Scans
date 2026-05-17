import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

extension ErrorHumanizer on Object {
  String toHumanMessage() {
    final error = this;
    
    if (error is SocketException) {
      return "The app can't talk to the server right now. 📡 Please check your Wi-Fi or data connection!";
    }
    
    if (error is PostgrestException) {
      if (error.code == '42P01') return "The database is missing a table. Please run the SQL migration script! 🛠️";
      if (error.code == '23505') return "This item already exists in the cloud! 💎";
      return "The cloud had a hiccup: ${error.message}";
    }

    if (error is AuthException) {
      return "Your cloud key is invalid. 🔑 Please check your Supabase settings.";
    }

    // Default human-friendly fallback
    final msg = toString().toLowerCase();
    if (msg.contains('network') || msg.contains('failed host')) {
      return "Network error! 🌐 Check your internet and try again.";
    }
    
    if (msg.contains('api key')) {
      return "AI Key missing! 🤖 Add your Gemini API Key in Settings to use this feature.";
    }

    return "Something went wrong, but we caught it! 🛡️ Error: ${toString()}";
  }
}
