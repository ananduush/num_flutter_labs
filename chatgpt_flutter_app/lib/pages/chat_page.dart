import 'package:chat_gpt_sdk/chat_gpt_sdk.dart';
import 'package:chatgpt_flutter_app/consts.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:flutter/material.dart';

/// ChatPage is the main screen for the ChatGPT Flutter application
/// It provides a chat interface using DashChat UI and integrates with OpenAI's GPT API
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  /// OpenAI instance configured with API key and timeout settings
  /// Uses chat_gpt_sdk wrapper for OpenAI API integration
  final _openAI = OpenAI.instance.build(
      token: OPENAI_API_KEY,
      baseOption: HttpSetup(
        receiveTimeout: const Duration(seconds: 5), // 5-second timeout for API calls
      ),
      enableLog: true); // Enable logging for debugging

  /// Represents the current user in the chat
  final ChatUser _user = ChatUser(
    id: '1',
    firstName: 'Charles',
    lastName: 'Leclerc',
  );

  /// Represents the ChatGPT bot user in the chat
  final ChatUser _gptChatUser = ChatUser(
    id: '2',
    firstName: 'Chat',
    lastName: 'GPT',
  );

  /// List to store all chat messages for display
  List<ChatMessage> _messages = <ChatMessage>[];
  
  /// List to track users currently typing (shows typing indicator)
  List<ChatUser> _typingUsers = <ChatUser>[];

  @override
  void initState() {
    super.initState();
    /*_messages.add(
      ChatMessage(
        text: 'Hey!',
        user: _user,
        createdAt: DateTime.now(),
      ),
    );*/
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // App bar with teal/green theme matching ChatGPT colors
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(0, 166, 126, 1), // ChatGPT teal color
        title: const Text(
          'GPT Chat',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),
      // DashChat provides the chat UI with message bubbles, input field, and typing indicators
      body: DashChat(
        currentUser: _user,
        messageOptions: const MessageOptions(
          currentUserContainerColor: Colors.black, // User messages in black
          containerColor: Color.fromRGBO(0, 166, 126, 1), // GPT messages in teal
          textColor: Colors.white, // White text for both message types
        ),
        onSend: (ChatMessage m) {
          getChatResponse(m); // Handle message sending and API call
        },
        messages: _messages, // Display all chat messages
        typingUsers: _typingUsers, // Show typing indicator when GPT is responding
      ),
    );
  }

  /// Handles sending messages to OpenAI API and processing responses
  /// This method manages the complete conversation flow including UI updates and error handling
  Future<void> getChatResponse(ChatMessage m) async {
    // Add user message to chat and show typing indicator
    setState(() {
      _messages.insert(0, m); // Insert at beginning for reverse chronological order
      _typingUsers.add(_gptChatUser); // Show "ChatGPT is typing..." indicator
    });
    
    try {
      // Build conversation history for API context
      // OpenAI API requires messages in chronological order with role-based formatting
      List<Map<String, dynamic>> messagesHistory =
          _messages.reversed.toList().map((m) {
        if (m.user == _user) {
          return Messages(role: Role.user, content: m.text).toJson();
        } else {
          return Messages(role: Role.assistant, content: m.text).toJson();
        }
      }).toList();
      
      // Create API request with conversation history and parameters
      final request = ChatCompleteText(
        messages: messagesHistory, // Full conversation context
        maxToken: 200, // Limit response length for cost control
        model: GptTurboChatModel(), // Use current GPT-3.5-turbo model
      );
      
      // Send request to OpenAI API
      final response = await _openAI.onChatCompletion(request: request);
      
      // Process API response and add GPT messages to chat
      for (var element in response!.choices) {
        if (element.message != null) {
          setState(() {
            _messages.insert(
                0,
                ChatMessage(
                    user: _gptChatUser,
                    createdAt: DateTime.now(),
                    text: element.message!.content)); // Add GPT response to chat
          });
        }
      }
    } catch (e) {
      // Handle API errors with user-friendly messages
      String errorMessage;
      
      // Check for specific error types and provide appropriate messages
      if (e.toString().contains('status code :429')) {
        errorMessage = "Sorry, the API usage limit has been exceeded. Please try again later or check your OpenAI account billing details.";
      } else if (e.toString().contains('status code :401')) {
        errorMessage = "Authentication failed. Please check your API key.";
      } else if (e.toString().contains('status code :404')) {
        errorMessage = "The requested model is not available. Please contact support.";
      } else if (e.toString().contains('timeout')) {
        errorMessage = "Request timed out. Please check your internet connection and try again.";
      } else {
        errorMessage = "An error occurred while processing your request. Please try again.";
      }
      
      // Add error message to chat as a system message
      setState(() {
        _messages.insert(
            0,
            ChatMessage(
                user: _gptChatUser,
                createdAt: DateTime.now(),
                text: errorMessage));
      });
      
      // Log the actual error for debugging
      print("ChatGPT API Error: $e");
    } finally {
      // Always remove typing indicator, whether successful or failed
      setState(() {
        _typingUsers.remove(_gptChatUser);
      });
    }
  }
}
