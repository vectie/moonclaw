// Generated from ui/rabbita-job/clients/client_vsc_ext_daemon_service by moon run build-clients.mbtx
import {services} from "../../client-desktop.mjs";
const api=services.client_vsc_ext_daemon_service;
export class DaemonService{static instance(){return api.static__DaemonService__instance__0(this);}
constructor(a0){api.base__DaemonService__Object__1(this,a0);}
_getTasks(){return api.method__DaemonService___getTasks__0(this);}
getTaskIdOfDir(a0){return api.method__DaemonService__getTaskIdOfDir__1(this,a0);}
get api(){return api.get__DaemonService__api__0(this);}}
import {setupMoonclawProcess as dependency0Ref0} from "@moonclaw/core/lib/node/moonclaw-setup.js";
import {getApi as dependency1Ref0} from "@moonclaw/core/lib/node/moonclaw-util.js";
import {get as dependency2Ref0} from "./global-state";
api.initialize({DaemonService,dependency_0:{setupMoonclawProcess:dependency0Ref0},dependency_1:{getApi:dependency1Ref0},dependency_2:{get:dependency2Ref0}});
