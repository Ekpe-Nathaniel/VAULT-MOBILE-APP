import re
from typing import Dict, Tuple


def validate_email(email: str) -> Tuple[bool, str]:
    pattern = r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$"
    if not re.match(pattern, email):
        return False, "Invalid email format"
    return True, ""


def validate_password_strength(password: str) -> Tuple[bool, str]:
    errors = []
    if len(password) < 8:
        errors.append("at least 8 characters")
    if not re.search(r"[A-Z]", password):
        errors.append("an uppercase letter")
    if not re.search(r"[a-z]", password):
        errors.append("a lowercase letter")
    if not re.search(r"\d", password):
        errors.append("a number")
    if not re.search(r"[!@#$%^&*(),.?\":{}|<>_\-+=~`[\]\\;'/]", password):
        errors.append("a special character")
    if errors:
        return False, "Password must contain " + ", ".join(errors)
    return True, ""


def validate_username(username: str) -> Tuple[bool, str]:
    if len(username) < 3:
        return False, "Username must be at least 3 characters"
    if not re.match(r"^[a-zA-Z0-9_]+$", username):
        return False, "Username can only contain letters, numbers, and underscores"
    return True, ""
