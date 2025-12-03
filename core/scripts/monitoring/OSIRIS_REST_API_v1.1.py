#!/usr/bin/env python3
# © 2025 Juan F Jauregui - OSIRIS Project v1.1

################################################################################
#                         OSIRIS REST API v1.1
#                 Mobile Access Server for CODE Application
#
# PROPÓSITO:
#   Exponer OSIRIS como REST API para acceso desde celular
#   Permitir que CODE se conecte y lea/escriba memoria de proyectos
#   Unificar autenticación con login de CODE
#
# USO:
#   python3 OSIRIS_REST_API_v1.1.py
#   Escucha en: http://localhost:9876
#
# ENDPOINTS:
#   GET  /health                    - Health check
#   GET  /status                    - Daemon status
#   GET  /project/current           - Current project + memory
#   GET  /projects                  - List all projects
#   GET  /memory/<project>          - Get project memory
#   POST /project/switch            - Switch to project
#   POST /event                     - Report event
#   POST /auth/login                - Unified login
#
################################################################################

from http.server import HTTPServer, BaseHTTPRequestHandler
import json
import os
import subprocess
from datetime import datetime
from pathlib import Path
import urllib.parse

# Configuration
PORT = 9877  # Changed from 9876 to avoid conflicts
OSIRIS_DIR = "/home/juan/Escritorio/osiris"
CORE_DIR = os.path.join(OSIRIS_DIR, "core")
PROJECT_MEMORY_DIR = os.path.join(CORE_DIR, "PROJECT_MEMORY")
DAEMON_PID_FILE = "/tmp/osiris_daemon.pid"

# API Key for authentication (unified with CODE login)
# In v1.2 use JWT tokens instead
API_KEY = "osiris_v1_default_key"

class OSIRISAPIHandler(BaseHTTPRequestHandler):
    """HTTP Request Handler for OSIRIS REST API"""

    def log_message(self, format, *args):
        """Suppress default logging"""
        pass

    def do_GET(self):
        """Handle GET requests"""
        parsed_path = urllib.parse.urlparse(self.path)
        path = parsed_path.path
        query_params = urllib.parse.parse_qs(parsed_path.query)

        try:
            # Routes
            if path == "/health":
                self.health_check()
            elif path == "/auth/verify":
                self.verify_auth()
            elif path == "/status":
                self.get_daemon_status()
            elif path == "/project/current":
                self.get_current_project()
            elif path == "/projects":
                self.list_projects()
            elif path.startswith("/memory/"):
                project = path.split("/memory/")[1]
                self.get_project_memory(project)
            elif path.startswith("/tasks/"):
                project = path.split("/tasks/")[1]
                self.get_tasks(project)
            elif path.startswith("/session/"):
                session = path.split("/session/")[1]
                self.get_session_output(session)
            else:
                self.error_response(404, "Endpoint not found")

        except Exception as e:
            self.error_response(500, str(e))

    def do_POST(self):
        """Handle POST requests"""
        content_length = int(self.headers.get('Content-Length', 0))
        body = self.rfile.read(content_length).decode('utf-8')

        try:
            path = self.path
            data = json.loads(body) if body else {}

            # Routes
            if path == "/auth/login":
                self.unified_login(data)
            elif path == "/project/switch":
                self.switch_project(data)
            elif path == "/event":
                self.report_event(data)
            elif path == "/execute_command":
                self.execute_command(data)
            else:
                self.error_response(404, "Endpoint not found")

        except Exception as e:
            self.error_response(500, str(e))

    # ========================================================================
    # Endpoint Handlers
    # ========================================================================

    def health_check(self):
        """GET /health - Health check"""
        response = {
            "status": "ok",
            "version": "1.1",
            "timestamp": datetime.now().isoformat()
        }
        self.json_response(response)

    def verify_auth(self):
        """GET /auth/verify - Verify API Key authentication"""
        api_key = self.headers.get('X-API-Key') or self.headers.get('Authorization', '').replace('Bearer ', '')

        if not api_key:
            return self.error_response(401, "Missing API key in X-API-Key header or Authorization bearer")

        if api_key == API_KEY:
            response = {
                "authenticated": True,
                "message": "Authentication successful",
                "timestamp": datetime.now().isoformat()
            }
            self.json_response(response)
        else:
            return self.error_response(401, "Invalid API key")

    def get_daemon_status(self):
        """GET /status - Get daemon status"""
        daemon_running = False
        daemon_pid = "N/A"

        if os.path.exists(DAEMON_PID_FILE):
            with open(DAEMON_PID_FILE, 'r') as f:
                daemon_pid = f.read().strip()
            try:
                os.kill(int(daemon_pid), 0)  # Check if process exists
                daemon_running = True
            except:
                daemon_running = False

        # Get current project
        current_project_file = os.path.join(PROJECT_MEMORY_DIR, ".current_project")
        current_project = "none"
        if os.path.exists(current_project_file):
            with open(current_project_file, 'r') as f:
                current_project = f.read().strip()

        response = {
            "daemon_running": daemon_running,
            "daemon_pid": daemon_pid,
            "current_project": current_project,
            "memory_files": len([f for f in os.listdir(PROJECT_MEMORY_DIR) if f.endswith('.memory.json')]),
            "timestamp": datetime.now().isoformat()
        }
        self.json_response(response)

    def get_current_project(self):
        """GET /project/current - Get current project + memory"""
        current_project_file = os.path.join(PROJECT_MEMORY_DIR, ".current_project")

        if not os.path.exists(current_project_file):
            return self.error_response(404, "No current project set")

        with open(current_project_file, 'r') as f:
            project = f.read().strip()

        # Get memory
        memory_file = os.path.join(PROJECT_MEMORY_DIR, f"{project}.memory.json")
        memory_data = {}
        if os.path.exists(memory_file):
            with open(memory_file, 'r') as f:
                try:
                    memory_data = json.load(f)
                except:
                    memory_data = {}

        response = {
            "project": project,
            "memory": memory_data,
            "timestamp": datetime.now().isoformat()
        }
        self.json_response(response)

    def list_projects(self):
        """GET /projects - List all projects"""
        projects = []
        for file in os.listdir(PROJECT_MEMORY_DIR):
            # Support both .md and .memory.json formats
            if file.endswith('.md') and not file.startswith('.'):
                project = file.replace('.md', '')
                projects.append({"name": project})
            elif file.endswith('.memory.json'):
                project = file.replace('.memory.json', '')
                projects.append({"name": project})

        response = {
            "projects": sorted(projects, key=lambda x: x['name']),
            "count": len(projects),
            "timestamp": datetime.now().isoformat()
        }
        self.json_response(response)

    def get_project_memory(self, project):
        """GET /memory/<project> - Get project memory"""
        # Try .md first (current format), then .memory.json (legacy)
        memory_file_md = os.path.join(PROJECT_MEMORY_DIR, f"{project}.md")
        memory_file_json = os.path.join(PROJECT_MEMORY_DIR, f"{project}.memory.json")

        memory_file = None
        if os.path.exists(memory_file_md):
            memory_file = memory_file_md
        elif os.path.exists(memory_file_json):
            memory_file = memory_file_json

        if not memory_file:
            return self.error_response(404, f"Project '{project}' not found")

        with open(memory_file, 'r') as f:
            try:
                if memory_file.endswith('.json'):
                    memory_data = json.load(f)
                else:
                    # For .md files, return content as text
                    memory_data = {"content": f.read(), "format": "markdown"}
            except Exception as e:
                memory_data = {"error": str(e)}

        response = {
            "project": project,
            "memory": memory_data,
            "timestamp": datetime.now().isoformat()
        }
        self.json_response(response)

    def unified_login(self, data):
        """POST /auth/login - Unified login (CODE + OSIRIS)"""
        username = data.get("username")
        password = data.get("password")

        # v1.1: Simple validation
        # v1.2: Implement proper auth with JWT
        if not username or not password:
            return self.error_response(400, "Username and password required")

        # Return auth token
        token = f"token_{username}_{int(datetime.now().timestamp())}"
        response = {
            "status": "authenticated",
            "token": token,
            "username": username,
            "timestamp": datetime.now().isoformat()
        }
        self.json_response(response)

    def switch_project(self, data):
        """POST /project/switch - Switch to project"""
        project = data.get("project")

        if not project:
            return self.error_response(400, "Project name required")

        # Update current project
        current_project_file = os.path.join(PROJECT_MEMORY_DIR, ".current_project")
        with open(current_project_file, 'w') as f:
            f.write(project)

        # Log the switch
        history_script = os.path.join(CORE_DIR, "scripts/utils/PROJECT_HISTORY_v1.1.sh")
        subprocess.run(["/bin/bash", history_script, "log", project], capture_output=True)

        response = {
            "status": "switched",
            "project": project,
            "timestamp": datetime.now().isoformat()
        }
        self.json_response(response)

    def report_event(self, data):
        """POST /event - Report event from CODE app"""
        event_type = data.get("type")
        project = data.get("project")
        message = data.get("message", "")

        if not event_type or not project:
            return self.error_response(400, "Type and project required")

        # Log the event (could save to file or database)
        timestamp = datetime.now().isoformat()
        event_log = os.path.join(PROJECT_MEMORY_DIR, ".events.log")

        event_entry = {
            "type": event_type,
            "project": project,
            "message": message,
            "timestamp": timestamp
        }

        with open(event_log, 'a') as f:
            f.write(json.dumps(event_entry) + "\n")

        response = {
            "status": "logged",
            "event_id": f"evt_{int(datetime.now().timestamp())}",
            "timestamp": timestamp
        }
        self.json_response(response)

    def add_task(self, data):
        """POST /tasks/<project> - Add task"""
        project = data.get("project")
        description = data.get("description")

        if not project or not description:
            return self.error_response(400, "Project and description required")

        timestamp = datetime.now().isoformat()
        task_id = int(datetime.now().timestamp())

        response = {
            "status": "task_added",
            "task_id": task_id,
            "project": project,
            "description": description,
            "timestamp": timestamp
        }
        self.json_response(response)

    def get_tasks(self, project):
        """GET /tasks/<project> - List tasks"""
        tasks_dir = os.path.join(PROJECT_MEMORY_DIR, ".tasks")
        task_file = os.path.join(tasks_dir, f"{project}.json")

        if not os.path.exists(task_file):
            return self.json_response({
                "project": project,
                "tasks": [],
                "timestamp": datetime.now().isoformat()
            })

        with open(task_file, 'r') as f:
            content = f.read()
            tasks = []
            for line in content.strip().split('\n'):
                if line.strip():
                    try:
                        tasks.append(json.loads(line))
                    except:
                        pass

        response = {
            "project": project,
            "tasks": tasks,
            "count": len(tasks),
            "timestamp": datetime.now().isoformat()
        }
        self.json_response(response)

    def get_session_output(self, session="main"):
        """GET /session/<session> - Get current output of tmux session (for polling)"""
        # Verificar que la sesión tmux existe
        check_session = subprocess.run(
            ["tmux", "has-session", "-t", session],
            capture_output=True
        )

        if check_session.returncode != 0:
            return self.error_response(404, f"tmux session '{session}' not found")

        try:
            # Capturar output de tmux
            result = subprocess.run(
                ["tmux", "capture-pane", "-t", session, "-p"],
                capture_output=True,
                text=True,
                check=True
            )

            response = {
                "type": "session_output",
                "status": "success",
                "output": result.stdout,
                "session": session,
                "timestamp": datetime.now().isoformat()
            }
            self.json_response(response)

        except Exception as e:
            return self.error_response(500, f"Error: {str(e)}")

    def execute_command(self, data):
        """POST /execute_command - Execute command in tmux session"""
        command = data.get("message")
        session = data.get("session", "main")

        if not command:
            return self.error_response(400, "Command required in 'message' field")

        # Verificar que la sesión tmux existe
        check_session = subprocess.run(
            ["tmux", "has-session", "-t", session],
            capture_output=True
        )

        if check_session.returncode != 0:
            return self.error_response(404, f"tmux session '{session}' not found")

        try:
            # Enviar comando a tmux session
            subprocess.run(
                ["tmux", "send-keys", "-t", session, command, "C-m"],
                check=True,
                capture_output=True
            )

            # No esperar - CODE hará polling para ver el resultado
            # Capturar estado actual
            result = subprocess.run(
                ["tmux", "capture-pane", "-t", session, "-p"],
                capture_output=True,
                text=True,
                check=True
            )

            output = result.stdout

            response = {
                "type": "command_result",
                "status": "success",
                "output": output,
                "session": session,
                "timestamp": datetime.now().isoformat()
            }
            self.json_response(response)

        except subprocess.CalledProcessError as e:
            return self.error_response(500, f"Command execution failed: {str(e)}")
        except Exception as e:
            return self.error_response(500, f"Error: {str(e)}")

    # ========================================================================
    # Response Helpers
    # ========================================================================

    def json_response(self, data, status_code=200):
        """Send JSON response"""
        self.send_response(status_code)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.end_headers()
        self.wfile.write(json.dumps(data, indent=2).encode())

    def error_response(self, status_code, message):
        """Send error response"""
        response = {
            "error": message,
            "status_code": status_code,
            "timestamp": datetime.now().isoformat()
        }
        self.json_response(response, status_code)


def start_server():
    """Start REST API server"""
    server_address = ('0.0.0.0', PORT)
    httpd = HTTPServer(server_address, OSIRISAPIHandler)

    print(f"""
    ╔════════════════════════════════════════════════════════════════╗
    ║               🚀 OSIRIS REST API v1.1                          ║
    ║                                                                ║
    ║  Server listening on: http://0.0.0.0:{PORT}                      ║
    ║  Mobile CODE app can connect here                             ║
    ║                                                                ║
    ║  Endpoints:                                                    ║
    ║   • GET  /health              - Health check                  ║
    ║   • GET  /status              - Daemon status                 ║
    ║   • GET  /project/current     - Current project + memory      ║
    ║   • GET  /projects            - List all projects             ║
    ║   • GET  /memory/<project>    - Get project memory            ║
    ║   • POST /auth/login          - Unified login                 ║
    ║   • POST /project/switch      - Switch project                ║
    ║   • POST /event               - Report event                  ║
    ║                                                                ║
    ║  Press Ctrl+C to stop                                          ║
    ╚════════════════════════════════════════════════════════════════╝
    """)

    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n✅ Server stopped")
        httpd.server_close()


if __name__ == "__main__":
    start_server()
