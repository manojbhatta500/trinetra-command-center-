import 'package:flutter/material.dart';
import 'package:trinetra_command_center/features/invite_accept/presentation/invite_accept_view.dart';
import 'package:trinetra_command_center/features/invite_verify/presentation/invite_verify_view.dart';
import 'package:trinetra_command_center/utils/theme.dart';

/// How the onboarding ended: sign in with [email]. [password] is only set
/// when the account was just created.
typedef InviteOnboardingResult = ({String email, String? password});

/// Invite code -> password, in one dialog. Returns null if it was closed.
Future<InviteOnboardingResult?> showInviteOnboardingDialog(
  BuildContext context,
) {
  return showDialog<InviteOnboardingResult>(
    context: context,
    // A stray click outside must not throw away what the user typed.
    barrierDismissible: false,
    builder: (_) => const _InviteOnboardingDialog(),
  );
}

/// Connects the invite_verify and invite_accept features, which don't know
/// about each other.
class _InviteOnboardingDialog extends StatefulWidget {
  const _InviteOnboardingDialog();

  @override
  State<_InviteOnboardingDialog> createState() =>
      _InviteOnboardingDialogState();
}

class _InviteOnboardingDialogState extends State<_InviteOnboardingDialog> {
  bool _verified = false;
  String _email = '';
  String _code = '';
  String? _userType;

  void _finish(String email, [String? password]) =>
      Navigator.of(context).pop((email: email, password: password));

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: _verified
              ? InviteAcceptView(
                  email: _email,
                  code: _code,
                  userType: _userType,
                  onAccepted: _finish,
                  onChangeCode: () => setState(() => _verified = false),
                  onGoToLogin: _finish,
                  onClose: _close,
                )
              : InviteVerifyView(
                  initialEmail: _email,
                  initialCode: _code,
                  onVerified: (email, code, userType) => setState(() {
                    _email = email;
                    _code = code;
                    _userType = userType;
                    _verified = true;
                  }),
                  onGoToLogin: _finish,
                  onClose: _close,
                ),
        ),
      ),
    );
  }
}
