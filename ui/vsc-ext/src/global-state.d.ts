// Public types preserved from the TypeScript API.
import { WebviewApi } from "@moonclaw/core/lib/types.js";
import type * as comlink from "comlink";
import type * as vscode from "vscode";
type GlobalState = {
    context?: vscode.ExtensionContext;
    cwd?: string;
    webviewApi?: comlink.Remote<WebviewApi>;
};
export declare function get<K extends keyof GlobalState>(key: K): GlobalState[K];
export declare function set<K extends keyof GlobalState>(key: K, value: GlobalState[K]): void;
export {};
