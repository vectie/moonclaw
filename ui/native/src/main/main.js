// Generated from ui/rabbita-job/clients/client_native_main_main by moon run build-clients.mbtx
import {services} from "../../../client-desktop.mjs";
const api=services.client_native_main_main;
import {setupMoonclawProcess as dependency0Ref0} from "@moonclaw/core/lib/node/moonclaw-setup.js";
import {getApi as dependency1Ref0,shutdown as dependency1Ref1} from "@moonclaw/core/lib/node/moonclaw-util.js";
import {app as dependency2Ref0,BrowserWindow as dependency2Ref1,dialog as dependency2Ref2,ipcMain as dependency2Ref3,shell as dependency2Ref4} from "electron";
import {default as dependency3Ref0} from "electron-squirrel-startup";
import {default as dependency4Ref0} from "path";
import {getResolvedShellEnv as dependency5Ref0} from "./shellEnv";
api.initialize({__dirname,dependency_0:{setupMoonclawProcess:dependency0Ref0},dependency_1:{getApi:dependency1Ref0,shutdown:dependency1Ref1},dependency_2:{app:dependency2Ref0,BrowserWindow:dependency2Ref1,dialog:dependency2Ref2,ipcMain:dependency2Ref3,shell:dependency2Ref4},dependency_3:{default:dependency3Ref0},dependency_4:{default:dependency4Ref0},dependency_5:{getResolvedShellEnv:dependency5Ref0}});
