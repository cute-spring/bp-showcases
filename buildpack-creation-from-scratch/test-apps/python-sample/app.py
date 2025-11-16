from flask import Flask, jsonify
from datetime import datetime
import os
import sys

app = Flask(__name__)

@app.route('/')
def hello():
    return jsonify({
        'message': 'Hello from Python Buildpack Sample!',
        'timestamp': datetime.now().isoformat(),
        'python_version': sys.version,
        'environment': os.getenv('FLASK_ENV', 'development'),
        'endpoints': [
            '/health',
            '/info',
            '/env'
        ]
    })

@app.route('/health')
def health():
    return jsonify({
        'status': 'healthy',
        'timestamp': datetime.now().isoformat()
    })

@app.route('/info')
def info():
    return jsonify({
        'app': 'Python Sample Application',
        'version': '1.0.0',
        'description': 'A sample application for testing Buildpacks',
        'built_with': ['Python', 'Flask'],
        'features': ['REST API', 'Health checks', 'Environment info']
    })

@app.route('/env')
def env():
    safe_env_vars = [
        'FLASK_ENV', 'PORT', 'HOSTNAME',
        'PATH', 'HOME', 'PWD', 'LANG', 'PYTHONPATH'
    ]
    
    env_vars = {}
    for key in safe_env_vars:
        value = os.getenv(key)
        if value:
            env_vars[key] = value
    
    return jsonify({
        'environment_variables': env_vars,
        'total_count': len(env_vars)
    })

@app.errorhandler(404)
def not_found(error):
    return jsonify({
        'error': 'Endpoint not found',
        'path': request.path,
        'method': request.method
    }), 404

@app.errorhandler(500)
def internal_error(error):
    return jsonify({
        'error': 'Internal server error',
        'message': str(error)
    }), 500

if __name__ == '__main__':
    port = int(os.getenv('PORT', 3000))
    host = os.getenv('HOST', '0.0.0.0')
    
    print(f"🚀 Python sample app starting on {host}:{port}")
    print(f"📍 Local: http://localhost:{port}")
    print(f"🌐 Health: http://localhost:{port}/health")
    print(f"ℹ️  Info: http://localhost:{port}/info")
    
    # 生产环境使用gunicorn，开发环境使用Flask开发服务器
    if os.getenv('FLASK_ENV') == 'production':
        from gunicorn.app.base import BaseApplication
        
        class FlaskApplication(BaseApplication):
            def __init__(self, app, options=None):
                self.options = options or {}
                self.application = app
                super().__init__()
            
            def load_config(self):
                config = {key: value for key, value in self.options.items() 
                         if key in self.cfg.settings and value is not None}
                for key, value in config.items():
                    self.cfg.set(key.lower(), value)
            
            def load(self):
                return self.application
        
        options = {
            'bind': f'{host}:{port}',
            'workers': 4,
            'timeout': 120,
            'accesslog': '-',
            'errorlog': '-'
        }
        
        FlaskApplication(app, options).run()
    else:
        app.run(host=host, port=port, debug=True)