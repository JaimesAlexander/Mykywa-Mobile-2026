"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.menuSuggestionFlow = void 0;
const genkit_1 = require("genkit");
const googleai_1 = require("@genkit-ai/googleai");
// Initialize Genkit
const ai = (0, genkit_1.genkit)({
    plugins: [(0, googleai_1.googleAI)()],
});
// Define a simple flow
exports.menuSuggestionFlow = ai.defineFlow({
    name: "menuSuggestionFlow",
    inputSchema: genkit_1.z.string(),
    outputSchema: genkit_1.z.string(),
}, async (subject) => {
    const { text } = await ai.generate(`Suggest a menu item for a restaurant that serves ${subject}.`);
    return text;
});
//# sourceMappingURL=index.js.map