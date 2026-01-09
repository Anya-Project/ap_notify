const notificationContainer = document.getElementById('notification-container');
const progressBarContainer = document.getElementById('progress-bar-container');

const App = {
    playAudio(soundFile, volume = 0.3) {
        if (!soundFile) return;
        const audio = new Audio(`sounds/${soundFile}`);
        audio.volume = volume;
        audio.play().catch(e => {});
    },

    Notification: {
        activeNotifications: {},

        show(data) {
            console.log("DEBUG 5: Fungsi App.Notification.show BERHASIL dipanggil.");
            const notifId = `notif-${data.type}-${data.message.replace(/\s+/g, '-')}`;

            if (this.activeNotifications[notifId]) {
                const existingNotif = this.activeNotifications[notifId];

                clearTimeout(existingNotif.timeoutId);
                existingNotif.timeoutId = setTimeout(() => {
                    this.hide(existingNotif.element, notifId);
                }, data.duration);

                const progressBar = existingNotif.element.querySelector('.progress-bar');
                if (progressBar) {
                    progressBar.style.animation = 'none';
                    void progressBar.offsetWidth;
                    progressBar.style.animation = `shrink ${data.duration / 1000}s linear`;
                }

                existingNotif.count++;
                let counterElement = existingNotif.element.querySelector('.notif-counter');
                if (!counterElement) {
                    counterElement = document.createElement('span');
                    counterElement.className = 'notif-counter';
                    const header = existingNotif.element.querySelector('.notif-header');
                    if (header) {
                        header.appendChild(counterElement);
                    }
                }
                counterElement.textContent = `(x${existingNotif.count})`;

                return;
            }

            const notifElement = document.createElement('div');
            notifElement.className = `notification ${data.type}`;
            notifElement.innerHTML = `
                ${data.tag ? `<div class="notif-tag">${data.tag}</div>` : ''}
                <div class="notif-header">
                    <i class="notif-icon ${data.icon}"></i>
                    <span class="notif-title">${data.title}</span>
                </div>
                <div class="notif-body">
                    <span class="notif-message">${data.message}</span>
                </div>
                <div class="progress-bar"></div>
            `;

            notificationContainer.prepend(notifElement);

            const progressBar = notifElement.querySelector('.progress-bar');
            if (progressBar) {
                progressBar.style.animationDuration = `${data.duration / 1000}s`;
            }
            
            const timeoutId = setTimeout(() => {
                this.hide(notifElement, notifId);
            }, data.duration);

            this.activeNotifications[notifId] = {
                element: notifElement,
                timeoutId: timeoutId,
                count: 1
            };

            setTimeout(() => {
                // INI BARIS YANG SUDAH DIPERBAIKI
                notifElement.classList.add('show');
                App.playAudio(data.sound);
            }, 100);
        },

        hide(element, notifId) {
            element.classList.remove('show');
            setTimeout(() => {
                element.remove();
                if (this.activeNotifications[notifId]) {
                    delete this.activeNotifications[notifId];
                }
            }, 400);
        }
    },
    
    ProgressBar: {
        interval: null,
        show(data) {
            progressBarContainer.innerHTML = `<div class="action-progress"><div class="action-progress-label">${data.label}</div><div class="action-progress-bar-bg"><div class="action-progress-bar-fill"></div></div></div>`;
            progressBarContainer.style.display = 'block';
            const fill = progressBarContainer.querySelector('.action-progress-bar-fill');
            const duration = data.duration;
            let startTime = Date.now();
            if (this.interval) clearInterval(this.interval);
            this.interval = setInterval(() => {
                let elapsedTime = Date.now() - startTime;
                let width = (elapsedTime / duration) * 100;
                fill.style.width = `${Math.min(width, 100)}%`;
                if (elapsedTime >= duration) clearInterval(this.interval);
            }, 50);
        },
        hide() {
            if (this.interval) clearInterval(this.interval);
            progressBarContainer.style.display = 'none';
            progressBarContainer.innerHTML = '';
        }
    }
};

window.addEventListener('message', function(event) {
    console.log(`DEBUG 4: NUI Message DITERIMA. Aksi: ${event.data.action}`);
    const { action, data } = event.data;
    if (action === 'showNotification') App.Notification.show(data);
    else if (action === 'showProgressBar') App.ProgressBar.show(data);
    else if (action === 'hideProgressBar') App.ProgressBar.hide();
});