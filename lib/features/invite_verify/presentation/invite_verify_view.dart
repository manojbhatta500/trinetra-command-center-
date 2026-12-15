import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trinetra_command_center/features/invite_verify/bloc/invite_verify_cubit.dart';
import 'package:trinetra_command_center/features/invite_verify/controller/invite_verify_controller.dart';
import 'package:trinetra_command_center/utils/form_widgets.dart';
import 'package:trinetra_command_center/utils/invite_problem.dart';

/// Entry widget of the invite_verify feature: asks for email + invite code
/// and checks them. What happens next is up to the host.
class InviteVerifyView extends StatelessWidget {
  const InviteVerifyView({
    super.key,
    required this.onVerified,
    required this.onGoToLogin,
    required this.onClose,
    this.initialEmail = '',
    this.initialCode = '',
  });

  /// The code is valid for [email], which will get the role [userType].
  final void Function(String email, String code, String? userType) onVerified;

  /// The invite was already used (or never existed): the user may have an
  /// account already.
  final ValueChanged<String> onGoToLogin;

  final VoidCallback onClose;
  final String initialEmail;
  final String initialCode;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InviteVerifyCubit(),
      child: _InviteVerifyBody(this),
    );
  }
}

class _InviteVerifyBody extends StatefulWidget {
  const _InviteVerifyBody(this.view);

  final InviteVerifyView view;

  @override
  State<_InviteVerifyBody> createState() => _InviteVerifyBodyState();
}

class _InviteVerifyBodyState extends State<_InviteVerifyBody> {
  late final _email = TextEditingController(text: widget.view.initialEmail);
  late final _code = TextEditingController(text: widget.view.initialCode);
  String? _emailError;
  String? _codeError;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _emailError = validateInviteeEmail(_email.text);
      _codeError = validateInviteCode(_code.text);
    });
    if (_emailError != null || _codeError != null) return;

    context.read<InviteVerifyCubit>().verifyInvite(
          email: _email.text.trim(),
          code: _code.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InviteVerifyCubit, InviteVerifyState>(
      listener: (context, state) {
        if (state is InviteVerifySuccess) {
          widget.view.onVerified(
            state.data.email ?? _email.text.trim(),
            state.code,
            state.data.userType,
          );
        }
      },
      builder: (context, state) {
        final loading = state is InviteVerifyLoading;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormHeader(
              icon: Icons.mark_email_read_rounded,
              eyebrow: 'Step 1 of 2',
              title: 'Enter your invite code',
              subtitle: 'Use the email you were invited with and the code '
                  'from your invite.',
              onClose: widget.view.onClose,
            ),
            const SizedBox(height: 24),
            const FormFieldLabel('Email'),
            TextField(
              controller: _email,
              enabled: !loading,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: 'you@organisation.com',
                errorText: _emailError,
              ),
            ),
            const SizedBox(height: 18),
            const FormFieldLabel('Invite code'),
            TextField(
              controller: _code,
              enabled: !loading,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: '8 letters and numbers',
                helperText: 'Upper and lower case matter',
                errorText: _codeError,
              ),
            ),
            if (state is InviteVerifyError) ...[
              const SizedBox(height: 16),
              _buildError(state.message),
            ],
            const SizedBox(height: 24),
            FormSubmitButton(
              label: 'Check code',
              loadingLabel: 'Checking...',
              loading: loading,
              onPressed: _submit,
            ),
          ],
        );
      },
    );
  }

  Widget _buildError(String message) {
    return switch (inviteProblemOf(message)) {
      InviteProblem.wrongCode => FormErrorBox(
          message: message,
          hint: 'Check upper and lower case, then try again.',
        ),
      InviteProblem.expired => FormErrorBox(
          message: message,
          hint: 'Contact your admin to get a new one.',
        ),
      InviteProblem.noPendingInvite ||
      InviteProblem.accountExists =>
        FormErrorBox(
          message: message,
          hint: 'Check the email. If you already used your code, sign in.',
          actionLabel: 'Sign in',
          onAction: () => widget.view.onGoToLogin(_email.text.trim()),
        ),
      InviteProblem.other => FormErrorBox(message: message),
    };
  }
}
