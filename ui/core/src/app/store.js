// Generated from ui/rabbita-job/clients/client_core_app_store by moon run build-clients.mbtx
import {services} from "../../../client-browser.mjs";
const api=services.client_core_app_store;
import {combineSlices as dependency0Ref0,configureStore as dependency0Ref1} from "@reduxjs/toolkit";
import {setupListeners as dependency1Ref0} from "@reduxjs/toolkit/query";
import {apiSlice as dependency2Ref0} from "../features/api/apiSlice";
import {homeSlice as dependency3Ref0} from "../features/session/homeSlice";
import {tasksSlice as dependency4Ref0} from "../features/session/tasksSlice";
import {urlSlice as dependency5Ref0} from "../features/session/urlSlice";
export const {makeStore,store}=api.initialize({dependency_0:{combineSlices:dependency0Ref0,configureStore:dependency0Ref1},dependency_1:{setupListeners:dependency1Ref0},dependency_2:{apiSlice:dependency2Ref0},dependency_3:{homeSlice:dependency3Ref0},dependency_4:{tasksSlice:dependency4Ref0},dependency_5:{urlSlice:dependency5Ref0}});
