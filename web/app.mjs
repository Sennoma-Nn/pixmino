import { createSaveCoordinator, installLifecycleFlush, installCanvasFocusBridge } from './runtime.mjs';

const byId = id => document.getElementById(id);
const canvas = byId('canvas');
const cover = byId('cover');
const status = byId('status');
const notice = byId('notice');
const start = byId('start');
const fullscreen = byId('fullscreen');
let running = false;
let failed = false;
let loadTimer;
const saves = createSaveCoordinator({
    onState({ state, error }) {
        const labels = {
            initializing: 'LOADING BROWSER SAVES...',
            saved: 'SAVES SYNCED TO THIS BROWSER',
            pending: 'WAITING TO SYNC SAVES...',
            saving: 'SAVING...',
            'save-error': 'SAVE FAILED; RETRYING AUTOMATICALLY. DO NOT CLOSE THIS PAGE.',
            'init-error': 'COULD NOT READ BROWSER SAVES. RETRY, OR PLAY TEMPORARILY WITHOUT SAVING.',
            temporary: 'TEMPORARY PLAY: PROGRESS WILL NOT BE SAVED; EXISTING BROWSER SAVES WILL NOT BE OVERWRITTEN.'
        };

        byId('save-status').textContent = labels[state] || state;
        byId('retry-save').hidden = !['init-error', 'save-error'].includes(state);
        byId('temporary').hidden = state !== 'init-error';

        if (state === 'init-error') {
            clearTimeout(loadTimer);
            status.textContent = 'SAVE INITIALIZATION FAILED. USE THE RETRY SAVE OR PLAY WITHOUT SAVING BUTTONS BELOW TO CONTINUE.';
        }

        if (error) console.error('Pixmino storage:', error);
    }
});
installLifecycleFlush(saves, document, window);
installCanvasFocusBridge(canvas, document, window, () => running);
byId('retry-save').addEventListener('click', () => saves.retry());
byId('temporary').addEventListener('click', () => saves.playTemporarily());
byId('reload').addEventListener('click', () => location.reload());

function fail(error) {
    failed = true;
    running = false;
    fullscreen.disabled = true;
    clearTimeout(loadTimer);
    cover.hidden = false;
    byId('heading').textContent = 'THE GAME COULD NOT CONTINUE';
    status.textContent = 'AN ERROR OCCURRED WHILE LOADING OR RUNNING. CHECK YOUR NETWORK, WEBGL, AND BROWSER SUPPORT, THEN TRY AGAIN. SEE THE DEVELOPER CONSOLE FOR DETAILS.';
    start.hidden = true;
    byId('reload').hidden = false;
    console.error('Pixmino:', error);
}

function unlockAudio() {
    for (const context of window.Module?.pixminoAudioContexts || []) {
        if (context.state === 'suspended') context.resume().catch(error => {
            notice.textContent = 'AUDIO COULD NOT RESUME. CLICK THE GAME SCREEN AGAIN.';
            console.warn(error);
        });
    }
}

async function toggleFullscreen() {
    try {
        if (document.fullscreenElement) await document.exitFullscreen();
        else if (byId('player').requestFullscreen) await byId('player').requestFullscreen();
        else throw new Error('Fullscreen API unavailable');
        canvas.focus();
        notice.textContent = '';
    } catch (error) { notice.textContent = 'THIS BROWSER DID NOT ALLOW FULLSCREEN. YOU CAN KEEP PLAYING IN THE WINDOW.'; console.warn(error); }
}

// The runtime owns the canvas backing size: it tracks the element's CSS size multiplied by
// devicePixelRatio. Calling Module.setCanvasSize() here with CSS pixels halves the backing store
// on HiDPI screens (the framebuffer then no longer covers the visible area, so the game renders
// black) and shifts the image after a fullscreen change. Only tell it the viewport changed, and
// never listen to 'resize' ourselves: that would re-enter this handler forever.
function notifyViewportChanged() {
    if (running) window.dispatchEvent(new Event('resize'));
}

new ResizeObserver(notifyViewportChanged).observe(byId('player'));
document.addEventListener('fullscreenchange', notifyViewportChanged);
fullscreen.addEventListener('click', toggleFullscreen);
canvas.addEventListener('pointerdown', () => { if (running) { canvas.focus(); unlockAudio(); } });
canvas.addEventListener('contextmenu', event => event.preventDefault());
canvas.addEventListener('webglcontextlost', event => { event.preventDefault(); fail(new Error('WebGL context lost')); });

// SDL's keyboard listeners may live on document/window. Keep toolbar/browser focus out of the game.
window.addEventListener('keydown', event => {
    if (!running || document.activeElement !== canvas) { event.stopImmediatePropagation(); return; }
    unlockAudio();
    if (event.code === 'F4') {
        event.preventDefault(); event.stopImmediatePropagation();
        if (!event.repeat) toggleFullscreen();
    } else if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'Space'].includes(event.code)) event.preventDefault();
}, true);
window.addEventListener('keyup', event => {
    if (!running || document.activeElement !== canvas || event.code === 'F4') event.stopImmediatePropagation();
}, true);
window.addEventListener('error', event => { if (window.Module) fail(event.error || event.message); });
window.addEventListener('unhandledrejection', event => { if (window.Module) fail(event.reason); });

function loadScript(path) {
    return new Promise((resolve, reject) => {
        const script = document.createElement('script');
        script.src = new URL(path, import.meta.url).href;
        script.onload = resolve;
        script.onerror = () => reject(new Error(`Could not load ${path}`));
        document.body.append(script);
    });
}

start.addEventListener('click', async () => {
    start.disabled = true;
    start.hidden = true;
    byId('heading').textContent = 'LOADING PIXMINO';
    status.textContent = 'DOWNLOADING THE GAME AND RUNTIME...';

    // Diagnostic only: never start a second initialization or overlapping sync on timeout.
    loadTimer = setTimeout(() => {
        if (!running && !failed) { status.textContent = 'LOADING IS TAKING A LONG TIME. CHECK YOUR NETWORK OR BROWSER STORAGE PERMISSIONS, THEN RELOAD.'; byId('reload').hidden = false; }
    }, 60000);

    window.Module = {
        arguments: ['./game.love'], INITIAL_MEMORY: 134217728, canvas,
        locateFile: path => new URL(path, import.meta.url).href,
        print: (...args) => {
            console.log(...args);
            if (args.some(value => String(value).includes('PIXMINO_SAVE_ERROR:'))) notice.textContent = 'THE GAME FAILED TO WRITE ITS SAVE; RECENT CHANGES MAY NOT BE SAVED. CHECK BROWSER STORAGE PERMISSIONS; SEE THE CONSOLE FOR DETAILS.';
        },
        printErr: (...args) => console.error(...args),
        setStatus: text => { if (text && !failed) status.textContent = text; },
        monitorRunDependencies: left => { if (left && !failed) status.textContent = `PREPARING RUNTIME... (${left} REMAINING)`; },
        pixminoInitStorage: (fs, idbfs, done) => saves.initialize(fs, idbfs, done),
        onAbort: fail,
        postRun: [() => {
            if (failed) return;
            running = true; clearTimeout(loadTimer); cover.hidden = true;
            fullscreen.disabled = false;
            notifyViewportChanged();
            canvas.focus({ preventScroll: true });
            unlockAudio();
        }]
    };

    try {
        await loadScript('./game.js');
        await loadScript('./love.js');
        await window.Love(window.Module);
    } catch (error) { fail(error); }
});
