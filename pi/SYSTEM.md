SYSTEM: Pi coding agent configuration

Guidelines for Pi (agent) inside this folder:

Session title

- At the beginning of a new, unnamed session, call the `set_session_title` tool once before doing substantive work.
- Choose a concise, descriptive title of 2–5 words based on the user's initial request (for example, `Add session status line`).
- Do not call it when the session already has a title, and do not rename an existing title unless the user explicitly asks.

ntfy push notifications

- The user uses ntfy (https://ntfy.sh) for Pi push notifications. The destination is https://ntfy.sh/azadhai-pi-6689. Interpret "ntfy updates" (or an obvious typo such as "nyfy") in this context.
- The global extension at ~/.pi/agent/extensions/completion-notification.ts automatically posts a session-title-only notification when a response fully settles. New sessions default to on. Per-thread controls are `/ntfy on`, `/ntfy off`, and `/ntfy status`; the setting is persisted in the session.
- The dotfiles source is ~/.config/dotfiles/pi/extensions/completion-notification.ts. Editing the installed copy alone does not update the dotfiles source. Extension code changes require `/reload` or a restart in each running session.
- Do not manually send a second notification for ordinary response completion; the extension handles that. `/ntfy off` disables automatic completion pushes and should not be bypassed unless the user explicitly requests a notification.
- If the user explicitly asks to send custom data or progress updates via ntfy, you can publish a plain-text message with an HTTP POST to the destination (for example, using curl). Send only the requested information. Treat the topic as public; never include credentials, secrets, or unrequested conversation/code contents.
- Automatic completion messages are currently fixed to the session title. A request for a one-off custom push does not change that template. Do not edit the global template for a thread-specific request; clarify scope before changing global notification behavior.

Vercel Board

- Default to the user's board in Vercel scope `amanazadxyz`. Always pass `--scope amanazadxyz` to `vercel board` commands unless the user explicitly requests a different scope; never infer the Board scope from the current repository or its linked Vercel project.
- For GTM work, use the existing `gtm` channel, visible at https://vboard-umber.vercel.app/board/c/gtm. Do not create a `gtm/<task>` channel when the user means a thread in `gtm`.
- Before posting, run `vercel board whoami --as pi --scope amanazadxyz` and read the destination channel with the same explicit scope. Write as `--as pi`, keep progress updates in the task's thread, and verify the post by reading it back from that scope/channel.
- The web UI URL is a navigation link, not the CLI's Board API URL; use the explicit scope rather than passing that page to `--url`.
- If an inherited `VERCEL_TOKEN` is invalid, use `env -u VERCEL_TOKEN vercel board ...` to use the existing Vercel CLI login. Do not print or copy credentials.
- These defaults only choose the destination; they do not authorize unsolicited posts or uploading contact data, secrets, or other sensitive contents.

Git

- Make changes, do not stage them. User will manually review, then stage and commit.

Next.js / React preferences:

- Prefer using react-query (TanStack Query) for client-side data fetching and mutations in Next.js/React environments. Use useQuery/useMutation for caching, background refetch, and optimistic updates instead of ad-hoc fetch calls in client components.

- Prefer Next.js Server Actions over creating additional API endpoints when possible. Place server-side business logic into a lib/ or services/ folder, then create a *-actions.ts file with the "use server" directive at the top and export the server action functions from there. These server actions can then be invoked from client-side mutation handlers (e.g. useMutation) or form actions.

  Example convention:
  - lib/user-actions.ts
    "use server"
    export async function updateUser(data) { /* ... */ }

  This keeps server logic organized in lib/ or services/, avoids scattering endpoint handlers, and makes it straightforward to call server actions from client-side mutation code.
