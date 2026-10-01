import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:chat_bubbles/bubbles/bubble_special_one.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../widgets/custom_text.dart';

import '../services/chat_service.dart';
import '../services/user_service.dart';

final ChatService chatService = ChatService();

class ChatDetailScreen extends StatefulWidget {
  final String currentUserId;
  final Map<String, dynamic> tappedUser;

  const ChatDetailScreen({
    Key? key,
    required this.currentUserId,
    required this.tappedUser,
  }) : super(key: key);

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _msgCtrl = TextEditingController();
  final FocusNode _msgFocus = FocusNode();
  final ScrollController _scrollCtrl = ScrollController();
  final Set<String> _statusUpdatesInProgress = {};

  late Future<String?> _currentUserIdFuture;
  bool _isSending = false;
  Timestamp? _sendingStartedAt;

  static const _postSendDelay = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    _currentUserIdFuture = _getCurrentUserId();
  }

// This method gets the current user's ID from the user service.
  Future<String?> _getCurrentUserId() async {
    final userData = await userService.value.getUserData();
    return (userData['id'] ?? userData['uid'] ?? '').toString();
  }

// This method checks for incoming messages that are not yet marked as "seen" and updates their status accordingly.
  void _markIncomingMessagesSeen(
    List<QueryDocumentSnapshot> docs,
    String currentUserId,
    String otherUserId,
  ) {
    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      if ((data['receiverId'] ?? '').toString() != currentUserId ||
          (data['status'] ?? 'sent') == 'seen' ||
          !_statusUpdatesInProgress.add(doc.id)) {
        continue;
      }

      unawaited(_setMessageAsSeen(otherUserId, doc.id));
    }
  }


// This method updates the status of a message to "seen" in the database.
  Future<void> _setMessageAsSeen(String otherUserId, String messageId) async {
    try {
      await chatService.updateMessageStatus(otherUserId, messageId, 'seen');
    } catch (error) {
      debugPrint('Failed to mark message as seen: $error');
    } finally {
      _statusUpdatesInProgress.remove(messageId);
    }
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _msgFocus.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

// This method handles the sending of a message to another user
  Future<void> _send(String currentUserId, String receiverId) async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() {
      _isSending = true;
      _sendingStartedAt = Timestamp.now();
    });

    try {
      await chatService.sendMessage(receiverId, text);
      _msgCtrl.clear();
      _msgFocus.requestFocus();

      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }

      await Future.delayed(_postSendDelay);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to send: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
          _sendingStartedAt = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tappedUserId = widget.tappedUser['uid'] ?? ''.toString();
    final tappedUserName = widget.tappedUser['firstName'] ?? ''.toString();

    return FutureBuilder<String?>(
      future: _currentUserIdFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snap.hasError || !snap.hasData || snap.data!.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('Error loading user data')),
          );
        }

        final currentUserId = snap.data!;

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: CustomText(text: tappedUserName, fontSize: 25.sp),
          ),
          body: Column(
            children: [
              // Messages
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: chatService.getMessage(currentUserId, tappedUserId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error loading messages: ${snapshot.error}',
                        ),
                      );
                    }

                    List<QueryDocumentSnapshot> docs =
                        snapshot.data?.docs ?? [];

                    _markIncomingMessagesSeen(
                      docs,
                      currentUserId,
                      tappedUserId.toString(),
                    );

                    // This blocks any messages sent after the user started sending from being displayed until the send is complete, preventing a "sending" message from appearing in the list.
                    if (_isSending && _sendingStartedAt != null) {
                      docs = docs.where((d) {
                        final data = d.data() as Map<String, dynamic>;
                        final senderId = (data['senderId'] ?? '').toString();
                        final ts = data['timestamp'];
                        if (senderId != currentUserId) return true;
                        if (ts is Timestamp) {
                          return ts.compareTo(_sendingStartedAt!) <= 0;
                        }
                        return true;
                      }).toList();
                    }

                    if (docs.isEmpty) {
                      return const Center(child: Text('No messages yet'));
                    }

                    return ListView.builder(
                      controller: _scrollCtrl,
                      reverse: true,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data() as Map<String, dynamic>;
                        final msgText = (data['message'] ?? '').toString();
                        final senderId = (data['senderId'] ?? '').toString();
                        final isMe = senderId == currentUserId;
                        final status = (data['status'] ?? 'sent').toString();
                        final statusLabel = switch (status) {
                          'seen' => 'Seen',
                          'delivered' => 'Delivered',
                          'sending' => 'Sending',
                          _ => 'Sent',
                        };

                        return Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 8,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.75,
                              ),
                              child: Column(
                                crossAxisAlignment: isMe
                                    ? CrossAxisAlignment.end
                                    : CrossAxisAlignment.start,
                                children: [
                                  BubbleSpecialOne(
                                    text: msgText.isNotEmpty
                                        ? msgText
                                        : '[empty]',
                                    isSender: isMe,
                                    color: isMe
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.grey.shade300,
                                    textStyle: TextStyle(
                                      color: isMe
                                          ? Colors.white
                                          : Colors.black87,
                                      fontSize: 15.sp,
                                      fontFamily: 'Poppins',
                                    ),
                                    tail: true,
                                  ),
                                  if (isMe)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 2,
                                        right: 4,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            statusLabel,
                                            style: TextStyle(
                                              fontSize: 10.sp,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            status == 'seen' ||
                                                    status == 'delivered'
                                                ? Icons.done_all
                                                : Icons.done,
                                            size: 14,
                                            color: status == 'seen'
                                                ? Colors.blue
                                                : Colors.grey.shade600,
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Composer
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          focusNode: _msgFocus,
                          enabled: !_isSending,
                          textInputAction: TextInputAction.send,
                          minLines: 1,
                          maxLines: 4,
                          onSubmitted: (_) => _isSending
                              ? null
                              : _send(currentUserId, tappedUserId),
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            hintStyle: const TextStyle(fontFamily: 'Poppins'),
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _isSending
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : IconButton(
                              icon: const Icon(Icons.send),
                              onPressed: () =>
                                  _send(currentUserId, tappedUserId),
                            ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
