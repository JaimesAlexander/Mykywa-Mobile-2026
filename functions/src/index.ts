import { fn } from "@genkit-ai/firebase/functions";
import { genkit, z } from "genkit";
import { googleAI } from "@genkit-ai/googleai";

// Initialize Genkit
const ai = genkit({
    plugins: [googleAI()],
});

// Define a simple flow
export const menuSuggestionFlow = ai.defineFlow(
    {
        name: "menuSuggestionFlow",
        inputSchema: z.string(),
        outputSchema: z.string(),
    },
    async (subject) => {
        const { text } = await ai.generate(`Suggest a menu item for a restaurant that serves ${subject}.`);
        return text;
    }
);
