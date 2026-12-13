// Generated from ui/rabbita-job/clients/client_vsc_ext_view by moon run build-clients.mbtx
import {services} from "../../client-desktop.mjs";
const api=services.client_vsc_ext_view;
export class MoonBitAgentViewProvider{static instance(a0){return api.static__MoonBitAgentViewProvider__instance__1(this,a0);}
constructor(a0,a1,a2,a3){api.base__MoonBitAgentViewProvider__Object__4(this,a0,a1,a2,a3);}
_getHtmlForWebview(a0){return api.method__MoonBitAgentViewProvider___getHtmlForWebview__1(this,a0);}
resolveWebviewView(a0,a1,a2){return api.method__MoonBitAgentViewProvider__resolveWebviewView__3(this,a0,a1,a2);}}
import {CompletionItemKind as dependency0Ref0} from "@moonclaw/core/lib/types.js";
import * as dependency1 from "comlink";
import * as dependency2 from "path";
import * as dependency3 from "vscode";
import * as dependency4 from "../../vsc-common/endpoint";
import {DaemonService as dependency5Ref0} from "./daemon-service";
import * as dependency6 from "./global-state";
api.initialize({MoonBitAgentViewProvider,dependency_0:{CompletionItemKind:dependency0Ref0},dependency_1:dependency1,dependency_2:dependency2,dependency_3:dependency3,dependency_4:dependency4,dependency_5:{DaemonService:dependency5Ref0},dependency_6:dependency6});
