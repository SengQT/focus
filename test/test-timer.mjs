#!/usr/bin/env node
import assert from "node:assert/strict"
import { clockText, isAllowed, parseEnd, toSeconds } from "../app/timer.mjs"

assert.equal(toSeconds("1", "2", "3"), 3723)
assert.equal(toSeconds("", "90", ""), 5400)
assert.deepEqual([0, 1, 86400, 86401, NaN].map(isAllowed), [false, true, true, false, false])
assert.deepEqual([86400, 86399, 3661, 1, 0].map(clockText), ["24:00:00", "23:59:59", "01:01:01", "00:00:01", "00:00:00"])
const now = 1798427251049
assert.equal(parseEnd(now + "\n", now), now)
assert.equal(parseEnd(String(now + 86400000), now), now + 86400000)
assert.deepEqual(["", "\n"].map(text => parseEnd(text, now)), [0, 0])
for (const text of ["abc", "12", "-1798427251049", "17984272510490", String(now + 86400001)]) assert.equal(parseEnd(text, now), NaN)
console.log("timer: ok")
