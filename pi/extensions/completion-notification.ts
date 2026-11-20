import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

const topicUrl = "https://ntfy.sh/azadhai-pi-6689";
const settingsEntryType = "ntfy-completion-settings";

function notificationsEnabled(ctx: ExtensionContext): boolean {
	// Read persisted session state rather than sharing a flag across threads.
	// Use all entries so tree navigation doesn't undo a thread-wide preference.
	const entries = ctx.sessionManager.getEntries();
	for (let i = entries.length - 1; i >= 0; i--) {
		const entry = entries[i];
		if (entry.type !== "custom" || entry.customType !== settingsEntryType) continue;
		const data = entry.data as { enabled?: unknown } | undefined;
		if (typeof data?.enabled === "boolean") return data.enabled;
	}
	return true;
}

export default function (pi: ExtensionAPI) {
	pi.registerCommand("ntfy", {
		description: "Control completion push notifications for this thread: on, off, status",
		handler: async (args, ctx) => {
			const action = args.trim().toLowerCase() || "status";
			if (action !== "on" && action !== "off" && action !== "status") {
				ctx.ui.notify("Usage: /ntfy on | off | status", "warning");
				return;
			}
			if (action !== "status") {
				pi.appendEntry(settingsEntryType, { enabled: action === "on" });
			}
			ctx.ui.notify(
				`Completion push notifications are ${notificationsEnabled(ctx) ? "on" : "off"} for this thread.`,
				"info",
			);
		},
	});

	// Unlike agent_end, this waits for retries and queued work to finish too.
	pi.on("agent_settled", async (event, ctx) => {
		if (event.aborted || !notificationsEnabled(ctx)) return;

		try {
			const sessionName = pi.getSessionName() || "Untitled session";
			const response = await fetch(topicUrl, {
				method: "POST",
				headers: {
					"Content-Type": "text/plain; charset=utf-8",
					Title: "Pi response complete",
					Tags: "white_check_mark",
				},
				// Keep conversation contents out of the public notification service.
				body: `Pi has finished responding in: ${sessionName}`,
				signal: AbortSignal.timeout(5_000),
			});
			if (!response.ok) {
				throw new Error(`ntfy returned HTTP ${response.status}`);
			}
		} catch (error) {
			// A notification failure must not break the agent's completed response.
			if (ctx.hasUI) {
				const message = error instanceof Error ? error.message : String(error);
				ctx.ui.notify(`Completion notification failed: ${message}`, "warning");
			}
		}
	});
}
