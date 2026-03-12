# Bridge Server

A Phase 1 contextual runtime bridge built on top of the `rubyMCP` SDK.
It exposes custom JSON-RPC methods for viewport orchestration over a stateless HTTP transport.

## How to run

```bash
bundle install
ruby apps/bridge_server/app.rb
```

The server starts on `http://0.0.0.0:4567`.

> **Note:** The server runs in stateless mode — no `initialize` handshake or `Mcp-Session-Id` header is required.

## Methods

### `viewport.resolve_input`

Resolves an arbitrary text input to a viewport URI and intent.

```bash
curl -s http://localhost:4567 \
  --json '{"jsonrpc":"2.0","id":1,"method":"viewport.resolve_input","params":{"input":"soil"}}'
```

Response:

```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "intent": "commerce.intent",
    "uri": "viewport://ae.store/packs/featured"
  }
}
```

### `viewport.activate`

Activates a viewport by URI and returns its registry entry.

```bash
curl -s http://localhost:4567 \
  --json '{"jsonrpc":"2.0","id":2,"method":"viewport.activate","params":{"uri":"viewport://ae.store/packs/featured"}}'
```

Response:

```json
{
  "jsonrpc": "2.0",
  "id": 2,
  "result": {
    "ok": true,
    "viewport": {
      "id": "store",
      "tools": ["agent.purchase", "store.check_inventory"]
    }
  }
}
```

### `viewport.capture`

Phase 1 stub — returns a synthetic capture resource URI for the given viewport.

```bash
curl -s http://localhost:4567 \
  --json '{"jsonrpc":"2.0","id":3,"method":"viewport.capture","params":{"uri":"viewport://privateclient/terminal"}}'
```

Response:

```json
{
  "jsonrpc": "2.0",
  "id": 3,
  "result": {
    "ok": true,
    "uri": "viewport://privateclient/terminal",
    "resource": "bridge://captures/<hash>.png"
  }
}
```

## Architecture

```
React surface
     │
     │ JSON-RPC (POST)
     ▼
Bridge Server (port 4567)
     │
     ├─ viewport.resolve_input  →  Resolver
     ├─ viewport.activate       →  ViewportRegistry
     └─ viewport.capture        →  stub
```

## Resolver routing

| Keyword(s)            | Intent             | URI                                  |
|-----------------------|--------------------|--------------------------------------|
| `soil`, `tierra`      | commerce.intent    | `viewport://ae.store/packs/featured` |
| `planet`, `biomasa`   | navigation.intent  | `viewport://privateclient/planet`    |
| `bluesky`, `post`     | social.intent      | `viewport://social.bridge/atproto`   |
| _(anything else)_     | terminal.intent    | `viewport://privateclient/terminal`  |

## Phase roadmap

- **Phase 1** (this): stateless HTTP, `viewport.*` custom methods
- **Phase 2**: session-oriented HTTP + SSE, `server.notify_tools_list_changed`
- **Phase 3**: live surface notifications, MCP tool hot-swap
