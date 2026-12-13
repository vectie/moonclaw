// Generated from ui/rabbita-job/clients/client_vsc_ext_webview_vscode by moon run build-clients.mbtx
import {services} from "../../client-browser.mjs";
const api=services.client_vsc_ext_webview_vscode;
class VscodeApiWrapper{constructor(){api.base__VscodeApiWrapper__Object__0(this);}
postMessage(a0){return api.method__VscodeApiWrapper__postMessage__1(this,a0);}}
import * as dependency0 from "../../vsc-common/endpoint";
export const {consumeEndpoint,provideEndpoint}=api.initialize({VscodeApiWrapper,dependency_0:dependency0});
