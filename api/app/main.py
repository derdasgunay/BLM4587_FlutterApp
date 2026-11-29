from fastapi import FastAPI
from app.routers import auth, categories, habits, users



app = FastAPI(title="Rutin Ağı API")
app.include_router(categories.router)
app.include_router(users.router)
app.include_router(habits.router)
app.include_router(auth.router)

@app.get("/")
def read_root():
    return {"durum" : "Sistem kuruldu"}

@app.get("/health")
def health():
    return {"durum": "ok"}
