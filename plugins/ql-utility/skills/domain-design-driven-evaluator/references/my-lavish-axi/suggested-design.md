# my-lavish-axi suggested design

No project code was changed by this evaluation. The proposal is a separate task.

## Target directory structure
```
src/server/
  index.js            # express app, mounts routers
  identity/routes.js  # sign-in page, nonce, signout, cookie
  session/routes.js   # session REST + websocket snapshot
  errors/routes.js
  shell/headers.js    # security headers, error handler
```

## Example: split the error handler out of server.js
```js
// src/server/shell/error-handler.js
export function errorHandler(log, redact) {
  return (err, req, res, _next) => {
    if (err.code === "VALIDATION_ERROR") return res.status(400).json({ error: { code: err.code, message: err.message } });
    const id = Math.random().toString(36).slice(2, 10);
    log(redact(`[${id}] ${err.stack}`));
    res.status(500).json({ error: { code: "INTERNAL", message: `Internal error (see server log, id ${id})` } });
  };
}
```

## Evidence from jev
- find "prints the CLI help usage text": `src/cli.js` line 1271 (0.85).
- find "error handler that sends err.message on 500 responses": no match in the scoped files (best 0.29), so it was located by reading the review's cited lines instead.

## Tests
Node's built-in test runner, files in `test/`; UX check uses Playwright with `channel: 'chrome'`.
