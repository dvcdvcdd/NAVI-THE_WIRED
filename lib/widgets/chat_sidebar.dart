import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../controllers/chat_controller.dart';

class ChatSidebar extends StatelessWidget {
  final VoidCallback onNewChat;
  final ValueChanged<String> onSelectChat;
  final ValueChanged<String> onDeleteChat;
  final bool showNewChatButton;

  const ChatSidebar({
    super.key,
    required this.onNewChat,
    required this.onSelectChat,
    required this.onDeleteChat,
    this.showNewChatButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ChatController>();

    return Column(
      children: [
        // ── NAVI / Copland OS Brand Header ────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.border, width: 1)),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.darkBg,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.7),
                    width: 1,
                  ),
                ),
                child: Image.asset(
                  'assets/copland_logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NAVI',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.2,
                        color: context.text,
                      ),
                    ),
                    Text(
                      'COPLAND OS // WIRED',
                      style: TextStyle(
                        fontFamily: 'Consolas',
                        fontSize: 10,
                        letterSpacing: 1.0,
                        color: AppColors.accent.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── New Session button ────────────────────────────────────
        if (showNewChatButton)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onNewChat,
                icon: const Icon(Icons.add_rounded, size: 17, color: AppColors.accent),
                label: Text(
                  'NEW SESSION',
                  style: TextStyle(
                    fontFamily: 'Consolas',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: context.text,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.isDark
                      ? AppColors.deepAzul.withValues(alpha: 0.35)
                      : AppColors.lightBgPanel,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  side: BorderSide(
                    color: AppColors.accent.withValues(alpha: 0.45),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),

        // ── Section label ─────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: Row(
            children: [
              Text(
                'LAYER 00 // SESSIONS',
                style: TextStyle(
                  fontFamily: 'Consolas',
                  fontSize: 10,
                  letterSpacing: 1.0,
                  color: context.textD,
                ),
              ),
            ],
          ),
        ),

        // ── Chat list ─────────────────────────────────────────────
        Expanded(
          child: Obx(() {
            final chats = ctrl.chats;
            if (chats.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.hub_outlined, size: 32, color: context.textD),
                    const SizedBox(height: 10),
                    Text(
                      'NO ACTIVE SESSIONS',
                      style: TextStyle(
                        fontFamily: 'Consolas',
                        fontSize: 11,
                        letterSpacing: 0.8,
                        color: context.textD,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: chats.length,
              itemBuilder: (context, index) {
                final chat = chats[index];
                final isActive = chat.id == ctrl.activeChatId.value;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Material(
                    color: isActive ? context.bgHover : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                    child: InkWell(
                      onTap: () => onSelectChat(chat.id),
                      borderRadius: BorderRadius.circular(5),
                      hoverColor: context.bgHover.withValues(alpha: 0.7),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          border: Border(
                            left: BorderSide(
                              color: isActive ? AppColors.accent : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                        child: Row(
                          children: [
                            Text(
                              '>',
                              style: TextStyle(
                                fontFamily: 'Consolas',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isActive ? AppColors.accent : context.textD,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                chat.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                                  color: isActive ? context.text : context.textM,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: IconButton(
                                onPressed: () => _confirmDelete(context, chat.id, chat.title),
                                icon: Icon(Icons.close_rounded, size: 14, color: context.textD),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                tooltip: 'Hapus sesi',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ),

        // ── Footer ────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.borderFaint)),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'LOCAL MEMORY // OFFLINE',
                style: TextStyle(
                  fontFamily: 'Consolas',
                  fontSize: 10,
                  letterSpacing: 0.7,
                  color: context.textD,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, String chatId, String chatTitle) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.bgPanel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: context.border),
        ),
        title: Text(
          'TERMINATE SESSION',
          style: TextStyle(
            fontFamily: 'Consolas',
            color: context.text,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        content: Text(
          'Hapus sesi "$chatTitle"?\nTindakan ini tidak dapat dibatalkan.',
          style: TextStyle(color: context.textM, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: context.textD)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDeleteChat(chatId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
