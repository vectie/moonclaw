// Public types preserved from the TypeScript API.
export interface Endpoint {
    addEventListener: (type: string, listener: (event: unknown) => void) => void;
    removeEventListener: (type: string, listener: (event: unknown) => void) => void;
    postMessage: (message: unknown) => void;
}
export interface EndpointProvider {
    addEventListener: (type: string, listener: (event: any) => void) => void;
}
export declare function newEndpoint(provider: EndpointProvider, postMessage: (message: unknown) => void, tag: string): Endpoint;
