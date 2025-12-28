# Point Fight Trainer - Design Visivo

## 1. Filosofia di Design

### Colore
- Tema scuro premium con sfondo quasi nero (#0D0D0D)
- Palette energetica che combina arancione/rosso vibrante (#FF6B35 → #FF4444) per i CTA
- Blu elettrico (#00D9FF) come colore secondario per accenti e dettagli
- Verde neon (#00FF87) per stati di successo e conferme
- Testo principale in bianco puro (#FFFFFF) per massima leggibilità
- Testo secondario in grigio chiaro (#A1A1AA)

### Tipografia
- Font primario: 'Outfit' - sans-serif moderno e geometrico
- Font secondario: 'Inter' - alternativa per body text
- Gerarchia tipografica marcata con pesi variabili (300, 400, 600, 700, 900)
- Titoli in maiuscolo per impatto visivo
- Spaziatura generosa per respiro e chiarezza

### Linguaggio Visivo
- Estetica sportiva e tecnologica
- Elementi con bordi sottili e glow effects
- Card con backdrop blur e bordi trasparenti
- Icone in stile outline con riempimento al passaggio
- Layout asimmetrico e dinamico per creare movimento

## 2. Effetti e Animazioni

### Hero Section
- Logo/icona con effetto glow arancione pulsante
- Testo con animazione fade-in e slide-up sequenziale
- Badge "Coming Soon" con animazione bounce infinito
- Form con focus states e micro-interazioni

### Background Effects
- Particelle fluttuanti con movimento casuale
- Gradient mesh sottile con colori brand
- Effetti di luce e ombre dinamiche
- Pattern geometrico semi-trasparente

### Scroll Animations
- Fade-in per le card delle features
- Slide-up per le sezioni con stagger delay
- Scale transform per le immagini mockup
- Counter animation per statistiche

### Hover Effects
- Pulsanti con glow expand e cambio colore
- Card con lift effect e bordo luminoso
- Immagini con zoom e overlay
- Link con underline animation

## 3. Layout e Struttura

### Grid System
- Mobile-first responsive design
- Container fluido con padding dinamico
- Colonne flessibili con gap consistente
- Breakpoints: 320px, 768px, 1024px, 1440px

### Componenti Principali
1. Navigation bar fissa con logo e CTA
2. Hero section full-height con contenuto centrato
3. Features grid con icone animate
4. Modalità switch con toggle interattivo
5. Mockup showcase con carosello
6. Target audience con icone e descrizioni
7. Testimonianze in card con avatar
8. Footer minimale con social links

## 4. Stile delle Sezioni

### Hero Section
- Sfondo con gradient mesh e particelle
- Logo/icona centrale con glow effect
- Titolo in maiuscolo con font weight 900
- Sottotitolo con gradient text
- Form inline con input e button
- Countdown timer con numeri grandi

### Features Section
- Grid responsive con 2-3 colonne
- Card con icona, titolo e descrizione
- Icone animate con bounce al caricamento
- Background con pattern geometrico
- Spaziatura generosa per separazione

### Modalità Section
- Layout split-screen su desktop
- Toggle switch per cambio modalità
- Contenuto con transizioni smooth
- Immagini mockup affiancate
- Colori diversi per ogni modalità

### Mockup Section
- Immagini 3D con shadow realistiche
- Carosello touch-friendly
- Badge "Coming Soon" sui mockup
- Effetti parallax allo scroll
- Call-to-action prominente

### Audience Section
- Icone personalizzate per ogni target
- Card con hover effects
- Layout masonry su mobile
- Colori diversi per categorie
- Micro-animazioni al caricamento

## 5. Interazioni e Micro-animations

### Form Interactions
- Input con border glow al focus
- Validazione in tempo reale
- Success state con checkmark animato
- Error state con shake animation
- Placeholder con fade-out smooth

### Button States
- Default: gradient arancione con glow
- Hover: expand e intensità glow aumentata
- Active: scale down e cambio colore
- Disabled: opacità ridotta e no interactions
- Loading: spinner animato

### Navigation
- Menu mobile con slide-in da destra
- Overlay con backdrop blur
- Link con underline animation
- Logo con redirect alla home
- Sticky behavior con background change

### Countdown Timer
- Numeri con flip animation
- Labels sottostanti
- Colore che cambia avvicinandosi allo zero
- Messaggio finale celebrativo
- Reset button nascosto

## 6. Responsive Behavior

### Mobile (320px - 767px)
- Single column layout
- Font size ridotto ma leggibile
- Touch-friendly targets (44px min)
- Menu hamburger
- Form a larghezza piena
- Immagini ottimizzate per mobile

### Tablet (768px - 1023px)
- Due colonne per features
- Layout ibrido per modalità
- Navigazione orizzontale
- Form inline dove possibile
- Mockup più grandi

### Desktop (1024px+)
- Multi-colonne per tutte le sezioni
- Hero con contenuto affiancato
- Features in grid 3 colonne
- Modalità side-by-side
- Mockup in showcase completo
- Footer con colonne multiple

## 7. Performance e Ottimizzazione

### Immagini
- WebP format con fallback
- Lazy loading per immagini non critiche
- Responsive images con srcset
- Compressione ottimizzata
- Placeholder blur-up

### Animazioni
- CSS transforms per performance
- RequestAnimationFrame per JS
- Intersection Observer per scroll
- GPU acceleration dove possibile
- Fallback per prefer-reduced-motion

### Font
- Font-display: swap per velocità
- Subset per caratteri italiani
- Preload per font critici
- Fallback system fonts

### JavaScript
- Vanilla JS senza framework
- Event delegation per performance
- Debouncing per scroll events
- LocalStorage per form data
- Service Worker per caching