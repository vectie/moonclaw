// Generated from ui/rabbita-job/clients/client_web_layout by moon run build-clients.mbtx
import {services} from "../../client-browser.mjs";
const api=services.client_web_layout;
import {jsx as dependency0Ref0,jsxs as dependency0Ref1} from "react/jsx-runtime";
import {useAppSelector as dependency1Ref0} from "@moonclaw/core/app/hooks.js";
import {AppSidebar as dependency2Ref0} from "@moonclaw/core/components/app-sidebar.js";
import {SidebarInset as dependency3Ref0,SidebarProvider as dependency3Ref1,SidebarTrigger as dependency3Ref2} from "@moonclaw/core/components/ui/sidebar.js";
import {useEventsQuery as dependency4Ref0} from "@moonclaw/core/features/api/apiSlice.js";
import {selectActiveTaskId as dependency5Ref0,selectTasks as dependency5Ref1} from "@moonclaw/core/features/session/tasksSlice.js";
import {Outlet as dependency6Ref0} from "react-router";
export const {Layout}=api.initialize({dependency_0:{jsx:dependency0Ref0,jsxs:dependency0Ref1},dependency_1:{useAppSelector:dependency1Ref0},dependency_2:{AppSidebar:dependency2Ref0},dependency_3:{SidebarInset:dependency3Ref0,SidebarProvider:dependency3Ref1,SidebarTrigger:dependency3Ref2},dependency_4:{useEventsQuery:dependency4Ref0},dependency_5:{selectActiveTaskId:dependency5Ref0,selectTasks:dependency5Ref1},dependency_6:{Outlet:dependency6Ref0}});
