const maxSeconds = 24 * 60 * 60

export function toSeconds(hours, minutes, seconds) {
    return Number(hours) * 3600 + Number(minutes) * 60 + Number(seconds)
}

export function isAllowed(seconds) {
    return Number.isInteger(seconds) && seconds >= 1 && seconds <= maxSeconds
}

export function clockText(seconds) {
    return [seconds / 3600, seconds / 60 % 60, seconds % 60]
        .map(part => String(Math.floor(part)).padStart(2, "0")).join(":")
}

export function parseEnd(text, now) {
    if (text.trim() === "") return 0
    const end = /^\d{13}\n?$/.test(text) ? Number(text) : NaN
    return end - now <= maxSeconds * 1000 ? end : NaN
}
