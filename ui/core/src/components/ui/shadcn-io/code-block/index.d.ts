// Public types preserved from the TypeScript API.
import { type IconType } from "@icons-pack/react-simple-icons";
import type { ComponentProps, HTMLAttributes, ReactNode } from "react";
import { Button } from "../../button";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "../../select";
export type BundledLanguage = string;
type CodeBlockData = {
    language: string;
    filename: string;
    code: string;
};
export type CodeBlockProps = HTMLAttributes<HTMLDivElement> & {
    defaultValue?: string;
    value?: string;
    onValueChange?: (value: string) => void;
    data: CodeBlockData[];
};
export declare const CodeBlock: ({ value: controlledValue, onValueChange: controlledOnValueChange, defaultValue, className, data, ...props }: CodeBlockProps) => import("react/jsx-runtime").JSX.Element;
export type CodeBlockHeaderProps = HTMLAttributes<HTMLDivElement>;
export declare const CodeBlockHeader: ({ className, ...props }: CodeBlockHeaderProps) => import("react/jsx-runtime").JSX.Element;
export type CodeBlockFilesProps = Omit<HTMLAttributes<HTMLDivElement>, "children"> & {
    children: (item: CodeBlockData) => ReactNode;
};
export declare const CodeBlockFiles: ({ className, children, ...props }: CodeBlockFilesProps) => import("react/jsx-runtime").JSX.Element;
export type CodeBlockFilenameProps = HTMLAttributes<HTMLDivElement> & {
    icon?: IconType;
    value?: string;
};
export declare const CodeBlockFilename: ({ className, icon, value, children, ...props }: CodeBlockFilenameProps) => import("react/jsx-runtime").JSX.Element | null;
export type CodeBlockSelectProps = ComponentProps<typeof Select>;
export declare const CodeBlockSelect: (props: CodeBlockSelectProps) => import("react/jsx-runtime").JSX.Element;
export type CodeBlockSelectTriggerProps = ComponentProps<typeof SelectTrigger>;
export declare const CodeBlockSelectTrigger: ({ className, ...props }: CodeBlockSelectTriggerProps) => import("react/jsx-runtime").JSX.Element;
export type CodeBlockSelectValueProps = ComponentProps<typeof SelectValue>;
export declare const CodeBlockSelectValue: (props: CodeBlockSelectValueProps) => import("react/jsx-runtime").JSX.Element;
export type CodeBlockSelectContentProps = Omit<ComponentProps<typeof SelectContent>, "children"> & {
    children: (item: CodeBlockData) => ReactNode;
};
export declare const CodeBlockSelectContent: ({ children, ...props }: CodeBlockSelectContentProps) => import("react/jsx-runtime").JSX.Element;
export type CodeBlockSelectItemProps = ComponentProps<typeof SelectItem>;
export declare const CodeBlockSelectItem: ({ className, ...props }: CodeBlockSelectItemProps) => import("react/jsx-runtime").JSX.Element;
export type CodeBlockCopyButtonProps = ComponentProps<typeof Button> & {
    onCopy?: () => void;
    onError?: (error: Error) => void;
    timeout?: number;
};
export declare const CodeBlockCopyButton: ({ asChild, onCopy, onError, timeout, children, className, ...props }: CodeBlockCopyButtonProps) => import("react/jsx-runtime").JSX.Element;
export type CodeBlockBodyProps = Omit<HTMLAttributes<HTMLDivElement>, "children"> & {
    children: (item: CodeBlockData) => ReactNode;
};
export declare const CodeBlockBody: ({ children, ...props }: CodeBlockBodyProps) => import("react/jsx-runtime").JSX.Element;
export type CodeBlockItemProps = HTMLAttributes<HTMLDivElement> & {
    value: string;
    lineNumbers?: boolean;
};
export declare const CodeBlockItem: ({ children, lineNumbers, className, value, ...props }: CodeBlockItemProps) => import("react/jsx-runtime").JSX.Element | null;
export type CodeBlockContentProps = HTMLAttributes<HTMLDivElement> & {
    themes?: {
        light: string;
        dark: string;
    };
    language?: BundledLanguage;
    syntaxHighlighting?: boolean;
    children: string;
};
export declare const CodeBlockContent: ({ children, themes, language, syntaxHighlighting, ...props }: CodeBlockContentProps) => import("react/jsx-runtime").JSX.Element;
export {};
