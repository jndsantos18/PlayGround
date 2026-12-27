#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
PORT="${PORT:-3000}"
WEB_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
time cd "$PROJECT_DIR"
/usr/bin/time -p test -n "$PORT"
/usr/bin/time -p mkdir -p "$DIST_DIR" "$WEB_DIR"

if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    /usr/bin/time -p npm ci --no-audit --no-fund
  elif [[ -f "$PROJECT_DIR/yarn.lock" ]]; then
    /usr/bin/time -p yarn install --non-interactive
  elif [[ -f "$PROJECT_DIR/pnpm-lock.yaml" ]]; then
    /usr/bin/time -p pnpm install --no-frozen-lockfile
  else
    /usr/bin/time -p npm install --no-audit --no-fund
  fi
  if node -e 'const p=require("./package.json"); process.exit(p.scripts?.build ? 0 : 1)'; then
    /usr/bin/time -p npm run build
  fi
  if [[ ! -f "$DIST_DIR/index.html" && -f "$PROJECT_DIR/index.html" ]]; then
    /usr/bin/time -p cp "$PROJECT_DIR/index.html" "$DIST_DIR/index.html"
  fi
fi

[[ -f "$DIST_DIR/index.html" ]] || { echo "No built static entry found at $DIST_DIR/index.html" >&2; exit 1; }
/usr/bin/time -p node -e 'const fs=require("node:fs");const path=require("node:path");const project=process.argv[1],directory=process.argv[2],target=process.argv[3];if(!path.isAbsolute(directory)||!directory.startsWith(project+path.sep))throw Error("Built directory must be inside project");fs.writeFileSync(target,JSON.stringify({project,directory})+"\n")' "$PROJECT_DIR" "$DIST_DIR" "$WEB_DIR/deployment-output.json"

/usr/bin/time -p node - "$DIST_DIR" "$PORT" <<'NODE'
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(process.argv[2]);
const port = Number(process.argv[3]);
const types = {'.html':'text/html; charset=utf-8','.css':'text/css; charset=utf-8','.js':'text/javascript; charset=utf-8','.json':'application/json','.svg':'image/svg+xml','.png':'image/png','.jpg':'image/jpeg'};
http.createServer((req,res)=>{
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url,'http://localhost').pathname); } catch { res.writeHead(400).end('Bad request'); return; }
  let file = path.resolve(root,'.'+pathname);
  if (!file.startsWith(root + path.sep) && file !== root) { res.writeHead(403).end('Forbidden'); return; }
  try {
    if (fs.statSync(file).isDirectory()) file = path.join(file,'index.html');
    const body = fs.readFileSync(file);
    res.writeHead(200,{'content-type':types[path.extname(file)]||'application/octet-stream','cache-control':'no-cache'});
    res.end(body);
  } catch { res.writeHead(404,{'content-type':'text/plain'}).end('Not found'); }
}).listen(port,'0.0.0.0',()=>console.log(`Serving ${root} on 0.0.0.0:${port}`));
NODE
