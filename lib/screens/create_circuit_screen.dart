import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/workout_provider.dart';
import '../models/workout.dart';
import '../utils/theme.dart';

class CreateCircuitScreen extends StatefulWidget {
  const CreateCircuitScreen({super.key});

  @override
  State<CreateCircuitScreen> createState() => _CreateCircuitScreenState();
}

class _CreateCircuitScreenState extends State<CreateCircuitScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  
  int _exerciseTime = 60;
  int _restTime = 20;
  int _rounds = 5;
  int _cycles = 2;
  int _cycleRestTime = 60;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  int get _totalDuration {
    final exerciseTotal = _exerciseTime * _rounds * _cycles;
    final restTotal = _restTime * (_rounds - 1) * _cycles;
    final cycleRestTotal = _cycleRestTime * (_cycles - 1);
    return exerciseTotal + restTotal + cycleRestTotal;
  }

  String _formatDuration(int seconds) {
    if (seconds >= 3600) {
      final hours = (seconds / 3600).floor();
      final mins = ((seconds % 3600) / 60).floor();
      return '${hours}h ${mins}m';
    } else if (seconds >= 60) {
      final mins = (seconds / 60).floor();
      final secs = seconds % 60;
      return secs > 0 ? '${mins}m ${secs}s' : '${mins}m';
    }
    return '${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),
            
            // Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Name Field
                    _buildNameField(),
                    const SizedBox(height: 8),
                    
                    // Description Field
                    _buildDescriptionField(),
                    const SizedBox(height: 16),
                    
                    // Work Time
                    _SettingRow(
                      title: 'Tempo Lavoro',
                      value: _exerciseTime,
                      color: AppColors.primaryStart,
                      icon: Icons.fitness_center,
                      min: 10,
                      max: 300,
                      step: 5,
                      formatValue: _formatDuration,
                      onChanged: (v) => setState(() => _exerciseTime = v),
                    ),
                    
                    // Rest Time
                    _SettingRow(
                      title: 'Tempo Riposo',
                      value: _restTime,
                      color: AppColors.accent,
                      icon: Icons.pause_circle_outline,
                      min: 5,
                      max: 120,
                      step: 5,
                      formatValue: _formatDuration,
                      onChanged: (v) => setState(() => _restTime = v),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Rounds & Cycles
                    _buildRoundsAndCycles(),
                    
                    const SizedBox(height: 8),
                    
                    // Cycle Rest Time
                    _SettingRow(
                      title: 'Riposo tra Cicli',
                      value: _cycleRestTime,
                      color: Colors.deepPurple,
                      icon: Icons.coffee,
                      min: 10,
                      max: 180,
                      step: 10,
                      formatValue: _formatDuration,
                      onChanged: (v) => setState(() => _cycleRestTime = v),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Summary Card
                    _buildSummary(),
                    
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
            
            // Save Button
            _buildSaveButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isPremium = authProvider.isPremium;
    final remaining = workoutProvider.getRemainingSlots(isPremium);
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nuovo Circuito',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  isPremium 
                      ? 'Durata: ${_formatDuration(_totalDuration)}'
                      : '$remaining slot rimanenti • ${_formatDuration(_totalDuration)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: remaining <= 0 && !isPremium ? Colors.red : AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.edit, color: AppColors.secondary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _nameController,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Nome del circuito',
                hintStyle: TextStyle(color: AppColors.textSecondary),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.description, color: AppColors.textSecondary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _descController,
              style: const TextStyle(color: Colors.white),
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Descrizione (opzionale)',
                hintStyle: TextStyle(color: AppColors.textSecondary),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoundsAndCycles() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Rounds
          Expanded(
            child: _buildInlineCounter(
              title: 'Round',
              value: _rounds,
              color: AppColors.secondary,
              icon: Icons.repeat,
              min: 1,
              max: 20,
              onChanged: (v) => setState(() => _rounds = v),
            ),
          ),
          Container(
            width: 1,
            height: 60,
            color: Colors.white.withOpacity(0.1),
            margin: const EdgeInsets.symmetric(horizontal: 8),
          ),
          // Cycles
          Expanded(
            child: _buildInlineCounter(
              title: 'Cicli',
              value: _cycles,
              color: Colors.purple,
              icon: Icons.loop,
              min: 1,
              max: 10,
              onChanged: (v) => setState(() => _cycles = v),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineCounter({
    required String title,
    required int value,
    required Color color,
    required IconData icon,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: value > min ? () => onChanged(value - 1) : null,
              child: Icon(
                Icons.remove_circle,
                color: value > min ? color : AppColors.textSecondary,
                size: 28,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '$value',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            GestureDetector(
              onTap: value < max ? () => onChanged(value + 1) : null,
              child: Icon(
                Icons.add_circle,
                color: value < max ? color : AppColors.textSecondary,
                size: 28,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.backgroundCard,
            AppColors.backgroundCardLight,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryStart.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            'RIEPILOGO CIRCUITO',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _SummaryItem(
                icon: Icons.fitness_center,
                value: _formatDuration(_exerciseTime),
                label: 'Lavoro',
                color: AppColors.primaryStart,
              ),
              _SummaryItem(
                icon: Icons.pause,
                value: _formatDuration(_restTime),
                label: 'Riposo',
                color: AppColors.accent,
              ),
              _SummaryItem(
                icon: Icons.repeat,
                value: '$_rounds × $_cycles',
                label: 'R × C',
                color: AppColors.secondary,
              ),
              _SummaryItem(
                icon: Icons.timer,
                value: _formatDuration(_totalDuration),
                label: 'Totale',
                color: Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isPremium = authProvider.isPremium;
    final canSave = workoutProvider.canAddWorkout(isPremium);
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: canSave ? _saveCircuit : _showPremiumDialog,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: canSave ? AppColors.primaryGradient : null,
            color: canSave ? null : Colors.grey.shade800,
            borderRadius: BorderRadius.circular(16),
            boxShadow: canSave ? [
              BoxShadow(
                color: AppColors.primaryStart.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ] : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                canSave ? Icons.save : Icons.lock,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 8),
              Text(
                canSave ? 'SALVA CIRCUITO' : 'LIMITE RAGGIUNTO',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveCircuit() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Inserisci un nome per il circuito'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    
    final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final workout = workoutProvider.createWorkout(
      title: _nameController.text.trim(),
      description: _descController.text.trim().isEmpty 
          ? 'Circuito personalizzato' 
          : _descController.text.trim(),
      type: WorkoutType.custom,
      roundDuration: _exerciseTime,
      restDuration: _restTime,
      totalRounds: _rounds,
    );
    
    final success = await workoutProvider.addWorkout(
      workout, 
      isPremium: authProvider.isPremium,
    );
    
    if (success) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Circuito "${workout.title}" salvato!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      _showPremiumDialog();
    }
  }

  void _showPremiumDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        title: Row(
          children: [
            Icon(Icons.star, color: Colors.amber),
            const SizedBox(width: 8),
            Text('Passa a Premium', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hai raggiunto il limite di 3 circuiti.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Text('Con Premium ottieni:', style: TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            _premiumFeature('Circuiti illimitati'),
            _premiumFeature('Sync cloud statistiche'),
            _premiumFeature('Nessuna pubblicità'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Più tardi'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Premium disponibile prossimamente!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: Text('ACQUISTA', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Widget _premiumFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.amber, size: 16),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ),
    );
  }
}

// Reused components from timer_config_screen
class _SettingRow extends StatelessWidget {
  final String title;
  final int value;
  final Color color;
  final IconData icon;
  final int min;
  final int max;
  final int step;
  final String Function(int) formatValue;
  final ValueChanged<int> onChanged;

  const _SettingRow({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
    required this.min,
    required this.max,
    required this.step,
    required this.formatValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  formatValue(value),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              GestureDetector(
                onTap: value > min ? () => onChanged((value - step).clamp(min, max)) : null,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: value > min ? color.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.remove,
                    color: value > min ? color : AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: color,
                    inactiveTrackColor: color.withOpacity(0.2),
                    thumbColor: color,
                    overlayColor: color.withOpacity(0.1),
                    trackHeight: 6,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                  ),
                  child: Slider(
                    value: value.toDouble(),
                    min: min.toDouble(),
                    max: max.toDouble(),
                    divisions: ((max - min) / step).round(),
                    onChanged: (v) => onChanged(v.round()),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: value < max ? () => onChanged((value + step).clamp(min, max)) : null,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: value < max ? color.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.add,
                    color: value < max ? color : AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _SummaryItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
