// Public types preserved from the TypeScript API.
import * as vscode from "vscode";
import { DaemonService } from "./daemon-service";
export declare class MoonBitAgentViewProvider implements vscode.WebviewViewProvider {
    static readonly viewType = "moonbit-agent.view";
    private _context;
    private _daemonService;
    private _taskId;
    private _cwd;
    private _view;
    private static _instance;
    static instance(cwd: string): Promise<MoonBitAgentViewProvider>;
    constructor(context: vscode.ExtensionContext, daemonService: DaemonService, cwd: string | undefined, taskId: string | undefined);
    private _getHtmlForWebview;
    resolveWebviewView(webviewView: vscode.WebviewView, _context: vscode.WebviewViewResolveContext, _token: vscode.CancellationToken): Thenable<void> | void;
}
