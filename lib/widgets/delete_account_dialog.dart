import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/stats_provider.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';
import '../utils/theme.dart';
import '../screens/auth/login_screen.dart';

/// Delete Account Dialog with OTP verification
/// Flow: Request OTP -> Enter OTP -> Confirm with "ELIMINA" -> Delete
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

enum DeleteStep { requestOtp, enterOtp, confirm }

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  DeleteStep _step = DeleteStep.requestOtp;
  String _maskedEmail = '';
  int _otpExpiresIn = 900;
  Timer? _expiryTimer;
  
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  
  int _countdown = 10;
  bool _countdownComplete = false;
  Timer? _countdownTimer;
  
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _expiryTimer?.cancel();
    _countdownTimer?.cancel();
    _otpController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _canDelete => 
      _countdownComplete && _confirmController.text.toUpperCase() == 'ELIMINA';

  Future<void> _requestOtp() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.token;
    if (token == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final apiService = ApiService();
      final response = await apiService.requestDeleteOtp(token);
      
      setState(() {
        _maskedEmail = response['email'] ?? '';
        _otpExpiresIn = response['expires_in'] ?? 900;
        _step = DeleteStep.enterOtp;
        _isLoading = false;
      });

      // Start expiry timer
      _startExpiryTimer();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _startExpiryTimer() {
    _expiryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_otpExpiresIn > 0) {
        setState(() => _otpExpiresIn--);
      } else {
        timer.cancel();
        setState(() => _errorMessage = 'Codice OTP scaduto. Richiedi un nuovo codice.');
      }
    });
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
        setState(() => _countdownComplete = true);
      }
    });
  }

  void _proceedToConfirm() {
    if (_otpController.text.length != 6) {
      setState(() => _errorMessage = 'Il codice OTP deve essere di 6 cifre');
      return;
    }
    
    setState(() {
      _step = DeleteStep.confirm;
      _errorMessage = null;
    });
    _startCountdown();
  }

  Future<void> _deleteAccount() async {
    if (!_canDelete) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final statsProvider = Provider.of<StatsProvider>(context, listen: false);
    final token = authProvider.token;

    if (token == null) return;

    setState(() => _isLoading = true);

    try {
      final apiService = ApiService();
      await apiService.deleteAccount(token, _otpController.text);

      // Clear all local data
      await SecureStorageService.clearAll();
      await statsProvider.clearStats();

      // Logout
      await authProvider.logout();

      if (mounted) {
        Navigator.of(context).pop();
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
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.backgroundCard,
      title: Row(
        children: [
          Icon(Icons.warning, color: Colors.red, size: 28),
          const SizedBox(width: 12),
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
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.5)),
                ),
                child: Text(_errorMessage!, style: TextStyle(color: Colors.red)),
              ),
            
            // Step 1: Request OTP
            if (_step == DeleteStep.requestOtp) _buildRequestOtpStep(),
            
            // Step 2: Enter OTP
            if (_step == DeleteStep.enterOtp) _buildEnterOtpStep(),
            
            // Step 3: Confirm deletion
            if (_step == DeleteStep.confirm) _buildConfirmStep(),
          ],
        ),
      ),
      actions: _buildActions(),
    );
  }

  Widget _buildRequestOtpStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDisclaimer('⚠️ Tutti i tuoi dati verranno eliminati permanentemente'),
        const SizedBox(height: 8),
        _buildDisclaimer('❌ Le statistiche e i circuiti NON potranno essere recuperati'),
        const SizedBox(height: 8),
        _buildDisclaimer('🚫 L\'azione è IRREVERSIBILE'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.secondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.email, color: AppColors.secondary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Ti invieremo un codice di verifica via email per confermare la tua identità.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEnterOtpStep() {
    final minutes = _otpExpiresIn ~/ 60;
    final seconds = _otpExpiresIn % 60;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Codice inviato a $_maskedEmail',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Text(
          'Scade in: ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
          style: TextStyle(
            color: _otpExpiresIn < 60 ? Colors.red : AppColors.accent,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Inserisci il codice a 6 cifre',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          style: TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 8),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            counterText: '',
            hintText: '000000',
            hintStyle: TextStyle(color: AppColors.textSecondary.withOpacity(0.3)),
            filled: true,
            fillColor: AppColors.backgroundDark,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.secondary),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.secondary, width: 2),
            ),
          ),
          onChanged: (_) => setState(() => _errorMessage = null),
        ),
      ],
    );
  }

  Widget _buildConfirmStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDisclaimer('⚠️ Tutti i tuoi dati verranno eliminati permanentemente'),
        const SizedBox(height: 8),
        _buildDisclaimer('❌ Le statistiche e i circuiti NON potranno essere recuperati'),
        const SizedBox(height: 8),
        _buildDisclaimer('🚫 L\'azione è IRREVERSIBILE'),
        const SizedBox(height: 24),

        if (!_countdownComplete) ...[
          Text(
            'Attendi prima di procedere',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (10 - _countdown) / 10,
            backgroundColor: Colors.grey.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
            minHeight: 8,
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '$_countdown secondi rimanenti...',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],

        if (_countdownComplete) ...[
          Text(
            'Digita ELIMINA per confermare',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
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
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.red, width: 2),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ],
    );
  }

  List<Widget> _buildActions() {
    return [
      TextButton(
        onPressed: _isLoading ? null : () => Navigator.pop(context),
        child: Text('Annulla'),
      ),
      if (_step == DeleteStep.requestOtp)
        ElevatedButton(
          onPressed: _isLoading ? null : _requestOtp,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text('INVIA CODICE'),
        ),
      if (_step == DeleteStep.enterOtp)
        ElevatedButton(
          onPressed: _isLoading || _otpController.text.length != 6 ? null : _proceedToConfirm,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: Colors.white,
          ),
          child: Text('VERIFICA'),
        ),
      if (_step == DeleteStep.confirm)
        ElevatedButton(
          onPressed: _canDelete && !_isLoading ? _deleteAccount : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _canDelete ? Colors.red : Colors.grey,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey.withOpacity(0.3),
          ),
          child: _isLoading
              ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text('ELIMINA DEFINITIVAMENTE'),
        ),
    ];
  }

  Widget _buildDisclaimer(String text) {
    return Text(
      text,
      style: TextStyle(color: Colors.red.withOpacity(0.9), fontSize: 13),
    );
  }
}
