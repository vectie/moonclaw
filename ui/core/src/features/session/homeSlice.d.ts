// Public types preserved from the TypeScript API.
import type { ChatDynamicVariable } from "../../lib/types";
type HomeState = {
    input: string;
    cwd?: string;
    webSearchEnabled: boolean;
    dynamicVariables: ChatDynamicVariable[];
};
export declare const initialState: HomeState;
export declare const homeSlice: import("@reduxjs/toolkit").Slice<HomeState, {
    setInput(state: import("@reduxjs/toolkit").WritableDraft<HomeState>, action: {
        payload: string;
    }): void;
    setCwd(state: import("@reduxjs/toolkit").WritableDraft<HomeState>, action: {
        payload: string | undefined;
    }): void;
    toggleWebSearchEnabled(state: import("@reduxjs/toolkit").WritableDraft<HomeState>): void;
    addDynamicVariable(state: import("@reduxjs/toolkit").WritableDraft<HomeState>, action: {
        payload: ChatDynamicVariable;
    }): void;
    updateDynamicVariableRanges(state: import("@reduxjs/toolkit").WritableDraft<HomeState>, action: {
        payload: {
            start: number;
            end: number;
        }[];
    }): void;
}, "home", "home", {
    selectInput(state: HomeState): string;
    selectCwd(state: HomeState): string | undefined;
    selectWebSearchEnabled(state: HomeState): boolean;
    selectDynamicVariables(state: HomeState): ChatDynamicVariable[];
}>;
export declare const setInput: import("@reduxjs/toolkit").ActionCreatorWithPayload<string, "home/setInput">, setCwd: import("@reduxjs/toolkit").ActionCreatorWithOptionalPayload<string | undefined, "home/setCwd">, toggleWebSearchEnabled: import("@reduxjs/toolkit").ActionCreatorWithoutPayload<"home/toggleWebSearchEnabled">, addDynamicVariable: import("@reduxjs/toolkit").ActionCreatorWithPayload<ChatDynamicVariable, "home/addDynamicVariable">, updateDynamicVariableRanges: import("@reduxjs/toolkit").ActionCreatorWithPayload<{
    start: number;
    end: number;
}[], "home/updateDynamicVariableRanges">;
export declare const selectInput: import("@reduxjs/toolkit").Selector<{
    home: HomeState;
}, string, []> & {
    unwrapped: (state: HomeState) => string;
}, selectCwd: import("@reduxjs/toolkit").Selector<{
    home: HomeState;
}, string | undefined, []> & {
    unwrapped: (state: HomeState) => string | undefined;
}, selectWebSearchEnabled: import("@reduxjs/toolkit").Selector<{
    home: HomeState;
}, boolean, []> & {
    unwrapped: (state: HomeState) => boolean;
}, selectDynamicVariables: import("@reduxjs/toolkit").Selector<{
    home: HomeState;
}, ChatDynamicVariable[], []> & {
    unwrapped: (state: HomeState) => ChatDynamicVariable[];
};
export {};
