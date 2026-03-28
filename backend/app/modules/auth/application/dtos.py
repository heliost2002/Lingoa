from pydantic import BaseModel, EmailStr


class RegisterRequest(BaseModel):
    username: str
    email: EmailStr
    password: str


class LoginRequest(BaseModel):
    username: str
    password: str


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"


class MeResponse(BaseModel):
    username: str
    email: EmailStr
    native_language: str | None = None
    target_language: str | None = None
    is_onboarded: bool = False


class ChangePasswordRequest(BaseModel):
    current_password: str
    new_password: str


class LanguageSetupRequest(BaseModel):
    native_language: str
    target_language: str
