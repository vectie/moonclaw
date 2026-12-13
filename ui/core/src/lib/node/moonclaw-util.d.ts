// Public types preserved from the TypeScript API.
import type { ResultTuple } from "../types";
export declare function getApi(workspaceRoot: string): Promise<ResultTuple<string>>;
export declare function shutdown(workspaceRoot: string): Promise<ResultTuple<undefined>>;
