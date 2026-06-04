from fastapi import APIRouter, Depends, HTTPException, Header
from sqlalchemy.orm import Session
from typing import Optional

from app.database import get_db
from app.schemas.auth import UserResponse, UpdateProfileRequest, MessageResponse
from app.services.auth_service import auth_service
from app.utils.security import verify_token

router = APIRouter(prefix="/user", tags=["User"])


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


@router.get("/profile", response_model=UserResponse)
def get_profile(
    db: Session = Depends(get_db),
    user_id: str = Depends(get_current_user_id),
):
    result, error, status_code = auth_service.get_profile(db, user_id)
    if error:
        raise HTTPException(status_code=status_code, detail=error)
    return result["user"]


@router.put("/profile", response_model=UserResponse)
def update_profile(
    request: UpdateProfileRequest,
    db: Session = Depends(get_db),
    user_id: str = Depends(get_current_user_id),
):
    result, error, status_code = auth_service.update_profile(db, user_id, request)
    if error:
        raise HTTPException(status_code=status_code, detail=error)
    return result["user"]
