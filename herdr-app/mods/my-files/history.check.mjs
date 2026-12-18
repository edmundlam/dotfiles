// Run with: node herdr-app/mods/my-files/history.check.mjs
import assert from "node:assert/strict";
import { ViewHistory } from "./history.js";

const h = new ViewHistory();
assert.equal(h.back(null), undefined, "nothing to go back to at the start");

h.open(null, "a.js");
h.open("a.js", "b.js");
assert.equal(h.back("b.js"), "a.js");
assert.equal(h.back("a.js"), null, "back from the first file returns to the tree");
assert.equal(h.back(null), undefined);
assert.equal(h.forward(null), "a.js");

h.open("a.js", "c.js");
assert.equal(h.forward("c.js"), undefined, "opening a new view drops the forward entries");

h.open("c.js", "c.js");
assert.equal(h.back("c.js"), "a.js", "reopening the shown view adds no entry");

console.log("history check passed");
