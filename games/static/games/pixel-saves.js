/* PIXEL universal game saves.
 * Local browser storage works for guests. Signed-in players additionally
 * sync the same slot to their PIXEL account through the Django API.
 */
(function (window) {
    'use strict';

    var PREFIX = 'pixel_game_save_v1:';
    var API = '/api/saves/';

    function localKey(slug) {
        return PREFIX + slug;
    }

    function readLocal(slug) {
        try {
            var raw = window.localStorage.getItem(localKey(slug));
            if (!raw) return null;
            var parsed = JSON.parse(raw);
            if (!parsed || typeof parsed !== 'object' || !parsed.state || typeof parsed.state !== 'object') return null;
            return parsed;
        } catch (error) {
            return null;
        }
    }

    function writeLocal(slug, state, savedAt) {
        try {
            window.localStorage.setItem(localKey(slug), JSON.stringify({
                state: state,
                savedAt: savedAt || new Date().toISOString()
            }));
            return true;
        } catch (error) {
            return false;
        }
    }

    function csrfToken() {
        var input = document.querySelector('input[name="csrfmiddlewaretoken"]');
        if (input && input.value) return input.value;
        var meta = document.querySelector('meta[name="csrf-token"]');
        return meta ? (meta.getAttribute('content') || '') : '';
    }

    function authenticated() {
        return window.PIXEL_AUTHENTICATED === true;
    }

    function validSlug(slug) {
        return typeof slug === 'string' && /^[a-zA-Z0-9_-]{1,80}$/.test(slug);
    }

    async function load(slug, fallbackState) {
        if (!validSlug(slug)) throw new Error('Некорректный код сохранения PIXEL.');
        var local = readLocal(slug);
        var fallback = fallbackState && typeof fallbackState === 'object' ? fallbackState : {};
        if (!authenticated()) return local ? local.state : fallback;

        try {
            var response = await fetch(API + encodeURIComponent(slug) + '/', { credentials: 'same-origin' });
            if (!response.ok) throw new Error('HTTP ' + response.status);
            var remote = await response.json();
            var remoteState = remote.save;
            var remoteTime = remote.updated_at ? Date.parse(remote.updated_at) : 0;
            var localTime = local && local.savedAt ? Date.parse(local.savedAt) : 0;

            if (remoteState && (!local || remoteTime >= localTime)) {
                writeLocal(slug, remoteState, remote.updated_at || new Date().toISOString());
                return remoteState;
            }
            if (local) {
                await save(slug, local.state);
                return local.state;
            }
            return fallback;
        } catch (error) {
            console.warn('PIXEL: облачное сохранение временно недоступно; используется локальная копия.', error);
            return local ? local.state : fallback;
        }
    }

    async function save(slug, state) {
        if (!validSlug(slug)) throw new Error('Некорректный код сохранения PIXEL.');
        if (!state || typeof state !== 'object' || Array.isArray(state)) throw new Error('Состояние сохранения должно быть объектом.');
        var savedAt = new Date().toISOString();
        var localOk = writeLocal(slug, state, savedAt);
        var result = { local: localOk, cloud: false };
        if (!authenticated()) return result;

        var token = csrfToken();
        if (!token) return result;
        var response = await fetch(API + encodeURIComponent(slug) + '/', {
            method: 'POST',
            credentials: 'same-origin',
            headers: { 'Content-Type': 'application/json', 'X-CSRFToken': token },
            body: JSON.stringify({ state: state })
        });
        if (!response.ok) throw new Error('Не удалось сохранить прогресс в аккаунте (HTTP ' + response.status + ').');
        result.cloud = true;
        return result;
    }

    window.PixelSaves = { load: load, save: save };
})(window);
