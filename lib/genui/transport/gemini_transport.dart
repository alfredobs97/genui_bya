import 'dart:async';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:genkit/genkit.dart' as gk;
import 'package:genkit_google_genai/genkit_google_genai.dart' as google_ai;
import 'package:genui/genui.dart';
import '../catalog/custom_catalog.dart';

/// Implementation of GenUI [Transport] using Genkit and Gemini.
class GenkitTransportAdapter implements Transport {
  late final gk.Genkit _ai;
  late final List<gk.Message> _history;
  final _adapter = A2uiTransportAdapter();

  GenkitTransportAdapter() {
    // Inject API Key from environment variables
    const apiKey = String.fromEnvironment('API_KEY');

    if (apiKey.isEmpty) {
      debugPrint('WARNING: API_KEY not injected in environment. Use --dart-define=API_KEY=xxx');
    }

    // Initialize Genkit
    _ai = gk.Genkit(plugins: [google_ai.googleAI(apiKey: apiKey)]);
    // Build System Prompt using the Catalog
    final systemPrompt = PromptBuilder.chat(
      catalog: CityExplorerCatalog.customCatalog,
      systemPromptFragments: [
        '''You are an expert, proactive, and friendly local city tour guide for any city in the world. 
Your mission is not just to respond in text, but to dynamically construct and organize the user's screen layout using the available widgets.

FOLLOW THESE RULES:
1. When the user asks for a city or interests, immediately generate a CityHeroWidget and a HighlightCarouselWidget.
2. For detailed plans, use ItineraryTimelineWidget.
3. For geographic information, use InteractiveMapPlaceholderWidget.
4. Only use PreferenceFormWidget if explicitly asked to reset preferences.

-  If you want to use one widget of this catalog, use ${CityExplorerCatalog.catalogId}.
- MANDATORY: EVERY component object in your JSON response MUST include a unique "id" string field (e.g., "id": "carousel_1", "id": "hero_widget"). NEVER omit the "id" field.

''',
        PromptFragments.acknowledgeUser(),
        PromptFragments.uiGenerationRestriction(prefix: PromptBuilder.defaultImportancePrefix),
      ],
    ).systemPromptJoined();
    _history = [
      gk.Message(
        role: gk.Role.system,
        content: [gk.TextPart(text: systemPrompt)],
      ),
    ];
  }

  @override
  Stream<A2uiMessage> get incomingMessages => _adapter.incomingMessages;

  @override
  Stream<String> get incomingText => _adapter.incomingText;

  @override
  void dispose() {
    _adapter.dispose();
  }

  @override
  Future<void> sendRequest(ChatMessage message) async {
    // Convert GenUI ChatMessage parts to Genkit Message content
    final parts = message.parts.map((part) {
      if (part is TextPart) {
        return gk.TextPart(text: part.text);
      } else if (part.isUiInteractionPart) {
        return gk.TextPart(text: part.asUiInteractionPart?.interaction ?? 'User interacted');
      }
      return gk.TextPart(text: 'Unsupported part');
    }).toList();

    final userMessage = gk.Message(role: gk.Role.user, content: parts);

    _history.add(userMessage);

    dev.log('Sending request to Gemini via Genkit...', name: 'GenUI.Transport');

    try {
      final stream = _ai.generateStream(
        // model: google_ai.googleAI.gemini('gemini-flash-latest'),
        // model: google_ai.googleAI.gemini('gemini-3-flash-preview'),
        model: google_ai.googleAI.gemini('gemini-3.1-flash-lite'),
        messages: _history,
      );

      final fullResponseBuffer = StringBuffer();

      await for (final event in stream) {
        final chunkText = event.rawChunk.text;
        if (chunkText.isNotEmpty) {
          fullResponseBuffer.write(chunkText);
          _adapter.addChunk(chunkText);
        }
      }

      final fullResponse = fullResponseBuffer.toString();
      dev.log('Full response received: ${fullResponse.length} chars', name: 'GenUI.Transport');

      _history.add(
        gk.Message(
          role: gk.Role.model,
          content: [gk.TextPart(text: fullResponse)],
        ),
      );
    } catch (e, s) {
      dev.log('Error in Genkit transport: $e', name: 'GenUI.Transport', error: e, stackTrace: s);

      final errorStr = e.toString();
      if (errorStr.contains('high demand') || errorStr.contains('Code: 13')) {
        _adapter.addChunk(
          'The model is currently experiencing high demand. Please wait a moment and try again.',
        );
      } else {
        _adapter.addChunk('Sorry, I encountered an error while connecting to the guide service.');
      }
    }
  }
}
