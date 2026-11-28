"""Small protocol fixture for actual Neovim attach/detach and capability tests."""
import json, sys
while True:
    headers = {}
    while True:
        line = sys.stdin.buffer.readline()
        if not line:
            sys.exit(0)
        if line == b'\r\n':
            break
        key, value = line.decode().split(':', 1)
        headers[key.lower()] = value.strip()
    msg = json.loads(sys.stdin.buffer.read(int(headers['content-length'])))
    if msg.get('method') == 'exit':
        break
    if 'id' not in msg:
        continue
    result = None
    if msg['method'] == 'initialize':
        result = {'capabilities': {'textDocumentSync': 1, 'hoverProvider': True,
            'definitionProvider': True, 'renameProvider': True,
            'documentSymbolProvider': True, 'workspaceSymbolProvider': True},
            'serverInfo': {'name': 'configuration-test-fixture', 'version': '1'}}
    elif msg['method'] in ('textDocument/documentSymbol', 'workspace/symbol'):
        result = []
    elif msg['method'] == 'textDocument/hover':
        result = {'contents': {'kind': 'markdown', 'value': 'Fixture symbol'}}
    body = json.dumps({'jsonrpc': '2.0', 'id': msg['id'], 'result': result}).encode()
    sys.stdout.buffer.write(f'Content-Length: {len(body)}\r\n\r\n'.encode() + body)
    sys.stdout.buffer.flush()
