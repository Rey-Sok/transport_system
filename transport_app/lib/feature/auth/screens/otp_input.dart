import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

class OtpInput extends StatefulWidget {
  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onCompleted;
  final bool autofocus;

  const OtpInput({
    super.key,
    required this.controller,
    this.length = 6,
    this.onCompleted,
    this.autofocus = true,
  });

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
    _focusNode.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    final activeIndex = text.length >= widget.length
        ? widget.length - 1
        : text.length;

    return SizedBox(
      height: 58,
      child: Stack(
        children: [
          // Visible circles.
          Row(
            children: List.generate(widget.length, (i) {
              final hasValue = i < text.length;
              final isActive = _focusNode.hasFocus && i == activeIndex;

              final borderColor = isActive
                  ? AppColors.primaryColor
                  : hasValue
                  ? AppColors.borderCard
                  : AppColors.cardLen;

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: i == widget.length - 1 ? 0 : AppSizes.sm,
                  ),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.cardLen.withValues(alpha: 0.35),
                          border: Border.all(
                            color: borderColor,
                            width: isActive ? 1.5 : 1,
                          ),
                        ),
                        child: hasValue
                            ? Text(
                          text[i],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                            : isActive
                            ? Container(
                          width: 2,
                          height: 22,
                          color: AppColors.primaryColor,
                        )
                            : null,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),

          // Real input (invisible). Tap, paste and SMS autofill all work.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                autofocus: widget.autofocus,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: widget.length,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  if (value.length == widget.length) {
                    widget.onCompleted?.call(value);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}