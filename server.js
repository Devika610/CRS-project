
import dotenv from "dotenv";
dotenv.config();
console.log("OPENAI KEY FOUND:", !!process.env.OPENAI_API_KEY);

import express from "express";
import bodyParser from "body-parser";
import { Pool } from "pg";
import fetch from "node-fetch";
import fs from "fs";
import path from "path";
import gTTS from "gtts";
import googleTTS from "google-tts-api";
import OpenAI from "openai";
import axios from "axios";
import multer from "multer";
import { execFile } from "child_process";

const app = express();

app.use(bodyParser.urlencoded({ extended: true }));
app.use(bodyParser.json());


app.use(express.static("public"));


// serve generated audio files
const audioDir = path.join(process.cwd(), "public/audio");
app.use("/audio", express.static(audioDir));

// --- PostgreSQL connection ---
const pool = new Pool({
  connectionString:
    process.env.DATABASE_URL ||
    "postgres://myuser:crs@localhost:5432/crs_db",
});

const upload = multer({ dest: "uploads/" });

const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY,
});

const DEFAULT_FALLBACK = {
  en: "Your query has been recorded. The administrator will contact you later.",
  ml: "നിങ്ങളുടെ ചോദ്യം രേഖപ്പെടുത്തി. അഡ്മിൻ പിന്നീട് നിങ്ങളെ ബന്ധപ്പെടും."
};

// const callerNumber = req.body.callerNumber;

async function dbQuery(text, params = []) {
  const client = await pool.connect();
  try {
    const res = await client.query(text, params);
    return res;
  } finally {
    client.release();
  }
}

// ---------------------------------------------------------------------------
// PASSTHRU  → called when caller presses a key in Gather applet
// ---------------------------------------------------------------------------
app.post("/exotel/passthru", async (req, res) => {
  try {
    let digits = req.body.digits || req.body.Digits || "";
    if (typeof digits === "string") digits = digits.replace(/^"+|"+$/g, "");

    const callSid =
      req.body.CallSid ||
      req.body.call_sid ||
      req.body.callSid ||
      req.body.call_sid;
    const from = req.body.From || req.body.from || null;
    const lang = req.query.lang === "ml" ? "ml" : "en";

    console.log("PASSTHRU:", { callSid, from, digits, lang });

    // log / insert base record
    await dbQuery(
      `INSERT INTO call_logs (call_sid, caller_number, language, status, created_at)
       VALUES ($1,$2,$3,'ongoing',now())
       ON CONFLICT (call_sid) DO NOTHING`,
      [callSid, from, lang]
    );

    if (!digits) return res.status(200).send("OK");

    const dnum = parseInt(digits, 10);
    if (isNaN(dnum)) return res.status(200).send("OK");

    // look up matching FAQ
    const faqRes = await dbQuery(
      "SELECT * FROM faqs WHERE key_num=$1 AND language=$2 LIMIT 1",
      [dnum, lang]
    );

    if (faqRes.rowCount === 0) {
  const fallbackText = DEFAULT_FALLBACK[lang];

  const fileName = `digit_fallback_${Date.now()}.mp3`;
  const filePath = path.join(audioDir, fileName);

  if (lang === "ml") {
    const url = googleTTS.getAudioUrl(fallbackText, { lang: "ml", slow: false });
    const response = await fetch(url);
    const buffer = await response.arrayBuffer();
    fs.writeFileSync(filePath, Buffer.from(buffer));
  } else {
    const gtts = new gTTS(fallbackText, "en");
    await new Promise((resolve, reject) =>
      gtts.save(filePath, err => (err ? reject(err) : resolve()))
    );
  }

  const audioUrl = `${req.protocol}://${req.get("host")}/audio/${fileName}`;

  return res.json({
    action: "play",
    play_url: audioUrl
  });
}


    const faq = faqRes.rows[0];
    const answerText = faq.answer;

    // ---------- Generate TTS audio ----------
    if (!fs.existsSync(audioDir)) fs.mkdirSync(audioDir, { recursive: true });

    const fileName = `answer_${faq.id}_${lang}.mp3`;
    const filePath = path.join(audioDir, fileName);

    // Generate TTS depending on language
    if (lang === "ml") {
      // Malayalam using google-tts-api
      const url = googleTTS.getAudioUrl(answerText, {
        lang: "ml",
        slow: false,
        host: "https://translate.google.com",
      });
      const response = await fetch(url);
      const buffer = await response.arrayBuffer();
      fs.writeFileSync(filePath, Buffer.from(buffer));
    } else {
      // English using gTTS
      const gtts = new gTTS(answerText, "en");
      await new Promise((resolve, reject) => {
        gtts.save(filePath, (err) => (err ? reject(err) : resolve()));
      });
    }

    const audioUrl = `${req.protocol}://${req.get("host")}/audio/${fileName}`;
    console.log("Generated audio:", audioUrl);

    // update call log
    await dbQuery(
      `UPDATE call_logs
         SET selected_faq_id=$1, answer_text=$2, status='solved', ended_at=now()
       WHERE call_sid=$3`,
      [faq.id, answerText, callSid]
    );

    fs.appendFileSync("call_debug.log", JSON.stringify({ time: new Date(), body: req.body }, null, 2) + "\n");


    // ✨ Respond to Exotel dynamically with play_url
    return res.json({
      action: "play",
      play_url: audioUrl,
    });
  } catch (err) {
    console.error("Error /exotel/passthru", err);
    res.status(500).send("ERR");
  }
});

// ---------------------------------------------------------------------------
// STATUS CALLBACK  → Exotel posts when call finishes
// ---------------------------------------------------------------------------
app.post("/exotel/status", async (req, res) => {
  try {
    const callSid =
      req.body.CallSid ||
      req.body.call_sid ||
      req.body.callSid ||
      req.body.call_sid;
    const status = req.body.Status || req.body.status || "completed";
    const recordingUrl = req.body.RecordingUrl || req.body.recording_url || null;

    await dbQuery(
      `UPDATE call_logs
         SET status=$1, recording_url=$2, ended_at=now()
       WHERE call_sid=$3`,
      [status, recordingUrl, callSid]
    );

    if (recordingUrl) console.log("Recording URL:", recordingUrl);

    res.status(200).send("OK");
  } catch (err) {
    console.error("Error /exotel/status", err);
    res.status(500).send("ERR");
  }
});

// ---------------------------------------------------------------------------
// RECORDING CALLBACK  → if user leaves a custom recorded query
// ---------------------------------------------------------------------------
// app.post("/exotel/recording", async (req, res) => {
//   try {
//     const callSid = req.body.CallSid || req.body.call_sid || null;
//     const recordingUrl = req.body.RecordingUrl || req.body.recording_url || null;
//     const lang = req.body.lang || "en";

//     await dbQuery(
//       `UPDATE call_logs
//          SET recording_url=$1, status='pending'
//        WHERE call_sid=$2`,
//       [recordingUrl, callSid]
//     );

//     res.status(200).send("OK");
//   } catch (err) {
//     console.error("Error /exotel/recording", err);
//     res.status(500).send("ERR");
//   }
// });

app.post("/exotel/recording", async (req, res) => {
  try {
    const callSid = req.body.CallSid || req.body.call_sid;
    const recordingUrl = req.body.RecordingUrl || req.body.recording_url;
    const lang = req.body.lang === "ml" ? "ml" : "en";

    if (!callSid || !recordingUrl) {
      return res.status(200).send("OK");
    }

    console.log("Recording received:", recordingUrl);
    // 1️⃣ Download recording
    const audioResponse = await axios.get(recordingUrl, {
      responseType: "arraybuffer",
    });

    const recordingsDir = path.join(process.cwd(), "recordings");
    if (!fs.existsSync(recordingsDir)) {
      fs.mkdirSync(recordingsDir);
    }

    const audioPath = path.join(recordingsDir, `${callSid}.wav`);
    fs.writeFileSync(audioPath, audioResponse.data);

     // 2️⃣ Speech-to-Text using Whisper
    const transcription = await openai.audio.transcriptions.create({
      file: fs.createReadStream(audioPath),
      model: "whisper-1",
    });

    const originalText = transcription.text;
    let englishText = originalText;

    // 3️⃣ Translate Malayalam → English
    if (lang === "ml") {
      const translation = await openai.chat.completions.create({
        model: "gpt-4o-mini",
        messages: [
          {
            role: "system",
            content: "Translate Malayalam to English accurately",
          },
          { role: "user", content: originalText },
        ],
      });
      englishText = translation.choices[0].message.content;
    }

    // 4️⃣ Save to DB
    await dbQuery(
      `UPDATE call_logs
       SET captured_question_original=$1,
           captured_question_english=$2,
           recording_url=$3,
           status='unsolved',
           ended_at=now()
       WHERE call_sid=$4`,
      [originalText, englishText, recordingUrl, callSid]
    );

    console.log("AI processed query:", englishText);

     // 5️⃣ Admin notification (console for now)
    console.log("ADMIN ALERT: New unsolved query received");

    res.status(200).send("OK");
  } catch (err) {
    console.error("Error in /exotel/recording", err);
    res.status(500).send("ERR");
  }
});

app.post("/stt/mic", upload.single("audio"), async (req, res) => {
  try {
    const { callSid, lang, phone } = req.body;
    const audioPath = req.file.path;

    execFile(
      "python",
      ["whisper_stt.py", audioPath, lang],
      async (error, stdout, stderr) => {
        if (error) {
          console.error("Whisper error:", stderr);
          return res.status(500).json({ error: "Whisper failed" });
        }

        const text = stdout.trim();
        console.log("LOCAL WHISPER TEXT:", text);
        const cleanText = text.toLowerCase().replace(/[^\w\s]/gi, "");
        console.log("CLEANED TEXT:", cleanText);  
// 🔍 Search FAQ using the transcribed text
const faqRes = await dbQuery(
  `SELECT *, 
    (
      SELECT COUNT(*) 
      FROM unnest(string_to_array(LOWER(question), ' ')) AS kw
      WHERE LOWER($2) LIKE '%' || kw || '%'
    ) AS match_score
   FROM faqs
   WHERE language = $1
   ORDER BY match_score DESC
   LIMIT 1`,
  [lang, cleanText]
);


// ✅ If answer found → generate audio
if (faqRes.rowCount > 0 && faqRes.rows[0].match_score >= 2) {
  const faq = faqRes.rows[0];
  const answerText = faq.answer;

  const audioDir = path.join(process.cwd(), "public/audio");
  if (!fs.existsSync(audioDir)) fs.mkdirSync(audioDir, { recursive: true });

  const fileName = `voice_answer_${faq.id}_${Date.now()}.mp3`;
  const filePath = path.join(audioDir, fileName);

  if (lang === "ml") {
    const url = googleTTS.getAudioUrl(answerText, { lang: "ml", slow: false });
    const response = await fetch(url);
    const buffer = await response.arrayBuffer();
    fs.writeFileSync(filePath, Buffer.from(buffer));
  } else {
    const gtts = new gTTS(answerText, "en");
    await new Promise((resolve, reject) =>
      gtts.save(filePath, err => (err ? reject(err) : resolve()))
    );
  }

  const audioUrl = `${req.protocol}://${req.get("host")}/audio/${fileName}`;

  // 💾 Save solved query
  await dbQuery(
    `INSERT INTO call_logs
     (call_sid, captured_question_original, answer_text, status, created_at, ended_at)
     VALUES ($1,$2,$3,'solved',now(),now())
     ON CONFLICT (call_sid)
     DO UPDATE SET
       answer_text = EXCLUDED.answer_text,
       status = 'solved',
       ended_at = now()`,
    [callSid, text, answerText]
  );

  return res.json({
    success: true,
    play_url: audioUrl
  });
}

// ❌ No FAQ match → save as pending
// await dbQuery(
//   `INSERT INTO call_logs
//    (call_sid, caller_number, captured_question_original, status, created_at)
//    VALUES ($1,$2,$3,'pending',now())
//    ON CONFLICT (call_sid)
//    DO UPDATE SET
//      caller_number = EXCLUDED.caller_number,
//      captured_question_original = EXCLUDED.captured_question_original,
//      status = 'pending'`,
//   [callSid, phone, text]
// );
await dbQuery(
  `UPDATE call_logs
   SET caller_number = $1,
       captured_question_original = $2,
       status = 'pending',
       ended_at = now()
   WHERE call_sid = $3`,
  [phone, text, callSid]
);
const fallbackText = DEFAULT_FALLBACK[lang];

const fileName = `voice_fallback_${Date.now()}.mp3`;
const filePath = path.join(audioDir, fileName);

if (lang === "ml") {
  const url = googleTTS.getAudioUrl(fallbackText, { lang: "ml", slow: false });
  const response = await fetch(url);
  const buffer = await response.arrayBuffer();
  fs.writeFileSync(filePath, Buffer.from(buffer));
} else {
  const gtts = new gTTS(fallbackText, "en");
  await new Promise((resolve, reject) =>
    gtts.save(filePath, err => (err ? reject(err) : resolve()))
  );
}

const audioUrl = `${req.protocol}://${req.get("host")}/audio/${fileName}`;

res.json({
  success: true,
  play_url: audioUrl
});


      }
    );
  } catch (err) {
    console.error("Local Whisper error:", err);
    res.status(500).json({ error: "STT failed" });
  }
});

app.post("/stt/transcribe", async (req, res) => {
  try {
    const { callSid, audioPath, lang } = req.body;

    // audioPath = local file path or downloaded recording
    const transcription = await openai.audio.transcriptions.create({
      file: fs.createReadStream(audioPath),
      model: "whisper-1",
      language: lang === "ml" ? "ml" : "en"
    });

    const text = transcription.text;

    await dbQuery(
  `UPDATE call_logs
   SET captured_question_original = $1,
       captured_question_english = $1,
       status = 'pending'
   WHERE call_sid = $2`,
  [text, callSid]
);


    res.json({
      success: true,
      transcription: text
    });

  } catch (err) {
    console.error("STT Error:", err);
    res.status(500).json({ error: "STT failed" });
  }
});


// ---------------------------------------------------------------------------
// CUSTOM QUERY → user types a question (simulator or IVR fallback)
// ---------------------------------------------------------------------------
app.post("/exotel/query", async (req, res) => {
  try {
    const { CallSid, From, question, lang } = req.body;

    if (!CallSid || !question) {
      return res.status(400).json({ error: "Missing CallSid or question" });
    }

    console.log("TYPED QUESTION:", question, "LANG:", lang);

    // ✅ SIMPLE, LANGUAGE-SAFE MATCHING
    const faqRes = await dbQuery(
  `SELECT *
   FROM faqs
   WHERE language = $2
   AND LOWER(question) LIKE '%' || LOWER($1) || '%'
   LIMIT 1`,
  [question.trim().toLowerCase(), lang]
);

    console.log("FAQ rows matched:", faqRes.rowCount);

    // ✅ ANSWER FOUND → PLAY AUDIO
    if (faqRes.rowCount > 0) {
      const faq = faqRes.rows[0];
      const answerText = faq.answer;

      const audioDir = path.join(process.cwd(), "public/audio");
      if (!fs.existsSync(audioDir)) fs.mkdirSync(audioDir, { recursive: true });

      const fileName = `typed_${faq.id}_${Date.now()}.mp3`;
      const filePath = path.join(audioDir, fileName);

      if (lang === "ml") {
        const url = googleTTS.getAudioUrl(answerText, {
          lang: "ml",
          slow: false,
        });
        const response = await fetch(url);
        const buffer = await response.arrayBuffer();
        fs.writeFileSync(filePath, Buffer.from(buffer));
      } else {
        const gtts = new gTTS(answerText, "en");
        await new Promise((resolve, reject) =>
          gtts.save(filePath, err => (err ? reject(err) : resolve()))
        );
      }

      const audioUrl = `${req.protocol}://${req.get("host")}/audio/${fileName}`;

      await dbQuery(
        `INSERT INTO call_logs
         (call_sid, caller_number, language,
          captured_question_original, answer_text,
          status, created_at, ended_at)
         VALUES ($1,$2,$3,$4,$5,'solved',now(),now())
         ON CONFLICT (call_sid)
         DO UPDATE SET
           answer_text = EXCLUDED.answer_text,
           status = 'solved',
           ended_at = now()`,
        [CallSid, From, lang, question, answerText]
      );

      return res.json({ play_url: audioUrl });
    }

    // ❌ NO ANSWER → SAVE FOR ADMIN
    await dbQuery(
      `INSERT INTO call_logs
       (call_sid, caller_number, language,
        captured_question_original, status, created_at)
       VALUES ($1,$2,$3,$4,'pending',now())
       ON CONFLICT (call_sid)
       DO UPDATE SET
         captured_question_original = EXCLUDED.captured_question_original,
         status = 'pending'`,
      [CallSid, From, lang, question]
    );

    const fallbackText = DEFAULT_FALLBACK[lang];

// Generate TTS
const fileName = `fallback_${Date.now()}.mp3`;
const filePath = path.join(audioDir, fileName);

if (lang === "ml") {
  const url = googleTTS.getAudioUrl(fallbackText, { lang: "ml", slow: false });
  const response = await fetch(url);
  const buffer = await response.arrayBuffer();
  fs.writeFileSync(filePath, Buffer.from(buffer));
} else {
  const gtts = new gTTS(fallbackText, "en");
  await new Promise((resolve, reject) =>
    gtts.save(filePath, err => (err ? reject(err) : resolve()))
  );
}

const audioUrl = `${req.protocol}://${req.get("host")}/audio/${fileName}`;

return res.json({
  play_url: audioUrl
});


  } catch (err) {
    console.error("ERROR in /exotel/query:", err);
    res.status(500).json({ error: "Server error" });
  }
});




// ---------------------------------------------------------------------------
// ADMIN endpoint to view logs quickly
// ---------------------------------------------------------------------------
app.get("/admin/call-logs", async (req, res) => {
  const rows = await dbQuery(
    "SELECT * FROM call_logs ORDER BY created_at DESC LIMIT 200"
  );
  res.json(rows.rows);
});

app.delete("/admin/delete-log/:callSid", async (req, res) => {
  try {
    const { callSid } = req.params;

    await dbQuery(
      "DELETE FROM call_logs WHERE call_sid = $1",
      [callSid]
    );

    res.json({ success: true });
  } catch (err) {
    console.error("Delete error:", err);
    res.status(500).json({ success: false });
  }
});

// ---------------------------------------------------------------------------
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`CRS backend running on port ${PORT}`);
  console.log(
    "Endpoints: /exotel/passthru /exotel/status /exotel/recording /admin/call-logs"
  );
});

app.get("/test", (req, res) => {
  res.send("STATIC OK");
});

app.post("/admin/reply", async (req, res) => {
  try {
    const { callSid, message } = req.body;

    const logRes = await dbQuery(
      "SELECT caller_number FROM call_logs WHERE call_sid = $1",
      [callSid]
    );

    if (logRes.rowCount === 0) {
      return res.status(404).json({ error: "Call not found" });
    }

    const phone = logRes.rows[0].caller_number;

    if (!phone) {
      return res.status(400).json({ error: "No phone number available" });
    }

    // 🔹 TODO: Integrate real SMS API here
    console.log(`Sending SMS to ${phone}: ${message}`);

    await dbQuery(
      `UPDATE call_logs
       SET admin_reply = $1,
           status = 'closed_by_admin',
           ended_at = now()
       WHERE call_sid = $2`,
      [message, callSid]
    );

    res.json({ success: true });

  } catch (err) {
    console.error("Reply error:", err);
    res.status(500).json({ error: "Server error" });
  }
});

app.post("/admin/add-faq", async (req, res) => {
  try {
    const { question, answer, language } = req.body;

    if (!question || !answer) {
      return res.status(400).json({ error: "Missing fields" });
    }

    await dbQuery(
  `INSERT INTO faqs (question, answer, language)
   VALUES ($1, $2, $3)`,
  [
    question.trim().toLowerCase(),
    answer.trim(),
    language || "en"
  ]
);


    res.json({ success: true });

  } catch (err) {
    console.error("Add FAQ error:", err);
    res.status(500).json({ error: "Server error" });
  }
});

app.put("/admin/update-faq/:id", async (req, res) => {
  try {
    const { question, answer, language } = req.body;
    const { id } = req.params;

    await dbQuery(
      `UPDATE faqs
       SET question = $1,
           answer = $2,
           language = $3
       WHERE id = $4`,
      [question.trim(), answer.trim(), language, id]
    );

    res.json({ success: true });

  } catch (err) {
    console.error("Update FAQ error:", err);
    res.status(500).json({ error: "Server error" });
  }
});

//Load FAQs from Backend
app.get("/admin/faqs", async (req, res) => {
  const rows = await dbQuery("SELECT * FROM faqs ORDER BY id DESC");
  res.json(rows.rows);
});
