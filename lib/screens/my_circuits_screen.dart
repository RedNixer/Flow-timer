import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/workout_provider.dart';
import '../providers/timer_provider.dart';
import '../models/workout.dart';
import '../utils/theme.dart';
import 'timer_screen.dart';
import 'create_circuit_screen.dart';

class MyCircuitsScreen extends StatefulWidget {
  const MyCircuitsScreen({super.key});

  @override
  State<MyCircuitsScreen> createState() => _MyCircuitsScreenState();
}

class _MyCircuitsScreenState extends State<MyCircuitsScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    final isPremium = authProvider.isPremium;
    final customWorkouts = workoutProvider.customWorkouts;
    final canAdd = workoutProvider.canAddWorkout(isPremium);
    final remaining = workoutProvider.getRemainingSlots(isPremium);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('I Miei Circuiti'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Limit Banner (for free users)
          if (!isPremium) _buildLimitBanner(customWorkouts.length, remaining),
          
          // Circuits List
          Expanded(
            child: customWorkouts.isEmpty
                ? _buildEmptyState(canAdd)
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: customWorkouts.length,
                    itemBuilder: (context, index) {
                      return _buildCircuitCard(context, customWorkouts[index], workoutProvider);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: canAdd
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateDialog(context, workoutProvider, isPremium),
              backgroundColor: AppColors.secondary,
              icon: const Icon(Icons.add),
              label: const Text('Nuovo Circuito'),
            )
          : FloatingActionButton.extended(
              onPressed: () => _showPremiumDialog(context),
              backgroundColor: Colors.grey,
              icon: const Icon(Icons.lock),
              label: const Text('Limite Raggiunto'),
            ),
    );
  }

  Widget _buildLimitBanner(int used, int remaining) {
    final isLimitReached = remaining <= 0;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isLimitReached 
            ? Colors.red.withOpacity(0.1) 
            : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLimitReached ? Colors.red : Colors.orange,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isLimitReached ? Icons.warning : Icons.info_outline,
            color: isLimitReached ? Colors.red : Colors.orange,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isLimitReached 
                      ? 'Limite Raggiunto!' 
                      : 'Account Free',
                  style: TextStyle(
                    color: isLimitReached ? Colors.red : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  isLimitReached
                      ? 'Passa a Premium per circuiti illimitati'
                      : '$used/3 circuiti utilizzati • $remaining rimanenti',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (isLimitReached)
            TextButton(
              onPressed: () => _showPremiumDialog(context),
              child: const Text('PREMIUM'),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool canAdd) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open,
            size: 80,
            color: AppColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Nessun Circuito Salvato',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            canAdd 
                ? 'Crea il tuo primo circuito personalizzato!'
                : 'Passa a Premium per creare circuiti',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          if (canAdd)
            ElevatedButton.icon(
              onPressed: () => _showCreateDialog(context, 
                  Provider.of<WorkoutProvider>(context, listen: false),
                  Provider.of<AuthProvider>(context, listen: false).isPremium),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Crea Circuito'),
            ),
        ],
      ),
    );
  }

  Widget _buildCircuitCard(BuildContext context, Workout workout, WorkoutProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryStart.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryStart, AppColors.primaryEnd],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getWorkoutTypeIcon(workout.type),
                color: Colors.white,
              ),
            ),
            title: Text(
              workout.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  workout.description,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildChip('${workout.totalRounds} round'),
                    const SizedBox(width: 8),
                    _buildChip('${workout.roundDuration}s lavoro'),
                    const SizedBox(width: 8),
                    _buildChip('${workout.restDuration}s riposo'),
                  ],
                ),
              ],
            ),
            trailing: PopupMenuButton(
              icon: Icon(Icons.more_vert, color: AppColors.textSecondary),
              color: AppColors.backgroundCard,
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'start',
                  child: Row(
                    children: [
                      Icon(Icons.play_arrow, color: Colors.green),
                      const SizedBox(width: 8),
                      Text('Avvia', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text('Modifica', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      const SizedBox(width: 8),
                      Text('Elimina', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                switch (value) {
                  case 'start':
                    _startWorkout(context, workout);
                    break;
                  case 'edit':
                    _showEditDialog(context, workout, provider);
                    break;
                  case 'delete':
                    _confirmDelete(context, workout, provider);
                    break;
                }
              },
            ),
          ),
          // Quick Start Button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: ElevatedButton(
              onPressed: () => _startWorkout(context, workout),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryStart,
              ),
              child: const Text('INIZIA ALLENAMENTO'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryStart.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.primaryStart,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  IconData _getWorkoutTypeIcon(WorkoutType type) {
    switch (type) {
      case WorkoutType.hiit:
        return Icons.local_fire_department;
      case WorkoutType.cardio:
        return Icons.directions_run;
      case WorkoutType.strength:
        return Icons.fitness_center;
      case WorkoutType.combat:
        return Icons.sports_mma;
      case WorkoutType.tabata:
        return Icons.timer;
      case WorkoutType.custom:
        return Icons.tune;
    }
  }

  void _startWorkout(BuildContext context, Workout workout) {
    final timerProvider = Provider.of<TimerProvider>(context, listen: false);
    timerProvider.configureFromWorkout(workout);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TimerScreen()),
    );
  }

  void _showCreateDialog(BuildContext context, WorkoutProvider provider, bool isPremium) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateCircuitScreen()),
    );
  }

  void _showEditDialog(BuildContext context, Workout workout, WorkoutProvider provider) {
    // For simplicity, just show a message. Full edit can be implemented later.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Modifica in arrivo in un prossimo aggiornamento!')),
    );
  }

  void _confirmDelete(BuildContext context, Workout workout, WorkoutProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        title: Text('Elimina Circuito', style: TextStyle(color: Colors.white)),
        content: Text(
          'Vuoi eliminare "${workout.title}"?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annulla'),
          ),
          TextButton(
            onPressed: () {
              provider.removeWorkout(workout.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Circuito eliminato')),
              );
            },
            child: Text('Elimina', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showPremiumDialog(BuildContext context) {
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
              'Con Premium ottieni:',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            _buildPremiumFeature('Circuiti illimitati'),
            _buildPremiumFeature('Sync cloud statistiche'),
            _buildPremiumFeature('Nessuna pubblicità'),
            _buildPremiumFeature('Supporto prioritario'),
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

  Widget _buildPremiumFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.amber, size: 18),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
