
import { genkit, z } from "genkit";
import { googleAI } from "@genkit-ai/googleai";

// Initialize Genkit
const ai = genkit({
    plugins: [googleAI()],
});

// Define a simple flow
// Define smartScheduleAssistant flow
export const smartScheduleAssistant = ai.defineFlow(
    {
        name: "smartScheduleAssistant",
        inputSchema: z.object({
            query: z.string(),
            userContext: z.string().optional(),
        }),
        outputSchema: z.object({
            answer: z.string(),
        }),
    },
    async (input) => {
        const { query, userContext } = input;

        const systemPrompt = `
You are the intelligent assistant for Mykywa Mobile, a scheduling app for yoga and fitness classes.
Your role is to help users find classes, check their bookings, and manage their schedule.
Be friendly, concise, and helpful.

User Context:
${userContext || "No context provided."}
`;

        const { text } = await ai.generate({
            prompt: `User Query: ${query}`,
            system: systemPrompt,
        });

        return { answer: text };
    }
);

