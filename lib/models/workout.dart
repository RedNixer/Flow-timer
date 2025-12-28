enum WorkoutType {
  speed,
  reaction,
  technique,
  custom,
}

class Workout {
  final String id;
  final String title;
  final String description;
  final WorkoutType type;
  final int roundDuration;  // seconds per round
  final int restDuration;   // seconds of rest
  final int totalRounds;    // number of rounds
  final bool isInteractive; // for reaction game
  final String? instructions; // Brief explanation of what to do
  final bool isPremium; // Requires video or subscription to unlock

  const Workout({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.roundDuration,
    required this.restDuration,
    required this.totalRounds,
    this.isInteractive = false,
    this.instructions,
    this.isPremium = false,
  });

  // Predefined workouts
  static const List<Workout> defaultWorkouts = [
    // === VELOCITÀ ===
    Workout(
      id: 'speed_1',
      title: 'Velocità Esplosiva',
      description: 'Allenamento ad alta intensità. Focus su velocità delle mani e combinazioni.',
      type: WorkoutType.speed,
      roundDuration: 60,
      restDuration: 20,
      totalRounds: 5,
      instructions: '''🥊 VELOCITÀ ESPLOSIVA

OBIETTIVO: Massima velocità nelle combinazioni

COSA FARE:
• Esegui combinazioni rapide di pugni (jab-cross-hook)
• Mantieni la guardia alta tra le combo
• Cerca di aumentare la velocità ad ogni round

CONSIGLI:
• Non sacrificare la tecnica per la velocità
• Respira in modo controllato
• Usa tutto il corpo, non solo le braccia''',
    ),
    Workout(
      id: 'speed_2',
      title: 'HIIT Combattimento',
      description: 'Intervalli ad alta intensità per massima potenza e resistenza.',
      type: WorkoutType.speed,
      roundDuration: 30,
      restDuration: 15,
      totalRounds: 8,
      instructions: '''⚡ HIIT COMBATTIMENTO

OBIETTIVO: Massima intensità a intervalli

COSA FARE:
• 30 secondi di lavoro MASSIMO
• Alterna: pugni veloci, ginocchiate, calci
• Durante il riposo: respira profondamente

CONSIGLI:
• Dai tutto nei 30 secondi
• Il riposo è breve, preparati subito
• Mantieni il ritmo alto per tutti gli 8 round''',
      isPremium: true,
    ),
    Workout(
      id: 'speed_3',
      title: 'Combo Rapide',
      description: 'Sequenze veloci di combinazioni. Perfetto per reattività.',
      type: WorkoutType.speed,
      roundDuration: 45,
      restDuration: 15,
      totalRounds: 6,
      instructions: '''💨 COMBO RAPIDE

OBIETTIVO: Fluidità nelle combinazioni

COSA FARE:
• Esegui combo di 3-4 colpi
• Jab-Cross-Hook-Uppercut
• Ripeti la sequenza più volte possibile

CONSIGLI:
• Concentrati sulla fluidità
• Ogni combo deve essere completa
• Muovi i piedi tra le combo''',
      isPremium: true,
    ),
    
    // === REAZIONE ===
    Workout(
      id: 'reaction_1',
      title: 'Tempo di Reazione',
      description: 'Testa i tuoi riflessi! Tocca quando vedi il segnale.',
      type: WorkoutType.reaction,
      roundDuration: 0,
      restDuration: 0,
      totalRounds: 15,
      isInteractive: true,
      instructions: '''⚡ TEMPO DI REAZIONE

OBIETTIVO: Migliorare i riflessi

COSA FARE:
• Attendi che lo schermo diventi VERDE
• Tocca lo schermo il più velocemente possibile
• NON toccare se è ancora ROSSO!

CONSIGLI:
• Tieni il pollice pronto vicino allo schermo
• Concentrati e respira
• Cerca di battere il tuo record!''',
    ),

    // === TECNICA ===
    Workout(
      id: 'tech_1',
      title: 'Tecnica Base',
      description: 'Movimenti lenti e controllati per perfezionare la forma.',
      type: WorkoutType.technique,
      roundDuration: 120,
      restDuration: 45,
      totalRounds: 3,
      instructions: '''🎯 TECNICA BASE

OBIETTIVO: Perfezionare la forma

COSA FARE:
• Movimenti LENTI e controllati
• Concentrati sulla postura e guardia
• Esegui ogni colpo con precisione

CONSIGLI:
• La velocità non conta, conta la forma
• Guarda il tuo riflesso se possibile
• Respira con ogni movimento''',
    ),
    Workout(
      id: 'tech_2',
      title: 'Difesa e Movimento',
      description: 'Footwork, schivate e contrattacchi. Lavora sulla mobilità.',
      type: WorkoutType.technique,
      roundDuration: 90,
      restDuration: 30,
      totalRounds: 4,
      instructions: '''🦶 DIFESA E MOVIMENTO

OBIETTIVO: Migliorare footwork e schivate

COSA FARE:
• Muoviti costantemente (avanti-indietro, laterale)
• Pratica schivate: slip, bob & weave
• Aggiungi contrattacchi dopo le schivate

CONSIGLI:
• Mantieni sempre l'equilibrio
• Non incrociare mai i piedi
• Schiva con tutto il corpo, non solo la testa''',
      isPremium: true,
    ),
    Workout(
      id: 'tech_3',
      title: 'Endurance',
      description: 'Resistenza e controllo del ritmo per round lunghi.',
      type: WorkoutType.technique,
      roundDuration: 180,
      restDuration: 30,
      totalRounds: 5,
      instructions: '''💪 ENDURANCE

OBIETTIVO: Costruire resistenza

COSA FARE:
• Round di 3 minuti - simula un match reale
• Mantieni un ritmo COSTANTE
• Non partire troppo forte!

CONSIGLI:
• Risparmia energia nei primi 60 secondi
• Aumenta l'intensità verso fine round
• Controlla sempre la respirazione''',
      isPremium: true,
    ),

    // === MATCH SIMULATION ===
    Workout(
      id: 'match_1',
      title: 'Round Point Fight',
      description: 'Simulazione match ufficiale. 3 round da 2 minuti.',
      type: WorkoutType.speed,
      roundDuration: 120,
      restDuration: 60,
      totalRounds: 3,
      instructions: '''🏆 ROUND POINT FIGHT

OBIETTIVO: Simulare un match ufficiale

COSA FARE:
• 3 round da 2 minuti (come in gara)
• Immagina un avversario davanti a te
• Attacca, difendi, contrattacca

STRATEGIA PER ROUND:
• R1: Studia, colpi singoli, prendi il ritmo
• R2: Aumenta pressione, combinazioni
• R3: Dai tutto! Sprint finale''',
      isPremium: true,
    ),
    Workout(
      id: 'warmup_1',
      title: 'Warm-up Completo',
      description: 'Riscaldamento ideale prima di un match o allenamento.',
      type: WorkoutType.technique,
      roundDuration: 60,
      restDuration: 30,
      totalRounds: 3,
      instructions: '''🔥 WARM-UP COMPLETO

OBIETTIVO: Preparare corpo e mente

ROUND 1 - Mobilità:
• Rotazioni spalle, anche, caviglie
• Stretching dinamico

ROUND 2 - Attivazione:
• Saltelli sul posto
• Shadow boxing leggero

ROUND 3 - Preparazione:
• Combinazioni a media intensità
• Simula movimenti di gara

IMPORTANTE: Non stancarti, risparmia per l'allenamento!''',
    ),
  ];
}

