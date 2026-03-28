from fastapi import APIRouter

from ....modules.auth.interfaces.http import router as auth_router

router = APIRouter()
router.include_router(auth_router, prefix="/auth", tags=["auth"])
