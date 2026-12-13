// Public types preserved from the TypeScript API.
import * as React from "react";
import type { Task } from "../lib/types";
import { Sidebar } from "./ui/sidebar";
type AppSidebarProps = React.ComponentProps<typeof Sidebar> & {
    activeTaskId?: string;
    tasks: Task[];
    footer?: React.ReactNode;
};
export declare function AppSidebar(props: AppSidebarProps): import("react/jsx-runtime").JSX.Element;
export {};
