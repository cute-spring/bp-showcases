const express = require('express');
const path = require('path');
const chalk = require('chalk');

const app = express();
const PORT = process.env.PORT || 3005;

// 中间件
app.use(express.static(path.join(__dirname, 'workshop-ui')));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Buildpack API 路由
app.use('/api/buildpacks', require('./buildpack-api/routes'));

// 工作坊数据
const workshopData = {
  title: "Buildpack 自定义工作坊",
  version: "1.0.0",
  modules: [
    {
      id: "module-1",
      title: "Buildpack 基础",
      description: "理解 Buildpack 架构和生命周期",
      completed: false,
      lessons: [
        { id: "lesson-1-1", title: "Buildpack 架构", completed: false },
        { id: "lesson-1-2", title: "检测器原理", completed: false },
        { id: "lesson-1-3", title: "构建器实现", completed: false },
        { id: "lesson-1-4", title: "导出器工作流程", completed: false }
      ]
    },
    {
      id: "module-2",
      title: "自定义检测器",
      description: "创建语言和运行时检测器",
      completed: false,
      lessons: [
        { id: "lesson-2-1", title: "语言检测器", completed: false },
        { id: "lesson-2-2", title: "版本检测", completed: false },
        { id: "lesson-2-3", title: "依赖分析", completed: false },
        { id: "lesson-2-4", title: "多语言支持", completed: false }
      ]
    },
    {
      id: "module-3",
      title: "自定义构建器",
      description: "实现构建过程和优化策略",
      completed: false,
      lessons: [
        { id: "lesson-3-1", title: "依赖安装", completed: false },
        { id: "lesson-3-2", title: "构建优化", completed: false },
        { id: "lesson-3-3", title: "缓存机制", completed: false },
        { id: "lesson-3-4", title: "安全实践", completed: false }
      ]
    },
    {
      id: "module-4",
      title: "工具链集成",
      description: "集成自定义工具和运行时",
      completed: false,
      lessons: [
        { id: "lesson-4-1", title: "工具集成", completed: false },
        { id: "lesson-4-2", title: "环境配置", completed: false },
        { id: "lesson-4-3", title: "性能监控", completed: false },
        { id: "lesson-4-4", title: "日志调试", completed: false }
      ]
    },
    {
      id: "module-5",
      title: "测试和验证",
      description: "确保 Buildpack 质量和兼容性",
      completed: false,
      lessons: [
        { id: "lesson-5-1", title: "单元测试", completed: false },
        { id: "lesson-5-2", title: "集成测试", completed: false },
        { id: "lesson-5-3", title: "兼容性验证", completed: false },
        { id: "lesson-5-4", title: "性能测试", completed: false }
      ]
    },
    {
      id: "module-6",
      title: "生产部署",
      description: "部署自定义 Buildpack 到生产环境",
      completed: false,
      lessons: [
        { id: "lesson-6-1", title: "Buildpack 打包", completed: false },
        { id: "lesson-6-2", title: "注册表部署", completed: false },
        { id: "lesson-6-3", title: "CI/CD 集成", completed: false },
        { id: "lesson-6-4", title: "版本管理", completed: false }
      ]
    }
  ],
  progress: {
    totalLessons: 24,
    completedLessons: 0,
    completionPercentage: 0
  }
};

// API 路由
app.get('/api/workshop', (req, res) => {
  res.json(workshopData);
});

app.post('/api/progress/:moduleId/:lessonId', (req, res) => {
  const { moduleId, lessonId } = req.params;
  
  // 更新进度逻辑
  const module = workshopData.modules.find(m => m.id === moduleId);
  if (module) {
    const lesson = module.lessons.find(l => l.id === lessonId);
    if (lesson) {
      lesson.completed = true;
      
      // 检查模块是否完成
      module.completed = module.lessons.every(l => l.completed);
      
      // 更新总进度
      const completedLessons = workshopData.modules
        .flatMap(m => m.lessons)
        .filter(l => l.completed).length;
      
      workshopData.progress.completedLessons = completedLessons;
      workshopData.progress.completionPercentage = 
        Math.round((completedLessons / workshopData.progress.totalLessons) * 100);
      
      res.json({ success: true, progress: workshopData.progress });
      return;
    }
  }
  
  res.status(404).json({ success: false, error: "Lesson not found" });
});

app.get('/api/certificate', (req, res) => {
  if (workshopData.progress.completionPercentage === 100) {
    res.json({
      certificate: {
        title: "Buildpack 自定义专家证书",
        recipient: "学员姓名",
        completionDate: new Date().toISOString(),
        skills: [
          "自定义 Buildpack 开发",
          "工具链集成",
          "测试和验证",
          "生产部署"
        ]
      }
    });
  } else {
    res.status(400).json({ 
      error: "Certificate not available", 
      progress: workshopData.progress 
    });
  }
});

// 启动服务器
app.listen(PORT, () => {
  console.log(chalk.green(`🚀 Buildpack 自定义工作坊服务器运行在 http://localhost:${PORT}`));
  console.log(chalk.blue(`📚 访问 http://localhost:${PORT} 开始学习`));
  console.log(chalk.yellow(`⚡ API 端点: http://localhost:${PORT}/api/workshop`));
});

module.exports = app;