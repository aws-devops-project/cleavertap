const express = require('express');
const app = express();
const PORT = process.env.PORT || 8080;

app.use(express.json());

// Health check endpoint
app.get('/health', (req, res) => {
    res.status(200).json({ status: 'healthy', timestamp: new Date().toISOString() });
});

// Ready check
app.get('/ready', (req, res) => {
    res.status(200).json({ status: 'ready' });
});

// Root endpoint
app.get('/', (req, res) => {
    res.json({ name: 'CleverTap App', version: '1.0.0', env: process.env.ENVIRONMENT });
});

// API endpoints
app.get('/api/users/:id', async (req, res) => {
    res.json({ id: req.params.id, name: 'Sample User' });
});

// Metrics endpoint
app.get('/metrics', (req, res) => {
    res.set('Content-Type', 'text/plain');
    res.send('# HELP http_requests_total Total HTTP requests\nhttp_requests_total 100\n');
});

// Graceful shutdown
const gracefulShutdown = (signal) => {
    console.log(`Received ${signal}. Shutting down...`);
    server.close(() => process.exit(0));
    setTimeout(() => process.exit(1), 30000);
};

process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
process.on('SIGINT', () => gracefulShutdown('SIGINT'));

const server = app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});

module.exports = app;
