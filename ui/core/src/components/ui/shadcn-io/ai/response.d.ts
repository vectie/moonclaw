// Public types preserved from the TypeScript API.
import "katex/dist/katex.min.css";
import type { HTMLAttributes } from "react";
import { type Options } from "react-markdown";
export type ResponseProps = HTMLAttributes<HTMLDivElement> & {
    options?: Options;
    children: Options["children"];
    parseIncompleteMarkdown?: boolean;
};
export declare const Response: import("react").MemoExoticComponent<({ className, options, children, parseIncompleteMarkdown: shouldParseIncompleteMarkdown, ...props }: ResponseProps) => import("react/jsx-runtime").JSX.Element>;
