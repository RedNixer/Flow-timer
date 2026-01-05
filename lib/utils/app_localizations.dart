/// Classe per la gestione delle traduzioni dell'app
/// Supporta: Italiano (default), English
class AppLocalizations {
  static final AppLocalizations _instance = AppLocalizations._internal();
  factory AppLocalizations() => _instance;
  AppLocalizations._internal();

  // Lingua corrente (0 = italiano, 1 = english)
  int _languageIndex = 0;

  void setLanguage(int index) {
    _languageIndex = index;
  }

  // ============================================
  // STRINGHE TRADOTTE
  // ============================================

  // --- GENERICHE ---
  String get appName => _get(['FLOW Timer', 'FLOW Timer']);
  String get ok => _get(['OK', 'OK']);
  String get cancel => _get(['Annulla', 'Cancel']);
  String get save => _get(['Salva', 'Save']);
  String get delete => _get(['Elimina', 'Delete']);
  String get edit => _get(['Modifica', 'Edit']);
  String get close => _get(['Chiudi', 'Close']);
  String get confirm => _get(['Conferma', 'Confirm']);
  String get yes => _get(['Sì', 'Yes']);
  String get no => _get(['No', 'No']);
  String get loading => _get(['Caricamento...', 'Loading...']);
  String get error => _get(['Errore', 'Error']);
  String get success => _get(['Successo', 'Success']);

  // --- NAVIGAZIONE / TAB ---
  String get home => _get(['Home', 'Home']);
  String get timer => _get(['Timer', 'Timer']);
  String get stats => _get(['Statistiche', 'Stats']);
  String get profile => _get(['Profilo', 'Profile']);
  String get settings => _get(['Impostazioni', 'Settings']);

  // --- HOME SCREEN ---
  String get quickStart => _get(['Inizio Rapido', 'Quick Start']);
  String get startWorkout => _get(['Inizia Allenamento', 'Start Workout']);
  String get myCircuits => _get(['I Miei Circuiti', 'My Circuits']);
  String get createCircuit => _get(['Crea Circuito', 'Create Circuit']);
  String get reactionGame => _get(['Gioco Reazione', 'Reaction Game']);
  String get trainReflexes =>
      _get(['Allena i tuoi riflessi', 'Train your reflexes']);

  // --- TIMER ---
  String get work => _get(['LAVORA', 'WORK']);
  String get rest => _get(['RIPOSO', 'REST']);
  String get cycleRest => _get(['PAUSA CICLO', 'CYCLE REST']);
  String get finished => _get(['FINITO', 'FINISHED']);
  String get round => _get(['Round', 'Round']);
  String get rounds => _get(['Round', 'Rounds']);
  String get cycle => _get(['Ciclo', 'Cycle']);
  String get cycles => _get(['Cicli', 'Cycles']);
  String get exerciseTime => _get(['Tempo Esercizio', 'Exercise Time']);
  String get restTime => _get(['Tempo Riposo', 'Rest Time']);
  String get cycleRestTime => _get(['Pausa tra Cicli', 'Cycle Rest Time']);
  String get totalDuration => _get(['Durata Totale', 'Total Duration']);
  String get start => _get(['Avvia', 'Start']);
  String get pause => _get(['Pausa', 'Pause']);
  String get resume => _get(['Riprendi', 'Resume']);
  String get reset => _get(['Reset', 'Reset']);
  String get stop => _get(['Stop', 'Stop']);

  // --- TIMER CONFIG ---
  String get configureTimer => _get(['Configura Timer', 'Configure Timer']);
  String get presetWorkouts => _get(['Allenamenti Preset', 'Preset Workouts']);
  String get customConfig =>
      _get(['Configurazione Personalizzata', 'Custom Configuration']);
  String get seconds => _get(['secondi', 'seconds']);
  String get minutes => _get(['minuti', 'minutes']);
  String get workTime => _get(['Tempo Lavoro', 'Work Time']);
  String get restTimeSetting => _get(['Tempo Riposo', 'Rest Time']);
  String get restBetweenCycles =>
      _get(['Riposo tra Cicli', 'Rest Between Cycles']);
  String get summary => _get(['RIEPILOGO', 'SUMMARY']);
  String get workLabel => _get(['Lavoro', 'Work']);
  String get restLabel => _get(['Riposo', 'Rest']);
  String get startTimer => _get(['AVVIA TIMER', 'START TIMER']);
  String get totalDurationLabel => _get(['Durata totale', 'Total duration']);

  // --- STATS ---
  String get yourStats => _get(['Le Tue Statistiche', 'Your Statistics']);
  String get totalWorkouts => _get(['Allenamenti Totali', 'Total Workouts']);
  String get totalMinutes => _get(['Minuti Totali', 'Total Minutes']);
  String get totalRounds => _get(['Round Totali', 'Total Rounds']);
  String get streak => _get(['Streak', 'Streak']);
  String get days => _get(['giorni', 'days']);
  String get day => _get(['giorno', 'day']);
  String get bestReaction => _get(['Miglior Reazione', 'Best Reaction']);
  String get avgReaction => _get(['Media Reazione', 'Avg Reaction']);
  String get weeklyActivity =>
      _get(['Attività Settimanale', 'Weekly Activity']);
  String get workoutsThisWeek =>
      _get(['Allenamenti questa settimana', 'Workouts this week']);
  String get noStatsYet => _get(['Nessuna statistica ancora', 'No stats yet']);
  String get workoutOverview =>
      _get(['PANORAMICA ALLENAMENTI', 'WORKOUT OVERVIEW']);
  String get weeklyGoal => _get(['OBIETTIVO SETT.', 'WEEKLY GOAL']);
  String get workoutsLabel => _get(['ALLENAMENTI', 'WORKOUTS']);
  String get caloriesBurned => _get(['CALORIE BRUCIATE', 'CALORIES BURNED']);
  String get dailyStreak => _get(['STREAK GIORNALIERO', 'DAILY STREAK']);
  String get progressOverTime =>
      _get(['PROGRESSI NEL TEMPO', 'PROGRESS OVER TIME']);
  String get workoutDurationMinutes =>
      _get(['Durata allenamenti (minuti)', 'Workout duration (minutes)']);
  String get completeWorkoutsToSee => _get([
        'Completa allenamenti per vedere i progressi',
        'Complete workouts to see progress'
      ]);
  String get workoutTypes => _get(['TIPI DI ALLENAMENTO', 'WORKOUT TYPES']);
  String get noDataYet => _get(['Nessun dato ancora', 'No data yet']);
  String get statsAchievements => _get(['ACHIEVEMENT', 'ACHIEVEMENTS']);
  String get firstWorkoutBadge => _get(['PRIMO WORKOUT', 'FIRST WORKOUT']);
  String get tenWorkoutsBadge => _get(['10 WORKOUT', '10 WORKOUTS']);
  String get fiftyWorkoutsBadge => _get(['50 WORKOUT', '50 WORKOUTS']);
  String get streak7Days => _get(['STREAK 7 GIORNI', '7 DAY STREAK']);
  String get streak30Days => _get(['STREAK 30 GIORNI', '30 DAY STREAK']);
  String get hundredMinutes => _get(['100 MINUTI', '100 MINUTES']);
  String get detailedStats =>
      _get(['STATISTICHE DETTAGLIATE', 'DETAILED STATISTICS']);
  String get avgDuration => _get(['Durata Media', 'Avg Duration']);
  String get thisWeek => _get(['Questa Settimana', 'This Week']);
  String get thisMonth => _get(['Questo Mese', 'This Month']);

  // --- PROFILO ---
  String get guest => _get(['Ospite', 'Guest']);
  String get loginToSync => _get(['Accedi per sincronizzare', 'Login to sync']);
  String get premium => _get(['PREMIUM', 'PREMIUM']);
  String get free => _get(['FREE', 'FREE']);
  String get accountLimits => _get(['Limiti Account', 'Account Limits']);
  String get customCircuits =>
      _get(['Circuiti Personalizzati', 'Custom Circuits']);
  String get used => _get(['utilizzati', 'used']);
  String get limitReached => _get(['Limite raggiunto!', 'Limit reached!']);
  String get upgradeToPremium => _get([
        'Passa a Premium per circuiti illimitati.',
        'Upgrade to Premium for unlimited circuits.'
      ]);
  String get goToPremium => _get(['PASSA A PREMIUM', 'GO PREMIUM']);
  String get canCreateMore => _get(['Puoi creare ancora', 'You can create']);
  String get circuits => _get(['circuiti', 'circuits']);
  String get achievements => _get(['Traguardi', 'Achievements']);
  String get firstWorkout => _get(['Primo Allenamento', 'First Workout']);
  String get tenWorkouts => _get(['10 Allenamenti', '10 Workouts']);
  String get threeDayStreak => _get(['3 Giorni di Streak', '3 Day Streak']);
  String get hundredRounds => _get(['100 Round', '100 Rounds']);
  String get sixtyMinutes => _get(['60 Minuti Totali', '60 Total Minutes']);
  String get reactionUnder300 => _get(['Reazione < 300ms', 'Reaction < 300ms']);
  String get infoAndPrivacy => _get(['Info e Privacy', 'Info & Privacy']);
  String get privacyPolicy => _get(['Privacy Policy', 'Privacy Policy']);
  String get termsOfService =>
      _get(['Termini di Servizio', 'Terms of Service']);
  String get appVersion => _get(['Versione App', 'App Version']);
  String get contactUs => _get(['Contattaci', 'Contact Us']);
  String get logout => _get(['Logout', 'Logout']);
  String get logoutConfirm =>
      _get(['Vuoi disconnetterti?', 'Do you want to log out?']);
  String get loginOrRegister =>
      _get(['ACCEDI O REGISTRATI', 'LOGIN OR REGISTER']);
  String get loginToSyncData => _get([
        'Le tue statistiche sono salvate solo su questo dispositivo. Accedi per sincronizzarle nel cloud.',
        'Your stats are saved only on this device. Login to sync them to the cloud.'
      ]);

  // --- IMPOSTAZIONI ---
  String get customizeExperience =>
      _get(['Personalizza la tua esperienza', 'Customize your experience']);
  String get audioFeedback => _get(['Audio & Feedback', 'Audio & Feedback']);
  String get sounds => _get(['Suoni', 'Sounds']);
  String get active => _get(['Attivo', 'Active']);
  String get disabled => _get(['Disattivato', 'Disabled']);
  String get volume => _get(['Volume', 'Volume']);
  String get soundType => _get(['Tipo Suono', 'Sound Type']);
  String get voiceCountdown => _get(['Voce Countdown', 'Voice Countdown']);
  String get vibration => _get(['Vibrazione', 'Vibration']);
  String get off => _get(['Off', 'Off']);
  String get light => _get(['Leggera', 'Light']);
  String get medium => _get(['Media', 'Medium']);
  String get strong => _get(['Forte', 'Strong']);
  String get appearance => _get(['Aspetto', 'Appearance']);
  String get themeColors => _get(['Tema Colori', 'Theme Colors']);
  String get keepScreenOn => _get(['Schermo Acceso', 'Keep Screen On']);
  String get keepDuringTimer =>
      _get(['Mantieni durante timer', 'Keep on during timer']);
  String get fontSize => _get(['Dimensione Font', 'Font Size']);
  String get small => _get(['Piccolo', 'Small']);
  String get normal => _get(['Normale', 'Normal']);
  String get large => _get(['Grande', 'Large']);
  String get language => _get(['Lingua', 'Language']);
  String get appLanguage => _get(['Lingua App', 'App Language']);
  String get info => _get(['Info', 'Info']);
  String get madeWithFlutter =>
      _get(['Fatto con Flutter', 'Made with Flutter']);
  String get forFighters =>
      _get(['Per tutti gli atleti 💪', 'For all athletes 💪']);

  // --- AUTH ---
  String get login => _get(['Accedi', 'Login']);
  String get register => _get(['Registrati', 'Register']);
  String get email => _get(['Email', 'Email']);
  String get password => _get(['Password', 'Password']);
  String get username => _get(['Username', 'Username']);
  String get forgotPassword =>
      _get(['Password dimenticata?', 'Forgot password?']);
  String get noAccount =>
      _get(['Non hai un account?', "Don't have an account?"]);
  String get haveAccount =>
      _get(['Hai già un account?', 'Already have an account?']);
  String get continueAsGuest =>
      _get(['Continua come ospite', 'Continue as guest']);
  String get loginError => _get(['Errore di login', 'Login error']);
  String get registerError =>
      _get(['Errore di registrazione', 'Registration error']);

  // --- CIRCUITI ---
  String get circuitName => _get(['Nome Circuito', 'Circuit Name']);
  String get saveCircuit => _get(['Salva Circuito', 'Save Circuit']);
  String get deleteCircuit => _get(['Elimina Circuito', 'Delete Circuit']);
  String get confirmDeleteCircuit => _get([
        'Sei sicuro di voler eliminare questo circuito?',
        'Are you sure you want to delete this circuit?'
      ]);
  String get circuitSaved => _get(['Circuito salvato!', 'Circuit saved!']);
  String get circuitDeleted => _get(['Circuito eliminato', 'Circuit deleted']);
  String get noCircuitsYet =>
      _get(['Nessun circuito ancora', 'No circuits yet']);
  String get createYourFirst => _get([
        'Crea il tuo primo circuito personalizzato',
        'Create your first custom circuit'
      ]);

  // --- REACTION GAME ---
  String get tapWhenGreen =>
      _get(['Tocca quando diventa verde!', 'Tap when it turns green!']);
  String get tooEarly => _get(['Troppo presto!', 'Too early!']);
  String get yourReaction => _get(['La tua reazione', 'Your reaction']);
  String get tryAgain => _get(['Riprova', 'Try again']);
  String get newRecord => _get(['Nuovo Record!', 'New Record!']);
  String get gameOver => _get(['Fine Partita', 'Game Over']);
  String get score => _get(['Punteggio', 'Score']);
  String get bestScore => _get(['Miglior Punteggio', 'Best Score']);

  // --- WORKOUT COMPLETE ---
  String get workoutComplete =>
      _get(['Allenamento Completato! 🎉', 'Workout Complete! 🎉']);
  String get greatJob => _get(['Ottimo lavoro!', 'Great job!']);
  String get duration => _get(['Durata', 'Duration']);
  String get roundsCompleted => _get(['Round Completati', 'Rounds Completed']);
  String get cyclesCompleted => _get(['Cicli Completati', 'Cycles Completed']);
  String get backToHome => _get(['Torna alla Home', 'Back to Home']);

  // --- COLORI TEMA ---
  String get orange => _get(['Arancione', 'Orange']);
  String get blue => _get(['Blu', 'Blue']);
  String get green => _get(['Verde', 'Green']);
  String get red => _get(['Rosso', 'Red']);

  // --- GIORNI SETTIMANA ---
  String get monday => _get(['L', 'M']);
  String get tuesday => _get(['M', 'T']);
  String get wednesday => _get(['M', 'W']);
  String get thursday => _get(['G', 'T']);
  String get friday => _get(['V', 'F']);
  String get saturday => _get(['S', 'S']);
  String get sunday => _get(['D', 'S']);

  // --- SYNC ---
  String get synced => _get(['Sincronizzato', 'Synced']);
  String get syncing => _get(['Sincronizzazione...', 'Syncing...']);
  String get syncPending => _get(['In attesa', 'Pending']);
  String get offline => _get(['Offline', 'Offline']);
  String get syncError => _get(['Errore sync', 'Sync error']);

  // --- PREMIUM ---
  String get premiumFeatures =>
      _get(['Funzionalità Premium', 'Premium Features']);
  String get unlimitedCircuits =>
      _get(['Circuiti illimitati', 'Unlimited circuits']);
  String get cloudSync => _get(['Sincronizzazione cloud', 'Cloud sync']);
  String get noAds => _get(['Nessuna pubblicità', 'No ads']);
  String get premiumSoon =>
      _get(['Premium disponibile prossimamente!', 'Premium coming soon!']);

  // --- HOME TAB ---
  String get readyToTrain => _get(['Pronto ad Allenarti?', 'Ready to Train?1']);
  String get yourJourneyStarts => _get([
        'Il tuo percorso verso il successo inizia qui',
        'Your journey to success starts here'
      ]);
  String get daysStreak => _get(['Giorni', 'Days']);
  String get workouts => _get(['Allenamenti', 'Workouts']);
  String get tapToStart => _get(['Tocca per iniziare', 'Tap to start']);
  String get startBtn => _get(['INIZIA', 'START']);
  String get quickActions => _get(['Azioni Rapide', 'Quick Actions']);
  String get speed => _get(['Velocità', 'Speed']);
  String get reaction => _get(['Reazione', 'Reaction']);
  String get technique => _get(['Tecnica', 'Technique']);
  String get circuitsSaved => _get(['circuiti salvati', 'circuits saved']);

  // --- WORKOUT SCREEN ---
  String get chooseYourWorkout =>
      _get(['Scegli il tuo\nAllenamento', 'Choose your\nWorkout']);
  String get selectProgram => _get(
      ['Seleziona un programma per iniziare', 'Select a program to start']);
  String get allFilter => _get(['Tutti', 'All']);
  String get strengthFilter => _get(['Forza', 'Strength']);
  String get noWorkoutFound =>
      _get(['Nessun allenamento trovato', 'No workout found']);
  String get teamWorkouts => _get(['Allenamenti Team', 'Team Workouts']);
  String get createdByCoach =>
      _get(['Creati dal tuo coach', 'Created by your coach']);
  String get generalWorkouts =>
      _get(['Allenamenti Generali', 'General Workouts']);
  String get standardPrograms =>
      _get(['Programmi standard', 'Standard programs']);
  String get premiumWorkout => _get(['Allenamento Premium', 'Premium Workout']);
  String get watchVideoToUnlock => _get(
      ['Guarda un breve video per sbloccare', 'Watch a short video to unlock']);
  String get for24Hours => _get(['per 24 ore!', 'for 24 hours!']);
  String get videoAbout30Sec =>
      _get(['Video di ~30 secondi', 'Video ~30 seconds']);
  String get watchVideo => _get(['Guarda Video', 'Watch Video']);
  String get instructions => _get(['ISTRUZIONI', 'INSTRUCTIONS']);
  String get startWorkoutBtn => _get(['INIZIA ALLENAMENTO', 'START WORKOUT']);
  String get workoutUnlocked =>
      _get(['sbloccato per 24 ore!', 'unlocked for 24 hours!']);
  String get loadingVideo => _get(['Caricamento video...', 'Loading video...']);
  String get videoNotAvailable => _get([
        'Video non disponibile. Riprova più tardi.',
        'Video not available. Try again later.'
      ]);
  String get videoNotReady => _get([
        'Video non pronto. Riprova tra poco.',
        'Video not ready. Try again soon.'
      ]);

  // --- WORKOUT TITLES ---
  String get tabataClassicTitle => _get(['Tabata Classic', 'Tabata Classic']);
  String get hiit3030Title => _get(['HIIT 30/30', 'HIIT 30/30']);
  String get hiit4515Title => _get(['HIIT 45/15', 'HIIT 45/15']);
  String get quickBurnTitle => _get(['Quick Burn 7 min', 'Quick Burn 7 min']);
  String get sprintIntervalsTitle =>
      _get(['Sprint Intervals', 'Sprint Intervals']);
  String get cardioEnduranceTitle =>
      _get(['Cardio Endurance', 'Cardio Endurance']);
  String get emom10Title => _get(['EMOM 10 min', 'EMOM 10 min']);
  String get strengthCircuitTitle =>
      _get(['Circuito Forza', 'Strength Circuit']);
  String get boxingRoundTitle =>
      _get(['Round Boxe 3 min', 'Boxing Round 3 min']);
  String get kickboxingHiitTitle =>
      _get(['Kickboxing HIIT', 'Kickboxing HIIT']);
  String get reactionTestTitle => _get(['Test Riflessi', 'Reflex Test']);
  String get stretchFlowTitle => _get(['Stretch Flow', 'Stretch Flow']);

  // --- WORKOUT DESCRIPTIONS ---
  String get tabataClassicDesc => _get([
        '20s lavoro / 10s riposo - Il classico protocollo Tabata.',
        '20s work / 10s rest - The classic Tabata protocol.'
      ]);
  String get hiit3030Desc => _get([
        'Intervalli equilibrati per massima intensità.',
        'Balanced intervals for maximum intensity.'
      ]);
  String get hiit4515Desc => _get([
        'Più lavoro, meno riposo - Per avanzati.',
        'More work, less rest - For advanced users.'
      ]);
  String get quickBurnDesc => _get([
        'Allenamento veloce quando hai poco tempo.',
        'Quick workout when you\'re short on time.'
      ]);
  String get sprintIntervalsDesc => _get([
        'Corsa/bici ad alta intensità con recupero.',
        'High intensity running/cycling with recovery.'
      ]);
  String get cardioEnduranceDesc => _get([
        'Intervalli lunghi per resistenza cardiovascolare.',
        'Long intervals for cardiovascular endurance.'
      ]);
  String get emom10Desc => _get([
        'Every Minute On the Minute - 10 minuti totali.',
        'Every Minute On the Minute - 10 minutes total.'
      ]);
  String get strengthCircuitDesc => _get(
      ['Esercizi di forza a corpo libero.', 'Bodyweight strength exercises.']);
  String get boxingRoundDesc => _get([
        'Round classico da 3 minuti con 1 min riposo.',
        'Classic 3-minute round with 1 min rest.'
      ]);
  String get kickboxingHiitDesc => _get([
        'Combinazioni esplosive di pugni e calci.',
        'Explosive punch and kick combinations.'
      ]);
  String get reactionTestDesc => _get([
        'Testa i tuoi riflessi! Tocca quando vedi il segnale.',
        'Test your reflexes! Tap when you see the signal.'
      ]);
  String get stretchFlowDesc => _get([
        'Transizioni lente per mobilità e stretching.',
        'Slow transitions for mobility and stretching.'
      ]);

  // --- WORKOUT INSTRUCTIONS ---
  String get tabataClassicInstr => _get([
        '''⏱️ TABATA CLASSIC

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
        '''⏱️ TABATA CLASSIC

GOAL: Maximum intensity in 4 minutes

WHAT TO DO:
• 20 seconds of MAX effort
• 10 seconds of rest
• Repeat for 8 rounds

RECOMMENDED EXERCISES:
• Burpees
• Mountain climbers
• Jumping jacks
• Squat jumps

TIPS:
• Choose ONE exercise and stick with it
• Give 100% every round'''
      ]);

  String get hiit3030Instr => _get([
        '''⚡ HIIT 30/30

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
        '''⚡ HIIT 30/30

GOAL: Alternate intense work and recovery

WHAT TO DO:
• 30 seconds of high-intensity exercise
• 30 seconds of active recovery or rest

RECOMMENDED EXERCISES:
• Sprint in place
• Box jumps
• Battle ropes
• Kettlebell swings

TIPS:
• Change exercise every 2-3 rounds
• Keep your heart rate in the target zone'''
      ]);

  String get hiit4515Instr => _get([
        '''🔥 HIIT 45/15

OBIETTIVO: Sfida la tua resistenza

COSA FARE:
• 45 secondi di lavoro intenso
• Solo 15 secondi di riposo

AVVERTENZA: Solo per chi ha già esperienza HIIT!

CONSIGLI:
• Prepara gli esercizi in anticipo
• Il recupero è breve, sfruttalo bene''',
        '''🔥 HIIT 45/15

GOAL: Challenge your endurance

WHAT TO DO:
• 45 seconds of intense work
• Only 15 seconds of rest

WARNING: Only for those with HIIT experience!

TIPS:
• Prepare exercises in advance
• Recovery is short, use it wisely'''
      ]);

  String get quickBurnInstr => _get([
        '''💨 QUICK BURN

OBIETTIVO: Massimo risultato in minimo tempo

PERFETTO PER:
• Pausa pranzo
• Prima di uscire
• Mattina presto

COSA FARE:
• 10 round veloci
• Scegli esercizi che conosci bene
• Nessuna attrezzatura necessaria''',
        '''💨 QUICK BURN

GOAL: Maximum results in minimum time

PERFECT FOR:
• Lunch break
• Before going out
• Early morning

WHAT TO DO:
• 10 quick rounds
• Choose exercises you know well
• No equipment needed'''
      ]);

  String get sprintIntervalsInstr => _get([
        '''🏃 SPRINT INTERVALS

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
        '''🏃 SPRINT INTERVALS

GOAL: Improve speed and power

WHAT TO DO:
• 30 seconds of MAX sprint
• 60 seconds of walking/recovery

IDEAL FOR:
• Outdoor running
• Treadmill
• Stationary bike
• Rowing machine

TIPS:
• Warm up properly first
• Sprint should be at 90-100%'''
      ]);

  String get cardioEnduranceInstr => _get([
        '''❤️ CARDIO ENDURANCE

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
        '''❤️ CARDIO ENDURANCE

GOAL: Build cardiovascular endurance

WHAT TO DO:
• 60 seconds of moderate-high work
• 30 seconds of active recovery

RECOMMENDED EXERCISES:
• Light jogging
• Jumping jacks
• Step-ups
• Cycling

TIPS:
• Maintain a sustainable pace
• Focus on your breathing'''
      ]);

  String get emom10Instr => _get([
        '''💪 EMOM 10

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
        '''💪 EMOM 10

GOAL: Volume and consistency

HOW IT WORKS:
• Every minute perform the required reps
• Remaining time is rest

EXAMPLE:
• 10 squats
• 10 push-ups
• 10 sit-ups

TIPS:
• Finish early = more rest
• But don\'t sacrifice form!'''
      ]);

  String get strengthCircuitInstr => _get([
        '''🏋️ CIRCUITO FORZA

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
        '''🏋️ STRENGTH CIRCUIT

GOAL: Build functional strength

SUGGESTED EXERCISES:
• Push-ups
• Squats
• Plank
• Lunges
• Dips
• Pull-ups (if available)

TIPS:
• Use bodyweight
• Focus on form
• Progressively increase difficulty'''
      ]);

  String get boxingRoundInstr => _get([
        '''🥊 ROUND BOXE

OBIETTIVO: Simulare un match di boxe

COSA FARE:
• Shadow boxing o sacco
• Mantieni la guardia alta
• Combina attacco e difesa

STRATEGIA:
• R1: Jab, movimento, studia il ritmo
• R2: Aumenta combinazioni
• R3: Dai tutto!''',
        '''🥊 BOXING ROUND

GOAL: Simulate a boxing match

WHAT TO DO:
• Shadow boxing or bag work
• Keep your guard up
• Combine attack and defense

STRATEGY:
• R1: Jab, movement, study the rhythm
• R2: Increase combinations
• R3: Give it all!'''
      ]);

  String get kickboxingHiitInstr => _get([
        '''🦵 KICKBOXING HIIT

OBIETTIVO: Cardio + Tecnica

COSA FARE:
• Combinazioni di pugni e calci
• Mantieni ritmo alto
• Lavora su entrambi i lati

COMBO SUGGERITE:
• Jab-Cross-Hook
• Jab-Cross-Calcio frontale
• Uppercut-Hook-Ginocchiata''',
        '''🦵 KICKBOXING HIIT

GOAL: Cardio + Technique

WHAT TO DO:
• Punch and kick combinations
• Keep a high pace
• Work on both sides

SUGGESTED COMBOS:
• Jab-Cross-Hook
• Jab-Cross-Front kick
• Uppercut-Hook-Knee strike'''
      ]);

  String get reactionTestInstr => _get([
        '''⚡ TEST RIFLESSI

OBIETTIVO: Migliorare tempo di reazione

COSA FARE:
• Attendi che lo schermo diventi VERDE
• Tocca il più velocemente possibile
• NON toccare se è ROSSO!

CONSIGLI:
• Tieni il pollice pronto
• Concentrati
• Batti il tuo record!''',
        '''⚡ REFLEX TEST

GOAL: Improve reaction time

WHAT TO DO:
• Wait for the screen to turn GREEN
• Tap as fast as possible
• DON\'T tap if it\'s RED!

TIPS:
• Keep your thumb ready
• Stay focused
• Beat your record!'''
      ]);

  String get stretchFlowInstr => _get([
        '''🧘 STRETCH FLOW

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
        '''🧘 STRETCH FLOW

GOAL: Mobility and recovery

WHAT TO DO:
• Slow, controlled movements
• Fluid transitions between positions
• Breathe deeply

SUGGESTED SEQUENCE:
• Cat-cow
• Downward dog
• Pigeon pose
• Spinal twist
• Child\'s pose

WHEN TO USE:
• After an intense workout
• In the morning when waking up
• On recovery days'''
      ]);

  // --- WORKOUT INTENSITY ---
  String get intensityHigh => _get(['Alta', 'High']);
  String get intensityMedium => _get(['Media', 'Medium']);
  String get intensityMax => _get(['Massima', 'Maximum']);
  String get intensityVariable => _get(['Variabile', 'Variable']);
  String get intensityLow => _get(['Bassa', 'Low']);

  // --- NAV BAR ---
  String get workoutsNav => _get(['Allenamenti', 'Workouts']);
  String get pointFight => _get(['FLOW Timer', 'FLOW Timer']);

  // ============================================
  // HELPER
  // ============================================
  String _get(List<String> translations) {
    if (_languageIndex >= 0 && _languageIndex < translations.length) {
      return translations[_languageIndex];
    }
    return translations[0]; // Default: italiano
  }
}

/// Singleton globale per accesso rapido
final tr = AppLocalizations();
