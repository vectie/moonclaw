// Generated from ui/rabbita-job/clients/client_vsc_ext_extension by moon run build-clients.mbtx
import {services} from "../../client-desktop.mjs";
const api=services.client_vsc_ext_extension;
import * as dependency0 from "vscode";
import {taskView as dependency1Ref0} from "./commands";
import {set as dependency2Ref0} from "./global-state";
import {MoonBitAgentViewProvider as dependency3Ref0} from "./view";
export const {activate,deactivate}=api.initialize({dependency_0:dependency0,dependency_1:{taskView:dependency1Ref0},dependency_2:{set:dependency2Ref0},dependency_3:{MoonBitAgentViewProvider:dependency3Ref0}});
