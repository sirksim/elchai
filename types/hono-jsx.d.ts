import type { JSX as HonoHTML } from "hono/jsx";

// Recent HTML attributes that Hono 5.0.1 doesn't declare yet; without them the
// editor can't autocomplete them. Hono's per-element attribute interfaces
// aren't exported, so they can't be extended directly: instead each element's
// entry in the runtime's IntrinsicElements is narrowed to Hono's attributes
// plus the missing ones.
type InvokerAttributes = {
  command?:
    | "show-modal"
    | "close"
    | "request-close"
    | "show-popover"
    | "hide-popover"
    | "toggle-popover"
    | `--${string}` // custom commands must start with --
    | undefined;
  commandfor?: string | undefined;
};

type DialogLightDismissAttributes = {
  closedby?: "any" | "closerequest" | "none" | undefined;
};

declare module "hono/jsx/jsx-runtime" {
  namespace JSX {
    interface IntrinsicElements {
      button: HonoHTML.IntrinsicElements["button"] & InvokerAttributes;
      dialog: HonoHTML.IntrinsicElements["dialog"] & DialogLightDismissAttributes;
    }
  }
}
