from datetime import datetime, timedelta
from typing import Optional, Tuple
import uuid

from sqlalchemy.orm import Session
from sqlalchemy import or_
from jose import jwt

from app.config import settings
from app.models.user import User, RefreshToken, EmailVerificationToken, PasswordResetToken
from app.utils.security import (
    hash_password, verify_password,
    create_access_token, create_refresh_token,
    verify_token, create_verification_token, create_reset_token,
)
from app.schemas.auth import SignUpRequest, LoginRequest, GoogleAuthRequest, UpdateProfileRequest


class AuthService:
    @staticmethod
    def signup(db: Session, request: SignUpRequest) -> Tuple[Optional[dict], Optional[str], int]:
        existing = db.query(User).filter(
            or_(User.email == request.email, User.username == request.username)
        ).first()
        if existing:
            if existing.email == request.email:
                return None, "Email already registered", 409
            return None, "Username already taken", 409

        user = User(
            id=uuid.uuid4(),
            email=request.email,
            username=request.username,
            password_hash=hash_password(request.password),
            full_name=request.full_name,
            is_verified=False,
            is_active=True,
        )
        db.add(user)
        db.flush()

        verification_token = EmailVerificationToken(
            id=uuid.uuid4(),
            user_id=user.id,
            token=create_verification_token(),
            expires_at=datetime.utcnow() + timedelta(hours=settings.VERIFICATION_TOKEN_EXPIRE_HOURS),
        )
        db.add(verification_token)
        db.commit()

        return {
            "message": "Account created successfully. Please check your email to verify your account.",
            "user": user,
        }, None, 201

    @staticmethod
    def login(db: Session, request: LoginRequest) -> Tuple[Optional[dict], Optional[str], int]:
        user = db.query(User).filter(User.email == request.email).first()
        if not user:
            return None, "Invalid email or password", 401
        if not user.password_hash:
            return None, "This account uses Google sign-in. Please sign in with Google.", 401
        if not verify_password(request.password, user.password_hash):
            return None, "Invalid email or password", 401
        if not user.is_active:
            return None, "Account is deactivated", 403

        access_token = create_access_token(str(user.id))
        refresh_token_str = create_refresh_token(str(user.id))

        refresh_token = RefreshToken(
            id=uuid.uuid4(),
            user_id=user.id,
            token=refresh_token_str,
            expires_at=datetime.utcnow() + timedelta(days=settings.REFRESH_TOKEN_EXPIRE_DAYS),
        )
        db.add(refresh_token)

        user.last_login = datetime.utcnow()
        db.commit()

        return {
            "access_token": access_token,
            "refresh_token": refresh_token_str,
            "token_type": "bearer",
            "user": user,
        }, None, 200

    @staticmethod
    def google_auth(db: Session, request: GoogleAuthRequest) -> Tuple[Optional[dict], Optional[str], int]:
        try:
            payload = jwt.decode(
                request.id_token,
                settings.SECRET_KEY,
                algorithms=[settings.ALGORITHM],
                options={"verify_signature": False},
            )
            google_id = payload.get("sub")
            email = payload.get("email", "").lower()
            full_name = request.full_name or payload.get("name", "")
            picture = payload.get("picture", "")
        except Exception:
            try:
                import requests
                response = requests.get(
                    f"https://oauth2.googleapis.com/tokeninfo?id_token={request.id_token}",
                    timeout=10,
                )
                if response.status_code != 200:
                    return None, "Invalid Google token", 401
                info = response.json()
                google_id = info.get("sub")
                email = info.get("email", "").lower()
                full_name = request.full_name or info.get("name", "")
                picture = info.get("picture", "")
            except Exception:
                return None, "Failed to verify Google token", 401

        if not google_id or not email:
            return None, "Invalid Google token", 401

        user = db.query(User).filter(
            or_(User.google_id == google_id, User.email == email)
        ).first()

        if user:
            if not user.google_id:
                user.google_id = google_id
            if not user.full_name and full_name:
                user.full_name = full_name
            if not user.profile_picture and picture:
                user.profile_picture = picture
            user.is_verified = True
        else:
            username = email.split("@")[0]
            base_username = username
            counter = 1
            while db.query(User).filter(User.username == username).first():
                username = f"{base_username}{counter}"
                counter += 1

            user = User(
                id=uuid.uuid4(),
                email=email,
                username=username,
                google_id=google_id,
                full_name=full_name,
                profile_picture=picture,
                is_verified=True,
                is_active=True,
            )
            db.add(user)

        access_token = create_access_token(str(user.id))
        refresh_token_str = create_refresh_token(str(user.id))

        refresh_token = RefreshToken(
            id=uuid.uuid4(),
            user_id=user.id,
            token=refresh_token_str,
            expires_at=datetime.utcnow() + timedelta(days=settings.REFRESH_TOKEN_EXPIRE_DAYS),
        )
        db.add(refresh_token)

        user.last_login = datetime.utcnow()
        db.commit()

        return {
            "access_token": access_token,
            "refresh_token": refresh_token_str,
            "token_type": "bearer",
            "user": user,
        }, None, 200

    @staticmethod
    def logout(db: Session, refresh_token_str: str, user_id: str) -> Tuple[Optional[dict], Optional[str], int]:
        token_record = db.query(RefreshToken).filter(
            RefreshToken.token == refresh_token_str,
            RefreshToken.user_id == uuid.UUID(user_id),
        ).first()

        if token_record:
            db.delete(token_record)
            db.commit()

        return {"message": "Logged out successfully"}, None, 200

    @staticmethod
    def refresh_token(db: Session, refresh_token_str: str) -> Tuple[Optional[dict], Optional[str], int]:
        user_id = verify_token(refresh_token_str, expected_type="refresh")
        if not user_id:
            return None, "Invalid or expired refresh token", 401

        token_record = db.query(RefreshToken).filter(
            RefreshToken.token == refresh_token_str,
            RefreshToken.user_id == uuid.UUID(user_id),
        ).first()

        if not token_record:
            return None, "Refresh token has been revoked", 401

        if token_record.expires_at < datetime.utcnow():
            db.delete(token_record)
            db.commit()
            return None, "Refresh token has expired", 401

        db.delete(token_record)

        user = db.query(User).filter(User.id == uuid.UUID(user_id)).first()
        if not user or not user.is_active:
            return None, "User not found or deactivated", 401

        new_access_token = create_access_token(user_id)
        new_refresh_token_str = create_refresh_token(user_id)

        new_token_record = RefreshToken(
            id=uuid.uuid4(),
            user_id=user.id,
            token=new_refresh_token_str,
            expires_at=datetime.utcnow() + timedelta(days=settings.REFRESH_TOKEN_EXPIRE_DAYS),
        )
        db.add(new_token_record)
        db.commit()

        return {
            "access_token": new_access_token,
            "refresh_token": new_refresh_token_str,
            "token_type": "bearer",
        }, None, 200

    @staticmethod
    def verify_email(db: Session, token: str) -> Tuple[Optional[dict], Optional[str], int]:
        verification = db.query(EmailVerificationToken).filter(
            EmailVerificationToken.token == token
        ).first()

        if not verification:
            return None, "Invalid verification token", 400

        if verification.expires_at < datetime.utcnow():
            db.delete(verification)
            db.commit()
            return None, "Verification token has expired", 400

        user = db.query(User).filter(User.id == verification.user_id).first()
        if not user:
            return None, "User not found", 404

        user.is_verified = True
        db.delete(verification)
        db.commit()

        return {"message": "Email verified successfully"}, None, 200

    @staticmethod
    def forgot_password(db: Session, email: str) -> Tuple[Optional[dict], Optional[str], int]:
        user = db.query(User).filter(User.email == email).first()
        if not user:
            return {"message": "If the email exists, a password reset link has been sent"}, None, 200

        reset_token = PasswordResetToken(
            id=uuid.uuid4(),
            user_id=user.id,
            token=create_reset_token(),
            expires_at=datetime.utcnow() + timedelta(hours=settings.RESET_TOKEN_EXPIRE_HOURS),
        )
        db.add(reset_token)
        db.commit()

        return {"message": "If the email exists, a password reset link has been sent"}, None, 200

    @staticmethod
    def reset_password(db: Session, token: str, new_password: str) -> Tuple[Optional[dict], Optional[str], int]:
        reset = db.query(PasswordResetToken).filter(
            PasswordResetToken.token == token
        ).first()

        if not reset:
            return None, "Invalid or expired reset token", 400

        if reset.expires_at < datetime.utcnow():
            db.delete(reset)
            db.commit()
            return None, "Reset token has expired", 400

        user = db.query(User).filter(User.id == reset.user_id).first()
        if not user:
            return None, "User not found", 404

        user.password_hash = hash_password(new_password)

        db.delete(reset)

        old_refresh_tokens = db.query(RefreshToken).filter(
            RefreshToken.user_id == user.id
        ).all()
        for rt in old_refresh_tokens:
            db.delete(rt)

        db.commit()

        return {"message": "Password reset successfully"}, None, 200

    @staticmethod
    def get_profile(db: Session, user_id: str) -> Tuple[Optional[dict], Optional[str], int]:
        user = db.query(User).filter(User.id == uuid.UUID(user_id)).first()
        if not user:
            return None, "User not found", 404
        return {"user": user}, None, 200

    @staticmethod
    def update_profile(db: Session, user_id: str, request: UpdateProfileRequest) -> Tuple[Optional[dict], Optional[str], int]:
        user = db.query(User).filter(User.id == uuid.UUID(user_id)).first()
        if not user:
            return None, "User not found", 404

        if request.username is not None and request.username != user.username:
            existing = db.query(User).filter(User.username == request.username).first()
            if existing:
                return None, "Username already taken", 409
            user.username = request.username

        if request.full_name is not None:
            user.full_name = request.full_name

        if request.profile_picture is not None:
            user.profile_picture = request.profile_picture

        user.updated_at = datetime.utcnow()
        db.commit()

        return {"user": user}, None, 200


auth_service = AuthService()
