// Public types preserved from the TypeScript API.
import type { ChatDynamicVariable, Status, TaskEvent, TaskOverview, Todo } from "@moonclaw/core/lib/types.js";
import { type PayloadAction } from "@reduxjs/toolkit";
import type { RootState } from "../../app/store";
type QueuedMessage = {
    id: string;
    content: string;
};
type Task = TaskOverview & {
    todos: Todo[];
    chatInput: string;
    inputQueue: QueuedMessage[];
    events: TaskEvent[];
    eventIds: Record<string, true>;
    webSearchEnabled: boolean;
    dynamicVariables: ChatDynamicVariable[];
};
export declare function defaultTask(params: TaskOverview): Task;
type TasksSliceState = {
    activeTask: string | undefined;
    tasks: Record<string, Task>;
};
export declare const tasksSlice: import("@reduxjs/toolkit").Slice<TasksSliceState, {
    setActiveTaskId(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: PayloadAction<string | undefined>): void;
    setStatusForTask(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: PayloadAction<{
        taskId: string;
        status: Status;
    }>): void;
    setTask(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: PayloadAction<TaskOverview>): void;
    setTasks(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: PayloadAction<TaskOverview[]>): void;
    setInputForTask(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: PayloadAction<{
        taskId: string;
        input: string;
    }>): void;
    toggleWebSearchForTask(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: PayloadAction<{
        taskId: string;
    }>): void;
    addToInputQueueForTask(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: PayloadAction<{
        taskId: string;
        message: QueuedMessage;
    }>): void;
    removeFromInputQueueForTask(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: PayloadAction<{
        taskId: string;
        id: string;
    }>): void;
    addDynamicVariablesForTask(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: PayloadAction<{
        taskId: string;
        variable: ChatDynamicVariable;
    }>): void;
    updateDynamicVariableRangesForTask(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: {
        payload: {
            taskId: string;
            newRanges: {
                start: number;
                end: number;
            }[];
        };
    }): void;
    pushEventForTask(state: import("@reduxjs/toolkit").WritableDraft<TasksSliceState>, action: PayloadAction<{
        taskId: string;
        event: TaskEvent;
    }>): void;
}, "tasks", "tasks", {
    selectTask(state: TasksSliceState, taskId: string): Task | undefined;
    selectTaskEvents(state: TasksSliceState, taskId: string): TaskEvent[] | undefined;
    selectActiveTaskId(state: TasksSliceState): string | undefined;
    selectTaskCwd(state: TasksSliceState, taskId: string): string | undefined;
    selectTaskTodos(state: TasksSliceState, taskId: string): Todo[] | undefined;
    selectTaskInput(state: TasksSliceState, taskId: string): string | undefined;
    selectConversationStatus(state: TasksSliceState, taskId: string): Status | undefined;
    selectInputQueue(state: TasksSliceState, taskId: string): QueuedMessage[] | undefined;
    selectWebSearchEnabledForTask(state: TasksSliceState, taskId: string): boolean | undefined;
    selectDynamicVariablesForTask(state: TasksSliceState, taskId: string): ChatDynamicVariable[] | undefined;
}>;
export declare const setTask: import("@reduxjs/toolkit").ActionCreatorWithPayload<TaskOverview, "tasks/setTask">, setTasks: import("@reduxjs/toolkit").ActionCreatorWithPayload<TaskOverview[], "tasks/setTasks">, setActiveTaskId: import("@reduxjs/toolkit").ActionCreatorWithOptionalPayload<string | undefined, "tasks/setActiveTaskId">, setInputForTask: import("@reduxjs/toolkit").ActionCreatorWithPayload<{
    taskId: string;
    input: string;
}, "tasks/setInputForTask">, setStatusForTask: import("@reduxjs/toolkit").ActionCreatorWithPayload<{
    taskId: string;
    status: Status;
}, "tasks/setStatusForTask">, addToInputQueueForTask: import("@reduxjs/toolkit").ActionCreatorWithPayload<{
    taskId: string;
    message: QueuedMessage;
}, "tasks/addToInputQueueForTask">, removeFromInputQueueForTask: import("@reduxjs/toolkit").ActionCreatorWithPayload<{
    taskId: string;
    id: string;
}, "tasks/removeFromInputQueueForTask">, pushEventForTask: import("@reduxjs/toolkit").ActionCreatorWithPayload<{
    taskId: string;
    event: TaskEvent;
}, "tasks/pushEventForTask">, toggleWebSearchForTask: import("@reduxjs/toolkit").ActionCreatorWithPayload<{
    taskId: string;
}, "tasks/toggleWebSearchForTask">, addDynamicVariablesForTask: import("@reduxjs/toolkit").ActionCreatorWithPayload<{
    taskId: string;
    variable: ChatDynamicVariable;
}, "tasks/addDynamicVariablesForTask">, updateDynamicVariableRangesForTask: import("@reduxjs/toolkit").ActionCreatorWithPayload<{
    taskId: string;
    newRanges: {
        start: number;
        end: number;
    }[];
}, "tasks/updateDynamicVariableRangesForTask">;
export declare const selectTask: import("@reduxjs/toolkit").Selector<{
    tasks: TasksSliceState;
}, Task | undefined, [taskId: string]> & {
    unwrapped: (state: TasksSliceState, taskId: string) => Task | undefined;
}, selectActiveTaskId: import("@reduxjs/toolkit").Selector<{
    tasks: TasksSliceState;
}, string | undefined, []> & {
    unwrapped: (state: TasksSliceState) => string | undefined;
}, selectTaskInput: import("@reduxjs/toolkit").Selector<{
    tasks: TasksSliceState;
}, string | undefined, [taskId: string]> & {
    unwrapped: (state: TasksSliceState, taskId: string) => string | undefined;
}, selectConversationStatus: import("@reduxjs/toolkit").Selector<{
    tasks: TasksSliceState;
}, Status | undefined, [taskId: string]> & {
    unwrapped: (state: TasksSliceState, taskId: string) => Status | undefined;
}, selectInputQueue: import("@reduxjs/toolkit").Selector<{
    tasks: TasksSliceState;
}, QueuedMessage[] | undefined, [taskId: string]> & {
    unwrapped: (state: TasksSliceState, taskId: string) => QueuedMessage[] | undefined;
}, selectTaskEvents: import("@reduxjs/toolkit").Selector<{
    tasks: TasksSliceState;
}, TaskEvent[] | undefined, [taskId: string]> & {
    unwrapped: (state: TasksSliceState, taskId: string) => TaskEvent[] | undefined;
}, selectTaskTodos: import("@reduxjs/toolkit").Selector<{
    tasks: TasksSliceState;
}, Todo[] | undefined, [taskId: string]> & {
    unwrapped: (state: TasksSliceState, taskId: string) => Todo[] | undefined;
}, selectTaskCwd: import("@reduxjs/toolkit").Selector<{
    tasks: TasksSliceState;
}, string | undefined, [taskId: string]> & {
    unwrapped: (state: TasksSliceState, taskId: string) => string | undefined;
}, selectWebSearchEnabledForTask: import("@reduxjs/toolkit").Selector<{
    tasks: TasksSliceState;
}, boolean | undefined, [taskId: string]> & {
    unwrapped: (state: TasksSliceState, taskId: string) => boolean | undefined;
}, selectDynamicVariablesForTask: import("@reduxjs/toolkit").Selector<{
    tasks: TasksSliceState;
}, ChatDynamicVariable[] | undefined, [taskId: string]> & {
    unwrapped: (state: TasksSliceState, taskId: string) => ChatDynamicVariable[] | undefined;
};
export declare const selectTasks: ((state: {
    tasks: TasksSliceState;
    home: {
        input: string;
        cwd?: string;
        webSearchEnabled: boolean;
        dynamicVariables: ChatDynamicVariable[];
    };
    url: {
        url: string;
    };
    api: import("@reduxjs/toolkit/query").CombinedState<{
        task: import("@reduxjs/toolkit/query").QueryDefinition<string, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: TaskOverview;
        }, "api", unknown>;
        newTask: import("@reduxjs/toolkit/query").MutationDefinition<{
            message: string;
            cwd?: string;
            web_search: boolean;
        }, import("@reduxjs/toolkit/query").BaseQueryFn<string | import("@reduxjs/toolkit/query").FetchArgs, unknown, import("@reduxjs/toolkit/query").FetchBaseQueryError>, "Tasks", {
            task: TaskOverview;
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
}) => Task[]) & {
    clearCache: () => void;
    resultsCount: () => number;
    resetResultsCount: () => void;
} & {
    resultFunc: (resultFuncArgs_0: Record<string, Task>) => Task[];
    memoizedResultFunc: ((resultFuncArgs_0: Record<string, Task>) => Task[]) & {
        clearCache: () => void;
        resultsCount: () => number;
        resetResultsCount: () => void;
    };
    lastResult: () => Task[];
    dependencies: [(state: RootState) => Record<string, Task>];
    recomputations: () => number;
    resetRecomputations: () => void;
    dependencyRecomputations: () => number;
    resetDependencyRecomputations: () => void;
} & {
    memoize: typeof import("@reduxjs/toolkit").weakMapMemoize;
    argsMemoize: typeof import("@reduxjs/toolkit").weakMapMemoize;
};
export {};
