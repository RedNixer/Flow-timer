<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Point Fight - Timer & Kickboxing Workouts</title>
    <meta name="description"
        content="Il timer definitivo per i tuoi allenamenti di Kickboxing. Round, riposo, esercizi guidati. Allena come un campione.">
    <link rel="stylesheet" href="css/styles.css">
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;800&display=swap" rel="stylesheet">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/animejs/3.2.1/anime.min.js"></script>
    <script src="https://cdn.tailwindcss.com"></script>
</head>

<body class="bg-black text-white font-['Outfit'] overflow-x-hidden">

    <!-- Floating Particles Background -->
    <div id="particles" class="fixed inset-0 pointer-events-none z-0"></div>

    <!-- Navbar -->
    <nav class="fixed w-full z-50 top-0 left-0 border-b border-white/10 backdrop-blur-xl bg-black/60">
        <div class="max-w-7xl mx-auto px-6 h-20 flex items-center justify-between">
            <div class="text-2xl font-bold tracking-tighter flex items-center gap-3">
                <img src="resources/app-icon.png" alt="Point Fight Logo"
                    class="w-10 h-10 rounded-xl shadow-lg shadow-orange-500/30">
                <span class="bg-gradient-to-r from-orange-400 to-red-500 bg-clip-text text-transparent">POINT
                    FIGHT</span>
            </div>
            <div class="hidden md:flex items-center gap-8 text-sm font-medium text-gray-400">
                <a href="#features" class="hover:text-white transition-colors">Features</a>
                <a href="#countdown" class="hover:text-white transition-colors">Launch</a>
                <a href="#suggestions" class="hover:text-white transition-colors">Feedback</a>
                <a href="#download"
                    class="px-6 py-2.5 rounded-full bg-gradient-to-r from-orange-500 to-red-600 text-white font-semibold hover:shadow-lg hover:shadow-orange-500/30 transition-all hover:scale-105">
                    Get App
                </a>
            </div>
            <!-- Mobile Menu Button -->
            <button class="md:hidden text-white" onclick="toggleMobileMenu()">
                <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6" fill="none" viewBox="0 0 24 24"
                    stroke="currentColor">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16" />
                </svg>
            </button>
        </div>
        <!-- Mobile Menu -->
        <div id="mobile-menu" class="hidden md:hidden bg-black/95 border-t border-white/10 px-6 py-4">
            <a href="#features" class="block py-3 text-gray-400 hover:text-white">Features</a>
            <a href="#countdown" class="block py-3 text-gray-400 hover:text-white">Launch</a>
            <a href="#suggestions" class="block py-3 text-gray-400 hover:text-white">Feedback</a>
            <a href="#download" class="block py-3 text-orange-500 font-semibold">Get App</a>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="relative min-h-screen flex items-center justify-center pt-20 overflow-hidden">
        <!-- Gradient Orbs -->
        <div
            class="absolute top-1/4 left-10 w-96 h-96 bg-orange-500 rounded-full blur-[150px] opacity-20 animate-pulse">
        </div>
        <div class="absolute bottom-1/4 right-10 w-80 h-80 bg-cyan-500 rounded-full blur-[150px] opacity-15 animate-pulse"
            style="animation-delay: 1s;"></div>
        <div
            class="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[600px] h-[600px] bg-red-600 rounded-full blur-[200px] opacity-10">
        </div>

        <div class="container mx-auto px-6 relative z-10 text-center">
            <!-- Badge -->
            <div
                class="inline-flex items-center gap-2 px-5 py-2.5 rounded-full bg-white/5 border border-white/10 mb-8 backdrop-blur-sm animate-fade-in-up">
                <span class="relative flex h-3 w-3">
                    <span
                        class="animate-ping absolute inline-flex h-full w-full rounded-full bg-green-400 opacity-75"></span>
                    <span class="relative inline-flex rounded-full h-3 w-3 bg-green-500"></span>
                </span>
                <span class="text-sm font-medium tracking-wider text-green-400">COMING SOON</span>
            </div>

            <h1 class="text-5xl md:text-7xl lg:text-8xl font-extrabold mb-6 tracking-tight leading-[1.1] animate-fade-in-up"
                style="animation-delay: 0.1s;">
                Train Like a <br>
                <span
                    class="bg-gradient-to-r from-orange-400 via-red-500 to-pink-500 bg-clip-text text-transparent">Champion</span>
            </h1>

            <p class="text-lg md:text-xl text-gray-400 max-w-2xl mx-auto mb-12 animate-fade-in-up leading-relaxed"
                style="animation-delay: 0.2s;">
                Il <strong class="text-white">Timer professionale</strong> per qualsiasi allenamento.
                Round personalizzabili, esercizi guidati, HIIT, Kickboxing, CrossFit e molto altro.
            </p>

            <div class="flex flex-col sm:flex-row items-center justify-center gap-4 animate-fade-in-up"
                style="animation-delay: 0.3s;">
                <a href="#download"
                    class="group relative px-8 py-4 bg-gradient-to-r from-orange-500 to-red-600 rounded-2xl font-bold text-lg overflow-hidden transition-all hover:scale-105 hover:shadow-xl hover:shadow-orange-500/25">
                    <div
                        class="absolute inset-0 bg-gradient-to-r from-white/0 via-white/25 to-white/0 translate-x-[-100%] group-hover:translate-x-[100%] transition-transform duration-700">
                    </div>
                    <span class="relative flex items-center gap-2">
                        🚀 Pre-Registrati Ora
                    </span>
                </a>
                <a href="#features"
                    class="px-8 py-4 bg-white/5 border border-white/10 rounded-2xl font-bold text-lg hover:bg-white/10 transition-all flex items-center gap-2 backdrop-blur-sm">
                    <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6 text-cyan-400" fill="none"
                        viewBox="0 0 24 24" stroke="currentColor">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                            d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                    </svg>
                    Scopri di più
                </a>
            </div>

            <!-- Pre-registration Benefits - Hero -->
            <div class="flex flex-wrap items-center justify-center gap-4 mt-8 animate-fade-in-up"
                style="animation-delay: 0.4s;">
                <div
                    class="flex items-center gap-2 bg-green-500/10 backdrop-blur-sm px-4 py-2 rounded-full border border-green-500/30">
                    <span class="text-xl">🎁</span>
                    <span class="text-green-400 font-semibold text-sm">3 Mesi GRATIS</span>
                </div>
                <div
                    class="flex items-center gap-2 bg-yellow-500/10 backdrop-blur-sm px-4 py-2 rounded-full border border-yellow-500/30">
                    <span class="text-xl">🏆</span>
                    <span class="text-yellow-400 font-semibold text-sm">Giveaway $50</span>
                </div>
            </div>

            <!-- App Mockups -->
            <div class="mt-20 relative max-w-5xl mx-auto animate-fade-in-up" style="animation-delay: 0.5s;">
                <div class="absolute inset-x-0 bottom-0 h-40 bg-gradient-to-t from-black to-transparent z-10"></div>

                <!-- Mobile: Horizontal Scroll -->
                <div class="md:hidden overflow-x-auto pb-8 px-4 -mx-4">
                    <div class="flex gap-4 w-max">
                        <div class="w-64 flex-shrink-0">
                            <img src="resources/mockup-2.png" alt="Timer Config"
                                class="rounded-[2rem] border-4 border-gray-800 shadow-2xl">
                        </div>
                        <div class="w-64 flex-shrink-0">
                            <img src="resources/mockup-1.png" alt="Home Screen"
                                class="rounded-[2rem] border-4 border-orange-500/50 shadow-2xl shadow-orange-500/20">
                        </div>
                        <div class="w-64 flex-shrink-0">
                            <img src="resources/mockup-3.png" alt="Stats Screen"
                                class="rounded-[2rem] border-4 border-gray-800 shadow-2xl">
                        </div>
                    </div>
                    <p class="text-center text-gray-500 text-xs mt-4">👈 Scorri per vedere tutte le schermate 👉</p>
                </div>

                <!-- Desktop: Grid -->
                <div class="hidden md:grid grid-cols-3 gap-6 items-end px-4">
                    <div class="transform translate-y-16 opacity-60 scale-90 hover:opacity-80 transition-all">
                        <img src="resources/mockup-2.png" alt="Timer Config"
                            class="rounded-[2rem] border-4 border-gray-800 shadow-2xl">
                    </div>
                    <div class="transform z-20 hover:scale-[1.02] transition-transform duration-500">
                        <img src="resources/mockup-1.png" alt="Home Screen"
                            class="rounded-[2rem] border-4 border-gray-800 shadow-2xl shadow-orange-500/10">
                    </div>
                    <div class="transform translate-y-16 opacity-60 scale-90 hover:opacity-80 transition-all">
                        <img src="resources/mockup-3.png" alt="Stats Screen"
                            class="rounded-[2rem] border-4 border-gray-800 shadow-2xl">
                    </div>
                </div>
            </div>
        </div>

        <!-- Scroll Indicator -->
        <div class="absolute bottom-10 left-1/2 -translate-x-1/2 animate-bounce">
            <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6 text-gray-500" fill="none" viewBox="0 0 24 24"
                stroke="currentColor">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 14l-7 7m0 0l-7-7m7 7V3" />
            </svg>
        </div>
    </section>

    <!-- Countdown Section -->
    <section id="countdown" class="py-24 relative overflow-hidden">
        <div class="absolute inset-0 bg-gradient-to-b from-transparent via-orange-950/20 to-transparent"></div>
        <div class="container mx-auto px-6 text-center relative z-10">
            <h2 class="text-3xl md:text-5xl font-bold mb-4">🚀 Conto alla Rovescia</h2>
            <p class="text-gray-400 mb-12 max-w-xl mx-auto">L'attesa è quasi finita. Preparati al lancio.</p>

            <div class="flex flex-wrap justify-center gap-4 md:gap-8 mb-12">
                <div class="countdown-box">
                    <span id="days"
                        class="text-5xl md:text-6xl font-extrabold bg-gradient-to-b from-white to-gray-400 bg-clip-text text-transparent">00</span>
                    <span class="text-xs md:text-sm text-gray-500 uppercase tracking-widest mt-2">Giorni</span>
                </div>
                <div class="countdown-box">
                    <span id="hours"
                        class="text-5xl md:text-6xl font-extrabold bg-gradient-to-b from-white to-gray-400 bg-clip-text text-transparent">00</span>
                    <span class="text-xs md:text-sm text-gray-500 uppercase tracking-widest mt-2">Ore</span>
                </div>
                <div class="countdown-box">
                    <span id="minutes"
                        class="text-5xl md:text-6xl font-extrabold bg-gradient-to-b from-white to-gray-400 bg-clip-text text-transparent">00</span>
                    <span class="text-xs md:text-sm text-gray-500 uppercase tracking-widest mt-2">Minuti</span>
                </div>
                <div class="countdown-box">
                    <span id="seconds"
                        class="text-5xl md:text-6xl font-extrabold bg-gradient-to-b from-orange-400 to-red-500 bg-clip-text text-transparent">00</span>
                    <span class="text-xs md:text-sm text-gray-500 uppercase tracking-widest mt-2">Secondi</span>
                </div>
            </div>

            <p class="text-gray-500 text-sm">Lancio previsto: <strong class="text-white">1 Febbraio 2026</strong></p>
        </div>
    </section>

    <!-- Features Section -->
    <section id="features" class="py-24 relative">
        <div class="container mx-auto px-6">
            <div class="text-center mb-16">
                <span class="text-orange-500 font-semibold tracking-wider text-sm mb-4 block">FUNZIONALITÀ</span>
                <h2 class="text-4xl md:text-5xl font-bold mb-6">Tutto ciò che ti serve per <span
                        class="text-cyan-400">Allenarti</span></h2>
                <p class="text-gray-400 max-w-2xl mx-auto">Timer versatile per ogni sport: HIIT, Kickboxing, CrossFit,
                    Boxe, MMA, Yoga, Tabata e qualsiasi allenamento a intervalli.</p>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
                <div class="feature-card group">
                    <div class="feature-icon bg-orange-500/10 group-hover:bg-orange-500/20">
                        <svg xmlns="http://www.w3.org/2000/svg" class="h-8 w-8 text-orange-500" fill="none"
                            viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                        </svg>
                    </div>
                    <h3 class="text-xl font-bold mb-3">Timer Universale</h3>
                    <p class="text-gray-400 text-sm leading-relaxed">Round, riposo e cicli completamente
                        personalizzabili. Perfetto per HIIT, Tabata, Boxe, CrossFit e qualsiasi sport.</p>
                </div>

                <div class="feature-card group">
                    <div class="feature-icon bg-cyan-500/10 group-hover:bg-cyan-500/20">
                        <svg xmlns="http://www.w3.org/2000/svg" class="h-8 w-8 text-cyan-500" fill="none"
                            viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M13 10V3L4 14h7v7l9-11h-7z" />
                        </svg>
                    </div>
                    <h3 class="text-xl font-bold mb-3">Allenamenti Predefiniti</h3>
                    <p class="text-gray-400 text-sm leading-relaxed">Esercizi guidati per Kickboxing, HIIT, Cardio e
                        altro. Oppure crea i tuoi allenamenti personalizzati.</p>
                </div>

                <!-- Feature 3 -->
                <div class="feature-card group">
                    <div class="feature-icon bg-green-500/10 group-hover:bg-green-500/20">
                        <svg xmlns="http://www.w3.org/2000/svg" class="h-8 w-8 text-green-500" fill="none"
                            viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z" />
                        </svg>
                    </div>
                    <h3 class="text-xl font-bold mb-3">Statistiche Dettagliate</h3>
                    <p class="text-gray-400 text-sm leading-relaxed">Traccia i tuoi allenamenti, streak giornalieri e
                        progressi con grafici intuitivi.</p>
                </div>

                <!-- Feature 4 -->
                <div class="feature-card group">
                    <div class="feature-icon bg-purple-500/10 group-hover:bg-purple-500/20">
                        <svg xmlns="http://www.w3.org/2000/svg" class="h-8 w-8 text-purple-500" fill="none"
                            viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15.536a5 5 0 001.414 1.414m2.828-9.9a9 9 0 0112.728 0" />
                        </svg>
                    </div>
                    <h3 class="text-xl font-bold mb-3">Audio & Vibrazione</h3>
                    <p class="text-gray-400 text-sm leading-relaxed">Suoni potenti e vibrazioni ti tengono concentrato
                        senza guardare il telefono.</p>
                </div>

                <!-- Feature 5 -->
                <div class="feature-card group">
                    <div class="feature-icon bg-pink-500/10 group-hover:bg-pink-500/20">
                        <svg xmlns="http://www.w3.org/2000/svg" class="h-8 w-8 text-pink-500" fill="none"
                            viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M7 21a4 4 0 01-4-4V5a2 2 0 012-2h4a2 2 0 012 2v12a4 4 0 01-4 4zm0 0h12a2 2 0 002-2v-4a2 2 0 00-2-2h-2.343M11 7.343l1.657-1.657a2 2 0 012.828 0l2.829 2.829a2 2 0 010 2.828l-8.486 8.485M7 17h.01" />
                        </svg>
                    </div>
                    <h3 class="text-xl font-bold mb-3">Design Moderno</h3>
                    <p class="text-gray-400 text-sm leading-relaxed">Interfaccia scura ed elegante, facile da leggere in
                        qualsiasi ambiente. Risparmia batteria.</p>
                </div>

                <!-- Feature 6 -->
                <div class="feature-card group">
                    <div class="feature-icon bg-yellow-500/10 group-hover:bg-yellow-500/20">
                        <svg xmlns="http://www.w3.org/2000/svg" class="h-8 w-8 text-yellow-500" fill="none"
                            viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                d="M12 18h.01M8 21h8a2 2 0 002-2V5a2 2 0 00-2-2H8a2 2 0 00-2 2v14a2 2 0 002 2z" />
                        </svg>
                    </div>
                    <h3 class="text-xl font-bold mb-3">Funziona Offline</h3>
                    <p class="text-gray-400 text-sm leading-relaxed">Niente internet? Nessun problema. Allenati ovunque,
                        anche senza connessione.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Suggestions Section -->
    <section id="suggestions" class="py-24 relative">
        <div class="absolute inset-0 bg-gradient-to-b from-transparent via-cyan-950/10 to-transparent"></div>
        <div class="container mx-auto px-6 relative z-10">
            <div class="max-w-3xl mx-auto">
                <div class="text-center mb-12">
                    <span class="text-cyan-400 font-semibold tracking-wider text-sm mb-4 block">SUGGERIMENTI</span>
                    <h2 class="text-4xl md:text-5xl font-bold mb-6">Aiutaci a creare l'app <span
                            class="text-orange-500">Perfetta</span></h2>
                    <p class="text-gray-400">Il tuo feedback è fondamentale. Dicci quali funzionalità vorresti!</p>
                </div>

                <form id="suggestion-form"
                    class="bg-white/5 backdrop-blur-xl border border-white/10 rounded-3xl p-8 md:p-10">
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
                        <div>
                            <label class="block text-sm font-medium text-gray-400 mb-2">Il tuo nome</label>
                            <input type="text" id="name" placeholder="Mario Rossi"
                                class="w-full px-5 py-4 bg-black/50 border border-white/10 rounded-xl text-white placeholder-gray-600 focus:outline-none focus:border-orange-500 transition-colors">
                        </div>
                        <div>
                            <label class="block text-sm font-medium text-gray-400 mb-2">Email (opzionale)</label>
                            <input type="email" id="suggestion-email" placeholder="mario@example.com"
                                class="w-full px-5 py-4 bg-black/50 border border-white/10 rounded-xl text-white placeholder-gray-600 focus:outline-none focus:border-orange-500 transition-colors">
                        </div>
                    </div>

                    <div class="mb-6">
                        <label class="block text-sm font-medium text-gray-400 mb-2">Categoria</label>
                        <select id="category"
                            class="w-full px-5 py-4 bg-black/50 border border-white/10 rounded-xl text-white focus:outline-none focus:border-orange-500 transition-colors appearance-none cursor-pointer">
                            <option value="feature">💡 Nuova Funzionalità</option>
                            <option value="improvement">🔧 Miglioramento</option>
                            <option value="bug">🐛 Segnala Bug</option>
                            <option value="other">💬 Altro</option>
                        </select>
                    </div>

                    <div class="mb-8">
                        <label class="block text-sm font-medium text-gray-400 mb-2">Il tuo suggerimento</label>
                        <textarea id="suggestion" rows="5" placeholder="Descrivi la tua idea in dettaglio..."
                            class="w-full px-5 py-4 bg-black/50 border border-white/10 rounded-xl text-white placeholder-gray-600 focus:outline-none focus:border-orange-500 transition-colors resize-none"></textarea>
                    </div>

                    <button type="submit"
                        class="w-full py-4 bg-gradient-to-r from-orange-500 to-red-600 rounded-xl font-bold text-lg hover:shadow-lg hover:shadow-orange-500/30 transition-all hover:scale-[1.02]">
                        Invia Feedback
                    </button>

                    <p id="suggestion-message" class="mt-4 text-center hidden"></p>
                </form>
            </div>
        </div>
    </section>

    <!-- Download CTA Section -->
    <section id="download" class="py-24">
        <div class="container mx-auto px-6">
            <div
                class="relative rounded-[2.5rem] overflow-hidden bg-gradient-to-br from-orange-600 via-red-600 to-pink-600 p-12 md:p-20 text-center">
                <!-- Decorative -->
                <div
                    class="absolute top-0 left-0 w-80 h-80 bg-white opacity-10 rounded-full blur-3xl -translate-x-1/2 -translate-y-1/2">
                </div>
                <div
                    class="absolute bottom-0 right-0 w-80 h-80 bg-black opacity-20 rounded-full blur-3xl translate-x-1/2 translate-y-1/2">
                </div>
                <div
                    class="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-96 h-96 border border-white/10 rounded-full">
                </div>
                <div
                    class="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] border border-white/5 rounded-full">
                </div>

                <div class="relative z-10">
                    <h2 class="text-4xl md:text-6xl font-extrabold mb-6 text-white">Pronto a fare il salto?</h2>
                    <p class="text-white/80 text-lg md:text-xl mb-6 max-w-2xl mx-auto">Unisciti alla community di atleti
                        che si allenano in modo più intelligente.</p>

                    <!-- Pre-registration Benefits -->
                    <div class="flex flex-col sm:flex-row items-center justify-center gap-6 mb-10">
                        <div
                            class="flex items-center gap-3 bg-white/10 backdrop-blur-sm px-5 py-3 rounded-full border border-white/20">
                            <span class="text-2xl">🎁</span>
                            <span class="font-bold">3 Mesi GRATIS</span>
                        </div>
                        <div
                            class="flex items-center gap-3 bg-white/10 backdrop-blur-sm px-5 py-3 rounded-full border border-white/20">
                            <span class="text-2xl">🏆</span>
                            <span class="font-bold">Giveaway $50</span>
                        </div>
                    </div>

                    <p class="text-white/60 text-sm mb-8 max-w-lg mx-auto">
                        Pre-registrati ora e ottieni <strong class="text-white">3 mesi gratis</strong> dell'app +
                        partecipa all'estrazione di un <strong class="text-white">buono da $50</strong> su un sito
                        sportivo a tua scelta!
                    </p>

                    <div class="flex flex-col sm:flex-row items-center justify-center gap-4">
                        <form id="email-form" class="flex flex-col gap-4 w-full max-w-lg">
                            <div class="flex flex-col sm:flex-row gap-3">
                                <input type="email" id="email-input" placeholder="📧 La tua email" required
                                    class="flex-1 px-5 py-4 rounded-xl bg-white/10 border border-white/20 text-white placeholder-white/50 focus:outline-none focus:bg-white/20 backdrop-blur-md transition-all">
                                <input type="tel" id="phone-input" placeholder="📱 Telefono (opzionale)"
                                    class="flex-1 px-5 py-4 rounded-xl bg-white/10 border border-white/20 text-white placeholder-white/50 focus:outline-none focus:bg-white/20 backdrop-blur-md transition-all">
                            </div>
                            <button type="submit"
                                class="px-8 py-4 bg-white text-red-600 rounded-xl font-bold hover:bg-gray-100 transition-all shadow-lg hover:scale-105">
                                🚀 Pre-Registrati
                            </button>
                        </form>
                    </div>
                    <p id="form-message" class="mt-4 text-white font-medium hidden"></p>
                    <p class="text-white/40 text-xs mt-6">Nessuno spam. Solo aggiornamenti importanti sul lancio.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="border-t border-white/20 bg-black py-12">
        <div class="container mx-auto px-6">
            <div class="flex flex-col items-center text-center gap-6">
                <!-- Logo -->
                <div class="text-2xl font-bold tracking-tighter flex items-center gap-3 text-white">
                    <img src="resources/app-icon.png" alt="Point Fight Logo" class="w-10 h-10 rounded-xl">
                    <span class="bg-gradient-to-r from-orange-400 to-red-500 bg-clip-text text-transparent">POINT
                        FIGHT</span>
                </div>

                <!-- Links -->
                <div class="flex flex-wrap justify-center gap-6">
                    <a href="privacy.html" class="text-white hover:text-orange-400 transition-colors">Privacy</a>
                    <a href="terms.html" class="text-white hover:text-orange-400 transition-colors">Terms</a>
                    <a href="mailto:timerinfoitaly@gmail.com"
                        class="text-white hover:text-orange-400 transition-colors">Contact</a>
                </div>

                <!-- Copyright -->
                <div class="text-white text-sm">
                    &copy; 2026 Point Fight. Fatto con ❤️ per gli atleti.
                </div>
            </div>
        </div>
    </footer>

    <script src="js/main.js"></script>
</body>

</html>