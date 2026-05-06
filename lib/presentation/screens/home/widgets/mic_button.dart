import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class MicButton extends StatefulWidget {
  final bool isRecording;
  final bool isProcessing;
  final VoidCallback? onTap;

  const MicButton({
    super.key,
    required this.isRecording,
    required this.isProcessing,
    this.onTap,
  });

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _rippleController;
  late Animation<double> _rippleAnim;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _rippleAnim = Tween<double>(begin: 0.9, end: 1.4).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(MicButton old) {
    super.didUpdateWidget(old);
    if (widget.isRecording && !old.isRecording) {
      _rippleController.repeat(reverse: false);
    } else if (!widget.isRecording) {
      _rippleController.stop();
      _rippleController.reset();
    }
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: 160,
        height: 160,
        child: AnimatedBuilder(
          animation: _rippleAnim,
          builder: (context, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                // Ripple rings
                if (widget.isRecording) ...[
                  _buildRipple(_rippleAnim.value, 0.3),
                  _buildRipple(
                    min(_rippleAnim.value * 1.1, 1.5),
                    0.15,
                  ),
                ],
                // Main button
                child!,
              ],
            );
          },
          child: _buildMainButton(),
        ),
      ),
    );
  }

  Widget _buildRipple(double scale, double opacity) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary.withOpacity(opacity),
        ),
      ),
    );
  }

  Widget _buildMainButton() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.isRecording
              ? [AppColors.accent, AppColors.accentLight]
              : [AppColors.primary, AppColors.primaryLight],
        ),
        boxShadow: [
          BoxShadow(
            color: (widget.isRecording ? AppColors.accent : AppColors.primary)
                .withOpacity(0.4),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: widget.isProcessing
          ? const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            )
          : Icon(
              widget.isRecording ? Icons.stop_rounded : Icons.mic_rounded,
              color: Colors.white,
              size: 42,
            ),
    );
  }
}
