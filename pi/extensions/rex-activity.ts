import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
	function report(state: "idle" | "working" | "done" | "clear") {
		if (!process.env.REX_BLOCK || !process.stdout.isTTY) return;

		process.stdout.write(`\x1b]7501;state=${state}:app=pi\x1b\\`);
	}

	pi.on("session_start", async () => report("idle"));
	pi.on("agent_start", async () => report("working"));
	// Wait until generation, tool calls, retries, and queued work have finished.
	pi.on("agent_settled", async () => report("done"));
	pi.on("session_shutdown", async () => report("clear"));
}
