import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import '../../genui/catalog/custom_catalog.dart';
import '../../genui/transport/gemini_transport.dart';
import 'welcome_genui_widget.dart';

class CityExplorerView extends StatefulWidget {
  const CityExplorerView({super.key});

  @override
  State<CityExplorerView> createState() => _CityExplorerViewState();
}

class _CityExplorerViewState extends State<CityExplorerView> {
  late Conversation _conversation;
  final List<ChatMessage> _messages = [];
  final TextEditingController _chatController = TextEditingController();
  final FocusNode _chatFocusNode = FocusNode();
  final ScrollController _canvasScrollController = ScrollController();

  // Custom Draggable State
  double _historyHeight = 0.0;

  @override
  void initState() {
    super.initState();
    _initializeConversation();
    _chatFocusNode.addListener(_onFocusChanged);
  }

  void _initializeConversation() {
    _conversation = Conversation(
      controller: SurfaceController(catalogs: [CityExplorerCatalog.basicCatalogWithCustom]),
      transport: GenkitTransportAdapter(),
    );
    // Listen to conversation changes to rebuild the UI
    _conversation.state.addListener(_onStateChanged);
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  void _onStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _conversation.state.removeListener(_onStateChanged);
    _conversation.dispose();
    _chatFocusNode.removeListener(_onFocusChanged);
    _chatController.dispose();
    _chatFocusNode.dispose();
    _canvasScrollController.dispose();
    super.dispose();
  }

  Future<void> _sendCurrentMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage.user(text);
    setState(() {
      _messages.add(userMessage);
    });

    _chatController.clear();
    _chatFocusNode.unfocus();

    await _conversation.sendRequest(userMessage);

    // Once the request is finished, we capture the final text from the state
    if (mounted) {
      setState(() {
        _messages.add(ChatMessage.model(_conversation.state.value.latestText));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _conversation.state.value;
    final hasActiveElements = state.surfaces.isNotEmpty;
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.7;

    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.explore_outlined, color: Colors.blueAccent),
            SizedBox(width: 8),
            Text('City Explorer AI', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.blueAccent),
            tooltip: 'Restart Demo',
            onPressed: () {
              setState(() {
                _conversation.state.removeListener(_onStateChanged);
                _conversation.dispose();
                _initializeConversation();
                _messages.clear();
                _historyHeight = 0.0;
              });
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Demo restarted successfully')));
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Background
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.grey[100]!, Colors.white],
                  ),
                ),
              ),
            ),

            // 2. Main Canvas
            Positioned.fill(
              child: Column(
                children: [
                  Expanded(
                    child: state.isWaiting
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.blueAccent.withValues(alpha: 0.6),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Building customized UI...',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : !hasActiveElements
                        ? const WelcomeGenUiWidget()
                        : ListView.builder(
                            controller: _canvasScrollController,
                            padding: const EdgeInsets.all(16.0),
                            itemCount: state.surfaces.length,
                            itemBuilder: (context, index) {
                              final surfaceId = state.surfaces[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 20.0),
                                child: Surface(
                                  surfaceContext: _conversation.controller.contextFor(surfaceId),
                                ),
                              );
                            },
                          ),
                  ),
                  // Space for the bottom interaction area
                  SizedBox(height: _historyHeight + 80),
                ],
              ),
            ),

            // 3. Resizable Interaction Panel
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 15,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // A. THE DRAG HANDLE
                    GestureDetector(
                      onVerticalDragUpdate: (details) {
                        setState(() {
                          _historyHeight -= details.delta.dy;
                          if (_historyHeight < 0) _historyHeight = 0;
                          if (_historyHeight > maxHeight) {
                            _historyHeight = maxHeight;
                          }
                        });
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // B. HISTORY AREA
                    if (_historyHeight > 20)
                      SizedBox(
                        height: _historyHeight,
                        child: _messages.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 40.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        size: 48,
                                        color: Colors.blueAccent.withValues(alpha: 0.3),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Your conversation will appear here',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Here you can see how the agent interacts with the system to build your experience.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(20),
                                itemCount: _messages.length,
                                itemBuilder: (context, index) {
                                  final msg = _messages[index];
                                  final isUser = msg.role == ChatMessageRole.user;

                                  if (msg.text.isEmpty) {
                                    return const SizedBox.shrink();
                                  }

                                  return Align(
                                    alignment: isUser
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(14),
                                      constraints: BoxConstraints(
                                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isUser ? Colors.blueAccent : Colors.grey[100],
                                        borderRadius: BorderRadius.only(
                                          topLeft: const Radius.circular(16),
                                          topRight: const Radius.circular(16),
                                          bottomLeft: isUser
                                              ? const Radius.circular(16)
                                              : Radius.zero,
                                          bottomRight: isUser
                                              ? Radius.zero
                                              : const Radius.circular(16),
                                        ),
                                      ),
                                      child: Text(
                                        msg.text,
                                        style: TextStyle(
                                          color: isUser ? Colors.white : Colors.black87,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),

                    // C. FIXED INPUT AREA
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: Colors.grey[200]!)),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _chatController,
                                focusNode: _chatFocusNode,
                                style: const TextStyle(fontSize: 14),
                                keyboardType: TextInputType.multiline,
                                minLines: _chatFocusNode.hasFocus ? 3 : 1,
                                maxLines: 5,
                                decoration: InputDecoration(
                                  hintText: 'Tell the guide what you\'d like to see...',
                                  hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey[100],
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                                onSubmitted: _sendCurrentMessage,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => _sendCurrentMessage(_chatController.text),
                              icon: const Icon(Icons.send_rounded, size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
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
