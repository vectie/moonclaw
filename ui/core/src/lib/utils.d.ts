// Public types preserved from the TypeScript API.
import { type ClassValue } from "clsx";
import type { ChatDynamicVariable, ResultTuple } from "./types";
export declare function cn(...inputs: ClassValue[]): string;
export declare function base(path: string): string | undefined;
export declare function jsonParseSafe<T>(str: string): ResultTuple<T>;
export declare function composeMessage(input: string, dynamicVariables: ChatDynamicVariable[]): string;
