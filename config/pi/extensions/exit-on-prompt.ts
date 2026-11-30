/**
 * Exit on prompt
 *
 * Typing `exit` (any case, optional surrounding whitespace) shuts pi down
 * immediately without invoking the LLM, so no tokens get spent on a goodbye.
 * Anything else passes through unchanged.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
	pi.on("input", async (event, ctx) => {
		// Don't intercept our own injected messages.
		if (event.source === "extension") {
			return { action: "continue" };
		}

		if (event.text.trim().toLowerCase() === "exit") {
			ctx.shutdown();
			// pi reads `action`; omp, which loads this file too, reads `handled`.
			return { action: "handled", handled: true };
		}

		return { action: "continue" };
	});
}
