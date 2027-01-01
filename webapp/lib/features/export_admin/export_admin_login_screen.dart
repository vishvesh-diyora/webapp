import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webapp/features/export_admin/export_admin_ui.dart';
import 'package:webapp/features/export_admin/export_admin_session.dart';
import 'package:webapp/features/export_admin/export_viewer_config_load_result.dart';
import 'package:webapp/features/export_admin/export_viewer_public_nav.dart';

class ExportAdminLoginScreen extends StatefulWidget {
  const ExportAdminLoginScreen({
    super.key,
    required this.loadResult,
    required this.onLoggedIn,
  });

  final ExportViewerConfigLoadResult loadResult;
  final VoidCallback onLoggedIn;

  @override
  State<ExportAdminLoginScreen> createState() => _ExportAdminLoginScreenState();
}

class _ExportAdminLoginScreenState extends State<ExportAdminLoginScreen> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  String? _error;

  ExportViewerConfigLoadResult get _result => widget.loadResult;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_result.canValidateLogin) {
      setState(() {
        _error = 'Login is not available right now. Please try again in a moment.';
      });
      return;
    }
    final ok = _user.text.trim() == _result.config.adminUsername &&
        _pass.text == _result.config.adminPassword;
    if (!ok) {
      setState(() => _error = 'Invalid username or password');
      return;
    }
    exportAdminSetLoggedIn(true);
    widget.onLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.dividerColor),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.18),
                    blurRadius: 32,
                    offset: const Offset(0, 12),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Icon(Icons.admin_panel_settings_outlined, color: primary),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Admin Panel',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.35,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Sign in to update your website',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _user,
                      textDirection: TextDirection.ltr,
                      style: GoogleFonts.plusJakartaSans(fontSize: 15),
                      decoration: exportAdminInputDecoration(context, 'Username'),
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _pass,
                      textDirection: TextDirection.ltr,
                      style: GoogleFonts.plusJakartaSans(fontSize: 15),
                      decoration: exportAdminInputDecoration(context, 'Password'),
                      obscureText: true,
                      onSubmitted: (_) => _submit(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: GoogleFonts.plusJakartaSans(
                          color: theme.colorScheme.error,
                          fontSize: 14,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withValues(alpha: 0.32),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: FilledButton.icon(
                        onPressed: _submit,
                        style: FilledButton.styleFrom(
                          elevation: 2,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        icon: const Icon(Icons.login_rounded, size: 20),
                        label: const Text('Login'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: exportViewerOpenPublicSiteImpl,
                      style: TextButton.styleFrom(
                        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
                      ),
                      child: const Text('Back to website'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}