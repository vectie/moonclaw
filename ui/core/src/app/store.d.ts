// Public types preserved from the TypeScript API.
import type { Action, ThunkAction } from "@reduxjs/toolkit";
declare const rootReducer: import("@reduxjs/toolkit").CombinedSliceReducer<{
    tasks: {
        activeTask: string | undefined;
        tasks: Record<string, import("../lib/types").TaskOverview & {
            todos: import("../lib/types").Todo[];
            chatInput: string;
            inputQueue: {
                id: string;
                content: string;
            }[];
            events: import("../lib/types").TaskEvent[];
            eventIds: Record<string, true>;
            webSearchEnabled: boolean;
            dynamicVariables: import("../lib/types").ChatDynamicVariable[];
        }>;
    };
    home: {
        input: string;
        cwd?: string;
        webSearchEnabled: boolean;
        dynamicVariables: import("../lib/types").ChatDynamicVariable[];
    };
    url: {
        url: string;
    };
    api: import("@reduxjs/toolkit/query").CombinedState<{
        task: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: import("../lib/types").TaskOverview;
        }, "api", unknown>;
        newTask: import("@reduxjs/toolkit/query").MutationDefinition<{
            message: string;
            cwd?: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: import("../lib/types").TaskOverview;
        }, "api", unknown>;
        postMessage: import("@reduxjs/toolkit/query").MutationDefinition<{
            taskId: string;
            content: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            id: string;
            queued: boolean;
        }, "api", unknown>;
        postCancel: import("@reduxjs/toolkit/query").MutationDefinition<{
            taskId: string;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", null, "api", unknown>;
        events: import("@reduxjs/toolkit/query").QueryDefinition<void, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
        taskEvents: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
    }, "Tasks", "api">;
}, {
    tasks: {
        activeTask: string | undefined;
        tasks: Record<string, import("../lib/types").TaskOverview & {
            todos: import("../lib/types").Todo[];
            chatInput: string;
            inputQueue: {
                id: string;
                content: string;
            }[];
            events: import("../lib/types").TaskEvent[];
            eventIds: Record<string, true>;
            webSearchEnabled: boolean;
            dynamicVariables: import("../lib/types").ChatDynamicVariable[];
        }>;
    };
    home: {
        input: string;
        cwd?: string;
        webSearchEnabled: boolean;
        dynamicVariables: import("../lib/types").ChatDynamicVariable[];
    };
    url: {
        url: string;
    };
    api: import("@reduxjs/toolkit/query").CombinedState<{
        task: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: import("../lib/types").TaskOverview;
        }, "api", unknown>;
        newTask: import("@reduxjs/toolkit/query").MutationDefinition<{
            message: string;
            cwd?: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: import("../lib/types").TaskOverview;
        }, "api", unknown>;
        postMessage: import("@reduxjs/toolkit/query").MutationDefinition<{
            taskId: string;
            content: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            id: string;
            queued: boolean;
        }, "api", unknown>;
        postCancel: import("@reduxjs/toolkit/query").MutationDefinition<{
            taskId: string;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", null, "api", unknown>;
        events: import("@reduxjs/toolkit/query").QueryDefinition<void, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
        taskEvents: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
    }, "Tasks", "api">;
}, Partial<{
    tasks: {
        activeTask: string | undefined;
        tasks: Record<string, import("../lib/types").TaskOverview & {
            todos: import("../lib/types").Todo[];
            chatInput: string;
            inputQueue: {
                id: string;
                content: string;
            }[];
            events: import("../lib/types").TaskEvent[];
            eventIds: Record<string, true>;
            webSearchEnabled: boolean;
            dynamicVariables: import("../lib/types").ChatDynamicVariable[];
        }>;
    };
    home: {
        input: string;
        cwd?: string;
        webSearchEnabled: boolean;
        dynamicVariables: import("../lib/types").ChatDynamicVariable[];
    };
    url: {
        url: string;
    };
    api: import("@reduxjs/toolkit/query").CombinedState<{
        task: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: import("../lib/types").TaskOverview;
        }, "api", unknown>;
        newTask: import("@reduxjs/toolkit/query").MutationDefinition<{
            message: string;
            cwd?: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: import("../lib/types").TaskOverview;
        }, "api", unknown>;
        postMessage: import("@reduxjs/toolkit/query").MutationDefinition<{
            taskId: string;
            content: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            id: string;
            queued: boolean;
        }, "api", unknown>;
        postCancel: import("@reduxjs/toolkit/query").MutationDefinition<{
            taskId: string;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", null, "api", unknown>;
        events: import("@reduxjs/toolkit/query").QueryDefinition<void, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
        taskEvents: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
    }, "Tasks", "api">;
}>>;
export type RootState = ReturnType<typeof rootReducer>;
export declare const makeStore: (preloadedState?: Partial<RootState>) => import("@reduxjs/toolkit").EnhancedStore<{
    tasks: {
        activeTask: string | undefined;
        tasks: Record<string, import("../lib/types").TaskOverview & {
            todos: import("../lib/types").Todo[];
            chatInput: string;
            inputQueue: {
                id: string;
                content: string;
            }[];
            events: import("../lib/types").TaskEvent[];
            eventIds: Record<string, true>;
            webSearchEnabled: boolean;
            dynamicVariables: import("../lib/types").ChatDynamicVariable[];
        }>;
    };
    home: {
        input: string;
        cwd?: string;
        webSearchEnabled: boolean;
        dynamicVariables: import("../lib/types").ChatDynamicVariable[];
    };
    url: {
        url: string;
    };
    api: import("@reduxjs/toolkit/query").CombinedState<{
        task: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: import("../lib/types").TaskOverview;
        }, "api", unknown>;
        newTask: import("@reduxjs/toolkit/query").MutationDefinition<{
            message: string;
            cwd?: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: import("../lib/types").TaskOverview;
        }, "api", unknown>;
        postMessage: import("@reduxjs/toolkit/query").MutationDefinition<{
            taskId: string;
            content: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            id: string;
            queued: boolean;
        }, "api", unknown>;
        postCancel: import("@reduxjs/toolkit/query").MutationDefinition<{
            taskId: string;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", null, "api", unknown>;
        events: import("@reduxjs/toolkit/query").QueryDefinition<void, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
        taskEvents: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
    }, "Tasks", "api">;
}, import("@reduxjs/toolkit").UnknownAction, import("@reduxjs/toolkit").Tuple<[import("@reduxjs/toolkit").StoreEnhancer<{
    dispatch: import("@reduxjs/toolkit").ThunkDispatch<{
        tasks: {
            activeTask: string | undefined;
            tasks: Record<string, import("../lib/types").TaskOverview & {
                todos: import("../lib/types").Todo[];
                chatInput: string;
                inputQueue: {
                    id: string;
                    content: string;
                }[];
                events: import("../lib/types").TaskEvent[];
                eventIds: Record<string, true>;
                webSearchEnabled: boolean;
                dynamicVariables: import("../lib/types").ChatDynamicVariable[];
            }>;
        };
        home: {
            input: string;
            cwd?: string;
            webSearchEnabled: boolean;
            dynamicVariables: import("../lib/types").ChatDynamicVariable[];
        };
        url: {
            url: string;
        };
        api: import("@reduxjs/toolkit/query").CombinedState<{
            task: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
                task: import("../lib/types").TaskOverview;
            }, "api", unknown>;
            newTask: import("@reduxjs/toolkit/query").MutationDefinition<{
                message: string;
                cwd?: string;
                web_search: boolean;
            }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
                task: import("../lib/types").TaskOverview;
            }, "api", unknown>;
            postMessage: import("@reduxjs/toolkit/query").MutationDefinition<{
                taskId: string;
                content: string;
                web_search: boolean;
            }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
                id: string;
                queued: boolean;
            }, "api", unknown>;
            postCancel: import("@reduxjs/toolkit/query").MutationDefinition<{
                taskId: string;
            }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", null, "api", unknown>;
            events: import("@reduxjs/toolkit/query").QueryDefinition<void, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
            taskEvents: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
        }, "Tasks", "api">;
    }, undefined, import("@reduxjs/toolkit").UnknownAction>;
}>, import("@reduxjs/toolkit").StoreEnhancer]>>;
export declare const store: import("@reduxjs/toolkit").EnhancedStore<{
    tasks: {
        activeTask: string | undefined;
        tasks: Record<string, import("../lib/types").TaskOverview & {
            todos: import("../lib/types").Todo[];
            chatInput: string;
            inputQueue: {
                id: string;
                content: string;
            }[];
            events: import("../lib/types").TaskEvent[];
            eventIds: Record<string, true>;
            webSearchEnabled: boolean;
            dynamicVariables: import("../lib/types").ChatDynamicVariable[];
        }>;
    };
    home: {
        input: string;
        cwd?: string;
        webSearchEnabled: boolean;
        dynamicVariables: import("../lib/types").ChatDynamicVariable[];
    };
    url: {
        url: string;
    };
    api: import("@reduxjs/toolkit/query").CombinedState<{
        task: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: import("../lib/types").TaskOverview;
        }, "api", unknown>;
        newTask: import("@reduxjs/toolkit/query").MutationDefinition<{
            message: string;
            cwd?: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: import("../lib/types").TaskOverview;
        }, "api", unknown>;
        postMessage: import("@reduxjs/toolkit/query").MutationDefinition<{
            taskId: string;
            content: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            id: string;
            queued: boolean;
        }, "api", unknown>;
        postCancel: import("@reduxjs/toolkit/query").MutationDefinition<{
            taskId: string;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", null, "api", unknown>;
        events: import("@reduxjs/toolkit/query").QueryDefinition<void, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
        taskEvents: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
    }, "Tasks", "api">;
}, import("@reduxjs/toolkit").UnknownAction, import("@reduxjs/toolkit").Tuple<[import("@reduxjs/toolkit").StoreEnhancer<{
    dispatch: import("@reduxjs/toolkit").ThunkDispatch<{
        tasks: {
            activeTask: string | undefined;
            tasks: Record<string, import("../lib/types").TaskOverview & {
                todos: import("../lib/types").Todo[];
                chatInput: string;
                inputQueue: {
                    id: string;
                    content: string;
                }[];
                events: import("../lib/types").TaskEvent[];
                eventIds: Record<string, true>;
                webSearchEnabled: boolean;
                dynamicVariables: import("../lib/types").ChatDynamicVariable[];
            }>;
        };
        home: {
            input: string;
            cwd?: string;
            webSearchEnabled: boolean;
            dynamicVariables: import("../lib/types").ChatDynamicVariable[];
        };
        url: {
            url: string;
        };
        api: import("@reduxjs/toolkit/query").CombinedState<{
            task: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
                task: import("../lib/types").TaskOverview;
            }, "api", unknown>;
            newTask: import("@reduxjs/toolkit/query").MutationDefinition<{
                message: string;
                cwd?: string;
                web_search: boolean;
            }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
                task: import("../lib/types").TaskOverview;
            }, "api", unknown>;
            postMessage: import("@reduxjs/toolkit/query").MutationDefinition<{
                taskId: string;
                content: string;
                web_search: boolean;
            }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
                id: string;
                queued: boolean;
            }, "api", unknown>;
            postCancel: import("@reduxjs/toolkit/query").MutationDefinition<{
                taskId: string;
            }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", null, "api", unknown>;
            events: import("@reduxjs/toolkit/query").QueryDefinition<void, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
            taskEvents: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", undefined, "api", unknown>;
        }, "Tasks", "api">;
    }, undefined, import("@reduxjs/toolkit").UnknownAction>;
}>, import("@reduxjs/toolkit").StoreEnhancer]>>;
export type AppStore = typeof store;
export type AppDispatch = AppStore["dispatch"];
export type AppThunk<ThunkReturnType = void> = ThunkAction<ThunkReturnType, RootState, unknown, Action>;
export {};
