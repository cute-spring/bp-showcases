const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

// 中间件
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// 路由
app.get('/', (req, res) => {
  res.json({
    message: 'Hello from Node.js Buildpack Sample!',
    timestamp: new Date().toISOString(),
    node_version: process.version,
    environment: process.env.NODE_ENV || 'development',
    endpoints: [
      '/health',
      '/info',
      '/env'
    ]
  });
});

app.get('/health', (req, res) => {
  res.json({
    status: 'healthy',
    uptime: process.uptime(),
    timestamp: new Date().toISOString()
  });
});

app.get('/info', (req, res) => {
  res.json({
    app: 'Node.js Sample Application',
    version: '1.0.0',
    description: 'A sample application for testing Buildpacks',
    built_with: ['Node.js', 'Express'],
    features: ['REST API', 'Health checks', 'Environment info']
  });
});

app.get('/env', (req, res) => {
  const envVars = {};
  
  // 只显示部分环境变量（避免敏感信息）
  const safeEnvVars = [
    'NODE_ENV', 'PORT', 'HOSTNAME', 
    'PATH', 'HOME', 'PWD', 'LANG'
  ];
  
  safeEnvVars.forEach(key => {
    if (process.env[key]) {
      envVars[key] = process.env[key];
    }
  });
  
  res.json({
    environment_variables: envVars,
    total_count: Object.keys(envVars).length
  });
});

// 错误处理中间件
app.use((err, req, res, next) => {
  console.error('Error:', err.stack);
  res.status(500).json({
    error: 'Something went wrong!',
    message: err.message
  });
});

// 404处理
app.use((req, res) => {
  res.status(404).json({
    error: 'Endpoint not found',
    path: req.path,
    method: req.method
  });
});

// 启动服务器
app.listen(port, () => {
  console.log(`🚀 Node.js sample app running on port ${port}`);
  console.log(`📍 Local: http://localhost:${port}`);
  console.log(`🌐 Health: http://localhost:${port}/health`);
  console.log(`ℹ️  Info: http://localhost:${port}/info`);
});

module.exports = app;