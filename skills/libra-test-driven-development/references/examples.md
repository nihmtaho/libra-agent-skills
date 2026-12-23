# Examples: libra-test-driven-development

Concrete red, green, clean loop.

## Good

```js
// 1. Test first, named after the behavior
test("refuses a second transfer in the same minute", () => {
  const account = accountWith({ balance: 100 })
  transfer(account, 20, { minute: 10 })
  expect(() => transfer(account, 20, { minute: 10 })).toThrow("duplicate")
})
```

```text
$ bash test.sh
FAIL: duplicate transfer was allowed

// 2. Smallest code that passes; run the full command from ## Run & verify
// 3. Refactor under green, in its own commit
```

Property test from a bug: state the invariant ("a transfer applies once"),
generate inputs that could break it, keep the original failing input as a fixed
case.

## Avoid

```text
- Writing the test after the code and calling it TDD.
- A test that already passes before any change (fix the test, not the code).
- Hiding the test data in a helper, or writing a property with no oracle.
```

A bug fix starts with a test that fails for the reason the bug is real; if you
cannot make it fail, you have not found the bug.
