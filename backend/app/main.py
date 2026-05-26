from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, ConfigDict
from sqlalchemy.orm import Session

from .database import Base, engine, get_db
from .llm_client import generate_answer
from .models import (
    KnowledgeChunk,
    Segment,
    SegmentAttribute,
    SegmentCategoryFact,
    SegmentMediaFact,
    Source,
)

app = FastAPI(
    title="Segment RAG API",
    version="0.1.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.on_event("startup")
def startup():
    Base.metadata.create_all(bind=engine)


@app.get("/health")
def health():
    return {"status": "ok"}


# ---------- SEGMENTS ----------

class SegmentCreate(BaseModel):
    code: str
    name: str
    short_description: str | None = None


class SegmentOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    code: str
    name: str
    short_description: str | None = None


@app.post("/segments", response_model=SegmentOut)
def create_segment(data: SegmentCreate, db: Session = Depends(get_db)):
    existing = db.query(Segment).filter(Segment.code == data.code).first()
    if existing:
        return existing

    segment = Segment(
        code=data.code,
        name=data.name,
        short_description=data.short_description,
    )
    db.add(segment)
    db.commit()
    db.refresh(segment)
    return segment


@app.get("/segments", response_model=list[SegmentOut])
def list_segments(db: Session = Depends(get_db)):
    return db.query(Segment).order_by(Segment.id.asc()).all()


@app.get("/segments/{segment_id}", response_model=SegmentOut)
def get_segment(segment_id: int, db: Session = Depends(get_db)):
    segment = db.get(Segment, segment_id)
    if not segment:
        raise HTTPException(status_code=404, detail="Segment not found")
    return segment


# ---------- ATTRIBUTES ----------

class SegmentAttributeCreate(BaseModel):
    type: str
    label: str
    value: str
    order_index: int | None = 0


class SegmentAttributeOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    type: str
    label: str
    value: str
    order_index: int


@app.post("/segments/{segment_id}/attributes", response_model=SegmentAttributeOut)
def create_segment_attribute(
    segment_id: int,
    data: SegmentAttributeCreate,
    db: Session = Depends(get_db),
):
    segment = db.get(Segment, segment_id)
    if not segment:
        raise HTTPException(status_code=404, detail="Segment not found")

    attr = SegmentAttribute(
        segment_id=segment_id,
        type=data.type,
        label=data.label,
        value=data.value,
        order_index=data.order_index or 0,
    )

    db.add(attr)
    db.commit()
    db.refresh(attr)
    return attr


@app.get("/segments/{segment_id}/attributes", response_model=list[SegmentAttributeOut])
def list_segment_attributes(segment_id: int, db: Session = Depends(get_db)):
    segment = db.get(Segment, segment_id)
    if not segment:
        raise HTTPException(status_code=404, detail="Segment not found")

    return (
        db.query(SegmentAttribute)
        .filter(SegmentAttribute.segment_id == segment_id)
        .order_by(SegmentAttribute.order_index.asc(), SegmentAttribute.id.asc())
        .all()
    )


# ---------- SOURCES ----------

class SourceCreate(BaseModel):
    name: str
    type: str | None = None
    file_path: str | None = None
    description: str | None = None
    year: int | None = None


class SourceOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    type: str | None = None
    file_path: str | None = None
    description: str | None = None
    year: int | None = None


@app.post("/sources", response_model=SourceOut)
def create_source(data: SourceCreate, db: Session = Depends(get_db)):
    source = Source(
        name=data.name,
        type=data.type,
        file_path=data.file_path,
        description=data.description,
        year=data.year,
    )
    db.add(source)
    db.commit()
    db.refresh(source)
    return source


@app.get("/sources", response_model=list[SourceOut])
def list_sources(db: Session = Depends(get_db)):
    return db.query(Source).order_by(Source.id.asc()).all()


# ---------- CATEGORY FACTS ----------

class CategoryFactCreate(BaseModel):
    category_code: str
    fact_type: str
    text: str
    source_id: int | None = None
    year: int | None = None


class CategoryFactOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    category_code: str
    fact_type: str
    text: str
    source_id: int | None = None
    year: int | None = None


@app.post("/segments/{segment_id}/category-facts", response_model=CategoryFactOut)
def create_category_fact(
    segment_id: int,
    data: CategoryFactCreate,
    db: Session = Depends(get_db),
):
    segment = db.get(Segment, segment_id)
    if not segment:
        raise HTTPException(status_code=404, detail="Segment not found")

    if data.source_id is not None and not db.get(Source, data.source_id):
        raise HTTPException(status_code=400, detail="Source not found")

    fact = SegmentCategoryFact(
        segment_id=segment_id,
        category_code=data.category_code,
        fact_type=data.fact_type,
        text=data.text,
        source_id=data.source_id,
        year=data.year,
    )

    db.add(fact)
    db.commit()
    db.refresh(fact)
    return fact


@app.get("/segments/{segment_id}/category-facts", response_model=list[CategoryFactOut])
def list_category_facts(segment_id: int, db: Session = Depends(get_db)):
    segment = db.get(Segment, segment_id)
    if not segment:
        raise HTTPException(status_code=404, detail="Segment not found")

    return (
        db.query(SegmentCategoryFact)
        .filter(SegmentCategoryFact.segment_id == segment_id)
        .order_by(SegmentCategoryFact.id.asc())
        .all()
    )


# ---------- MEDIA FACTS ----------

class MediaFactCreate(BaseModel):
    fact_type: str
    text: str
    source_id: int | None = None
    year: int | None = None


class MediaFactOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    fact_type: str
    text: str
    source_id: int | None = None
    year: int | None = None


@app.post("/segments/{segment_id}/media-facts", response_model=MediaFactOut)
def create_media_fact(
    segment_id: int,
    data: MediaFactCreate,
    db: Session = Depends(get_db),
):
    segment = db.get(Segment, segment_id)
    if not segment:
        raise HTTPException(status_code=404, detail="Segment not found")

    if data.source_id is not None and not db.get(Source, data.source_id):
        raise HTTPException(status_code=400, detail="Source not found")

    fact = SegmentMediaFact(
        segment_id=segment_id,
        fact_type=data.fact_type,
        text=data.text,
        source_id=data.source_id,
        year=data.year,
    )

    db.add(fact)
    db.commit()
    db.refresh(fact)
    return fact


@app.get("/segments/{segment_id}/media-facts", response_model=list[MediaFactOut])
def list_media_facts(segment_id: int, db: Session = Depends(get_db)):
    segment = db.get(Segment, segment_id)
    if not segment:
        raise HTTPException(status_code=404, detail="Segment not found")

    return (
        db.query(SegmentMediaFact)
        .filter(SegmentMediaFact.segment_id == segment_id)
        .order_by(SegmentMediaFact.id.asc())
        .all()
    )


# ---------- KNOWLEDGE CHUNKS ----------

class KnowledgeChunkCreate(BaseModel):
    text: str
    category_code: str | None = None
    segment_code: str | None = None
    type: str | None = None
    source: str | None = None
    year: int | None = None
    tags: list[str] | None = None


class KnowledgeChunkOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    text: str
    segment_code: str | None = None
    category_code: str | None = None
    type: str | None = None
    source: str | None = None
    year: int | None = None
    tags: list[str] | None = None


@app.post("/knowledge-chunks", response_model=KnowledgeChunkOut)
def create_knowledge_chunk(
    data: KnowledgeChunkCreate,
    db: Session = Depends(get_db),
):
    chunk = KnowledgeChunk(
        text=data.text,
        category_code=data.category_code,
        segment_code=data.segment_code,
        type=data.type,
        source=data.source,
        year=data.year,
        tags=data.tags or [],
    )

    db.add(chunk)
    db.commit()
    db.refresh(chunk)
    return chunk


@app.get("/knowledge-chunks", response_model=list[KnowledgeChunkOut])
def list_knowledge_chunks(
    segment_code: str | None = None,
    category_code: str | None = None,
    type: str | None = None,
    db: Session = Depends(get_db),
):
    query = db.query(KnowledgeChunk)

    if segment_code:
        query = query.filter(KnowledgeChunk.segment_code == segment_code)

    if category_code:
        query = query.filter(KnowledgeChunk.category_code == category_code)

    if type:
        query = query.filter(KnowledgeChunk.type == type)

    return query.order_by(KnowledgeChunk.id.asc()).all()


# ---------- ASK ----------

class AskRequest(BaseModel):
    question: str
    segment_code: str | None = None
    category_code: str | None = None


@app.post("/ask")
def ask(request: AskRequest, db: Session = Depends(get_db)):
    segment = None
    segment_profile_text = ""

    if request.segment_code:
        segment = (
            db.query(Segment)
            .filter(Segment.code == request.segment_code)
            .first()
        )

        if segment:
            attrs = (
                db.query(SegmentAttribute)
                .filter(SegmentAttribute.segment_id == segment.id)
                .order_by(
                    SegmentAttribute.order_index.asc(),
                    SegmentAttribute.id.asc(),
                )
                .all()
            )

            segment_profile_text = "\n".join(
                f"- {attr.label}: {attr.value}" for attr in attrs
            )

    chunks_query = db.query(KnowledgeChunk)

    if request.segment_code:
        chunks_query = chunks_query.filter(
            (KnowledgeChunk.segment_code == request.segment_code)
            | (KnowledgeChunk.segment_code.is_(None))
        )

    if request.category_code:
        chunks_query = chunks_query.filter(
            (KnowledgeChunk.category_code == request.category_code)
            | (KnowledgeChunk.category_code.is_(None))
        )

    chunks = (
        chunks_query
        .order_by(KnowledgeChunk.year.desc().nullslast(), KnowledgeChunk.id.asc())
        .limit(40)
        .all()
    )

    facts_text = "\n".join(f"- {chunk.text}" for chunk in chunks)

    if not chunks and not segment:
        return {
            "answer": (
                "В базе знаний пока нет фактов по этому сегменту и категории. "
                "Добавьте данные исследований, и я смогу ответить точнее."
            )
        }

    system_prompt = (
        "Ты — аналитический ассистент по покупательским сегментам. "
        "Отвечай строго на основе переданных фактов. "
        "Не придумывай данные. Если фактов недостаточно — скажи об этом."
    )

    context_blocks = []

    if segment:
        context_blocks.append(f"СЕГМЕНТ: {segment.name} ({segment.code})")
        if segment.short_description:
            context_blocks.append(f"КРАТКОЕ ОПИСАНИЕ: {segment.short_description}")
        if segment_profile_text:
            context_blocks.append(f"ПРОФИЛЬ СЕГМЕНТА:\n{segment_profile_text}")

    if facts_text:
        context_blocks.append(f"ФАКТЫ ИССЛЕДОВАНИЙ:\n{facts_text}")

    context_final = "\n\n".join(context_blocks)

    user_prompt = f"""
Вот контекст из базы знаний:

{context_final}

Вопрос исследователя:
{request.question}

Сформулируй ответ:
- кратко и по делу;
- от лица представителя сегмента;
- строго на основе фактов выше;
- если данных недостаточно, прямо скажи об этом.
"""

    answer = generate_answer(
        [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt},
        ]
    )

    return {"answer": answer}