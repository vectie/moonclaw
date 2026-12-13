/* eslint-disable @typescript-eslint/no-explicit-any -- Preserve the variadic callback and generic query signatures emitted by tsc. */
// Public types preserved from the TypeScript API.
import type * as monaco from "monaco-editor-core";
type Handler = (...args: any[]) => any;
export declare function registerCommand(id: string, callback: Handler): monaco.IDisposable;
export declare function executeCommand(id: string, ...args: any[]): any;
export {};
