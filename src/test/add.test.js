const assert = require('assert');
const add = require('iichat3d\src\test/lib/add');     

describe('add()', () => {
  it('добавляет два числа', () => {
    const result = add(2, 3);
    assert.strictEqual(result, 5);
  });

  it('возвращает 0, если оба аргумента 0', () => {
    assert.strictEqual(add(0, 0), 0);
  });
});