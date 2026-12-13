// Generated from ui/rabbita-job/clients/client_core_routes_home by moon run build-clients.mbtx
import {services} from "../../../client-browser.mjs";
const api=services.client_core_routes_home;
import {jsx as dependency0Ref0,jsxs as dependency0Ref1} from "react/jsx-runtime";
import {Folder as dependency1Ref0,X as dependency1Ref1} from "lucide-react";
import {useEffect as dependency2Ref0,useRef as dependency2Ref1} from "react";
import {useNavigate as dependency3Ref0} from "react-router";
import {useAppDispatch as dependency4Ref0,useAppSelector as dependency4Ref1} from "../app/hooks.js";
import {TaskPromptInput as dependency5Ref0} from "../components/task-prompt-input.js";
import {PromptInputButton as dependency6Ref0,PromptInputTools as dependency6Ref1} from "../components/ui/shadcn-io/ai/prompt-input.js";
import {Tooltip as dependency7Ref0,TooltipContent as dependency7Ref1,TooltipTrigger as dependency7Ref2} from "../components/ui/tooltip.js";
import {WebSearchToggleTool as dependency8Ref0} from "../components/web-search-toggle-tool.js";
import {useNewTaskMutation as dependency9Ref0} from "../features/api/apiSlice.js";
import {addDynamicVariable as dependency10Ref0,selectCwd as dependency10Ref1,selectDynamicVariables as dependency10Ref2,selectInput as dependency10Ref3,selectWebSearchEnabled as dependency10Ref4,setCwd as dependency10Ref5,setInput as dependency10Ref6,toggleWebSearchEnabled as dependency10Ref7,updateDynamicVariableRanges as dependency10Ref8} from "../features/session/homeSlice.js";
import {setActiveTaskId as dependency11Ref0,setTask as dependency11Ref1} from "../features/session/tasksSlice.js";
import {RAL as dependency12Ref0} from "../lib/ral";
import {base as dependency13Ref0,composeMessage as dependency13Ref1} from "../lib/utils.js";
export default (api.initialize({dependency_0:{jsx:dependency0Ref0,jsxs:dependency0Ref1},dependency_1:{Folder:dependency1Ref0,X:dependency1Ref1},dependency_2:{useEffect:dependency2Ref0,useRef:dependency2Ref1},dependency_3:{useNavigate:dependency3Ref0},dependency_4:{useAppDispatch:dependency4Ref0,useAppSelector:dependency4Ref1},dependency_5:{TaskPromptInput:dependency5Ref0},dependency_6:{PromptInputButton:dependency6Ref0,PromptInputTools:dependency6Ref1},dependency_7:{Tooltip:dependency7Ref0,TooltipContent:dependency7Ref1,TooltipTrigger:dependency7Ref2},dependency_8:{WebSearchToggleTool:dependency8Ref0},dependency_9:{useNewTaskMutation:dependency9Ref0},dependency_10:{addDynamicVariable:dependency10Ref0,selectCwd:dependency10Ref1,selectDynamicVariables:dependency10Ref2,selectInput:dependency10Ref3,selectWebSearchEnabled:dependency10Ref4,setCwd:dependency10Ref5,setInput:dependency10Ref6,toggleWebSearchEnabled:dependency10Ref7,updateDynamicVariableRanges:dependency10Ref8},dependency_11:{setActiveTaskId:dependency11Ref0,setTask:dependency11Ref1},dependency_12:{RAL:dependency12Ref0},dependency_13:{base:dependency13Ref0,composeMessage:dependency13Ref1}})).default;
