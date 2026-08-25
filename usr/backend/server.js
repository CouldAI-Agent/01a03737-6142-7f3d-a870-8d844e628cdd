require('dotenv').config();
const express = require('express');
const { spawn } = require('child_process');
const { sequelize } = require('./models');

const app = express();
app.use(express.json());

// Secure Route to run Scrapers / AI Pipelines (avoids RCE)
// Using spawn instead of exec to prevent shell injection vulnerabilities.
app.post('/api/enrich-company', (req, res) => {
    const { companyName } = req.body;
    if (!companyName || typeof companyName !== 'string') {
        return res.status(400).json({ error: 'Invalid company name.' });
    }

    // SAFE EXECUTION: Using spawn with an array of arguments, never raw shell strings.
    // Example: calling a hypothetical python script for CrewAI enrichment
    const pythonProcess = spawn('python3', ['crewai_enricher.py', companyName]);

    let dataString = '';

    pythonProcess.stdout.on('data', (data) => {
        dataString += data.toString();
    });

    pythonProcess.stderr.on('data', (data) => {
        console.error(`AI stderr: ${data}`);
    });

    pythonProcess.on('close', (code) => {
        if (code !== 0) {
            return res.status(500).json({ error: 'Failed to enrich company data.' });
        }
        try {
            const parsed = JSON.parse(dataString);
            res.json({ success: true, data: parsed });
        } catch (err) {
            res.status(500).json({ error: 'Invalid response from AI module.' });
        }
    });
});

// Start Server & Connect DB
const PORT = process.env.PORT || 3000;
app.listen(PORT, async () => {
    console.log(`Server running on port ${PORT}`);
    try {
        await sequelize.authenticate();
        console.log('Database connected successfully.');
    } catch (error) {
        console.error('Unable to connect to the database:', error);
    }
});
