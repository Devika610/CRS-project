-- Minimal tables for Phase 1
CREATE TABLE IF NOT EXISTS faqs (
  id SERIAL PRIMARY KEY,
  key_num INT,
  question TEXT NOT NULL,
  answer TEXT NOT NULL,
  answer_malayalam TEXT,
  created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS call_logs (
  id SERIAL PRIMARY KEY,
  call_sid VARCHAR(128) UNIQUE,
  caller_number VARCHAR(64),
  language VARCHAR(10) DEFAULT 'en', -- 'en' or 'ml'
  selected_faq_id INT REFERENCES faqs(id),
  captured_question_original TEXT,
  captured_question_english TEXT,
  recording_url TEXT,
  status VARCHAR(20) DEFAULT 'pending', -- pending | solved | unsolved
  created_at TIMESTAMP DEFAULT now(),
  ended_at TIMESTAMP
);
