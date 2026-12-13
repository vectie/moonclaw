// Public types preserved from the TypeScript API.
import type { ChatStatus } from "ai";
import type { ComponentProps, HTMLAttributes } from "react";
import { Button } from "../../button";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "../../select";
import { Textarea } from "../../textarea";
export type PromptInputProps = HTMLAttributes<HTMLFormElement>;
export declare const PromptInput: ({ className, ...props }: PromptInputProps) => import("react/jsx-runtime").JSX.Element;
export type PromptInputTextareaProps = ComponentProps<typeof Textarea> & {
    minHeight?: number;
    maxHeight?: number;
};
export declare const PromptInputTextarea: ({ onChange, className, placeholder, minHeight, maxHeight, ...props }: PromptInputTextareaProps) => import("react/jsx-runtime").JSX.Element;
export type PromptInputToolbarProps = HTMLAttributes<HTMLDivElement>;
export declare const PromptInputToolbar: ({ className, ...props }: PromptInputToolbarProps) => import("react/jsx-runtime").JSX.Element;
export type PromptInputToolsProps = HTMLAttributes<HTMLDivElement>;
export declare const PromptInputTools: ({ className, ...props }: PromptInputToolsProps) => import("react/jsx-runtime").JSX.Element;
export type PromptInputButtonProps = ComponentProps<typeof Button>;
export declare const PromptInputButton: ({ variant, className, size, ...props }: PromptInputButtonProps) => import("react/jsx-runtime").JSX.Element;
export type PromptInputSubmitProps = ComponentProps<typeof Button> & {
    status?: ChatStatus;
};
export declare const PromptInputSubmit: ({ className, variant, size, status, children, ...props }: PromptInputSubmitProps) => import("react/jsx-runtime").JSX.Element;
export type PromptInputModelSelectProps = ComponentProps<typeof Select>;
export declare const PromptInputModelSelect: (props: PromptInputModelSelectProps) => import("react/jsx-runtime").JSX.Element;
export type PromptInputModelSelectTriggerProps = ComponentProps<typeof SelectTrigger>;
export declare const PromptInputModelSelectTrigger: ({ className, ...props }: PromptInputModelSelectTriggerProps) => import("react/jsx-runtime").JSX.Element;
export type PromptInputModelSelectContentProps = ComponentProps<typeof SelectContent>;
export declare const PromptInputModelSelectContent: ({ className, ...props }: PromptInputModelSelectContentProps) => import("react/jsx-runtime").JSX.Element;
export type PromptInputModelSelectItemProps = ComponentProps<typeof SelectItem>;
export declare const PromptInputModelSelectItem: ({ className, ...props }: PromptInputModelSelectItemProps) => import("react/jsx-runtime").JSX.Element;
export type PromptInputModelSelectValueProps = ComponentProps<typeof SelectValue>;
export declare const PromptInputModelSelectValue: ({ className, ...props }: PromptInputModelSelectValueProps) => import("react/jsx-runtime").JSX.Element;
