// Generated from ui/rabbita-job/clients/client_vsc_ext_webview_alltasks by moon run build-clients.mbtx
import {services} from "../../client-browser.mjs";
const api=services.client_vsc_ext_webview_alltasks;
import {jsx as dependency0Ref0,jsxs as dependency0Ref1} from "react/jsx-runtime";
import {useAppSelector as dependency1Ref0} from "@moonclaw/core/app/hooks.js";
import {Card as dependency2Ref0,CardDescription as dependency2Ref1,CardHeader as dependency2Ref2,CardTitle as dependency2Ref3} from "@moonclaw/core/components/ui/card.js";
import {ScrollArea as dependency3Ref0} from "@moonclaw/core/components/ui/scroll-area.js";
import {selectTasks as dependency4Ref0} from "@moonclaw/core/features/session/tasksSlice.js";
import {getTaskIcon as dependency5Ref0} from "@moonclaw/core/lib/task-utils.js";
import {Clock as dependency6Ref0,Folder as dependency6Ref1} from "lucide-react";
import {useNavigate as dependency7Ref0} from "react-router";
export default (api.initialize({dependency_0:{jsx:dependency0Ref0,jsxs:dependency0Ref1},dependency_1:{useAppSelector:dependency1Ref0},dependency_2:{Card:dependency2Ref0,CardDescription:dependency2Ref1,CardHeader:dependency2Ref2,CardTitle:dependency2Ref3},dependency_3:{ScrollArea:dependency3Ref0},dependency_4:{selectTasks:dependency4Ref0},dependency_5:{getTaskIcon:dependency5Ref0},dependency_6:{Clock:dependency6Ref0,Folder:dependency6Ref1},dependency_7:{useNavigate:dependency7Ref0}})).default;
