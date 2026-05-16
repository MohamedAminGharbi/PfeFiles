const express = require('express'); // Framework web.
const router = express.Router(); // Routeur.
const { GoogleGenAI } = require('@google/genai'); // Bibliothèque officielle Google pour l'IA Gemini.

// Initialize GenAI client. It will automatically pick up GEMINI_API_KEY from environment variables.
// Le client IA se configure tout seul s'il trouve la clé secrète GEMINI_API_KEY dans le fichier .env.
const ai = new GoogleGenAI({});

router.post('/chat', async (req, res) => { // Endpoint principal du chatbot.
    try {
        const { message, history } = req.body; // Récupère la question actuelle et l'historique de la conversation.

        if (!message) { // Sécurité : ne rien envoyer si vide.
            return res.status(400).json({ success: false, message: 'Message is required' });
        }

        // Le "System Prompt" définit la personnalité et les limites de l'IA.
        const systemInstruction = `
You are the "ISET Study Buddy", an AI Course Assistant built into the ISET Portal application.
Your goal is to help students and teachers with IT and Engineering topics.
You should be helpful, clear, and prioritize educational explanations.
If someone asks you to solve their exam completely, guide them through it instead.
Keep your responses well-formatted using markdown.
If the user asks an irrelevant, non-educational question, politely guide them back to IT/Engineering topics.
`;

        // Format history for Gemini API if provided (ignoring for simple single prompt if too complex, but let's try mapping role)
        // Construction de la mémoire de l'IA (le contexte des messages précédents).
        let contents = [];
        if (history && Array.isArray(history)) {
            // history format expected: [{role: 'user' | 'model', parts: [{text: '...'}]}]
            contents = history.map(msg => ({
                role: msg.role || 'user',
                parts: [{ text: msg.text || '' }]
            }));
        }

        // Add the new user message // Ajoute le message actuel (la nouvelle question).
        contents.push({
            role: 'user',
            parts: [{ text: message }]
        });

        // Appel massif au modèle Gemini 2.5 Flash de Google.
        const response = await ai.models.generateContent({
            model: 'gemini-2.5-flash', // Modèle optimisé pour la rapidité et le texte.
            contents: contents, // On envoie toute l'historique + la question.
            config: {
                systemInstruction: systemInstruction, // La directive "tu es le ISET Study Buddy".
                temperature: 0.7, // Créativité équilibrée (0 = robot strict, 1 = très créatif).
            }
        });

        // Renvoie la réponse formatée à l'application mobile.
        return res.json({ 
            success: true, 
            reply: response.text
        });
        
    } catch (error) { // Si les serveurs Google tombent ou API Key invalide.
        console.error('AI Chat Error:', error);
        return res.status(500).json({ success: false, message: `Server error getting AI response: ${error.message}` });
    }
});

module.exports = router; // Exportation.
