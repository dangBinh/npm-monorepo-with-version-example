import { describe, it } from 'node:test';
import assert from 'node:assert';
import { sum, greet } from '../dist/index.js';

describe('sum', () => {
  it('adds two numbers', () => {
    assert.strictEqual(sum(2, 3), 5);
  });

  it('handles negatives', () => {
    assert.strictEqual(sum(-1, 1), 0);
  });
});

describe('greet', () => {
  it('returns greeting string', () => {
    assert.strictEqual(greet('World'), 'Hello, World!');
  });
});
