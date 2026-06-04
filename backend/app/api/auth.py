from fastapi import APIRouter, Depends, HTTPException, Header
from sqlalchemy.orm import Session
from typing import Optional

from app.database import get_db
from app.schemas.auth import (
    SignUpRequest, LoginRequest, GoogleAuthRequest, LogoutRequest,
    ForgotPasswordRequest, ResetPasswordRequest, VerifyEmailRequest,
    RefreshTokenRequest, LoginResponse, SignUpResponse, MessageResponse,
)
from app.services.auth_service import auth_service
from app.services.email_service import email_service
from app.utils.security import verify_token

router = APIRouter(prefix="/auth", tags=["Authentication"])


def get_current_user_id(authorization: Optional[str] = Header(None)) -> str:
    if not authorization:
        raise HTTPException(status_code=401, detail="Not authenticated")
    scheme, _, token = authorization.partition(" ")
    if scheme.lower() != "bearer":
        raise HTTPException(status_code=401, detail="Invalid authentication scheme")
    user_id = verify_token(token, expected_type="access")
    if not user_id:
        raise HTTPException(status_code=401, detail="Invalid or expired token")
    return user_id


@router.post("/signup", response_model=SignUpResponse, status_code=201)
def signup(request: SignUpRequest, db: Session = Depends(get_db)):
    result, error, status_code = auth_service.signup(db, request)
    if error:
        raise HTTPException(status_code=status_code, detail=error)
    return SignUpResponse(message=result["message"], user=result["user"])


@router.post("/login", response_model=LoginResponse)
def login(request: LoginRequest, db: Session = Depends(get_db)):
    result, error, status_code = auth_service.login(db, request)
    if error:
        raise HTTPException(status_code=status_code, detail=error)
    return LoginResponse(
        access_token=result["access_token"],
        refresh_token=result["refresh_token"],
        token_type=result["token_type"],
        user=result["user"],
    )


@router.post("/google", response_model=LoginResponse)
def google_auth(request: GoogleAuthRequest, db: Session = Depends(get_db)):
    result, error, status_code = auth_service.google_auth(db, request)
    if error:
        raise HTTPException(status_code=status_code, detail=error)
    return LoginResponse(
        access_token=result["access_token"],
        refresh_token=result["refresh_token"],
        token_type=result["token_type"],
        user=result["user"],
    )


@router.post("/logout", response_model=MessageResponse)
def logout(
    request: LogoutRequest,
    db: Session = Depends(get_db),
    user_id: str = Depends(get_current_user_id),
):
    result, error, status_code = auth_service.logout(db, request.refresh_token, user_id)
    if error:
        raise HTTPException(status_code=status_code, detail=error)
    return MessageResponse(message=result["message"])


@router.post("/forgot-password", response_model=MessageResponse)
def forgot_password(request: ForgotPasswordRequest, db: Session = Depends(get_db)):
    result, error, status_code = auth_service.forgot_password(db, request.email)
    if error:
        raise HTTPException(status_code=status_code, detail=error)
    return MessageResponse(message=result["message"])


@router.post("/reset-password", response_model=MessageResponse)
def reset_password(request: ResetPasswordRequest, db: Session = Depends(get_db)):
    result, error, status_code = auth_service.reset_password(db, request.token, request.new_password)
    if error:
        raise HTTPException(status_code=status_code, detail=error)
    return MessageResponse(message=result["message"])


@router.post("/verify-email", response_model=MessageResponse)
def verify_email(request: VerifyEmailRequest, db: Session = Depends(get_db)):
    result, error, status_code = auth_service.verify_email(db, request.token)
    if error:
        raise HTTPException(status_code=status_code, detail=error)
    return MessageResponse(message=result["message"])


@router.post("/refresh-token")
def refresh_token(request: RefreshTokenRequest, db: Session = Depends(get_db)):
    result, error, status_code = auth_service.refresh_token(db, request.refresh_token)
    if error:
        raise HTTPException(status_code=status_code, detail=error)
    return result
