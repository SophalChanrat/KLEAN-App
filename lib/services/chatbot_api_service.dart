// filepath: lib/services/chatbot_api_service.dart

import 'package:cloud_functions/cloud_functions.dart';
import 'package:klean_app/core/constants/app_constants.dart';

/// Calls the Firebase Cloud Function proxy that forwards the user's
/// message to the Node.js AI backend and returns the bot reply.
///
/// Flutter → Cloud Function (`chatProxy`) → Node backend → AI response.
class ChatbotApiService {
  final FirebaseFunctions _functions;

  ChatbotApiService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  /// Sends [userMessage] to the Cloud Function and returns the bot's
  /// reply text.
  ///
  /// Throws a [ChatbotApiException] when the call fails so the caller
  /// can mark the message status as `"failed"`.
  Future<String> getBotReply(String userMessage) async {
    try {
      // Call the callable Cloud Function by name.
      final callable = _functions.httpsCallable(
        AppConstants.chatFunctionName,
        options: HttpsCallableOptions(
          timeout: const Duration(seconds: 30),
        ),
      );

      final result = await callable.call<Map<String, dynamic>>({
        'message': userMessage,
      });

      // The Cloud Function must return { "reply": "…" }.
      final data = result.data;
      if (data == null || data['reply'] == null) {
        throw ChatbotApiException('Empty response from Cloud Function.');
      }

      return data['reply'] as String;
    } on FirebaseFunctionsException catch (e) {
      throw ChatbotApiException(
        e.message ?? 'Cloud Function error: ${e.code}',
      );
    } catch (e) {
      if (e is ChatbotApiException) rethrow;
      throw ChatbotApiException(e.toString());
    }
  }
}

/// Custom exception so callers can catch chatbot‑specific errors.
class ChatbotApiException implements Exception {
  final String message;
  const ChatbotApiException(this.message);

  @override
  String toString() => 'ChatbotApiException: $message';
}
