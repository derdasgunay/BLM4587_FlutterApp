from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db import get_db
from app.models.user import User
from app.routers.users import create_user
from app.schemas.user import RegisterRequest, TokenResponse, UserCreate, UserRead
from app.security import create_access_token, get_current_user, verify_password



router = APIRouter(prefix="/auth", tags= ["Kimlik Doğrulama"])

@router.post("/register", response_model=UserRead, status_code=status.HTTP_201_CREATED)
def register(data: RegisterRequest, db: Session = Depends(get_db)):
    return create_user(UserCreate(**data.model_dump()), db)


@router.post("/login", response_model=TokenResponse)
def login(form: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    user = db.scalar(select(User).where(User.email == form.username.lower()))
    
    if user is None or not verify_password(form.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="E-posta veya şifre hatalı",
        )
    return TokenResponse(access_token=create_access_token(user))

@router.get("/me", response_model= UserRead)
def me(user: User = Depends(get_current_user)):
    return user