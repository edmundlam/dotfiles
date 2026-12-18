// Back/forward through what the Files panel shows, like a browser. A view is a file path, or null for the tree.
export class ViewHistory {
  constructor() {
    this.backStack = [];
    this.forwardStack = [];
  }

  // Records moving from `current` to `next`. Opening something new drops the forward entries.
  open(current, next) {
    if (current === next) return;
    this.backStack.push(current);
    this.forwardStack = [];
  }

  // Returns the view to show, or undefined when there is nowhere to go.
  back(current) {
    if (!this.backStack.length) return undefined;
    this.forwardStack.push(current);
    return this.backStack.pop();
  }

  forward(current) {
    if (!this.forwardStack.length) return undefined;
    this.backStack.push(current);
    return this.forwardStack.pop();
  }
}
