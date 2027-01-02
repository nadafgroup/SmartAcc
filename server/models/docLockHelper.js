const DEFAULT_LOCKED = new Set(['Completed', 'Closed', 'Converted', 'Cancelled']);

function isStatusLocked(status, extraLocked = []) {
    const s = String(status || '').trim();
    if (!s) return false;
    if (DEFAULT_LOCKED.has(s)) return true;
    return extraLocked.includes(s);
}

function assertEditable(status, docLabel = 'Record', extraLocked = []) {
    if (isStatusLocked(status, extraLocked)) {
        throw new Error(`${docLabel} is ${status} and cannot be edited or deleted.`);
    }
}

module.exports = { isStatusLocked, assertEditable };
