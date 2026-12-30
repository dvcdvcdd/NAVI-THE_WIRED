import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import '../models/message_model.dart';
import '../services/llm_service.dart';

class ChatBubble extends StatelessWidget {
  final MessageModel message;
  /// If true, this is the last AI message and we show speed info
  final bool showSpeed;

  const ChatBubble({super.key, required this.message, this.showSpeed = false});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final isSmall = MediaQuery.of(context).size.width < 600;
    final hPad = isSmall ? 14.0 : 22.0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isUser
            ? Colors.transparent
            : context.bgMsgAi.withValues(alpha: 0.82),
        border: isUser
            ? null
            : Border(
                top: BorderSide(color: context.borderFaint, width: 1),
                bottom: BorderSide(color: context.borderFaint, width: 1),
              ),
      ),
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Avatar (NAVI / Copland Eye for Lain, Terminal icon for User) ──
          Container(
            width: 30,
            height: 30,
            padding: isUser ? EdgeInsets.zero : const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isUser ? context.bgHover : AppColors.darkBg,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: isUser
                    ? context.border
                    : AppColors.accent.withValues(alpha: 0.75),
                width: 1,
              ),
            ),
            child: isUser
                ? Icon(Icons.terminal_rounded, size: 16, color: context.textM)
                : Image.asset('assets/copland_logo.png', fit: BoxFit.contain),
          ),
          const SizedBox(width: 14),

          // ── Content ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sender transmission header
                Row(
                  children: [
                    Text(
                      isUser ? 'USER // NAVI' : 'LAIN // THE WIRED',
                      style: TextStyle(
                        fontFamily: 'Consolas',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: isUser
                            ? context.textM
                            : AppColors.accent,
                      ),
                    ),
                    if (!isUser && showSpeed) ...[
                      const SizedBox(width: 10),
                      Obx(() {
                        final llm = Get.find<LlmService>();
                        final speed = llm.isGenerating.value
                            ? llm.tokensPerSecond.value
                            : llm.lastGenerationSpeed.value;
                        if (speed <= 0) return const SizedBox.shrink();
                        return Text(
                          '[${speed.toStringAsFixed(1)} t/s]',
                          style: TextStyle(
                            fontFamily: 'Consolas',
                            fontSize: 10,
                            color: context.textD,
                          ),
                        );
                      }),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                _buildContent(context, isUser),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isUser) {
    if (isUser) {
      return SelectableText(
        message.content,
        style: TextStyle(
          fontSize: 15,
          color: context.text,
          height: 1.6,
        ),
      );
    }

    // AI: render markdown cleanly
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MarkdownBody(
          data: message.content,
          selectable: true,
          styleSheet: MarkdownStyleSheet(
            p: TextStyle(fontSize: 15, color: context.text, height: 1.7),
            h1: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.accent),
            h2: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: context.text),
            h3: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: context.text),
            code: TextStyle(
              fontFamily: 'Consolas',
              fontSize: 13,
              color: AppColors.accentHi,
              backgroundColor: context.isDark
                  ? AppColors.deepAzul.withValues(alpha: 0.45)
                  : Colors.black.withValues(alpha: 0.06),
            ),
            codeblockDecoration: BoxDecoration(
              color: const Color(0xFF040816),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: AppColors.darkBorder),
            ),
            codeblockPadding: const EdgeInsets.all(14),
            blockquoteDecoration: BoxDecoration(
              color: AppColors.accentDim.withValues(alpha: 0.14),
              border: const Border(
                left: BorderSide(color: AppColors.accent, width: 2.5),
              ),
            ),
            blockquotePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            listBullet: TextStyle(color: AppColors.accent),
            tableHead: TextStyle(fontWeight: FontWeight.w600, color: context.text, fontSize: 14),
            tableBody: TextStyle(color: context.text, fontSize: 14),
            tableBorder: TableBorder.all(color: context.border),
            tableCellsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            horizontalRuleDecoration: BoxDecoration(
              border: Border(top: BorderSide(color: context.border)),
            ),
          ),
        ),

        // Copy action
        if (message.content.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: message.content));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tersalin ke clipboard'),
                    duration: Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.copy_rounded, size: 13, color: context.textD),
                    const SizedBox(width: 5),
                    Text(
                      'COPY',
                      style: TextStyle(
                        fontFamily: 'Consolas',
                        fontSize: 11,
                        letterSpacing: 0.7,
                        color: context.textD,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
