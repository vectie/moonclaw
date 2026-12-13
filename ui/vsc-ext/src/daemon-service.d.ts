// Public types preserved from the TypeScript API.
export declare class DaemonService {
    _api: string;
    private static _instance;
    static instance(): Promise<DaemonService>;
    private constructor();
    private _getTasks;
    getTaskIdOfDir(dir: string): Promise<string | undefined>;
    get api(): string;
}
