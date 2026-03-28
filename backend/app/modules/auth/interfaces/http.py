from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from ....shared.auth import create_access_token, get_current_user
from ....shared.db.session import get_db
from ..application.dtos import (
    ChangePasswordRequest,
    LanguageSetupRequest,
    LoginRequest,
    MeResponse,
    RegisterRequest,
    TokenResponse,
)
from ..application.services import AuthService
from ..infrastructure.repo_sql import SqlUserRepository

router = APIRouter()


@router.post("/register", response_model=TokenResponse)
def register(payload: RegisterRequest, db: Session = Depends(get_db)) -> TokenResponse:
    service = AuthService(SqlUserRepository(db))
    try:
        user = service.register(
            username=payload.username, email=payload.email, password=payload.password
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc

    token = create_access_token(user.username)
    return TokenResponse(access_token=token)


@router.post("/login", response_model=TokenResponse)
def login(payload: LoginRequest, db: Session = Depends(get_db)) -> TokenResponse:
    service = AuthService(SqlUserRepository(db))
    user = service.authenticate(payload.username, payload.password)
    if user is None:
        raise HTTPException(status_code=401, detail="Invalid credentials")
    token = create_access_token(user.username)
    return TokenResponse(access_token=token)


@router.get("/me", response_model=MeResponse)
def me(
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> MeResponse:
    service = AuthService(SqlUserRepository(db))
    user = service._repo.get_by_username(current_user)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")
    return MeResponse(
        username=user.username,
        email=user.email,
        native_language=user.native_language,
        target_language=user.target_language,
        is_onboarded=user.is_onboarded,
    )


@router.post("/change-password")
def change_password(
    payload: ChangePasswordRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict:
    service = AuthService(SqlUserRepository(db))
    try:
        service.change_password(
            current_user, payload.current_password, payload.new_password
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    return {"status": "ok"}


@router.post("/language")
def set_language(
    payload: LanguageSetupRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict:
    service = AuthService(SqlUserRepository(db))
    try:
        service.set_languages(
            current_user, payload.native_language, payload.target_language
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    return {"status": "ok"}


@router.delete("/delete")
def delete_account(
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict:
    service = AuthService(SqlUserRepository(db))
    try:
        service.delete_account(current_user)
    except ValueError as exc:
        raise HTTPException(status_code=404, detail=str(exc)) from exc
    return {"status": "ok"}
