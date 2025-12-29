import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/stats_provider.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';
import '../utils/theme.dart';
import '../screens/auth/login_screen.dart';

class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  int _countdown = 10;
  bool _countdownComplete = false;
  Timer? _timer;
  final TextEditingController _confirmController = TextEditingController();
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
        setState(() => _countdownComplete = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _canDelete => 
      _countdownComplete && _confirmController.text.toUpperCase() == 'ELIMINA';

  Future<void> _deleteAccount() async {
    if (!_canDelete) return;

    final authProvider =Provider.of<AuthProvider>(context, listen: false);
    final statsProvider = Provider.of<StatsProvider>(context, listen: false);
    final token = authProvider.token;

    if (token == null) return;

    setState(() => _isDeleting = true);

    try {
      final apiService = ApiService();
      await apiService.deleteAccount(token);

      // Clear all local data
      await SecureStorageService.clearAll();
      await statsProvider.clearStats();

      // Logout
      await authProvider.logout();

      if (mounted) {
        Navigator.of(context).pop(); // Close dialog
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account eliminato con successo'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isDeleting = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Errore: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.backgroundCard,
      title: Row(
        children: [
          Icon(Icons.warning, color: Colors.red, size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Elimina Account',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Disclaimers
            _buildDisclaimer('⚠️ Tutti i tuoi dati verranno eliminati permanentemente'),
            SizedBox(height: 8),
            _buildDisclaimer('❌ Le statistiche e i circuiti NON potranno essere recuperati'),
            SizedBox(height: 8),
            _buildDisclaimer('🚫 L\'azione è IRREVERSIBILE'),
            SizedBox(height: 24),

            // Countdown
            if (!_countdownComplete) ...[
              Text(
                'Attendi prima di procedere',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 12),
              LinearProgressIndicator(
                value: (10 - _countdown) / 10,
                backgroundColor: Colors.grey.withOpacity(0.3),
                valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                minHeight: 8,
              ),
              SizedBox(height: 8),
              Center(
                child: Text(
                  '$_countdown secondi rimanenti...',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],

            // Confirmation field (after countdown)
            if (_countdownComplete) ...[
              Text(
                'Digita ELIMINA per confermare',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 12),
              TextField(
                controller: _confirmController,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'ELIMINA',
                  hintStyle: TextStyle(color: AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.backgroundDark,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.red),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.red.withOpacity(0.5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.red, width: 2),
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isDeleting ? null : () => Navigator.pop(context),
          child: Text('Annulla'),
        ),
        ElevatedButton(
          onPressed: _canDelete && !_isDeleting ? _deleteAccount : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _canDelete ? Colors.red : Colors.grey,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey.withOpacity(0.3),
          ),
          child: _isDeleting
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text('ELIMINA DEFINITIVAMENTE'),
        ),
      ],
    );
  }

  Widget _buildDisclaimer(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.red.withOpacity(0.9),
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
