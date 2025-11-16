const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

app.get('/', (req, res) => {
  res.json({
    message: 'Hello from Node.js Buildpack Demo!',
    language: 'JavaScript',
    runtime: 'Node.js',
    version: process.version,
    timestamp: new Date().toISOString()
  });
});

app.get('/health', (req, res) => {
  res.json({ status: 'healthy', uptime: process.uptime() });
});

app.listen(port, () => {
  console.log(`Node.js server running on port ${port}`);
  console.log('Buildpack detection: ✅ Node.js detected');
  console.log('Dependencies installed: ✅ npm packages');
});