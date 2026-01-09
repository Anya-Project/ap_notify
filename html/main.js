const uiContainer = document.getElementById('ui-container');
let activeIframe = null;

function clearUI() {
    if (activeIframe) {
        uiContainer.removeChild(activeIframe);
        activeIframe = null;
    }
}

function showUI(page) {
    clearUI();
    const iframe = document.createElement('iframe');
    iframe.src = page; 
    uiContainer.appendChild(iframe);
    activeIframe = iframe;
}

window.addEventListener('message', function(event) {
    const item = event.data;

    switch (item.type) {
        case 'showKTP':
            showUI('ktp/index.html');
            setTimeout(() => {
                if (activeIframe) {
                    activeIframe.contentWindow.postMessage(item, '*');
                }
            }, 100); 
            break;

        case 'showPraKerja':
            showUI('prakerja/index.html');
            setTimeout(() => {
                if (activeIframe) {
                    activeIframe.contentWindow.postMessage(item, '*');
                }
            }, 100);
            break;

        case 'hideAll':
            clearUI();
            break;
    }
});