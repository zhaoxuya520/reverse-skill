# 2026-06-29 burp-mcp-full full test and fixes

## Scenario category
BurpSuite extension development/testing

## Target overview
Run a full runtime availability test of the burp-mcp-full extension (Burp Suite Professional MCP Full Control, 63 tools), and find and fix 3 bugs + 1 bridge-layer race condition.

## Full execution chain

1. Static validation: check that the Java dispatch table / getToolList() / bridge buildToolDefinitions all agree on the same 63 tools
2. Build: build.bat automates fat-jar packaging (JDK 21, montoya-api 2025.5, gson 2.11.0, nanohttpd 2.3.1)
3. Load: load the extension in Burp Suite Professional 2026.4.2, confirm `[MCP] Server started`
4. Runtime testing: in 5 batches, call 127.0.0.1:9876 directly through a node http client:
   - Batch 1: 30 read-only/encode-decode/query tools (zero side effects)
   - Batch 2: network send types (send_request / repeater / intruder, target scanme.nmap.org)
   - Batch 3: 7 Intruder variants (attack/async/wordlist/pitchfork/cluster_bomb/battering_ram/with_options, small-scale enumeration)
   - Batch 4: Scope/config/rules/handler/add_issue/compare
   - Batch 5: crawl + proxy_clear
5. Found and fixed 3 bugs; regression verification passed

## Pitfall log

| Problem | Cause | Fix | Time spent |
|------|------|---------|------|
| `scan()` request_count always 0 | AuditConfiguration does not accept a seed URL; the code omitted the addRequest call | Parse host/port/path from the url, build a GET HttpRequest, feed it to activeAudit.addRequest() | 2h (incl. verification) |
| `send_to_intruder()` reports HttpRequest must have an HttpService | Used the HttpRequest.httpRequest(raw) overload without a service | Add buildRequestWithService(): regex-parse host/port/https from the Host header → HttpService, use the httpRequest(HttpService, raw) overload | 20min |
| `set_upstream_proxy()` NPE when parameters are missing | params.get("proxy_host") returns null → .getAsString() NPE | Add a null check: if (!params.has("proxy_host")) return a clear error | 5min |
| mcp-bridge.js API async race: the 4th of 4 fast requests loses its response | process.exit(0) on stdin close kills in-flight HTTP requests | pending counter + stdinClosed flag → exit only after all requests finish | 1h (incl. mock tests) |
| curl HTTP_CODE=000 cannot probe the port | curl is sandbox-blocked on this host | Probe with the node http module instead | 5min |
| Wrong guess for the Montoya API Audit package path | Inferred from online javadoc that Audit is under the scanner package | javap-decompiled the real montoya-api-2025.5.jar, confirmed it is under scanner.audit | 30min |
| Edit tool matching failed due to file encoding | UTF-8 with BOM Chinese content displayed with mangled encoding in the terminal | Do the replacement in Python with utf-8-sig | 10min |

## Toolchain findings

- In montoya-api 2025.5, Audit is at `burp.api.montoya.scanner.audit.Audit` (not scanner.Audit)
- The AuditConfiguration factory method does not accept a seed URL; seeds must be fed via Audit.addRequest(HttpRequest)
- HttpRequest.httpRequest(raw) without a service overload is enough for Repeater, but Intruder requires an HttpService
- Intruder.sendToIntruder(HttpRequest) requires the request to carry a service
- api.burpSuite().version()'s major()/minor()/build() went deprecation→removal in 2025.5; use buildNumber()/edition()/toString() instead
- send_request goes through http.sendRequest() and does not enter proxy history
- curl is sandbox-blocked on this host; use node http to probe
- The IDA MCP port is not fixed at 13337 (it increments per instance), but the Burp MCP port is configurable via system properties/env and stays fixed

## Key code/commands

### Full test script pattern
```javascript
const http = require('http');
function call(tool, params={}, timeoutMs=30000) {
  return new Promise((resolve) => {
    const body = JSON.stringify({tool, params});
    const req = http.request({hostname:'127.0.0.1',port:9876,path:'/',method:'POST',
      headers:{'Content-Type':'application/json','Content-Length':Buffer.byteLength(body)}}, (res)=>{
      let d=''; res.on('data',c=>d+=c); res.on('end',()=>{ try{resolve(JSON.parse(d));}catch(e){resolve({__raw:d.slice(0,200)});} });
    });
    req.on('error', e => resolve({__err: e.message}));
    req.on('timeout', () => { req.destroy(); resolve({__timeout:true}); });
    req.setTimeout(timeoutMs);
    req.write(body); req.end();
  });
}
```

### buildRequestWithService (core fix)
```java
private HttpRequest buildRequestWithService(String rawRequest) {
    java.util.regex.Matcher m = java.util.regex.Pattern.compile(
            "(?im)^Host:\\s*([^:\r\n]+)(?::(\\d+))?\\s*$").matcher(rawRequest);
    if (!m.find()) return HttpRequest.httpRequest(rawRequest);
    String host = m.group(1).trim();
    boolean isHttps = rawRequest.contains("https://") || rawRequest.contains(":443");
    int port = m.group(2) != null ? Integer.parseInt(m.group(2))
              : (isHttps ? 443 : 80);
    HttpService svc = HttpService.httpService(host, port, isHttps);
    return HttpRequest.httpRequest(svc, rawRequest);
}
```

### Bridge-layer race fix (mcp-bridge.js)
```javascript
let pending = 0;
let stdinClosed = false;
rl.on('line', async (line) => { ... pending++; ... finally { pending--; if (stdinClosed && pending === 0) process.exit(0); } });
rl.on('close', () => { stdinClosed = true; if (pending === 0) process.exit(0); });
```

### scan() seed fix
```java
// Build a GET seed request from the URL, then feed it to audit
java.net.URL u = new java.net.URL(url);
String host = u.getHost();
boolean isHttps = "https".equalsIgnoreCase(u.getProtocol());
int port = u.getPort() > 0 ? u.getPort() : (isHttps ? 443 : 80);
String path = (u.getPath() == null || u.getPath().isEmpty()) ? "/" : u.getPath();
String pathQuery = u.getQuery() != null ? path + "?" + u.getQuery() : path;
HttpService svc = HttpService.httpService(host, port, isHttps);
HttpRequest seedReq = HttpRequest.httpRequest(svc,
    "GET " + pathQuery + " HTTP/1.1\r\nHost: " + host + "\r\nConnection: close\r\n\r\n");
activeAudit.addRequest(seedReq);
```

## Improvement suggestions for this package

- The routing matrix already covers BurpSuite MCP; no change needed
- `burpsuite-mcp-guide.md` has the changelog appended (3 fixes + bridge layer + full verification results)
- The tool table has been updated for Scanner (scan gained a mode parameter) and Intruder (send_to_intruder Host header requirement)
- No new bootstrap entry needed (the build script build.bat is self-contained)
- The IDA MCP port is not fixed; suggest noting that in the MCP service management table

## Reusable patterns/script snippets

- The 63-tool full availability test script pattern (see key code above). Applicable to regression testing of any HTTP-based MCP extension.
- The buildRequestWithService pattern: parse HttpService from the Host header. Applicable to all Montoya API scenarios that must build an HttpRequest + HttpService from a raw request.

## Evolution actions
- [x] Updated the routing matrix (routing already covered it; no change needed)
- [ ] Updated tool-index (uses .template; no change needed)
- [ ] Updated bootstrap-manifest (no new tools)
- [x] Updated sub-skill docs (changelog appended to burpsuite-mcp-guide.md)
- [x] Added pitfall entries (this item)
- [ ] No update needed

## Environment info
- OS: Windows 11 Pro for Workstations 10.0.26200
- Tool versions: JDK 21.0.11+10 / Burp Suite Professional 2026.4.2 (20260402000047704)
- Target platform: montoya-api 2025.5 / gson 2.11.0 / nanohttpd 2.3.1
- Test target: scanme.nmap.org (authorized testing site)

## Sanitization requirements
The test target is the public testing site scanme.nmap.org; no sanitization needed. Contains no real domains/IPs/Tokens/usernames.

## Index sync (last step before committing)

After writing this journal, you MUST sync `_index.md`:

1. Add a row to the matching subsection under "by scenario category" (with date and keywords)
2. Update the counts in "cumulative stats" and the "last updated" date

---
<!-- [community contribution] After finishing, ask the user whether to PR this to the main repo. Process in CONTRIBUTE-BACK.md -->
