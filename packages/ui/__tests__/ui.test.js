import { describe, it } from 'node:test';
import assert from 'node:assert';
import { showGreeting } from '../dist/index.js';

describe('showGreeting', () => {
  it('returns UI-prefixed greeting', () => {
    assert.strictEqual(showGreeting('Alice'), 'UI: Hello, Alice!');
  });
});
