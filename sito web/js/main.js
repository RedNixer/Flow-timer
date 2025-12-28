// ==========================================
// POINT FIGHT TRAINER - WEBSITE JAVASCRIPT
// ==========================================

document.addEventListener('DOMContentLoaded', () => {
    initCountdown();
    initForms();
    initScrollEffects();
});

// ==========================================
// COUNTDOWN TIMER
// ==========================================
function initCountdown() {
    // Set launch date: February 1, 2026
    const launchDate = new Date('2026-02-01T00:00:00').getTime();

    function updateCountdown() {
        const now = new Date().getTime();
        const distance = launchDate - now;

        if (distance < 0) {
            document.getElementById('days').innerText = '00';
            document.getElementById('hours').innerText = '00';
            document.getElementById('minutes').innerText = '00';
            document.getElementById('seconds').innerText = '00';
            return;
        }

        const days = Math.floor(distance / (1000 * 60 * 60 * 24));
        const hours = Math.floor((distance % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));
        const minutes = Math.floor((distance % (1000 * 60 * 60)) / (1000 * 60));
        const seconds = Math.floor((distance % (1000 * 60)) / 1000);

        document.getElementById('days').innerText = String(days).padStart(2, '0');
        document.getElementById('hours').innerText = String(hours).padStart(2, '0');
        document.getElementById('minutes').innerText = String(minutes).padStart(2, '0');
        document.getElementById('seconds').innerText = String(seconds).padStart(2, '0');
    }

    updateCountdown();
    setInterval(updateCountdown, 1000);
}

// ==========================================
// FORMS HANDLING
// ==========================================
function initForms() {
    // Email Subscription Form
    const emailForm = document.getElementById('email-form');
    const formMessage = document.getElementById('form-message');

    if (emailForm) {
        emailForm.addEventListener('submit', async (e) => {
            e.preventDefault();
            const email = document.getElementById('email-input').value;
            const phone = document.getElementById('phone-input')?.value || '';

            if (email) {
                const btn = emailForm.querySelector('button');
                const originalText = btn.innerText;

                btn.innerText = 'Invio in corso...';
                btn.disabled = true;

                try {
                    const response = await fetch('api/preregister.php', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ email, phone })
                    });

                    const result = await response.json();

                    if (result.success) {
                        showSuccessPopup();
                        emailForm.reset();
                    } else {
                        showErrorPopup(result.error || 'Errore sconosciuto');
                    }
                } catch (error) {
                    console.error('Error:', error);
                    showErrorPopup('Errore di connessione. Riprova.');
                } finally {
                    btn.innerText = originalText;
                    btn.disabled = false;
                }
            }
        });
    }

    // Success Popup
    function showSuccessPopup() {
        const popup = document.createElement('div');
        popup.id = 'success-popup';
        popup.innerHTML = `
            <div class="fixed inset-0 bg-black/80 backdrop-blur-sm z-50 flex items-center justify-center p-4" onclick="this.remove()">
                <div class="bg-gradient-to-br from-gray-900 to-black border border-white/20 rounded-3xl p-8 max-w-md w-full text-center transform animate-popup" onclick="event.stopPropagation()">
                    <div class="w-20 h-20 mx-auto mb-6 rounded-full bg-gradient-to-r from-green-500 to-emerald-500 flex items-center justify-center animate-bounce-in">
                        <svg xmlns="http://www.w3.org/2000/svg" class="h-10 w-10 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="3" d="M5 13l4 4L19 7" />
                        </svg>
                    </div>
                    <h3 class="text-2xl font-bold text-white mb-2">🎉 Sei nella Lista!</h3>
                    <p class="text-gray-400 mb-6">Ti contatteremo al lancio dell'app. Preparati a ricevere:</p>
                    <div class="flex flex-col gap-3 mb-6">
                        <div class="flex items-center gap-3 bg-green-500/10 px-4 py-3 rounded-xl border border-green-500/30">
                            <span class="text-2xl">🎁</span>
                            <span class="text-green-400 font-semibold">3 Mesi GRATIS Premium</span>
                        </div>
                        <div class="flex items-center gap-3 bg-yellow-500/10 px-4 py-3 rounded-xl border border-yellow-500/30">
                            <span class="text-2xl">🏆</span>
                            <span class="text-yellow-400 font-semibold">Partecipazione Giveaway $50</span>
                        </div>
                    </div>
                    <button onclick="document.getElementById('success-popup').remove()" 
                        class="w-full py-3 bg-gradient-to-r from-orange-500 to-red-600 rounded-xl font-bold text-white hover:shadow-lg transition-all">
                        Fantastico! 🚀
                    </button>
                </div>
            </div>
        `;
        document.body.appendChild(popup);
    }

    // Error Popup
    function showErrorPopup(message) {
        const popup = document.createElement('div');
        popup.id = 'error-popup';
        popup.innerHTML = `
            <div class="fixed inset-0 bg-black/80 backdrop-blur-sm z-50 flex items-center justify-center p-4" onclick="this.remove()">
                <div class="bg-gradient-to-br from-gray-900 to-black border border-red-500/30 rounded-3xl p-8 max-w-md w-full text-center" onclick="event.stopPropagation()">
                    <div class="w-16 h-16 mx-auto mb-4 rounded-full bg-red-500/20 flex items-center justify-center">
                        <svg xmlns="http://www.w3.org/2000/svg" class="h-8 w-8 text-red-500" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                        </svg>
                    </div>
                    <h3 class="text-xl font-bold text-white mb-2">Oops!</h3>
                    <p class="text-gray-400 mb-6">${message}</p>
                    <button onclick="document.getElementById('error-popup').remove()" 
                        class="px-8 py-3 bg-white/10 border border-white/20 rounded-xl font-bold text-white hover:bg-white/20 transition-all">
                        Chiudi
                    </button>
                </div>
            </div>
        `;
        document.body.appendChild(popup);
    }

    // Suggestion Form - Send to Telegram
    const suggestionForm = document.getElementById('suggestion-form');
    const suggestionMessage = document.getElementById('suggestion-message');

    if (suggestionForm) {
        suggestionForm.addEventListener('submit', async (e) => {
            e.preventDefault();

            const name = document.getElementById('name').value;
            const email = document.getElementById('suggestion-email').value;
            const category = document.getElementById('category').value;
            const suggestion = document.getElementById('suggestion').value;

            if (!suggestion.trim()) {
                suggestionMessage.classList.remove('hidden');
                suggestionMessage.innerText = '⚠️ Please enter your suggestion.';
                suggestionMessage.className = 'mt-4 text-center text-red-400';
                return;
            }

            const btn = suggestionForm.querySelector('button[type="submit"]');
            const originalText = btn.innerText;
            btn.innerText = 'Sending to Telegram...';
            btn.disabled = true;

            try {
                const response = await fetch('api/send-feedback.php', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                    },
                    body: JSON.stringify({
                        name: name || 'Anonymous',
                        email: email || '',
                        category,
                        suggestion
                    })
                });

                const result = await response.json();

                if (result.success) {
                    suggestionMessage.classList.remove('hidden');
                    suggestionMessage.innerText = '✅ Grazie! Il tuo feedback è stato inviato su Telegram.';
                    suggestionMessage.className = 'mt-4 text-center text-green-400 font-medium';
                    suggestionForm.reset();
                } else {
                    throw new Error(result.error || 'Unknown error');
                }
            } catch (error) {
                console.error('Error:', error);
                suggestionMessage.classList.remove('hidden');
                suggestionMessage.innerText = '❌ Errore nell\'invio. Riprova più tardi.';
                suggestionMessage.className = 'mt-4 text-center text-red-400';
            } finally {
                btn.innerText = originalText;
                btn.disabled = false;

                setTimeout(() => {
                    suggestionMessage.classList.add('hidden');
                }, 5000);
            }
        });
    }
}

// ==========================================
// SCROLL EFFECTS
// ==========================================
function initScrollEffects() {
    const navbar = document.querySelector('nav');

    window.addEventListener('scroll', () => {
        if (window.scrollY > 50) {
            navbar.classList.add('shadow-xl');
            navbar.style.backgroundColor = 'rgba(0, 0, 0, 0.9)';
        } else {
            navbar.classList.remove('shadow-xl');
            navbar.style.backgroundColor = '';
        }
    });

    // Smooth Scroll for Anchor Links
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
        anchor.addEventListener('click', function (e) {
            e.preventDefault();
            const target = document.querySelector(this.getAttribute('href'));
            if (target) {
                target.scrollIntoView({ behavior: 'smooth', block: 'start' });
                // Close mobile menu if open
                const mobileMenu = document.getElementById('mobile-menu');
                if (mobileMenu) {
                    mobileMenu.classList.add('hidden');
                }
            }
        });
    });
}

// ==========================================
// MOBILE MENU
// ==========================================
function toggleMobileMenu() {
    const menu = document.getElementById('mobile-menu');
    menu.classList.toggle('hidden');
}