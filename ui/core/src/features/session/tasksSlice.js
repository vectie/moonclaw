// Generated from ui/rabbita-job/clients/client_core_features_session_tasksslice by moon run build-clients.mbtx
import {services} from "../../../../client-browser.mjs";
const api=services.client_core_features_session_tasksslice;
import {createSelector as dependency0Ref0} from "@reduxjs/toolkit";
import {createAppSlice as dependency1Ref0} from "../../app/createAppSlice";
import * as dependency2 from "./dynamic-variables";
export const {addDynamicVariablesForTask,addToInputQueueForTask,defaultTask,pushEventForTask,removeFromInputQueueForTask,selectActiveTaskId,selectConversationStatus,selectDynamicVariablesForTask,selectInputQueue,selectTask,selectTaskCwd,selectTaskEvents,selectTaskInput,selectTaskTodos,selectTasks,selectWebSearchEnabledForTask,setActiveTaskId,setInputForTask,setStatusForTask,setTask,setTasks,tasksSlice,toggleWebSearchForTask,updateDynamicVariableRangesForTask}=api.initialize({dependency_0:{createSelector:dependency0Ref0},dependency_1:{createAppSlice:dependency1Ref0},dependency_2:dependency2});
