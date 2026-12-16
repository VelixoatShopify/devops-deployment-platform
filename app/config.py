def build_app_info(app_name: str, environment: str) -> dict:
    if not app_name.strip():
        raise ValueError("app_name cannot be empty")

    if not environment.strip():
        raise ValueError("environment cannot be empty")

    return {
        "app_name": app_name,
        "environment": environment
    }
