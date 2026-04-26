"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.orchestrateIncident = void 0;
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const genai_1 = require("@google/genai");
admin.initializeApp();
// Initialize Gemini Client
// Assumes GEMINI_API_KEY is set in environment, or using default ADC
const ai = new genai_1.GoogleGenAI({});
exports.orchestrateIncident = functions.firestore
    .document("incidents/{incidentId}")
    .onWrite(async (change, context) => {
    // If the document is deleted, do nothing
    if (!change.after.exists) {
        return;
    }
    const incidentData = change.after.data();
    if (!incidentData)
        return;
    // Only process if it's a new incident or doesn't have an AI analysis yet
    // Also, a real system might want to re-run on new sensor data.
    if (incidentData.ai_analysis) {
        return;
    }
    const venueId = incidentData.venue_id;
    if (!venueId) {
        console.error("No venue_id provided in incident");
        return;
    }
    try {
        // 1. Fetch Venue Data (nodes)
        const venueDoc = await admin.firestore().collection("venues").doc(venueId).get();
        const venueData = venueDoc.data();
        // 2. Prepare Prompt for Gemini
        const prompt = `
        You are OmniGuard AI, a crisis management system.
        An incident of type '${incidentData.type}' has been reported at node location: '${incidentData.location_node}'.
        Other context: ${JSON.stringify(incidentData)}
        
        Venue map nodes: ${JSON.stringify((venueData === null || venueData === void 0 ? void 0 : venueData.nodes) || [])}
        
        Analyze the situation and output a JSON object containing:
        1. "severity": An integer from 1 to 10 (10 being most severe).
        2. "summary": A brief textual summary for staff.
        3. "unsafe_nodes": An array of node IDs that should be avoided during evacuation/routing.
        `;
        // 3. Call Gemini
        const response = await ai.models.generateContent({
            model: 'gemini-2.5-flash',
            contents: prompt,
            config: {
                responseMimeType: 'application/json',
            }
        });
        const textResponse = response.text;
        if (!textResponse)
            throw new Error("No response from Gemini");
        const aiAnalysis = JSON.parse(textResponse);
        // 4. Update Incident with AI Analysis
        await change.after.ref.update({
            ai_analysis: aiAnalysis,
            status: "active" // Ensure status is active once analyzed
        });
        console.log(`Successfully analyzed incident ${context.params.incidentId}`);
    }
    catch (error) {
        console.error("Error orchestrating incident:", error);
    }
});
//# sourceMappingURL=index.js.map