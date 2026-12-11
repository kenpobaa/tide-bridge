const net = require("net");
const WebSocket = require("ws");

const LOCAL_HOST = "127.0.0.1";
const LOCAL_PORT = 3333;
const WSS_URL = "wss://kirinambok.foo/mining";
const TOKEN = process.env.TIDE_WSS_TOKEN;

if (!TOKEN) {
  console.error("ERROR: TIDE_WSS_TOKEN belum diatur.");
  process.exit(1);
}

const server = net.createServer((local) => {
  console.log("Miner connected locally.");

  local.pause();

  const ws = new WebSocket(WSS_URL, {
    headers: {
      Authorization: `Bearer ${TOKEN}`
    },
    handshakeTimeout: 15000,
    perMessageDeflate: false,
    maxPayload: 1024 * 1024
  });

  let closed = false;
  let pendingBytes = 0;

  function shutdown() {
    if (closed) return;
    closed = true;
    local.destroy();
    if (ws.readyState === WebSocket.OPEN) {
      ws.close();
    } else if (ws.readyState === WebSocket.CONNECTING) {
      ws.terminate();
    }
  }

  ws.on("open", () => {
    console.log("Connected securely to TIDE WSS gateway.");
    local.resume();
  });

  local.on("data", (data) => {
    if (ws.readyState !== WebSocket.OPEN) {
      shutdown();
      return;
    }

    pendingBytes += data.length;

    if (pendingBytes > 1024 * 1024) {
      local.pause();
    }

    ws.send(data, { binary: true }, (err) => {
      pendingBytes -= data.length;

      if (err) {
        shutdown();
        return;
      }

      if (pendingBytes < 256 * 1024 && !closed) {
        local.resume();
      }
    });
  });

  ws.on("message", (data, isBinary) => {
    if (!isBinary) {
      shutdown();
      return;
    }

    if (!local.destroyed && !local.write(data)) {
      if (ws._socket) ws._socket.pause();

      local.once("drain", () => {
        if (ws._socket && !ws._socket.destroyed) {
          ws._socket.resume();
        }
      });
    }
  });

  ws.on("error", (err) => {
    console.error("WSS error:", err.message);
    shutdown();
  });

  ws.on("close", () => {
    console.log("WSS connection closed.");
    if (!closed) {
      closed = true;
      local.destroy();
    }
  });

  local.on("error", (err) => {
    console.error("Local TCP error:", err.message);
    shutdown();
  });

  local.on("close", () => {
    if (!closed) {
      closed = true;
      if (ws.readyState === WebSocket.OPEN) ws.close();
      else if (ws.readyState === WebSocket.CONNECTING) ws.terminate();
    }
  });
});

server.on("error", (err) => {
  console.error("Bridge server error:", err.message);
});

server.listen(LOCAL_PORT, LOCAL_HOST, () => {
  console.log(`TIDE TCP bridge listening on ${LOCAL_HOST}:${LOCAL_PORT}`);
});
