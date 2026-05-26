import { useEffect, useState } from 'react';
import './App.css';
import './cards.css';

const API_BASE = 'http://127.0.0.1:8000';

const CATEGORIES = [
  { code: 'milk', label: 'Молоко' },
  { code: 'cream', label: 'Сливки' },
  { code: 'yogurt', label: 'Йогурт' },
  { code: 'butter', label: 'Масло' },
];

function App() {
  const [segments, setSegments] = useState([]);
  const [selectedSegment, setSelectedSegment] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('milk');

  const [question, setQuestion] = useState('');
  const [answer, setAnswer] = useState('');
  const [facts, setFacts] = useState([]);

  const [loadingSegments, setLoadingSegments] = useState(false);
  const [loadingAnswer, setLoadingAnswer] = useState(false);
  const [loadingFacts, setLoadingFacts] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    async function loadSegments() {
      setLoadingSegments(true);
      setError('');

      try {
        const response = await fetch(`${API_BASE}/segments`);

        if (!response.ok) {
          throw new Error(`Ошибка загрузки сегментов: ${response.status}`);
        }

        const data = await response.json();
        setSegments(data);

        if (data.length > 0) {
          setSelectedSegment(data[0].code);
        }
      } catch (err) {
        console.error(err);
        setError('Не удалось загрузить сегменты с API.');
      } finally {
        setLoadingSegments(false);
      }
    }

    loadSegments();
  }, []);

  useEffect(() => {
    async function loadFacts() {
      if (!selectedSegment || !selectedCategory) {
        setFacts([]);
        return;
      }

      setLoadingFacts(true);

      try {
        const params = new URLSearchParams({
          segment_code: selectedSegment,
          category_code: selectedCategory,
        });

        const response = await fetch(`${API_BASE}/knowledge-chunks?${params}`);

        if (!response.ok) {
          throw new Error(`Ошибка загрузки фактов: ${response.status}`);
        }

        const data = await response.json();
        setFacts(Array.isArray(data) ? data : []);
      } catch (err) {
        console.error(err);
        setFacts([]);
      } finally {
        setLoadingFacts(false);
      }
    }

    loadFacts();
  }, [selectedSegment, selectedCategory]);

  async function handleSubmit(event) {
    event.preventDefault();

    if (!question.trim()) {
      setError('Введите вопрос.');
      return;
    }

    setLoadingAnswer(true);
    setError('');
    setAnswer('');

    try {
      const response = await fetch(`${API_BASE}/ask`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          question: question.trim(),
          segment_code: selectedSegment,
          category_code: selectedCategory,
        }),
      });

      if (!response.ok) {
        throw new Error(`Ошибка запроса: ${response.status}`);
      }

      const data = await response.json();
      setAnswer(data.answer || 'Пустой ответ.');
    } catch (err) {
      console.error(err);
      setError('Не удалось получить ответ от модели.');
    } finally {
      setLoadingAnswer(false);
    }
  }

  const selectedSegmentData = segments.find(
    (segment) => segment.code === selectedSegment,
  );

  return (
    <div className="app-shell">
      <aside className="sidebar">
        <div className="logo-block">
          <div className="logo-dot" />
          <div className="logo-text">
            <div className="logo-title">Segment RAG</div>
            <div className="logo-subtitle">аудитория × категория</div>
          </div>
        </div>

        <div className="sidebar-section">
          <div className="section-label">Сегмент</div>

          {loadingSegments ? (
            <div className="hint-text">Загружаем сегменты…</div>
          ) : (
            <div className="segment-list">
              {segments.map((segment) => (
                <button
                  key={segment.id}
                  type="button"
                  className={
                    segment.code === selectedSegment
                      ? 'segment-pill segment-pill-active'
                      : 'segment-pill'
                  }
                  onClick={() => setSelectedSegment(segment.code)}
                >
                  <span className="segment-pill-name">{segment.name}</span>
                  <span className="segment-pill-code">{segment.code}</span>
                </button>
              ))}
            </div>
          )}
        </div>

        <div className="sidebar-section">
          <div className="section-label">Категория</div>

          <select
            className="select-control"
            value={selectedCategory}
            onChange={(event) => setSelectedCategory(event.target.value)}
          >
            {CATEGORIES.map((category) => (
              <option key={category.code} value={category.code}>
                {category.label}
              </option>
            ))}
          </select>
        </div>

        <div className="sidebar-footer">
          <div className="hint-text">
            Сейчас база заполнена в основном по категории «Молоко». Следующие
            категории: сливки, йогурт, масло.
          </div>
        </div>
      </aside>

      <main className="content">
        <header className="content-header">
          <div>
            <h1 className="page-title">Ассистент по сегментам</h1>
            <p className="page-subtitle">
              Задаём вопрос выбранному сегменту и смотрим, на какие факты он
              опирается.
            </p>
          </div>

          {selectedSegmentData && (
            <div className="current-segment-chip">
              <span className="chip-label">Текущий сегмент</span>
              <span className="chip-name">{selectedSegmentData.name}</span>
              <span className="chip-code">{selectedSegmentData.code}</span>
            </div>
          )}
        </header>

        {error && <div className="error-text">{error}</div>}

        <section className="card ask-card">
          <form onSubmit={handleSubmit}>
            <label className="field-label" htmlFor="question">
              Вопрос ассистенту
            </label>

            <textarea
              id="question"
              className="textarea"
              value={question}
              onChange={(event) => setQuestion(event.target.value)}
              placeholder="Например: какие паттерны поведения у этого сегмента в молочной категории?"
              rows={4}
            />

            <div className="ask-actions">
              <button
                className="primary-btn"
                type="submit"
                disabled={loadingAnswer}
              >
                {loadingAnswer ? 'Думаю…' : 'Спросить'}
              </button>

              <span className="hint-text">
                {selectedSegment || 'segment'} · {selectedCategory}
              </span>
            </div>
          </form>
        </section>

        <section className="card answer-card">
          <div className="card-header">
            <div className="card-title">Ответ модели</div>
            <div className="badge-outline">
              {selectedSegment || '—'} · {selectedCategory}
            </div>
          </div>

          {answer ? (
            <div className="answer-text">{answer}</div>
          ) : (
            <div className="placeholder-text">
              Ответ появится здесь после запроса.
            </div>
          )}
        </section>

        <section className="card facts-card">
          <div className="card-header">
            <div className="card-title">Факты из базы знаний</div>
            <div className="badge-muted">
              {loadingFacts ? 'Загрузка…' : `${facts.length} фактов`}
            </div>
          </div>

          {facts.length === 0 && !loadingFacts ? (
            <div className="placeholder-text">
              Для выбранного сегмента и категории фактов пока нет.
            </div>
          ) : (
            <div className="facts-grid">
              {facts.map((fact) => (
                <article key={fact.id} className="fact-card">
                  <div className="fact-header">
                    <span className="fact-type">{fact.type || 'fact'}</span>
                    {fact.year && (
                      <span className="fact-year">{fact.year}</span>
                    )}
                  </div>

                  <div className="fact-text">{fact.text}</div>

                  <div className="fact-footer">
                    {Array.isArray(fact.tags) &&
                      fact.tags.map((tag) => (
                        <span key={tag} className="fact-tag-pill">
                          {tag}
                        </span>
                      ))}
                  </div>

                  {fact.source && (
                    <div className="fact-source">{fact.source}</div>
                  )}
                </article>
              ))}
            </div>
          )}
        </section>
      </main>
    </div>
  );
}

export default App;
