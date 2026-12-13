// Generated from ui/rabbita-job/clients/client_core_features_api_apislice by moon run build-clients.mbtx
import {services} from "../../../../client-browser.mjs";
const api=services.client_core_features_api_apislice;
import {createApi as dependency0Ref0,fetchBaseQuery as dependency0Ref1} from "@reduxjs/toolkit/query/react";
import {pushEventForTask as dependency1Ref0,removeFromInputQueueForTask as dependency1Ref1,setTask as dependency1Ref2,setTasks as dependency1Ref3} from "../session/tasksSlice";
import {selectUrl as dependency2Ref0} from "../session/urlSlice";
export const {apiSlice,useEventsQuery,useNewTaskMutation,usePostCancelMutation,usePostMessageMutation,useTaskEventsQuery,useTaskQuery}=api.initialize({dependency_0:{createApi:dependency0Ref0,fetchBaseQuery:dependency0Ref1},dependency_1:{pushEventForTask:dependency1Ref0,removeFromInputQueueForTask:dependency1Ref1,setTask:dependency1Ref2,setTasks:dependency1Ref3},dependency_2:{selectUrl:dependency2Ref0}});
