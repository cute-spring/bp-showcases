const express = require('express');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 3000;

// 中间件
app.use(cors());
app.use(express.json());

// 健康检查端点
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    uptime: process.uptime()
  });
});

// 基本信息端点
app.get('/', (req, res) => {
  res.json({
    message: '🚀 手动 Buildpack 构建的 Node.js 应用程序',
    version: '1.0.0',
    environment: process.env.NODE_ENV || 'development',
    endpoints: [
      { path: '/health', method: 'GET', description: '健康检查' },
      { path: '/info', method: 'GET', description: '应用程序信息' },
      { path: '/buildpack', method: 'GET', description: 'Buildpack 信息' }
    ]
  });
});

// 应用程序信息
app.get('/info', (req, res) => {
  res.json({
    nodeVersion: process.version,
    platform: process.platform,
    memoryUsage: process.memoryUsage(),
    env: process.env.NODE_ENV
  });
});

// Buildpack 信息端点
app.get('/buildpack', (req, res) => {
  res.json({
    buildpack: {
      name: '手动构建生命周期',
      description: '不使用 pack CLI 的手动 Buildpack 构建演示',
      stages: [
        { name: 'detector', description: '检测应用程序类型和依赖' },
        { name: 'analyzer', description: '分析应用程序元数据和生成构建计划' },
        { name: 'builder', description: '执行构建过程和安装依赖' },
        { name: 'exporter', description: '导出应用程序镜像' }
      ],
      features: [
        '多阶段 Docker 构建',
        '自动依赖检测',
        '生产环境优化',
        '非root用户安全',
        '健康检查'
      ]
    }
  });
});

// 错误处理中间件
app.use((err, req, res, next) => {
  console.error('错误:', err.stack);
  res.status(500).json({
    error: '内部服务器错误',
    message: process.env.NODE_ENV === 'development' ? err.message : 'Something went wrong!'
  });
});

// 404 处理
app.use((req, res) => {
  res.status(404).json({
    error: '端点未找到',
    path: req.path,
    availableEndpoints: [
      '/health',
      '/',
      '/info',
      '/buildpack'
    ]
  });
});

// 启动服务器
app.listen(PORT, () => {
  console.log(`✅ 服务器运行在端口 ${PORT}`);
  console.log(`🌐 本地访问: http://localhost:${PORT}`);
  console.log(`📊 健康检查: http://localhost:${PORT}/health`);
  console.log(`📋 应用程序信息: http://localhost:${PORT}/info`);
  console.log(`🛠️  Buildpack 信息: http://localhost:${PORT}/buildpack`);
});

module.exports = app;