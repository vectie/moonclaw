import type { Notification } from "./events.js";
export * from "./events.js";

export declare class moonclaw {
  start(prompt: string): AsyncGenerator<Notification, void, unknown>;
}
