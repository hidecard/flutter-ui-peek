// Flutter UI Peek — VS Code extension (M1b).
// Starts `flutter run -d web-server -t lib/main_preview.dart`,
// shows it in a webview phone frame beside your code, lists the
// manually registered screens, and refreshes on Dart file save.
// No emulator. Native-plugin screens need mocks; final testing
// stays on a real phone.
const vscode = require('vscode');
const { spawn } = require('child_process');
const fs = require('fs');
const path = require('path');
const TEMPLATES = require('./templates');

let proc = null;
let panel = null;
let baseUrl = null;
let output = null;

/** Screen names from lib/preview/preview_registry.dart (manual register). */
function readScreens(root) {
  const file = path.join(root, 'lib', 'preview', 'preview_registry.dart');
  try {
    // Ignore commented-out entries.
    const text = fs.readFileSync(file, 'utf8')
      .split('\n').filter((l) => !l.trim().startsWith('//')).join('\n');
    const names = [];
    const re = /PreviewEntry\(\s*'([^']+)'/g;
    let m;
    while ((m = re.exec(text)) !== null) names.push(m[1]);
    return names;
  } catch (_) {
    return [];
  }
}

function html() {
  return `<!DOCTYPE html><html><head><meta charset="utf-8">
<style>
body{font-family:var(--vscode-font-family);color:var(--vscode-foreground);
margin:0;display:flex;flex-direction:column;height:100vh}
#bar{padding:6px 12px;border-bottom:1px solid var(--vscode-panel-border);
display:flex;gap:8px;align-items:center}
#status{opacity:.8;font-size:12px}
iframe{flex:1;border:0;width:100%}
button.action{padding:4px 10px;border:0;border-radius:4px;cursor:pointer;
background:var(--vscode-button-background);color:var(--vscode-button-foreground)}
</style></head><body>
<div id="bar"><button class="action" id="refresh">Refresh</button>
<span id="status">Starting… first start can take ~40s.</span></div>
<iframe id="frame"></iframe>
<script>
const vscode = acquireVsCodeApi();
function load(){ vscode.postMessage({type:'load'}); }
document.getElementById('refresh').addEventListener('click', load);
window.addEventListener('message', e => {
  const msg = e.data;
  if (msg.type === 'url') {
    document.getElementById('frame').src = msg.url;
    document.getElementById('status').textContent = 'Preview only — save a Dart file to refresh. Final test on a real phone.';
  }
  if (msg.type === 'refresh') load();
  if (msg.type === 'status') document.getElementById('status').textContent = msg.text;
});
</script></body></html>`;
}

function stop() {
  if (proc) {
    try { proc.stdin.write('q'); } catch (_) {}
    const p = proc;
    setTimeout(() => { try { p.kill(); } catch (_) {} }, 3000);
    proc = null;
  }
  baseUrl = null;
}

async function open() {
  const folders = vscode.workspace.workspaceFolders;
  if (!folders || !folders.length) {
    vscode.window.showErrorMessage('Flutter UI Peek: open a Flutter project folder first.');
    return;
  }
  const root = folders[0].uri.fsPath;
  const cfg = vscode.workspace.getConfiguration('flutterUiPeek');
  const entrypoint = cfg.get('entrypoint') || 'lib/main_preview.dart';
  // One command does everything: generate preview files if missing
  // (never overwrites), register App (main.dart), create web/ if absent.
  if (!fs.existsSync(path.join(root, 'pubspec.yaml'))) {
    vscode.window.showErrorMessage('Flutter UI Peek: no pubspec.yaml here — open your Flutter project root.');
    return;
  }
  if (!fs.existsSync(path.join(root, entrypoint))) {
    const { written } = setupFiles(root);
    vscode.window.showInformationMessage(
      `Flutter UI Peek: created ${written.join(', ')}. Your app (main.dart) is registered first.`);
  }
  const flutterBin = cfg.get('flutterPath') || 'flutter';
  if (!fs.existsSync(path.join(root, 'web'))) {
    vscode.window.showInformationMessage('Flutter UI Peek: creating web/ folder…');
    await new Promise((resolve) => {
      const c = spawn(flutterBin, ['create', '--platforms=web', '.'],
        { cwd: root, shell: process.platform === 'win32' });
      c.on('exit', resolve); c.on('error', resolve);
    });
  }

  if (!panel) {
    panel = vscode.window.createWebviewPanel(
      'flutterUiPeek', 'Flutter UI Peek', vscode.ViewColumn.Beside,
      { enableScripts: true, retainContextWhenHidden: true });
    panel.onDidDispose(() => { panel = null; stop(); });
    panel.webview.onDidReceiveMessage((msg) => {
      if (msg.type === 'load' && baseUrl && panel) {
        panel.webview.postMessage({ type: 'url', url: `${baseUrl}/` });
      }
    });
  }
  panel.webview.html = html();
  panel.reveal(vscode.ViewColumn.Beside);

  if (proc && baseUrl) {
    panel.webview.postMessage({ type: 'url', url: `${baseUrl}/` });
    return;
  }

  stop();
  const flutter = cfg.get('flutterPath') || 'flutter';
  const port = cfg.get('port') || 0;
  output = output || vscode.window.createOutputChannel('Flutter UI Peek');
  output.show(true);
  proc = spawn(flutter,
    ['run', '-d', 'web-server', '-t', entrypoint, '--web-port', String(port)],
    { cwd: root, shell: process.platform === 'win32' });

  const startedAt = Date.now();
  const tick = setInterval(() => {
    if (baseUrl || !panel) { clearInterval(tick); return; }
    const secs = Math.round((Date.now() - startedAt) / 1000);
    panel.webview.postMessage({ type: 'status',
      text: `Starting Flutter web server… ${secs}s (first start compiles Flutter Web and can take ~40s; later reloads are fast).` });
  }, 1000);
  let buf = '';
  const onData = (data) => {
    const text = data.toString();
    output.append(text);
    buf += text;
    const m = buf.match(/https?:\/\/localhost:\d+/);
    if (m && !baseUrl) {
      baseUrl = m[0];
      if (panel) panel.webview.postMessage({ type: 'url', url: `${baseUrl}/` });
    }
    if (/Page requires refresh|Reloaded application/.test(text) && panel) {
      panel.webview.postMessage({ type: 'refresh' });
    }
  };
  proc.stdout.on('data', onData);
  proc.stderr.on('data', onData);
  proc.on('exit', (code) => {
    proc = null;
    baseUrl = null;
    if (panel) {
      panel.webview.postMessage({
        type: 'status',
        text: `Flutter web server stopped (exit ${code}). Run "Flutter UI Peek: Open Preview" again. See Output > Flutter UI Peek.`,
      });
    }
  });
}

/** Write preview files that do not exist yet. Never overwrites. */
function detectAppClass(root) {
  try {
    const main = fs.readFileSync(path.join(root, 'lib', 'main.dart'), 'utf8');
    const run = main.match(/runApp\(\s*(?:const\s+)?([A-Z][A-Za-z0-9_]*)\s*\(/);
    if (run) return run[1];
    const cls = main.match(/class\s+([A-Z][A-Za-z0-9_]*)\s+extends\s+StatelessWidget/);
    return cls ? cls[1] : null;
  } catch (_) { return null; }
}

function setupFiles(root) {
  const written = [];
  const skipped = [];
  const appClass = detectAppClass(root);
  for (const [rel, raw] of Object.entries(TEMPLATES)) {
    let content = raw;
    if (rel === 'lib/preview/preview_registry.dart' && appClass) {
      content = content
        .replace("import 'package:flutter/material.dart';",
          "import 'package:flutter/material.dart';\n\nimport '../main.dart';")
        .replace("const previewRegistry = <PreviewEntry>[",
          "const previewRegistry = <PreviewEntry>[\n  PreviewEntry('App (main.dart)', _app),")
        .replace("// TODO: replace",
          `Widget _app(BuildContext context) => const ${appClass}();\n\n// TODO: replace`);
    }
    const dest = path.join(root, rel);
    if (fs.existsSync(dest)) { skipped.push(rel); continue; }
    fs.mkdirSync(path.dirname(dest), { recursive: true });
    fs.writeFileSync(dest, content);
    written.push(rel);
  }
  return { written, skipped };
}

async function setup() {
  const folders = vscode.workspace.workspaceFolders;
  if (!folders || !folders.length) {
    vscode.window.showErrorMessage('Flutter UI Peek: open a Flutter project folder first.');
    return;
  }
  const root = folders[0].uri.fsPath;
  if (!fs.existsSync(path.join(root, 'pubspec.yaml'))) {
    vscode.window.showErrorMessage('Flutter UI Peek: no pubspec.yaml here — open your Flutter project root.');
    return;
  }
  const { written, skipped } = setupFiles(root);
  const noWeb = !fs.existsSync(path.join(root, 'web'));
  const msg =
    (written.length ? `Created ${written.join(', ')}. ` : 'Nothing created. ') +
    (skipped.length ? `Kept existing ${skipped.join(', ')}. ` : '') +
    'Register your screens in lib/preview/preview_registry.dart, then run "Flutter UI Peek: Open Preview".' +
    (noWeb ? ' This project has no web/ folder yet: run flutter create --platforms=web .' : '');
  vscode.window.showInformationMessage(msg);
  const reg = path.join(root, 'lib', 'preview', 'preview_registry.dart');
  if (fs.existsSync(reg)) {
    const doc = await vscode.workspace.openTextDocument(reg);
    await vscode.window.showTextDocument(doc);
  }
}

function activate(context) {
  // Live Server style: one-click status bar button.
  const bar = vscode.window.createStatusBarItem(vscode.StatusBarAlignment.Right, 100);
  bar.text = '$(phone) Peek';
  bar.tooltip = 'Flutter UI Peek: Open Preview';
  bar.command = 'flutterUiPeek.open';
  bar.show();
  context.subscriptions.push(bar);
  const cfg = vscode.workspace.getConfiguration('flutterUiPeek');
  if (cfg.get('autoOpen')) open();
  context.subscriptions.push(
    vscode.commands.registerCommand('flutterUiPeek.open', open),
    vscode.commands.registerCommand('flutterUiPeek.setup', setup),
    vscode.commands.registerCommand('flutterUiPeek.stop', () => {
      stop();
      if (panel) panel.webview.postMessage({ type: 'status', text: 'Preview server stopped.' });
    }),
    // Save a Dart file -> ask Flutter to reload -> webview refreshes.
    // Web-server mode needs a page refresh; the extension does it for you.
    vscode.workspace.onDidSaveTextDocument((doc) => {
      if (!proc || !doc.fileName.endsWith('.dart')) return;
      try { proc.stdin.write('r'); } catch (_) {}
      if (panel) {
        setTimeout(() => panel && panel.webview.postMessage({ type: 'refresh' }), 1200);
      }
    }),
  );
}

function deactivate() { stop(); }

module.exports = { activate, deactivate, readScreens, setupFiles, detectAppClass };
