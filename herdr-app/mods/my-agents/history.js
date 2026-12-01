// Back/forward through focused terminals, like an editor's navigation history.
export class FocusHistory {
  constructor(limit = 50) {
    this.entries = [];
    this.index = -1;
    this.limit = limit;
    // Set by back/forward until focus lands there: renders in between still see the terminal being left.
    this.pending = null;
  }

  static PENDING_MS = 1000;

  // Records a newly focused terminal. Visiting after going back drops the forward entries, as in a browser.
  visit(address, now = Date.now()) {
    if (this.pending && now <= this.pending.until) {
      if (address === this.pending.address) this.pending = null;
      return;
    }
    this.pending = null;
    if (!address || address === this.entries[this.index]) return;
    this.entries = this.entries.slice(0, this.index + 1);
    this.entries.push(address);
    if (this.entries.length > this.limit) this.entries.shift();
    this.index = this.entries.length - 1;
  }

  // Returns the previous live terminal, skipping closed ones, or null at the start.
  back(isLive, now = Date.now()) {
    return this.step(-1, isLive, now);
  }

  // Returns the next live terminal, skipping closed ones, or null at the end.
  forward(isLive, now = Date.now()) {
    return this.step(1, isLive, now);
  }

  step(direction, isLive, now) {
    for (let i = this.index + direction; i >= 0 && i < this.entries.length; i += direction) {
      if (isLive(this.entries[i])) {
        this.index = i;
        this.pending = { address: this.entries[i], until: now + FocusHistory.PENDING_MS };
        return this.entries[i];
      }
    }
    return null;
  }
}
