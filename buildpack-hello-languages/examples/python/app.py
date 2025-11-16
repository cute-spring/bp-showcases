from flask import Flask, jsonify
import datetime
import os

app = Flask(__name__)

@app.route('/')
def hello():
    return jsonify({
        'message': 'Hello from Python Buildpack Demo!',
        'language': 'Python',
        'runtime': 'Python 3',
        'version': os.sys.version,
        'timestamp': datetime.datetime.now().isoformat()
    })

@app.route('/health')
def health():
    return jsonify({'status': 'healthy', 'platform': os.sys.platform})

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    print(f"Python server running on port {port}")
    print("Buildpack detection: ✅ Python detected")
    print("Dependencies installed: ✅ pip packages")
    app.run(host='0.0.0.0', port=port)