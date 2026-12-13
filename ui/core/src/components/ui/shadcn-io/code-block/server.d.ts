// Public types preserved from the TypeScript API.
import type { HTMLAttributes } from "react";
import { type BundledLanguage, type CodeOptionsMultipleThemes } from "shiki";
export type CodeBlockContentProps = HTMLAttributes<HTMLDivElement> & {
    themes?: CodeOptionsMultipleThemes["themes"];
    language?: BundledLanguage;
    children: string;
    syntaxHighlighting?: boolean;
};
export declare const CodeBlockContent: ({ children, themes, language, syntaxHighlighting, ...props }: CodeBlockContentProps) => Promise<import("react/jsx-runtime").JSX.Element>;
