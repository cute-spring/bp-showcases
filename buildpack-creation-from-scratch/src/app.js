/* 🛠️ 从零创建Buildpack - 主应用文件 */

const express = require('express');
const path = require('path');
const chalk = require('chalk');

const app = express();
const PORT = process.env.PORT || 3000;

// 中间件
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static(path.join(__dirname, 'public')));

// 模拟数据 - Buildpack模板
const buildpackTemplates = {
  nodejs: {
    name: "Node.js Buildpack",
    language: "nodejs",
    version: "0.1.0",
    description: "A Buildpack for Node.js applications",
    homepage: "https://buildpacks.io",
    licenses: [{ type: "MIT" }],
    stacks: [{ id: "io.buildpacks.stacks.jammy" }],
    order: [
      {
        group: [
          { id: "nodejs", version: "18.*" }
        ]
      }
    ]
  },
  python: {
    name: "Python Buildpack",
    language: "python",
    version: "0.1.0",
    description: "A Buildpack for Python applications",
    homepage: "https://buildpacks.io",
    licenses: [{ type: "MIT" }],
    stacks: [{ id: "io.buildpacks.stacks.jammy" }],
    order: [
      {
        group: [
          { id: "python", version: "3.10.*" }
        ]
      }
    ]
  },
  java: {
    name: "Java Buildpack",
    language: "java",
    version: "0.1.0",
    description: "A Buildpack for Java applications",
    homepage: "https://buildpacks.io",
    licenses: [{ type: "MIT" }],
    stacks: [{ id: "io.buildpacks.stacks.jammy" }],
    order: [
      {
        group: [
          { id: "java", version: "11.*" }
        ]
      }
    ]
  }
};

// 学习进度数据
const learningProgress = {
  modules: [
    {
      id: 1,
      title: "Buildpack基础概念",
      completed: false,
      lessons: [
        { id: 1, title: "理解Buildpack生命周期", completed: false },
        { id: 2, title: "学习buildpack.toml结构", completed: false },
        { id: 3, title: "掌握检测器原理", completed: false }
      ]
    },
    {
      id: 2,
      title: "实践创建Buildpack",
      completed: false,
      lessons: [
        { id: 4, title: "创建第一个Node.js Buildpack", completed: false },
        { id: 5, title: "添加Python支持", completed: false },
        { id: 6, title: "实现Java构建", completed: false }
      ]
    },
    {
      id: 3,
      title: "高级特性实现",
      completed: false,
      lessons: [
        { id: 7, title: "依赖缓存优化", completed: false },
        { id: 8, title: "多阶段构建", completed: false },
        { id: 9, title: "安全扫描集成", completed: false }
      ]
    },
    {
      id: 4,
      title: "部署和发布",
      completed: false,
      lessons: [
        { id: 10, title: "打包Buildpack", completed: false },
        { id: 11, title: "发布到仓库", completed: false },
        { id: 12, title: "持续集成配置", completed: false }
      ]
    }
  ],
  totalLessons: 12,
  completedLessons: 0,
  progressPercentage: 0
};

// API路由
app.get('/api/buildpack-templates', (req, res) => {
  res.json(buildpackTemplates);
});

app.get('/api/learning-progress', (req, res) => {
  res.json(learningProgress);
});

app.post('/api/complete-lesson', (req, res) => {
  const { moduleId, lessonId } = req.body;
  
  const module = learningProgress.modules.find(m => m.id === moduleId);
  if (module) {
    const lesson = module.lessons.find(l => l.id === lessonId);
    if (lesson && !lesson.completed) {
      lesson.completed = true;
      learningProgress.completedLessons++;
      learningProgress.progressPercentage = 
        Math.round((learningProgress.completedLessons / learningProgress.totalLessons) * 100);
      
      // 检查模块是否完成
      if (module.lessons.every(l => l.completed)) {
        module.completed = true;
      }
      
      res.json({ success: true, progress: learningProgress });
      return;
    }
  }
  
  res.json({ success: false, message: "Lesson not found" });
});

app.get('/api/create-buildpack', (req, res) => {
  const { name, language, description } = req.query;
  
  if (!name || !language) {
    return res.status(400).json({ 
      error: "Name and language are required" 
    });
  }
  
  const template = buildpackTemplates[language];
  if (!template) {
    return res.status(400).json({ 
      error: "Unsupported language" 
    });
  }
  
  const buildpack = {
    ...template,
    name: name,
    description: description || template.description
  };
  
  res.json({
    success: true,
    buildpack: buildpack,
    message: `Buildpack '${name}' created successfully for ${language}`
  });
});

// 静态文件服务
app.get('/', (req, res) => {
  res.send(`
    <!DOCTYPE html>
    <html lang="zh-CN">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>从零创建Buildpack</title>
      <style>
        body {
          font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
          margin: 0;
          padding: 20px;
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          color: #333;
        }
        .container {
          max-width: 1200px;
          margin: 0 auto;
          background: white;
          border-radius: 12px;
          padding: 30px;
          box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        }
        .header {
          text-align: center;
          margin-bottom: 30px;
        }
        .header h1 {
          color: #4a5568;
          margin-bottom: 10px;
        }
        .header p {
          color: #718096;
          font-size: 18px;
        }
        .progress-bar {
          background: #e2e8f0;
          border-radius: 10px;
          height: 20px;
          margin: 20px 0;
          overflow: hidden;
        }
        .progress-fill {
          background: linear-gradient(90deg, #48bb78, #38a169);
          height: 100%;
          border-radius: 10px;
          transition: width 0.3s ease;
        }
        .modules-grid {
          display: grid;
          grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
          gap: 20px;
          margin-top: 30px;
        }
        .module-card {
          background: #f7fafc;
          border: 1px solid #e2e8f0;
          border-radius: 8px;
          padding: 20px;
        }
        .module-card h3 {
          color: #2d3748;
          margin-bottom: 15px;
        }
        .lesson-item {
          display: flex;
          align-items: center;
          margin: 8px 0;
        }
        .lesson-checkbox {
          margin-right: 10px;
        }
        .completed {
          color: #48bb78;
          text-decoration: line-through;
        }
        .api-section {
          background: #edf2f7;
          padding: 20px;
          border-radius: 8px;
          margin-top: 30px;
        }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <h1>🚀 从零创建Buildpack</h1>
          <p>学习如何从基础开始创建完整的Cloud Native Buildpack</p>
        </div>
        
        <div class="progress-section">
          <h3>学习进度: <span id="progress-percentage">0%</span></h3>
          <div class="progress-bar">
            <div class="progress-fill" style="width: 0%"></div>
          </div>
        </div>
        
        <div class="modules-grid" id="modules-container">
          <!-- 模块内容将通过JavaScript动态加载 -->
        </div>
        
        <div class="api-section">
          <h3>📡 API端点</h3>
          <ul>
            <li><strong>GET /api/buildpack-templates</strong> - 获取Buildpack模板</li>
            <li><strong>GET /api/learning-progress</strong> - 获取学习进度</li>
            <li><strong>POST /api/complete-lesson</strong> - 标记课程完成</li>
            <li><strong>GET /api/create-buildpack</strong> - 创建Buildpack</li>
          </ul>
        </div>
      </div>
      
      <script>
        // 加载学习进度
        async function loadProgress() {
          try {
            const response = await fetch('/api/learning-progress');
            const progress = await response.json();
            
            // 更新进度条
            document.getElementById('progress-percentage').textContent = 
              progress.progressPercentage + '%';
            document.querySelector('.progress-fill').style.width = 
              progress.progressPercentage + '%';
            
            // 渲染模块
            renderModules(progress.modules);
          } catch (error) {
            console.error('Error loading progress:', error);
          }
        }
        
        function renderModules(modules) {
          const container = document.getElementById('modules-container');
          container.innerHTML = modules.map(module => `
            <div class="module-card">
              <h3>${module.id}. ${module.title} ${module.completed ? '✅' : ''}</h3>
              ${module.lessons.map(lesson => `
                <div class="lesson-item">
                  <input type="checkbox" class="lesson-checkbox" 
                         ${lesson.completed ? 'checked' : ''}
                         onchange="completeLesson(${module.id}, ${lesson.id})">
                  <span class="${lesson.completed ? 'completed' : ''}">
                    ${lesson.id}. ${lesson.title}
                  </span>
                </div>
              `).join('')}
            </div>
          `).join('');
        }
        
        async function completeLesson(moduleId, lessonId) {
          try {
            const response = await fetch('/api/complete-lesson', {
              method: 'POST',
              headers: {
                'Content-Type': 'application/json'
              },
              body: JSON.stringify({ moduleId: moduleId, lessonId: lessonId })
            });
            
            const result = await response.json();
            if (result.success) {
              loadProgress(); // 重新加载进度
            }
          } catch (error) {
            console.error('Error completing lesson:', error);
          }
        }
        
        // 初始化加载
        loadProgress();
      </script>
    </body>
    </html>
  `);
});

// 启动服务器
app.listen(PORT, () => {
  console.log(chalk.green(`🚀 从零创建Buildpack服务器启动成功!`));
  console.log(chalk.blue(`📍 本地访问: http://localhost:${PORT}`));
  console.log(chalk.yellow(`📚 学习如何从基础创建完整的Buildpack`));
  console.log(chalk.gray(`─────────────────────────────────────`));
});

module.exports = app;