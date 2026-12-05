const vscode = require('vscode');

exports.activate = ctx => {
  ctx.subscriptions.push(vscode.window.registerUriHandler({
    handleUri(uri) {
      const url = uri.query.replace(/^url=/, '');
      if (!/^http:\/\/(127\.0\.0\.1|localhost)(:\d+)?(\/|$)/.test(url)) {
        vscode.window.showWarningMessage('navegador-integrado: URL recusada (só 127.0.0.1/localhost): ' + url);
        return;
      }
      vscode.commands.executeCommand('simpleBrowser.show', url);
    }
  }));
};

exports.deactivate = () => {};
