# [seed] JS signature reverse (Webpack + AES + timestamp)

## Scenario category
JS signature

## Target overview
Recover the algorithm that generates a web app's API `sign` parameter and reproduce it locally.

## Full execution chain

1. Capture in the browser → find a POST request carrying `sign` and `timestamp` parameters
2. Search the JS source for "sign" → locate the webpack-bundled chunk file
3. Set a breakpoint where sign is assigned → it hits, inspect the call stack
4. Walk back up the call stack → find the signing function (in some webpack module)
5. Analyze the signing logic: `sign = HmacSHA256(sorted_params + timestamp, secret_key)`
6. Key source: hardcoded in another webpack module
7. Reproduce locally in Node.js → the generated sign matches the browser
8. Verify: request the API with the reproduced sign → normal data returned

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| Searching "sign" returns too many hits | Variable names minified after webpack bundling | Search `sign=` instead, or find the request in the network panel and trace back via initiator | 15min |
| Breakpoint hits but the code is unreadable | webpack minification + name mangling | Format with Chrome's Pretty Print, plus SourceMap if available | 10min |
| Local reproduction mismatches | Wrong parameter ordering | Study the sort logic in the source carefully (alphabetical by key + special-character handling) | 30min |
| timestamp precision wrong | Server uses seconds, I used milliseconds | `Math.floor(Date.now() / 1000)` | 5min |
| Key not found | Key is required from another chunk file | `console.log` the key variable at the breakpoint | 10min |

## Toolchain findings

- Chrome DevTools' initiator column locates the signing function faster than searching the source
- For webpack-bundled code, Pretty Print + breakpoints are more efficient than reading raw
- If SourceMaps (.map files) exist, restore the original code directly
- Node.js's `crypto` module can reproduce most signing algorithms directly

## Key code/commands

```javascript
// Node.js reproduction
const crypto = require('crypto');

function generateSign(params, timestamp, secretKey) {
    // 1. Sort parameters alphabetically by key
    const sorted = Object.keys(params).sort().map(k => `${k}=${params[k]}`).join('&');
    // 2. Append the timestamp
    const message = sorted + '&timestamp=' + timestamp;
    // 3. HMAC-SHA256
    return crypto.createHmac('sha256', secretKey).update(message).digest('hex');
}

const params = { user_id: '123', action: 'query' };
const timestamp = Math.floor(Date.now() / 1000);
const secretKey = 'hardcoded_key_from_webpack';
console.log(generateSign(params, timestamp, secretKey));
```

## Improvement suggestions for this package

- js-reverse's env-patching.md should add "how to handle dependencies between webpack chunks"
- Suggest adding a "common signature algorithm identification" cheat sheet (HMAC-SHA256 vs MD5 vs custom)

## Reusable patterns/script snippets

**Standard JS signature reverse flow**:
```text
1. Capture and find the request carrying the signature
2. Locate the signing function via initiator/call stack
3. Analyze the signing logic (parameter sorting + concatenation + encryption)
4. Find the key source (hardcoded / returned by an API / time-derived)
5. Reproduce in Node.js
6. Compare and verify
```

**Common signature patterns**:
```text
- HmacSHA256(sorted_params, key) → most common
- MD5(params + salt + timestamp) → older systems
- AES(JSON.stringify(params), key) → encryption rather than signing
- RSA sign → rare, usually financial
```

## Evolution actions
- [ ] No routing matrix update needed
- [ ] No bootstrap-manifest update needed
- [ ] No sub-skill doc update needed

## Environment info
- OS: Windows
- Tool versions: Chrome DevTools, Node.js 20+
- Target platform: Web (Webpack-bundled SPA)

## Sanitization requirements
This entry is seed data written from public technique patterns and involves no real target.

---
<!-- [community contribution] Seed data, no PR needed -->
