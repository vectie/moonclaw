// Public types preserved from the TypeScript API.
import type { ChatStatus } from "ai";
import type { ChatDynamicVariable } from "../lib/types";
export interface TaskPromptInputHandle {
    clear: () => void;
    focus: () => void;
}
interface TaskPromptInputProps {
    onChange: (value: string) => void;
    onSubmit: () => void;
    onAddDynamicVariable: (variable: ChatDynamicVariable) => void;
    onUpdateDynamicVariableRanges: (newRanges: {
        start: number;
        end: number;
    }[]) => void;
    dynamicVariables: ChatDynamicVariable[];
    placeholder: string;
    className?: string;
    inputTools?: React.ReactNode;
    chatStatus?: ChatStatus;
    ref?: React.Ref<TaskPromptInputHandle>;
}
export declare function TaskPromptInput({ onChange, onSubmit, onAddDynamicVariable, onUpdateDynamicVariableRanges, dynamicVariables, className, inputTools, placeholder, chatStatus, ref, }: TaskPromptInputProps): import("react/jsx-runtime").JSX.Element;
export {};
