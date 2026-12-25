import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/header.dart';
import 'sign_in_screen.dart';

class ApprovalPendingScreen extends StatefulWidget {
  const ApprovalPendingScreen({
    super.key,
    required this.authService,
    required this.user,
  });

  final AuthService authService;
  final AppUser user;

  @override
  State<ApprovalPendingScreen> createState() => _ApprovalPendingScreenState();
}

class _ApprovalPendingScreenState extends State<ApprovalPendingScreen> {
  bool _isApproving = false;

  void _returnToSignIn({String? message}) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => SignInScreen(
          authService: widget.authService,
          message: message,
        ),
      ),
      (_) => false,
    );
  }

  Future<void> _previewReview() async {
    await showDialog<void>(
      context: context,
        builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.white,
          surfaceTintColor: AppColors.transparent,
          title: const Text(
            'Administrator review',
            style: TextStyle(
              color: AppColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Approve ${widget.user.username} (${widget.user.email}) as a '
            'volunteer? Once approved, this account can sign in and accept '
            'SOS requests.',
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              onPressed: _isApproving
                  ? null
                  : () => Navigator.of(dialogContext).pop(),
              child: const Text('Keep pending'),
            ),
            ElevatedButton(
              onPressed: _isApproving
                  ? null
                  : () async {
                      setDialogState(() => _isApproving = true);
                      try {
                        await widget.authService
                            .approveVolunteer(widget.user.email);
                        if (!dialogContext.mounted) return;
                        Navigator.of(dialogContext).pop();
                        _returnToSignIn(
                          message:
                              'Volunteer approved. You can now sign in.',
                        );
                      } on AuthServiceException catch (e) {
                        if (!dialogContext.mounted) return;
                        setDialogState(() => _isApproving = false);
                        Navigator.of(dialogContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.message)),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                surfaceTintColor: AppColors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isApproving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Text('Approve'),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() => _isApproving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              showBack: true,
              onBack: () => _returnToSignIn(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.warningBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.warningIcon,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Approval pending',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'We received your volunteer application.',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Submitted',
                            style: TextStyle(
                              color: AppColors.text,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'An administrator will review your details before '
                            'you can accept SOS requests.',
                            style: TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Return to Sign In',
                      onPressed: () => _returnToSignIn(),
                    ),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Preview administrator review',
                      onPressed: _previewReview,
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
