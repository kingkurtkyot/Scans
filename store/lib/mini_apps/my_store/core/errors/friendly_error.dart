/// Human-friendly error wrapper that translates technical exceptions
/// into plain English with actionable fix suggestions.
class FriendlyError {
  final String title;
  final String message;
  final String? suggestion;

  const FriendlyError({
    required this.title,
    required this.message,
    this.suggestion,
  });

  /// Wrap any exception into a user-friendly message
  factory FriendlyError.from(Object error) {
    final msg = error.toString().toLowerCase();

    if (msg.contains('socket') || msg.contains('connection') || msg.contains('network')) {
      return const FriendlyError(
        title: 'No Internet Connection',
        message: "We can't reach the server right now.",
        suggestion: 'Please check your Wi-Fi or mobile data and try again.',
      );
    }

    if (msg.contains('timeout')) {
      return const FriendlyError(
        title: 'Request Timed Out',
        message: 'The server took too long to respond.',
        suggestion: 'Try again in a few seconds. If the problem continues, check your connection.',
      );
    }

    if (msg.contains('permission') || msg.contains('denied')) {
      return const FriendlyError(
        title: 'Permission Needed',
        message: "The app doesn't have permission to do that.",
        suggestion: 'Go to your phone Settings → Apps → My Store and grant the needed permission.',
      );
    }

    if (msg.contains('api') || msg.contains('key') || msg.contains('unauthorized') || msg.contains('401')) {
      return const FriendlyError(
        title: 'AI Connection Problem',
        message: 'Your AI key seems invalid or expired.',
        suggestion: 'Go to Settings → AI Configuration and enter a valid Gemini API key.',
      );
    }

    if (msg.contains('storage') || msg.contains('disk') || msg.contains('space')) {
      return const FriendlyError(
        title: 'Storage Full',
        message: "Your device doesn't have enough storage space.",
        suggestion: 'Free up some space by deleting unused apps or files, then try again.',
      );
    }

    if (msg.contains('database') || msg.contains('sqlite') || msg.contains('drift')) {
      return const FriendlyError(
        title: 'Data Error',
        message: 'Something went wrong with the local database.',
        suggestion: 'Try restarting the app. If the issue persists, use Settings → Backup & Restore.',
      );
    }

    return FriendlyError(
      title: 'Something Went Wrong',
      message: 'An unexpected error occurred. Don\'t worry, your data is safe.',
      suggestion: 'Try again. If the problem continues, restart the app.',
    );
  }
}
