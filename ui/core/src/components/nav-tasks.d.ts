// Public types preserved from the TypeScript API.
import type { Status, Task } from "../lib/types";
export declare function getTaskIcon(status: Status): import("react/jsx-runtime").JSX.Element | undefined;
type NavTasksProps = {
    activeTaskId?: string;
    tasks: Task[];
};
export declare function NavTasks(props: NavTasksProps): import("react/jsx-runtime").JSX.Element;
export {};
