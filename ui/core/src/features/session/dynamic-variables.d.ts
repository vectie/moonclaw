// Public types preserved from the TypeScript API.
import type { ChatDynamicVariable } from "../../lib/types";
type HasDynamicVariables = {
    dynamicVariables: ChatDynamicVariable[];
};
export declare function get<T extends HasDynamicVariables>(obj: T): ChatDynamicVariable[];
export declare function add<T extends HasDynamicVariables>(obj: T, variable: ChatDynamicVariable): void;
export declare function updateRanges<T extends HasDynamicVariables>(obj: T, newRanges: {
    start: number;
    end: number;
}[]): void;
export {};
