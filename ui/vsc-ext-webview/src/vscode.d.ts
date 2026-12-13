// Public types preserved from the TypeScript API.
import type { VscodeApi } from "@moonclaw/core/lib/types.js";
import type * as comlink from "comlink";
import * as endpoint from "../../vsc-common/endpoint";
declare global {
    function acquireVsCodeApi(): endpoint.Endpoint;
    interface Window {
        vscodeApi: comlink.Remote<VscodeApi>;
    }
}
export declare const provideEndpoint: endpoint.Endpoint;
export declare const consumeEndpoint: endpoint.Endpoint;
