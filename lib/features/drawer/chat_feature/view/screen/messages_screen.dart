import 'dart:async';
import 'package:delivery/core/socket/socket_manager.dart';
import 'package:delivery/features/drawer/chat_feature/logic/cubit/chat_cubit.dart';
import 'package:delivery/features/drawer/chat_feature/logic/models/messages_model.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:delivery/core/utils/app_colors.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/utils/app_styles.dart';
import '../../../../../l10n/app_localizations.dart';
import '../widget/chat_input.dart';
import '../widget/message_builder.dart';

class MessagesScreenUI extends StatefulWidget {
  final String tripId;
  final String? chatRoomId;
  final String? customerName;
  final String? customerImage;

  const MessagesScreenUI({
    super.key,
    required this.tripId,
    this.chatRoomId,
    this.customerName,
    this.customerImage,
  });

  @override
  State<MessagesScreenUI> createState() => _MessagesScreenUIState();
}

class _MessagesScreenUIState extends State<MessagesScreenUI> {
  final ScrollController _scrollController = ScrollController();
  final _socketManager = SocketManager();
  late final ChatCubit _chatCubit;
  
  // Stream subscription for new messages
  StreamSubscription? _newMessageSubscription;

  @override
  void initState() {
    super.initState();
    _chatCubit = context.read<ChatCubit>();
    
    // Fetch initial messages
    Future.microtask(() async {
      await _chatCubit.getMessages(tripId: widget.tripId);
      
      Future.delayed(const Duration(milliseconds: 500), () {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    });
    
    _scrollController.addListener(_onScroll);
    _setupSocketListeners();
    _joinRoom();
  }

  void _setupSocketListeners() {
    // Listen for new messages using SocketManager stream
    _newMessageSubscription = _socketManager.onNewMessage.listen((data) {
        final messageData = data;
        
        // Extract fields with safe null handling
        final id = messageData['id']?.toString() ?? 
                   messageData['_id']?.toString() ?? 
                   DateTime.now().millisecondsSinceEpoch.toString();
        
        final message = messageData['message']?.toString() ?? '';
        final messageType = messageData['messageType']?.toString() ?? 'text';
        
        // Check if message is from me or from other user
        final isMe = messageData['isMe'] == true;
        
        // Handle timestamp
        final timestampData = messageData['timestamp'];
        DateTime timestamp;
        
        if (timestampData != null) {
          if (timestampData is int) {
            timestamp = DateTime.fromMillisecondsSinceEpoch(timestampData);
          } else if (timestampData is String) {
            timestamp = DateTime.tryParse(timestampData) ?? DateTime.now();
          } else {
            timestamp = DateTime.now();
          }
        } else {
          timestamp = DateTime.now();
        }
        
        // Create ChatMessage
        final chatMessage = ChatMessage(
          id: id,
          message: message,
          messageType: messageType,
          timestamp: _formatTimestamp(timestamp),
          isMe: isMe, // Check from response data
          location: messageData['location'] != null
              ? {
                  'lat': messageData['location']['lat'],
                  'lng': messageData['location']['lng'],
                  'address': messageData['location']['address'],
                }
              : {},
          canSend: true,
        );
        
        
        // Add message to cubit
        _chatCubit.addNewMessage(chatMessage);
        
        // Auto-scroll to bottom when new message arrives
        Future.delayed(const Duration(milliseconds: 300), () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });

    });
  }

  void _joinRoom() {
    if (!_socketManager.isConnected) {
      // Retry after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _socketManager.isConnected) {
          _joinRoom();
        }
      });
      return;
    }
    
    // Use SocketManager to join room
    _socketManager.emitJoinRoom(widget.tripId);
  }

  String _formatTimestamp(DateTime timestamp) {
    final hour = timestamp.hour > 12 ? timestamp.hour - 12 : timestamp.hour;
    final period = timestamp.hour >= 12 ? 'م' : 'ص';
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  @override
  void dispose() {
    _scrollController.dispose();
    
    _newMessageSubscription?.cancel();
    
    _chatCubit.clearMessages();
    
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels <= 
        _scrollController.position.minScrollExtent + 200) {
      // Load more when user scrolls to the top (older messages are at top)
      _chatCubit.loadMoreMessages(tripId: widget.tripId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        leading: IconButton(
          onPressed: () {
            context.go(Routes.chatList);
          },
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.grey.withOpacity(0.2),
              backgroundImage: widget.customerImage != null && widget.customerImage!.isNotEmpty
                  ? NetworkImage(widget.customerImage!)
                  : null,
              child: widget.customerImage == null || widget.customerImage!.isEmpty
                  ? const Icon(Icons.person, color: AppColors.grey)
                  : null,
            ),
            const SizedBox(width: 10),
            Text(
              widget.customerName ?? 'Customer',
              style: AppStyles.font14w600,
            ),
          ],
        ),
      ),
      body: BlocBuilder<ChatCubit, ChatState>(
        builder: (context, state) {
          if(state is GetMessagesLoading && !state.isLoadingMore){
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryColor,
              ),
            );
          }
          
          if(state is GetMessagesFailure && !state.isLoadingMore){
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    state.errorMessage,
                    style: AppStyles.font16w500.copyWith(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      _chatCubit.getMessages(
                        tripId: widget.tripId,
                        refresh: true,
                      );
                    },
                    child: Text(locale.retry),
                  ),
                ],
              ),
            );
          }
          
          if(state is GetMessagesSuccess){
            final messages = state.messages;
            final pagination = state.pagination;
            // Allow sending messages even if the list is empty
            final canSendMessages = messages.isNotEmpty ? messages.first.canSend : true;
            
            return Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      // await context.read<ChatCubit>().getMessages(
                      //   tripId: widget.tripId,
                      //   refresh: true,
                      // );
                    },
                    color: AppColors.primaryColor,
                    child: messages.isEmpty
                        ? const Center(
                            child: SizedBox(),

                          )
                        : ListView.builder(
                            controller: _scrollController,
                            reverse: false, // Normal order: latest at bottom
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            itemCount: messages.length + (pagination?.hasMorePages == true ? 1 : 0),
                            itemBuilder: (context, index) {
                              // Show loading indicator at the top (for older messages)
                              if (index == 0 && pagination?.hasMorePages == true) {
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16.h),
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.primaryColor,
                                    ),
                                  ),
                                );
                              }
                              
                              // Adjust index if there's a loading indicator
                              final messageIndex = pagination?.hasMorePages == true ? index - 1 : index;
                              
                              // Reverse messages: API returns newest first, we want oldest first
                              final reversedMessages = messages.reversed.toList();
                              final msg = reversedMessages[messageIndex];
                              
                              return MessageBuilder(
                                messageType: msg.messageType,
                                time: msg.timestamp,
                                isMe: msg.isMe,
                                message: msg.message,
                                attach: null,
                                isPending: msg.isPending,
                              );
                            },
                          ),
                  ),
                ),
                if (canSendMessages)
                  ConversationInput(
                    tripId: widget.tripId,
                    chatRoomId: widget.chatRoomId,
                    scrollController: _scrollController,
                  )
                else
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        locale.chatIsView,
                        style: AppStyles.font14w600.copyWith(
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
