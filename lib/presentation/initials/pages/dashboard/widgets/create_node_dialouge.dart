import 'package:flutter/material.dart';
import 'package:trinetra_command_center/utils/theme.dart';

// ---------------------------------------------------------------------------
// Trigger Function (Call this from anywhere in your app)
// ---------------------------------------------------------------------------

Future<void> showCreateNodeDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (context) => const CreateNodeDialog(),
  );
}

// ---------------------------------------------------------------------------
// Create Node Dialog Widget
// ---------------------------------------------------------------------------

class CreateNodeDialog extends StatefulWidget {
  const CreateNodeDialog({super.key});

  @override
  State<CreateNodeDialog> createState() => _CreateNodeDialogState();
}

class _CreateNodeDialogState extends State<CreateNodeDialog> {
  final _idController = TextEditingController();
  final _secretController = TextEditingController();
  String _selectedModel = 'ESP32 Edge Pro';
  bool _loading = false;

  final List<String> _models = [
    'ESP32 Edge Pro',
    'Raspberry Pi 5 Gateway',
    'STM32 Power Node',
  ];

  @override
  void dispose() {
    _idController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_idController.text.trim().isEmpty || _secretController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields.')),
      );
      return;
    }

    setState(() => _loading = true);

    // TODO: Add your backend node provisioning call here
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() => _loading = false);

    Navigator.of(context).pop(); // Close dialog
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Node ${_idController.text.trim()} provisioned successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF329AC5);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF245B77).withAlpha(25),
                blurRadius: 32,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with icon & close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accent.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add_box_rounded, color: accent, size: 22),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: AppColors.secondaryText, size: 20),
                    splashRadius: 18,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'PROVISION NODE',
                style: TextStyle(
                  color: accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Create Smartbox',
                style: TextStyle(
                  color: AppColors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Enter hardware credentials to link the physical unit to the mesh.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              // Input 1: Smartbox ID
              _InputField(
                label: 'Smartbox ID',
                hint: 'e.g., SN-9021-ESP',
                controller: _idController,
                enabled: !_loading,
              ),
              const SizedBox(height: 16),

              // Input 2: Secret Key
              _InputField(
                label: 'Secret Key',
                hint: 'Enter secure hardware token',
                controller: _secretController,
                obscure: true,
                enabled: !_loading,
              ),
              const SizedBox(height: 16),

              // Input 3: Hardware Model Dropdown (3rd input)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hardware Variant',
                    style: TextStyle(
                      color: AppColors.black,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FBFE),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFD3E6F0)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedModel,
                        isExpanded: true,
                        style: TextStyle(color: AppColors.black, fontSize: 13, fontWeight: FontWeight.w600),
                        items: _models.map((model) {
                          return DropdownMenuItem(
                            value: model,
                            child: Text(model),
                          );
                        }).toList(),
                        onChanged: _loading ? null : (val) => setState(() => _selectedModel = val!),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Submit Action Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Register & Connect',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.2),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Internal Text Input Helper
// ---------------------------------------------------------------------------

class _InputField extends StatelessWidget {
  const _InputField({
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    required this.enabled,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.black,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          enabled: enabled,
          style: TextStyle(color: AppColors.black, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: AppColors.secondaryText.withAlpha(120), fontSize: 12),
            filled: true,
            fillColor: const Color(0xFFF7FBFE),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD3E6F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD3E6F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF329AC5), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}