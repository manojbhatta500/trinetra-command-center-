import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:trinetra_command_center/features/invite/bloc/invite_user_types_cubit.dart';
import 'package:trinetra_command_center/features/invite/bloc/send_invite_cubit.dart';
import 'package:trinetra_command_center/features/invite/controller/invite_controller.dart';
import 'package:trinetra_command_center/features/invite/presentation/widgets/invite_success.dart';
import 'package:trinetra_command_center/features/invite/presentation/widgets/user_type_picker.dart';
import 'package:trinetra_command_center/utils/theme.dart';

/// Opens [InviteView] in a dialog. Call from any screen.
Future<void> showInviteDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepBlue.withAlpha(25),
                blurRadius: 32,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: InviteView(onClose: () => Navigator.of(dialogContext).pop()),
          ),
        ),
      ),
    ),
  );
}

/// Entry widget of the invite feature: provides its cubits and loads the
/// user types. Lays out at its natural height (wrap in a scroll view).
class InviteView extends StatelessWidget {
  const InviteView({
    super.key,
    this.onClose,
    this.userTypesCubit,
    this.sendInviteCubit,
  });

  /// Shows a close button and "Cancel"/"Done" when set.
  final VoidCallback? onClose;

  /// Only for tests; the app lets the view create its own cubits.
  final InviteUserTypesCubit? userTypesCubit;
  final SendInviteCubit? sendInviteCubit;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              (userTypesCubit ?? InviteUserTypesCubit())..fetchUserTypes(),
        ),
        BlocProvider(create: (_) => sendInviteCubit ?? SendInviteCubit()),
      ],
      child: _InviteBody(onClose: onClose),
    );
  }
}

class _InviteBody extends StatefulWidget {
  const _InviteBody({this.onClose});

  final VoidCallback? onClose;

  @override
  State<_InviteBody> createState() => _InviteBodyState();
}

class _InviteBodyState extends State<_InviteBody> {
  final _emailController = TextEditingController();
  int? _selectedTypeId;
  String? _emailError;
  String? _typeError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    final emailError = validateInviteEmail(_emailController.text);
    final typeError = validateUserType(_selectedTypeId);
    setState(() {
      _emailError = emailError;
      _typeError = typeError;
    });
    if (emailError != null || typeError != null) return;

    context.read<SendInviteCubit>().sendInvite(
          email: normalizeEmail(_emailController.text),
          userTypeId: _selectedTypeId!,
        );
  }

  void _inviteAnother() {
    _emailController.clear();
    setState(() {
      _selectedTypeId = null;
      _emailError = null;
      _typeError = null;
    });
    context.read<SendInviteCubit>().reset();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SendInviteCubit, SendInviteState>(
      builder: (context, sendState) {
        if (sendState is SendInviteSuccess) {
          return InviteSuccess(
            message: inviteSuccessMessage(sendState.data, sendState.email),
            onInviteAnother: _inviteAnother,
            onDone: widget.onClose,
          );
        }

        final sending = sendState is SendInviteLoading;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(onClose: widget.onClose),
            const SizedBox(height: 24),
            const _Label('Email address'),
            const SizedBox(height: 8),
            TextField(
              controller: _emailController,
              enabled: !sending,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              onChanged: (_) {
                if (_emailError != null) setState(() => _emailError = null);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: 'name@example.com',
                prefixIcon: const Icon(Icons.alternate_email_rounded),
                errorText: _emailError,
              ),
            ),
            const SizedBox(height: 20),
            const _Label('Role'),
            const SizedBox(height: 8),
            _buildRolePicker(enabled: !sending),
            if (_typeError != null) ...[
              const SizedBox(height: 6),
              Text(
                _typeError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ],
            if (sendState is SendInviteError) ...[
              const SizedBox(height: 16),
              _ErrorBox(message: sendState.message),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (widget.onClose != null)
                  TextButton(
                    onPressed: sending ? null : widget.onClose,
                    child: const Text('Cancel'),
                  ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: sending ? null : _submit,
                  icon: sending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(sending ? 'Sending…' : 'Send invite'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildRolePicker({required bool enabled}) {
    return BlocBuilder<InviteUserTypesCubit, InviteUserTypesState>(
      builder: (context, state) => switch (state) {
        InviteUserTypesInitial() => const SizedBox.shrink(),
        InviteUserTypesLoading() => Shimmer.fromColors(
            baseColor: const Color(0xFFE0ECF2),
            highlightColor: Colors.white,
            child: Column(
              children: List.generate(
                3,
                (_) => Container(
                  height: 54,
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        InviteUserTypesError(:final message) => _ErrorBox(
            message: 'Could not load roles: $message',
            onRetry: () =>
                context.read<InviteUserTypesCubit>().fetchUserTypes(),
          ),
        InviteUserTypesSuccess(:final data) => UserTypePicker(
            types: selectableUserTypes(data.data ?? const []),
            selectedId: _selectedTypeId,
            enabled: enabled,
            onSelected: (id) => setState(() {
              _selectedTypeId = id;
              _typeError = null;
            }),
          ),
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.onClose});

  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.commandBlue.withAlpha(28),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.person_add_alt_1_rounded,
              color: AppColors.deepBlue),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TEAM ACCESS',
                style: TextStyle(
                  color: AppColors.commandBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.8,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Invite User',
                style: TextStyle(
                  color: AppColors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Send an invite and choose what this person can access.',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
              ),
            ],
          ),
        ),
        if (onClose != null)
          IconButton(
            tooltip: 'Close',
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded,
                color: AppColors.secondaryText, size: 20),
          ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: AppColors.black,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      );
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: errorColor.withAlpha(18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: errorColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: errorColor, fontSize: 12.5),
            ),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
