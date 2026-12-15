import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trinetra_command_center/features/invite_accept/bloc/invite_accept_cubit.dart';
import 'package:trinetra_command_center/features/invite_accept/controller/invite_accept_controller.dart';
import 'package:trinetra_command_center/utils/form_widgets.dart';
import 'package:trinetra_command_center/utils/invite_problem.dart';

/// Entry widget of the invite_accept feature: asks for a password and creates
/// the account for an invite whose [code] was already checked.
class InviteAcceptView extends StatelessWidget {
  const InviteAcceptView({
    super.key,
    required this.email,
    required this.code,
    required this.onAccepted,
    required this.onChangeCode,
    required this.onGoToLogin,
    required this.onClose,
    this.userType,
  });

  final String email;
  final String code;

  /// Role the account will get, shown to the user.
  final String? userType;

  /// The account exists now. Log in with exactly this email and password.
  final void Function(String email, String password) onAccepted;

  /// Go back to enter another email or code.
  final VoidCallback onChangeCode;

  /// The account already exists.
  final ValueChanged<String> onGoToLogin;

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InviteAcceptCubit(),
      child: _InviteAcceptBody(this),
    );
  }
}

class _InviteAcceptBody extends StatefulWidget {
  const _InviteAcceptBody(this.view);

  final InviteAcceptView view;

  @override
  State<_InviteAcceptBody> createState() => _InviteAcceptBodyState();
}

class _InviteAcceptBodyState extends State<_InviteAcceptBody> {
  final _password = TextEditingController();
  final _repeated = TextEditingController();
  bool _obscure = true;
  String? _passwordError;
  String? _repeatedError;

  @override
  void dispose() {
    _password.dispose();
    _repeated.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _passwordError = validateNewPassword(_password.text);
      _repeatedError = _passwordError == null
          ? validateRepeatedPassword(_password.text, _repeated.text)
          : null;
    });
    if (_passwordError != null || _repeatedError != null) return;

    context.read<InviteAcceptCubit>().acceptInvite(
          email: widget.view.email,
          code: widget.view.code,
          password: _password.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final role = view.userType == null ? '' : ' as ${view.userType}';

    return BlocConsumer<InviteAcceptCubit, InviteAcceptState>(
      listener: (context, state) {
        if (state is InviteAcceptSuccess) {
          view.onAccepted(state.data.user?.email ?? view.email, _password.text);
        }
      },
      builder: (context, state) {
        final loading = state is InviteAcceptLoading;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormHeader(
              icon: Icons.lock_rounded,
              eyebrow: 'Step 2 of 2',
              title: 'Create your password',
              subtitle: 'Joining$role with ${view.email}',
              // Closing now could hide that the account was just created.
              onClose: loading ? null : view.onClose,
            ),
            const SizedBox(height: 24),
            const FormFieldLabel('Password'),
            TextField(
              controller: _password,
              enabled: !loading,
              autofocus: true,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                hintText: 'At least 8 characters',
                errorText: _passwordError,
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Show password' : 'Hide password',
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const FormFieldLabel('Repeat password'),
            TextField(
              controller: _repeated,
              enabled: !loading,
              obscureText: _obscure,
              autofillHints: const [AutofillHints.newPassword],
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: 'Type it again',
                errorText: _repeatedError,
              ),
            ),
            if (state is InviteAcceptError) ...[
              const SizedBox(height: 16),
              _buildError(state.message),
            ],
            const SizedBox(height: 24),
            FormSubmitButton(
              label: 'Create account',
              loadingLabel: 'Creating account...',
              loading: loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: loading ? null : view.onChangeCode,
                child: const Text('Back to invite code'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildError(String message) {
    final view = widget.view;
    return switch (inviteProblemOf(message)) {
      InviteProblem.wrongCode => FormErrorBox(
          message: message,
          hint: 'Go back and enter the code again.',
          actionLabel: 'Change code',
          onAction: view.onChangeCode,
        ),
      InviteProblem.expired => FormErrorBox(
          message: message,
          hint: 'Contact your admin to get a new one.',
        ),
      InviteProblem.noPendingInvite ||
      InviteProblem.accountExists =>
        FormErrorBox(
          message: message,
          hint: 'You can sign in with your password.',
          actionLabel: 'Sign in',
          onAction: () => view.onGoToLogin(view.email),
        ),
      InviteProblem.other => FormErrorBox(message: message),
    };
  }
}
