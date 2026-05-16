const express = require('express'); // Framework web.
const router = express.Router(); // Création du routeur modulaire.
const multer = require('multer'); // Middleware de gestion d'upload (ici utilisé pour les images d'emplois du temps).
const { GoogleGenAI } = require('@google/genai'); // Client officiel de Google pour l'IA Gemini.
const db = require('../config/db'); // Base de données MySQL.

// Set up multer for memory storage // Configuration de l'upload en mémoire vive (RAM) au lieu du disque physique.
// Cela permet d'envoyer l'image directement à l'API Google sans avoir à créer un fichier lourd sur le serveur.
const storage = multer.memoryStorage();
const upload = multer({ storage: storage });

// Initialize GenAI client. It will automatically pick up GEMINI_API_KEY from environment variables. // Initialisation du client IA.
const ai = new GoogleGenAI({});

// Route principale complexe : Reçoit une photo d'emploi du temps, l'envoie à l'IA, puis insère les cours dans la base de données.
router.post('/upload-ocr', upload.single('scheduleImage'), async (req, res) => {
    try {
        if (!req.file) {
            return res.status(400).json({ success: false, message: 'No image uploaded' });
        }
        
        const classe = req.body.classe;
        if (!classe) {
            return res.status(400).json({ success: false, message: 'Target classe not provided' });
        }

        // Prepare the image for Gemini
        const imagePart = {
            inlineData: {
                data: req.file.buffer.toString('base64'),
                mimeType: req.file.mimetype
            }
        };

        const prompt = `
Extract the class schedule from this image into a strict JSON array.
No markdown, no explanation, ONLY output a valid JSON array.
Each object in the array should represent one scheduling block and match this exact schema:
{
  "day_of_week": "Mon", (Use exact short abbreviations: Mon, Tue, Wed, Thu, Fri, Sat)
  "start_time": "08:30", (24h HH:MM format)
  "end_time": "10:00", (24h HH:MM format)
  "subject": "Subject Name", 
  "room": "Room String",
  "class_type": "Cours" (or "TD" or "TP", if not specified guess based on typical patterns or use "Cours")
}
Analyze the grid carefully to align time headers with days.
`;

        // Helper function for retry with exponential backoff
        const generateContentWithRetry = async (aiClient, options, maxRetries = 3) => {
            let attempt = 0;
            while (attempt < maxRetries) {
                try {
                    return await aiClient.models.generateContent(options);
                } catch (error) {
                    attempt++;
                    // Check if it's a transient error (503 Unavailable or 429 Too Many Requests)
                    if (error.status === 503 || error.status === 429 || (error.message && error.message.includes('503'))) {
                        if (attempt >= maxRetries) {
                            throw error;
                        }
                        const delayMs = Math.pow(2, attempt) * 1500; // 3s, 6s...
                        console.warn(`Gemini API busy (503). Retrying in ${delayMs}ms (Attempt ${attempt}/${maxRetries})...`);
                        await new Promise(res => setTimeout(res, delayMs));
                    } else {
                        throw error; 
                    }
                }
            }
        };

        // Call Gemini
        const response = await generateContentWithRetry(ai, {
            model: 'gemini-2.5-flash',
            contents: [prompt, imagePart],
            config: {
                temperature: 0.2, // Low temperature for factual extraction
                responseMimeType: "application/json"
            }
        });

        let jsonRaw = response.text;
        
        // Sometimes the model outputs markdown anyway even if constrained. 
        // We'll strip it if present.
        jsonRaw = jsonRaw.replace(/```json/g, '').replace(/```/g, '').trim();
        
        let scheduleItems;
        try {
            scheduleItems = JSON.parse(jsonRaw);
        } catch (e) {
            console.error("Gemini Parsing Error:", e);
            console.error("Raw Output:", jsonRaw);
            return res.status(500).json({ success: false, message: 'Failed to parse Gemini output into JSON.' });
        }

        if (!Array.isArray(scheduleItems)) {
            return res.status(500).json({ success: false, message: 'Gemini did not return an array.' });
        }

        // We should first clear out old schedules for this class before inserting new ones.
        await db.query('DELETE FROM class_schedules WHERE classe = ?', [classe]);

        let insertedCount = 0;
        // Insert new records
        for (const item of scheduleItems) {
            const { day_of_week, start_time, end_time, subject, room, class_type } = item;
            
            // Skip invalid items logically
            if (!day_of_week || !start_time || !end_time) continue;

            await db.query(
                'INSERT INTO class_schedules (classe, day_of_week, start_time, end_time, subject, room, class_type) VALUES (?, ?, ?, ?, ?, ?, ?)',
                [classe, day_of_week, start_time, end_time, subject || 'Unknown', room || 'TBD', class_type || 'Cours']
            );
            insertedCount++;
        }

        return res.json({ 
            success: true, 
            message: `Successfully processed image and inserted ${insertedCount} schedule items for ${classe}.`,
            items: scheduleItems
        });
        
    } catch (error) {
        console.error('OCR Route Error:', error);
        return res.status(500).json({ success: false, message: `Server error parsing image: ${error.message}` });
    }
});

// ─── Admin Routes (must come BEFORE the /:classe wildcard) ────────────────────
// /!\ Attention à l'ordre des routes dans Node.js : Les chemins statiques comme "/admin/..." doivent toujours 
// être déclarés AVANT les paramètres dynamiques comme "/:classe", sinon Express confondra le mot "admin" avec un nom de classe !

// List all distinct classes that have a published schedule // Route Admin : Récupérer le nom de toutes les classes ayant un emploi du temps.
router.get('/admin/classes', async (req, res) => {
    try {
        const [rows] = await db.query(
            'SELECT classe, COUNT(*) as slot_count FROM class_schedules GROUP BY classe ORDER BY classe ASC'
        );
        res.json({ success: true, classes: rows });
    } catch (error) {
        console.error('List classes error:', error);
        res.status(500).json({ success: false, message: 'Server error.' });
    }
});

// Delete the ENTIRE schedule for a class
router.delete('/admin/class/:classe', async (req, res) => {
    try {
        const classe = decodeURIComponent(req.params.classe);
        const [result] = await db.query('DELETE FROM class_schedules WHERE classe = ?', [classe]);
        res.json({
            success: true,
            message: `Deleted ${result.affectedRows} slot(s) for ${classe}.`,
            affectedRows: result.affectedRows
        });
    } catch (error) {
        console.error('Delete class schedule error:', error);
        res.status(500).json({ success: false, message: 'Server error deleting schedule.' });
    }
});

// Delete a SINGLE schedule slot by ID
router.delete('/admin/slot/:id', async (req, res) => {
    try {
        const id = req.params.id;
        const [result] = await db.query('DELETE FROM class_schedules WHERE id = ?', [id]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'Slot not found.' });
        }
        res.json({ success: true, message: 'Slot deleted successfully.' });
    } catch (error) {
        console.error('Delete slot error:', error);
        res.status(500).json({ success: false, message: 'Server error deleting slot.' });
    }
});

// ─── Mobile App Route (wildcard — must be LAST) ────────────────────────────────
// Fetches all schedule slots for a given student class group // Route Mobile : Récupération de l'emploi du temps complet d'une classe (ex: DSI2.1).
router.get('/:classe', async (req, res) => {
    try {
        const classe = req.params.classe;
        const [rows] = await db.query(
            'SELECT * FROM class_schedules WHERE classe = ? ORDER BY FIELD(day_of_week, "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"), start_time ASC',
            [classe]
        );
        res.json({ success: true, schedule: rows });
    } catch (error) {
        console.error('Fetch Schedule Error:', error);
        res.status(500).json({ success: false, message: 'Server error fetching schedule.' });
    }
});

module.exports = router; // Exportation du module de routes.
