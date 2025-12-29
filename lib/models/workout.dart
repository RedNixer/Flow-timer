enum WorkoutType {
  hiit,       // High Intensity Interval Training
  cardio,     // Cardio/Sprint intervals
  strength,   // Forza/Resistance
  combat,     // Arti marziali/Boxe
  tabata,     // Tabata classico
  custom,     // Personalizzato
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
    // === TABATA ===
    Workout(
      id: 'tabata_classic',
      title: 'Tabata Classic',
      description: '20s lavoro / 10s riposo - Il classico protocollo Tabata.',
      type: WorkoutType.tabata,
      roundDuration: 20,
      restDuration: 10,
      totalRounds: 8,
      instructions: '''⏱️ TABATA CLASSIC

OBIETTIVO: Massima intensità in 4 minuti

COSA FARE:
• 20 secondi di lavoro MASSIMO
• 10 secondi di riposo
• Ripeti per 8 round

ESERCIZI CONSIGLIATI:
• Burpees
• Mountain climbers
• Jumping jacks
• Squat jump

CONSIGLI:
• Scegli UN esercizio e mantienilo
• Dai il 100% in ogni round''',
    ),
    
    // === HIIT ===
    Workout(
      id: 'hiit_30_30',
      title: 'HIIT 30/30',
      description: 'Intervalli equilibrati per massima intensità.',
      type: WorkoutType.hiit,
      roundDuration: 30,
      restDuration: 30,
      totalRounds: 10,
      instructions: '''⚡ HIIT 30/30

OBIETTIVO: Alternare lavoro intenso e recupero

COSA FARE:
• 30 secondi di esercizio ad alta intensità
• 30 secondi di recupero attivo o riposo

ESERCIZI CONSIGLIATI:
• Sprint sul posto
• Box jump
• Battle ropes
• Kettlebell swings

CONSIGLI:
• Cambia esercizio ogni 2-3 round
• Mantieni il cuore nella zona target''',
    ),
    Workout(
      id: 'hiit_45_15',
      title: 'HIIT 45/15',
      description: 'Più lavoro, meno riposo - Per avanzati.',
      type: WorkoutType.hiit,
      roundDuration: 45,
      restDuration: 15,
      totalRounds: 8,
      isPremium: true,
      instructions: '''🔥 HIIT 45/15

OBIETTIVO: Sfida la tua resistenza

COSA FARE:
• 45 secondi di lavoro intenso
• Solo 15 secondi di riposo

AVVERTENZA: Solo per chi ha già esperienza HIIT!

CONSIGLI:
• Prepara gli esercizi in anticipo
• Il recupero è breve, sfruttalo bene''',
    ),
    Workout(
      id: 'quick_burn',
      title: 'Quick Burn 7 min',
      description: 'Allenamento veloce quando hai poco tempo.',
      type: WorkoutType.hiit,
      roundDuration: 30,
      restDuration: 10,
      totalRounds: 10,
      instructions: '''💨 QUICK BURN

OBIETTIVO: Massimo risultato in minimo tempo

PERFETTO PER:
• Pausa pranzo
• Prima di uscire
• Mattina presto

COSA FARE:
• 10 round veloci
• Scegli esercizi che conosci bene
• Nessuna attrezzatura necessaria''',
    ),
    
    // === CARDIO ===
    Workout(
      id: 'sprint_intervals',
      title: 'Sprint Intervals',
      description: 'Corsa/bici ad alta intensità con recupero.',
      type: WorkoutType.cardio,
      roundDuration: 30,
      restDuration: 60,
      totalRounds: 6,
      isPremium: true,
      instructions: '''🏃 SPRINT INTERVALS

OBIETTIVO: Migliorare velocità e potenza

COSA FARE:
• 30 secondi di sprint MASSIMO
• 60 secondi di camminata/recupero

IDEALE PER:
• Corsa outdoor
• Tapis roulant
• Cyclette
• Vogatore

CONSIGLI:
• Riscaldati bene prima
• Lo sprint deve essere al 90-100%''',
    ),
    Workout(
      id: 'cardio_endurance',
      title: 'Cardio Endurance',
      description: 'Intervalli lunghi per resistenza cardiovascolare.',
      type: WorkoutType.cardio,
      roundDuration: 60,
      restDuration: 30,
      totalRounds: 8,
      instructions: '''❤️ CARDIO ENDURANCE

OBIETTIVO: Costruire resistenza cardiovascolare

COSA FARE:
• 60 secondi di lavoro moderato-alto
• 30 secondi di recupero attivo

ESERCIZI CONSIGLIATI:
• Corsa leggera
• Jumping jacks
• Step-ups
• Ciclismo

CONSIGLI:
• Mantieni un ritmo sostenibile
• Concentrati sulla respirazione''',
    ),
    
    // === STRENGTH ===
    Workout(
      id: 'emom_10',
      title: 'EMOM 10 min',
      description: 'Every Minute On the Minute - 10 minuti totali.',
      type: WorkoutType.strength,
      roundDuration: 40,
      restDuration: 20,
      totalRounds: 10,
      isPremium: true,
      instructions: '''💪 EMOM 10

OBIETTIVO: Volume e consistenza

COME FUNZIONA:
• Ogni minuto esegui le ripetizioni richieste
• Il tempo rimanente è riposo

ESEMPIO:
• 10 squat
• 10 push-up
• 10 sit-up

CONSIGLI:
• Finisci prima = più riposo
• Ma non sacrificare la forma!''',
    ),
    Workout(
      id: 'strength_circuit',
      title: 'Circuito Forza',
      description: 'Esercizi di forza a corpo libero.',
      type: WorkoutType.strength,
      roundDuration: 45,
      restDuration: 15,
      totalRounds: 6,
      instructions: '''🏋️ CIRCUITO FORZA

OBIETTIVO: Costruire forza funzionale

ESERCIZI SUGGERITI:
• Push-up
• Squat
• Plank
• Lunges
• Dips
• Pull-up (se disponibile)

CONSIGLI:
• Usa il peso corporeo
• Concentrati sulla forma
• Aumenta difficoltà progressivamente''',
    ),
    
    // === COMBAT ===
    Workout(
      id: 'boxing_round',
      title: 'Round Boxe 3 min',
      description: 'Round classico da 3 minuti con 1 min riposo.',
      type: WorkoutType.combat,
      roundDuration: 180,
      restDuration: 60,
      totalRounds: 3,
      isPremium: true,
      instructions: '''🥊 ROUND BOXE

OBIETTIVO: Simulare un match di boxe

COSA FARE:
• Shadow boxing o sacco
• Mantieni la guardia alta
• Combina attacco e difesa

STRATEGIA:
• R1: Jab, movimento, studia il ritmo
• R2: Aumenta combinazioni
• R3: Dai tutto!''',
    ),
    Workout(
      id: 'kickboxing_hiit',
      title: 'Kickboxing HIIT',
      description: 'Combinazioni esplosive di pugni e calci.',
      type: WorkoutType.combat,
      roundDuration: 45,
      restDuration: 15,
      totalRounds: 8,
      instructions: '''🦵 KICKBOXING HIIT

OBIETTIVO: Cardio + Tecnica

COSA FARE:
• Combinazioni di pugni e calci
• Mantieni ritmo alto
• Lavora su entrambi i lati

COMBO SUGGERITE:
• Jab-Cross-Hook
• Jab-Cross-Calcio frontale
• Uppercut-Hook-Ginocchiata''',
    ),
    
    // === VARI ===
    Workout(
      id: 'reaction_test',
      title: 'Test Riflessi',
      description: 'Testa i tuoi riflessi! Tocca quando vedi il segnale.',
      type: WorkoutType.custom,
      roundDuration: 0,
      restDuration: 0,
      totalRounds: 15,
      isInteractive: true,
      instructions: '''⚡ TEST RIFLESSI

OBIETTIVO: Migliorare tempo di reazione

COSA FARE:
• Attendi che lo schermo diventi VERDE
• Tocca il più velocemente possibile
• NON toccare se è ROSSO!

CONSIGLI:
• Tieni il pollice pronto
• Concentrati
• Batti il tuo record!''',
    ),
    Workout(
      id: 'stretch_flow',
      title: 'Stretch Flow',
      description: 'Transizioni lente per mobilità e stretching.',
      type: WorkoutType.custom,
      roundDuration: 60,
      restDuration: 5,
      totalRounds: 5,
      instructions: '''🧘 STRETCH FLOW

OBIETTIVO: Mobilità e recupero

COSA FARE:
• Movimenti lenti e controllati
• Transizioni fluide tra posizioni
• Respira profondamente

SEQUENZA SUGGERITA:
• Cat-cow
• Downward dog
• Pigeon pose
• Spinal twist
• Child's pose

QUANDO USARLO:
• Dopo un allenamento intenso
• La mattina al risveglio
• Nei giorni di recupero''',
    ),
  ];
}

