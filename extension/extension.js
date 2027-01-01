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

let proc = null;
let panel = null;
let baseUrl = null;
let output = null;

/** Screen names from lib/preview/preview_registry.dart (manual register). */
function readScreens(root) {
  const file = path.join(root, 'lib', 'preview', 'preview_registry.dart');
  try {
    const text = fs.readFileSync(file, 'utf8');
    const names = [];
    const re = /PreviewEntry\(\s*'([^']+)'/g;
    let m;
    while ((m = re.exec(text)) !== null) names.push(m[1]);
    return names;
  } catch (_) {
    return [];
  }
}

function html(screens) {
  const items = screens
    .map((s) => `<button class="screen" data-name="${s.replace(/"/g, '&quot;')}">${s}</button>`)
    .join('');
  return `<!DOCTYPE html><html><head><meta charset="utf-8">
<style>
body{font-family:var(--vscode-font-family);color:var(--vscode-foreground);
margin:0;display:flex;height:100vh}
#side{width:200px;padding:12px;border-right:1px solid var(--vscode-panel-border);
overflow:auto;flex:none}
#side h3{margin:0 0 8px;font-size:13px}
.screen{display:block;width:100%;text-align:left;margin:4px 0;padding:6px 8px;
background:var(--vscode-button-secondaryBackground);
color:var(--vscode-button-secondaryForeground);border:0;border-radius:4px;cursor:pointer}
.screen:hover{background:var(--vscode-button-secondaryHoverBackground)}
#main{flex:1;display:flex;flex-direction:column}
#bar{padding:8px 12px;border-bottom:1px solid var(--vscode-panel-border);
display:flex;gap:8px;align-items:center}
#status{opacity:.8;font-size:12px}
iframe{flex:1;border:0;width:100%}
button.action{padding:4px 10px;border:0;border-radius:4px;cursor:pointer;
background:var(--vscode-button-background);color:var(--vscode-button-foreground)}
.note{font-size:11px;opacity:.75;margin-top:12px;line-height:1.5}
</style></head><body>
<div id="side"><h3>Screens (manual register)</h3><div id="screens">${items || '<p>No screens found in lib/preview/preview_registry.dart</p>'}</div>
<p class="note">Preview only — not an emulator. Native plugins need mocks.
Final test on a real phone. Saving a Dart file refreshes the preview.</p></div>
<div id="main"><div id="bar"><button class="action" id="refresh">Refresh</button>
<span id="status">Starting Flutter web server… first start can take a while.</span></div>
<iframe id="frame"></iframe></div>
<script>
const vscode = acquireVsCodeApi();
let current = '';
function load(name){
  current = name || current;
  vscode.postMessage({type:'load', screen: current});
}
document.querySelectorAll('.screen').forEach(b =>
  b.addEventListener('click', () => load(b.dataset.name)));
document.getElementById('refresh').addEventListener('click', () => load());
window.addEventListener('message', e => {
  const msg = e.data;
  if (msg.type === 'url') {
    document.getElementById('frame').src = msg.url;
    document.getElementById('status').textContent = msg.url;
  }
  if (msg.type === 'refresh') load();
  if (msg.type === 'status') {
    document.getElementById('status').textContent = msg.text;
  }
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
  if (!fs.existsSync(path.join(root, entrypoint))) {
    vscode.window.showErrorMessage(
      `Flutter UI Peek: ${entrypoint} not found. Copy lib/main_preview.dart and ` +
      'lib/preview/preview_registry.dart from github.com/hidecard/flutter-ui-peek, ' +
      'register your screens, then try again.');
    return;
  }

  if (!panel) {
    panel = vscode.window.createWebviewPanel(
      'flutterUiPeek', 'Flutter UI Peek', vscode.ViewColumn.Beside,
      { enableScripts: true, retainContextWhenHidden: true });
    panel.onDidDispose(() => { panel = null; stop(); });
    panel.webview.onDidReceiveMessage((msg) => {
      if (msg.type === 'load' && baseUrl && panel) {
        const q = msg.screen ? `?screen=${encodeURIComponent(msg.screen)}` : '';
        panel.webview.postMessage({ type: 'url', url: `${baseUrl}/${q}` });
      }
    });
  }
  panel.webview.html = html(readScreens(root));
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

function activate(context) {
  context.subscriptions.push(
    vscode.commands.registerCommand('flutterUiPeek.open', open),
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

module.exports = { activate, deactivate, readScreens };
