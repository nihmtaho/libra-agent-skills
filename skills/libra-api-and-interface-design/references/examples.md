# Examples: libra-api-and-interface-design

Concrete shapes for the API contract rules. The rules live in `SKILL.md`.

## Good

Write the contract in `docs/api/transfers.md` before the handler:

```text
POST /transfers
request:  { "amount_cents": 500, "currency": "USD", "idempotency_key": "t-123" }
success:  201 { "id": "tr_1", "status": "pending" }
error:    422 { "error": { "code": "invalid_amount", "message": "amount_cents must be > 0" } }
auth:     bearer token
version:  v1, additive
```

Validate once at the boundary, before business logic:

```js
if (!Number.isInteger(input.amount_cents) || input.amount_cents <= 0) {
  return error(422, "invalid_amount")
}
```

## Avoid

```js
// Handler trusts the caller, invents a second error shape and changes the
// response shape with no contract or version note.
return res.json({ ok: false, msg: "bad input" })
```

One shape for success and one error envelope in the contract; the handler
implements that contract instead of negotiating a new one in code.
