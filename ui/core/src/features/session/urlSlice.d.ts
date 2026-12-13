// Public types preserved from the TypeScript API.
type UrlState = {
    url: string;
};
export declare const urlSlice: import("@reduxjs/toolkit").Slice<UrlState, {
    setUrl(state: import("@reduxjs/toolkit").WritableDraft<UrlState>, action: {
        payload: string;
    }): void;
}, "url", "url", {
    selectUrl(state: UrlState): string;
}>;
export declare const setUrl: import("@reduxjs/toolkit").ActionCreatorWithPayload<string, "url/setUrl">;
export declare const selectUrl: import("@reduxjs/toolkit").Selector<{
    url: UrlState;
}, string, []> & {
    unwrapped: (state: UrlState) => string;
};
export {};
