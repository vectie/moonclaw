// Public types preserved from the TypeScript API.
export declare const useAppDispatch: import("react-redux").UseDispatch<import("@reduxjs/toolkit").ThunkDispatch<{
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
}, undefined, import("@reduxjs/toolkit").UnknownAction> & import("@reduxjs/toolkit").Dispatch<import("@reduxjs/toolkit").UnknownAction>>;
export declare const useAppSelector: import("react-redux").UseSelector<{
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
}>;
