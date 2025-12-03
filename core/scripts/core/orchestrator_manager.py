#!/usr/bin/env python3
# © 2025 Juan F Jauregui - OSIRIS Project v1.1
"""
Orchestrator Manager for Multi-Instance Claude Code System
Manages instance coordination, resource locking, and task queue
Version: 1.0.0
"""

import json
import os
import time
import logging
import uuid
import threading
from datetime import datetime
from typing import Dict, List, Optional, Any
from pathlib import Path
from dataclasses import dataclass, asdict, field
import hashlib

# ============================================================================
# LOGGING CONFIGURATION
# ============================================================================

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


# ============================================================================
# DATA CLASSES
# ============================================================================

@dataclass
class InstanceContext:
    """Context information for a Claude instance"""
    project: str = ""
    file_being_edited: Optional[str] = None
    compilation_status: str = "idle"  # idle, compiling, compiled, failed
    last_compilation: Optional[str] = None


@dataclass
class InstanceCapabilities:
    """Capabilities of a Claude instance"""
    can_compile: bool = True
    can_edit_code: bool = True
    can_commit_to_git: bool = True
    can_run_tests: bool = True


@dataclass
class InstanceHealth:
    """Health metrics of a Claude instance"""
    response_time_ms: int = 0
    error_count: int = 0
    last_error: Optional[str] = None
    uptime_seconds: int = 0


@dataclass
class Task:
    """Task in the queue"""
    id: str = field(default_factory=lambda: str(uuid.uuid4())[:8])
    priority: int = 5  # 1-10, 10 is highest
    status: str = "pending"  # pending, assigned, in_progress, completed, failed
    assigned_to: Optional[str] = None
    created_at: str = field(default_factory=lambda: datetime.utcnow().isoformat() + 'Z')
    started_at: Optional[str] = None
    completed_at: Optional[str] = None
    description: str = ""
    requires_resources: List[str] = field(default_factory=list)
    retries_left: int = 3
    estimated_duration_seconds: int = 300


@dataclass
class Instance:
    """Claude instance"""
    id: str
    type: str = "main"  # main, dev, testing, api
    status: str = "idle"  # idle, busy, waiting_for_input, error, offline
    created_at: str = field(default_factory=lambda: datetime.utcnow().isoformat() + 'Z')
    last_activity: str = field(default_factory=lambda: datetime.utcnow().isoformat() + 'Z')
    current_task: Optional[str] = None
    locked_resources: List[str] = field(default_factory=list)
    process_pid: Optional[int] = None
    context: InstanceContext = field(default_factory=InstanceContext)
    capabilities: InstanceCapabilities = field(default_factory=InstanceCapabilities)
    health: InstanceHealth = field(default_factory=InstanceHealth)


# ============================================================================
# ORCHESTRATOR MANAGER CLASS
# ============================================================================

class OrchestratorManager:
    """
    Manages multi-instance Claude Code sessions
    Handles coordination, resource locking, and task queue
    """

    def __init__(self, orchestrator_file: str = None):
        # Portabilidad: determinar ruta dinámicamente
        if orchestrator_file is None:
            script_dir = Path(__file__).parent
            orchestrator_file = str(script_dir / "ORCHESTRATOR.json")
        """Initialize the orchestrator manager"""
        self.orchestrator_file = orchestrator_file
        self.lock = threading.RLock()

        # Load or initialize orchestrator
        self.data = self._load_orchestrator()
        logger.info(f"✅ Orchestrator Manager initialized - {self.orchestrator_file}")

    # ========================================================================
    # FILE OPERATIONS
    # ========================================================================

    def _load_orchestrator(self) -> Dict[str, Any]:
        """Load orchestrator from file or create default"""
        if os.path.exists(self.orchestrator_file):
            try:
                with open(self.orchestrator_file, 'r') as f:
                    return json.load(f)
            except Exception as e:
                logger.error(f"❌ Error loading orchestrator: {e}")
                return self._create_default_orchestrator()
        return self._create_default_orchestrator()

    def _create_default_orchestrator(self) -> Dict[str, Any]:
        """Create default orchestrator structure"""
        return {
            "orchestrator_version": "1.0.0",
            "created_at": datetime.utcnow().isoformat() + 'Z',
            "last_updated": datetime.utcnow().isoformat() + 'Z',
            "active_instances": [],
            "task_queue": [],
            "resources": {
                "file_locks": {},
                "exclusive_access": [],
                "shared_resources": []
            },
            "conflicts_log": [],
            "configuration": {
                "max_concurrent_instances": 5,
                "max_concurrent_compilations": 1,
                "resource_lock_timeout_seconds": 3600,
                "task_timeout_seconds": 7200,
                "health_check_interval_seconds": 30,
                "cleanup_inactive_after_seconds": 1800,
                "enable_auto_recovery": True,
                "enable_conflict_detection": True,
                "enable_task_queue": True,
                "log_all_conflicts": True
            },
            "monitoring": {
                "total_instances_ever": 1,
                "total_tasks_completed": 0,
                "total_conflicts": 0,
                "avg_task_duration_seconds": 0.0,
                "system_uptime_hours": 0.0,
                "last_maintenance": None
            }
        }

    def _save_orchestrator(self) -> bool:
        """Save orchestrator to file"""
        try:
            self.data['last_updated'] = datetime.utcnow().isoformat() + 'Z'
            with open(self.orchestrator_file, 'w') as f:
                json.dump(self.data, f, indent=2)
            return True
        except Exception as e:
            logger.error(f"❌ Error saving orchestrator: {e}")
            return False

    # ========================================================================
    # INSTANCE MANAGEMENT
    # ========================================================================

    def register_instance(self, instance_id: str, instance_type: str = "main") -> bool:
        """
        Register a new Claude instance

        Args:
            instance_id: Unique identifier (e.g., 'main_01', 'dev_01')
            instance_type: Type of instance (main, dev, testing, api)

        Returns:
            True if registered, False if already exists
        """
        with self.lock:
            # Check if instance already exists
            if self._get_instance(instance_id):
                logger.warning(f"⚠️ Instance {instance_id} already registered")
                return False

            # Check max instances
            if len(self.data['active_instances']) >= self.data['configuration']['max_concurrent_instances']:
                logger.error(f"❌ Max concurrent instances reached ({self.data['configuration']['max_concurrent_instances']})")
                return False

            instance = Instance(
                id=instance_id,
                type=instance_type,
                status="idle"
            )

            self.data['active_instances'].append(asdict(instance))
            self.data['monitoring']['total_instances_ever'] += 1

            if self._save_orchestrator():
                logger.info(f"✅ Instance registered: {instance_id} (type: {instance_type})")
                return True
            return False

    def unregister_instance(self, instance_id: str) -> bool:
        """Unregister a Claude instance"""
        with self.lock:
            # Release all locks
            self._release_all_locks(instance_id)

            # Remove instance
            self.data['active_instances'] = [
                inst for inst in self.data['active_instances']
                if inst['id'] != instance_id
            ]

            if self._save_orchestrator():
                logger.info(f"✅ Instance unregistered: {instance_id}")
                return True
            return False

    def _get_instance(self, instance_id: str) -> Optional[Dict]:
        """Get instance data"""
        for inst in self.data['active_instances']:
            if inst['id'] == instance_id:
                return inst
        return None

    def update_instance_status(self, instance_id: str, status: str) -> bool:
        """Update instance status"""
        with self.lock:
            instance = self._get_instance(instance_id)
            if not instance:
                logger.error(f"❌ Instance not found: {instance_id}")
                return False

            instance['status'] = status
            instance['last_activity'] = datetime.utcnow().isoformat() + 'Z'
            return self._save_orchestrator()

    # ========================================================================
    # RESOURCE LOCKING
    # ========================================================================

    def lock_resource(self, instance_id: str, resource: str, exclusive: bool = False) -> bool:
        """
        Lock a resource for an instance

        Args:
            instance_id: Instance requesting lock
            resource: Resource identifier
            exclusive: If True, only one instance can hold lock

        Returns:
            True if lock acquired, False otherwise
        """
        with self.lock:
            # Check if resource is already locked (exclusive)
            if exclusive:
                for lock in self.data['resources']['exclusive_access']:
                    if lock['resource'] == resource:
                        logger.warning(f"⚠️ Resource locked exclusively: {resource} by {lock['held_by']}")
                        return False

            instance = self._get_instance(instance_id)
            if not instance:
                logger.error(f"❌ Instance not found: {instance_id}")
                return False

            # Add lock
            if exclusive:
                self.data['resources']['exclusive_access'].append({
                    'resource': resource,
                    'held_by': instance_id,
                    'acquired_at': datetime.utcnow().isoformat() + 'Z'
                })

            instance['locked_resources'].append(resource)

            if self._save_orchestrator():
                logger.info(f"✅ Resource locked: {resource} (by {instance_id}, exclusive={exclusive})")
                return True
            return False

    def unlock_resource(self, instance_id: str, resource: str) -> bool:
        """Release a resource lock"""
        with self.lock:
            instance = self._get_instance(instance_id)
            if not instance:
                return False

            if resource in instance['locked_resources']:
                instance['locked_resources'].remove(resource)

            # Remove from exclusive access
            self.data['resources']['exclusive_access'] = [
                lock for lock in self.data['resources']['exclusive_access']
                if not (lock['resource'] == resource and lock['held_by'] == instance_id)
            ]

            return self._save_orchestrator()

    def _release_all_locks(self, instance_id: str) -> bool:
        """Release all locks held by an instance"""
        with self.lock:
            instance = self._get_instance(instance_id)
            if instance:
                instance['locked_resources'] = []

            self.data['resources']['exclusive_access'] = [
                lock for lock in self.data['resources']['exclusive_access']
                if lock['held_by'] != instance_id
            ]

            return self._save_orchestrator()

    # ========================================================================
    # TASK QUEUE MANAGEMENT
    # ========================================================================

    def add_task(self, description: str, priority: int = 5,
                 requires_resources: List[str] = None,
                 estimated_duration: int = 300) -> str:
        """
        Add a task to the queue

        Returns:
            Task ID
        """
        with self.lock:
            task = Task(
                priority=max(1, min(10, priority)),
                description=description,
                requires_resources=requires_resources or [],
                estimated_duration_seconds=estimated_duration
            )

            self.data['task_queue'].append(asdict(task))
            self._save_orchestrator()

            logger.info(f"✅ Task added: {task.id} (priority: {task.priority})")
            return task.id

    def assign_task(self, task_id: str, instance_id: str) -> bool:
        """Assign a task to an instance"""
        with self.lock:
            task = self._get_task(task_id)
            instance = self._get_instance(instance_id)

            if not task or not instance:
                return False

            # Check if instance has required resources
            for resource in task['requires_resources']:
                if resource not in instance['locked_resources']:
                    logger.warning(f"⚠️ Instance {instance_id} missing resource: {resource}")
                    return False

            task['status'] = 'assigned'
            task['assigned_to'] = instance_id
            instance['current_task'] = task_id
            instance['status'] = 'busy'

            return self._save_orchestrator()

    def complete_task(self, task_id: str) -> bool:
        """Mark a task as completed"""
        with self.lock:
            task = self._get_task(task_id)
            if not task:
                return False

            task['status'] = 'completed'
            task['completed_at'] = datetime.utcnow().isoformat() + 'Z'

            # Update instance
            if task['assigned_to']:
                instance = self._get_instance(task['assigned_to'])
                if instance:
                    instance['current_task'] = None
                    instance['status'] = 'idle'

            self.data['monitoring']['total_tasks_completed'] += 1
            return self._save_orchestrator()

    def _get_task(self, task_id: str) -> Optional[Dict]:
        """Get task from queue"""
        for task in self.data['task_queue']:
            if task['id'] == task_id:
                return task
        return None

    # ========================================================================
    # CONFLICT DETECTION
    # ========================================================================

    def detect_conflicts(self) -> List[Dict]:
        """Detect resource conflicts between instances"""
        conflicts = []

        with self.lock:
            instances = self.data['active_instances']

            # Check for conflicting file locks
            file_locks = self.data['resources']['file_locks']
            for file_path, lock_info in file_locks.items():
                locked_by = lock_info.get('locked_by')
                if locked_by:
                    instance = self._get_instance(locked_by)
                    if instance and instance['status'] not in ['busy', 'waiting_for_input']:
                        conflicts.append({
                            'timestamp': datetime.utcnow().isoformat() + 'Z',
                            'type': 'stale_lock',
                            'resource': file_path,
                            'instance': locked_by
                        })

            # Check for shared resource conflicts
            for resource_info in self.data['resources']['shared_resources']:
                resource = resource_info.get('resource')
                accessed_by = resource_info.get('accessed_by', [])

                if len(accessed_by) > 1:
                    conflicts.append({
                        'timestamp': datetime.utcnow().isoformat() + 'Z',
                        'type': 'concurrent_access',
                        'resource': resource,
                        'instances': accessed_by
                    })

        return conflicts

    def log_conflict(self, instance_1: str, instance_2: str, resource: str,
                    resolution: str = "queued", severity: str = "medium") -> bool:
        """Log a conflict"""
        with self.lock:
            conflict = {
                'timestamp': datetime.utcnow().isoformat() + 'Z',
                'instance_1': instance_1,
                'instance_2': instance_2,
                'resource': resource,
                'resolution': resolution,
                'severity': severity
            }

            self.data['conflicts_log'].append(conflict)
            self.data['monitoring']['total_conflicts'] += 1

            logger.warning(f"⚠️ Conflict: {instance_1} vs {instance_2} on {resource} ({severity})")
            return self._save_orchestrator()

    # ========================================================================
    # MONITORING & HEALTH
    # ========================================================================

    def get_instance_list(self) -> List[Dict]:
        """Get list of active instances"""
        with self.lock:
            return self.data['active_instances']

    def get_task_queue(self) -> List[Dict]:
        """Get current task queue"""
        with self.lock:
            return sorted(self.data['task_queue'],
                         key=lambda t: t['priority'],
                         reverse=True)

    def get_system_status(self) -> Dict[str, Any]:
        """Get overall system status"""
        with self.lock:
            active_instances = len(self.data['active_instances'])
            pending_tasks = len([t for t in self.data['task_queue'] if t['status'] == 'pending'])
            total_conflicts = self.data['monitoring']['total_conflicts']

            return {
                'active_instances': active_instances,
                'pending_tasks': pending_tasks,
                'total_conflicts': total_conflicts,
                'system_uptime_hours': self.data['monitoring']['system_uptime_hours'],
                'last_updated': self.data['last_updated']
            }

    # ========================================================================
    # CLEANUP & MAINTENANCE
    # ========================================================================

    def cleanup_inactive_instances(self) -> List[str]:
        """Remove instances inactive for too long"""
        removed = []
        timeout = self.data['configuration']['cleanup_inactive_after_seconds']

        with self.lock:
            current_time = datetime.utcnow()
            to_remove = []

            for inst in self.data['active_instances']:
                last_activity = datetime.fromisoformat(inst['last_activity'].replace('Z', '+00:00'))
                idle_seconds = (current_time - last_activity).total_seconds()

                if idle_seconds > timeout and inst['status'] == 'idle':
                    to_remove.append(inst['id'])

            for instance_id in to_remove:
                self.unregister_instance(instance_id)
                removed.append(instance_id)

            if removed:
                logger.info(f"✅ Cleaned up {len(removed)} inactive instances")

        return removed


# ============================================================================
# CLI INTERFACE
# ============================================================================

def main():
    """CLI interface for orchestrator"""
    import sys

    orchestrator = OrchestratorManager()

    if len(sys.argv) < 2:
        print("Usage: orchestrator_manager.py <command> [args...]")
        print("\nCommands:")
        print("  register <instance_id> [type]     - Register instance")
        print("  unregister <instance_id>          - Unregister instance")
        print("  status <instance_id> <status>     - Update instance status")
        print("  lock <instance_id> <resource>     - Lock resource")
        print("  unlock <instance_id> <resource>   - Unlock resource")
        print("  add-task <description> [priority] - Add task to queue")
        print("  list-instances                    - List all instances")
        print("  list-tasks                        - List task queue")
        print("  system-status                     - Get system status")
        print("  detect-conflicts                  - Detect conflicts")
        return

    command = sys.argv[1]

    if command == "register" and len(sys.argv) >= 3:
        instance_type = sys.argv[3] if len(sys.argv) > 3 else "main"
        orchestrator.register_instance(sys.argv[2], instance_type)

    elif command == "unregister" and len(sys.argv) >= 3:
        orchestrator.unregister_instance(sys.argv[2])

    elif command == "status" and len(sys.argv) >= 4:
        orchestrator.update_instance_status(sys.argv[2], sys.argv[3])

    elif command == "lock" and len(sys.argv) >= 4:
        orchestrator.lock_resource(sys.argv[2], sys.argv[3])

    elif command == "unlock" and len(sys.argv) >= 4:
        orchestrator.unlock_resource(sys.argv[2], sys.argv[3])

    elif command == "add-task" and len(sys.argv) >= 3:
        priority = int(sys.argv[3]) if len(sys.argv) > 3 else 5
        task_id = orchestrator.add_task(sys.argv[2], priority)
        print(f"Task created: {task_id}")

    elif command == "list-instances":
        instances = orchestrator.get_instance_list()
        print(json.dumps(instances, indent=2))

    elif command == "list-tasks":
        tasks = orchestrator.get_task_queue()
        print(json.dumps(tasks, indent=2))

    elif command == "system-status":
        status = orchestrator.get_system_status()
        print(json.dumps(status, indent=2))

    elif command == "detect-conflicts":
        conflicts = orchestrator.detect_conflicts()
        print(json.dumps(conflicts, indent=2))

    else:
        print(f"Unknown command: {command}")


if __name__ == "__main__":
    main()
