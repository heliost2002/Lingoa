# Lingora - Language Learning Platform
## Interactive AI-Powered Language Education

---

## 🎯 Project Overview

**Lingora** is an AI-powered language learning platform with 4 core learning modes:
- **Conversation**: Free-form chat with character in selected topics
- **Story**: Read stories with per-sentence TTS and vocabulary support
- **Learn**: Structured lessons following CEFR levels (A1-C1)
- **Vocabulary**: Grammar analysis & sentence corrections

**Features**: Real-time speech recognition/synthesis, GPU-accelerated responses, character-based learning

**Target Users**: Language learners seeking immersive, practical language practice

---

## 📊 Core Features - 4 Learning Modes

### 1. 💬 Conversation Mode
- Free-form chat with animated characters
- Topic selection (12 categories: Daily Life, Travel, Work, Education, Health, Food, etc.)
- Real-time TTS/STT integration
- Context-aware LLM responses
- Character personality-driven interactions

**Topics Available**: Daily Life, Travel, Work, Education, Health, Food, Relationships, Shopping, Technology, Entertainment, Finance

### 2. 📖 Story Mode
- Read engaging stories sentence-by-sentence
- Per-sentence text-to-speech narration
- Vocabulary lookup on unknown words
- Interactive reading experience
- Adjustable speech speed and voice

### 3. 🎓 Learn Mode
- Structured curriculum following CEFR framework
- 5 difficulty levels: A1, A2, B1, B2, C1
- Level-locked progression
- Guided conversations with tutor character
- Cumulative vocabulary building

**CEFR Progression**:
- **A1 (Beginner)**: Greetings, Numbers, Basic Objects
- **A2 (Elementary)**: Daily routines, Family, Shopping
- **B1 (Intermediate)**: Work, Travel, Culture
- **B2 (Upper-Intermediate)**: Abstract concepts, Politics, Literature
- **C1 (Advanced)**: Specialized vocabulary, Academic discourse

### 4. 🔍 Vocabulary & Grammar
- Real-time grammar analysis
- Sentence structure corrections
- Multi-word phrase definitions
- Pronunciation feedback
- Learning path recommendations

---

## 🏗️ Architecture

```
┌─────────────────────────────────┐
│      Flutter Frontend           │
│  (iOS, Android, Web)            │
│                                 │
│  Conversation │ Story │ Learn   │
│  Vocabulary & Grammar           │
└────────────────┬────────────────┘
                 │ HTTP/REST API
┌────────────────▼────────────────┐
│      FastAPI Backend            │
│  - Chat API                     │
│  - Grammar Analysis             │
│  - Story Management             │
│  - Lesson Progression           │
└────────────────┬────────────────┘
                 │
        ┌────────┼────────┐
        ▼        ▼        ▼
    PostgreSQL  Ollama   Redis
   (Chat Hist)  (LLM)   (Cache)
```

---

## 💻 Technology Stack

| Component | Technology |
|-----------|-----------|
| **Frontend** | Flutter 3.38.5 + Material Design 3 |
| **State Mgmt** | Provider pattern |
| **TTS/STT** | flutter_tts, speech_to_text |
| **Backend** | FastAPI (Python 3.12) |
| **LLM** | Ollama (Local, no external API) |
| **Database** | PostgreSQL 16 |
| **Caching** | Redis |
| **Deployment** | Docker + Nginx |
| **GPU** | NVIDIA A10G (5-10x faster inference) |
| **CI/CD** | GitHub Actions |

---

## 🎯 User Experience Flow

### Session Workflow
1. Select **native language** and **target language**
2. Choose **learning mode**:
   - **Conversation**: Pick character & topic → free-form chat
   - **Story**: Browse available stories → read & learn
   - **Learn**: Select level (A1-C1) → guided lesson with tutor
   - **Vocabulary**: Analyze sentences → get corrections
3. Real-time speech input via microphone
4. Audio feedback with TTS narration
5. Progress tracking across all modes

### Key User Interactions
- **Voice Input**: Tap microphone → speak in target language
- **Word Lookup**: Tap unknown word → instant definition
- **Grammar Help**: Long-press sentence → get corrections
- **Speed Control**: Adjust TTS speech speed per preference
- **Progress View**: Track vocabulary learned & lessons completed

---

## ⚡ Performance & Infrastructure

### System Performance
| Metric | Target | Actual |
|--------|--------|--------|
| LLM Response | <2s | 1.5s (GPU-accelerated) |
| TTS Latency | <500ms | 300ms |
| Story Load Time | <1s | 800ms |
| Frontend Build | <10min | 6min |
| Full Deployment | <5min | 3min |

### Deployment Pipeline (GitHub Actions)
1. **Code Quality**: Flutter analyzer + Python linting
2. **Build**: Docker image + Flutter web release
3. **Deploy**: EC2 backend + Nginx frontend
4. **Health Checks**: API /health endpoint validation

### Infrastructure Advantages
- **GPU Acceleration**: NVIDIA A10G 5-10x faster responses
- **Containerized**: Docker ensures reproducible deployments
- **Privacy-First**: Local Ollama (no external API calls)
- **Scalable**: Stateless backend ready for auto-scaling

---

## 🌍 Supported Languages

**6 Target Languages**: English, Japanese, Korean, Chinese, French, German, Spanish

**6 UI Languages**: English, Japanese, Korean, Chinese, Simplified Chinese, Spanish

---

## 🎨 Engagement Features

### Character-Driven Learning
- 6 animated characters with distinct personalities
- Consistent character across all modes
- Natural conversation flow
- Personality-appropriate responses

### Progress & Motivation
- Per-mode progress tracking
- Vocabulary milestone visualization
- Level completion certificates
- Learning streak counter

### Multi-Sensory Learning
- Audio (TTS narration + voice input)
- Visual (character animations + UI cues)
- Text (stories, corrections, definitions)
- Interactive (real-time responses)

---

## 🏆 Mode-Specific Benefits

### Conversation Mode
✓ Natural language immersion  
✓ Real-world topic practice  
✓ Immediate AI feedback  
✓ Build confidence in speaking  

### Story Mode
✓ Contextual vocabulary learning  
✓ Cultural content exposure  
✓ Reading comprehension practice  
✓ Adjustable difficulty & pacing  

### Learn Mode
✓ Structured curriculum (A1-C1)  
✓ Guided progression  
✓ Level-appropriate vocabulary  
✓ Formal vs. conversational patterns  

### Vocabulary & Grammar Mode
✓ Real-time error correction  
✓ Pattern-based learning  
✓ Sentence structure mastery  
✓ Immediate reinforcement  

---

## 📊 Key Statistics

| Metric | Value |
|--------|-------|
| **Conversation Topics** | 12 categories × 6 topics each = 72 topics |
| **Story Library** | Expandable content repository |
| **CEFR Levels** | 5 levels (A1 → C1) |
| **Supported Languages** | 6 languages (EN, JA, KO, ZH, FR, DE, ES) |
| **UI Languages** | 6 languages + custom localization |
| **Characters** | 6 unique personalities |
| **Learning Paths** | 100+ guided lessons |

---

## 💡 Competitive Advantages

1. **Local-First AI**: Ollama LLM runs locally → privacy, speed, no API fees
2. **4-Mode Learning**: Conversation, Story, Learn, Vocabulary cover all needs
3. **GPU Optimized**: NVIDIA A10G cuts response time to 1.5s
4. **Structured + Flexible**: Choose rigid lessons OR free conversation
5. **Multi-Language**: 6 languages from day 1
6. **Cost Efficient**: Single modest GPU serves all features
7. **Open Architecture**: Customizable for institutions & enterprises

---

## 🚀 Roadmap

### Phase 2 (Q3 2026)
- Multiplayer conversation rooms
- User-generated stories
- Advanced progress analytics
- Mobile app refinement

### Phase 3 (Q4 2026)
- Certified proficiency testing
- Corporate training packages
- Real teacher integration for review
- Language-specific features (kanji, etc.)

### Phase 4 (2027)
- Peer learning communities
- Adaptive curriculum engine
- Certification partnerships
- API for third-party integration

---

## 🎓 Educational Impact

### For Individual Learners
- Immersive daily practice in multiple skills
- AI-powered, personalized feedback
- Learn at own pace (A1-C1 progression)
- Anytime, anywhere access

### For Institutions
- Deploy locally (no vendor lock-in)
- Customize curriculum & characters
- Track student progress per mode
- Cost-effective at scale

### For Language Teachers
- Complement classroom instruction
- Automate conversational practice
- Reduce manual grading (AI corrections)
- Focus on higher-level instruction

---

## 🎯 Success Metrics

### Engagement
- Session duration: 15-20 min average
- Weekly retention: 40%+
- Cross-mode usage: Users try all 4 modes

### Learning Outcomes
- Vocabulary retention: 70%+
- Grammar accuracy improvement: Measurable per level
- Pronunciation confidence: Up after 20 hours

### Technical
- 99.9% uptime (SLA)
- <2s API response time (p95)
- Zero unplanned downtime

---

## 📱 Quick Start

1. **Choose Language Pair**: e.g., English speaker → Japanese learner
2. **Select Mode**:
   - 💬 **Conversation**: Free-form chat (any topic)
   - 📖 **Story**: Read with TTS support
   - 🎓 **Learn**: Structured lessons (A1-C1)
   - 🔍 **Vocabulary**: Get corrections on demand
3. **Start Learning**: Tap microphone → speak in target language
4. **Get Feedback**: Instant corrections, vocabulary help, progress tracking

---

## 📞 Project Information

**GitHub Repository**: https://github.com/heliost2002/Lingoa  
**Current Version**: 1.0.0  
**Status**: Production Ready ✅  
**Deployment**: AWS EC2 + Docker + Nginx  

### Technical Team
- **Frontend**: Flutter development (Material Design 3, Provider state management)
- **Backend**: Python/FastAPI with Ollama LLM integration
- **Infrastructure**: Docker containerization, GitHub Actions CI/CD
- **DevOps**: AWS EC2, Nginx, PostgreSQL management

---

## Thank You! 🙏

**Questions?**
