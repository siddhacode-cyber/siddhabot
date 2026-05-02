# SiddhaBot – Product Requirements Document (PRD)

## 1. Product Overview

**Product Name:** SiddhaBot
**Category:** AI Chat + Voice Assistant Application
**Platform:** Android (Primary), Web (Future), iOS (Future)
**Backend:** SQLite3 + OpenRouter API

**Description:**
SiddhaBot is a premium AI assistant application similar to ChatGPT that provides intelligent text responses using OpenRouter-powered large language models. It also includes advanced memory capabilities and a built-in Text-to-Speech (TTS) engine with 30 selectable voices (15 male + 15 female). Users can generate voice responses and download them directly.

The goal of SiddhaBot is to create a modern, premium, fast, and intelligent AI companion for chatting, learning, coding help, productivity, and voice generation.

---

## 2. Vision Statement

To build a smart AI assistant platform that combines conversational intelligence, persistent memory, and high-quality voice generation in a premium user experience.

---

## 3. Target Users

### Primary Users

* Students
* Developers
* Content creators
* YouTube creators
* AI learners
* Productivity-focused users

### Secondary Users

* Businesses
* Educators
* Voiceover creators
* App testers and researchers

---

## 4. Core Features

### 4.1 AI Chat System

Users can interact with SiddhaBot just like ChatGPT.

**Capabilities:**

* Natural conversation responses
* Coding assistance
* Knowledge Q&A
* Multi-language support
* Context-aware replies
* Fast response streaming

**Powered By:**

* OpenRouter API

Supported model types:

* GPT-style models
* Coding models
* Reasoning models

---

### 4.2 Memory System (Persistent Memory Engine)

SiddhaBot remembers user preferences and conversation context.

**Memory Features:**

* Store user name
* Store preferences
* Save chat history
* Personalized responses
* Long-term memory storage

Example:
User: "My name is Siddhant"

Later:
Bot: "Hello Siddhant, how can I help today?"

Memory stored in:

* MySQL database

---

### 4.3 Text-to-Speech (TTS) Engine

SiddhaBot converts AI responses into natural voices.

**Voice Library:**

* 15 Male voices
* 15 Female voices
* Total: 30 voices

**Voice Controls:**

* Speed control
* Pitch control
* Tone adjustment
* Language selection (future)

**User Actions:**

* Convert text to speech
* Play audio instantly
* Download generated audio

Supported formats:

* MP3
* WAV

---

### 4.4 Voice Download Feature

Users can download generated speech.

Download options:

* Save to device
* Share audio
* Export voice content

Use cases:

* YouTube narration
* Reels voiceover
* Study listening
* Accessibility

---

### 4.5 Premium UI/UX Design

Modern, smooth, and professional interface.

Design goals:

* Clean layout
* Fast animations
* Dark mode
* Light mode
* Gesture navigation
* Chat bubbles like ChatGPT

Screens:

* Splash screen
* Login screen
* Chat screen
* Voice generator screen
* Settings screen
* Memory manager screen

---

### 4.6 Authentication System

Secure login system powered by Firebase Authentication.

Login options:

* Google login (Firebase Google Auth only)

Technical requirements:

* Firebase Authentication integration
* SHA key configuration required for Android release builds
* Secure signing integration

Future:

* Guest login
* Multi-device session sync

---

### 4.7 Chat History Management

Users can manage conversations easily.

Features:

* Save chats automatically
* Rename chats
* Delete chats
* Export chats

Stored in:

* SQLite3 local database (offline-first storage)
* Optional cloud sync (future upgrade)

---

### 4.8 Model Selection System

Users can choose AI models.

Example:

* Fast model
* Smart model
* Coding model
* Creative model

API Source:

* OpenRouter

---

### 4.9 Settings Panel

User customization options.

Settings include:

* Theme selection
* Voice selection
* Memory control
* Language selection
* Notification toggle

---

## 5. Technical Architecture

### 5.1 Frontend

Technology:

* Flutter (Primary official framework)

Responsibilities:

* Premium UI rendering
* Chat interface (ChatGPT-style experience)
* Voice playback system
* Text-to-Speech controls
* Authentication flow (Firebase Google Auth + Gmail OTP)
* Local SQLite3 integration

Supported platforms (Flutter advantage):

* Android (Primary target)
* iOS (Future support)
* Web (Future support)

---

### 5.2 Backend

Technology stack:

* Firebase Authentication
* SQLite3 local database
* Node.js (optional cloud sync server – future phase)

Responsibilities:

* User authentication
* Local memory storage
* Chat history storage
* Voice request handling

---

### 5.3 AI Integration Layer

Primary provider:

* OpenRouter API

Functions:

* Send prompts
* Receive responses
* Select models dynamically

---

### 5.4 Database Schema (Basic – SQLite3)

Tables:

**Users Table**

* id
* name
* email
* auth_provider
* created_at

**Chats Table**

* chat_id
* user_id
* messages
* timestamp

**Memory Table**

* memory_id
* user_id
* key
* value

**Voice Files Table**

* file_id
* user_id
* voice_type
* file_path
* created_at

---

## 6. Performance Requirements

Target performance:

* Response time < 2 seconds
* Voice generation < 5 seconds
* Smooth scrolling chat UI
* Offline cache support (future)

---

## 7. Security Requirements

Security features:

* Encrypted API requests
* Secure login tokens (JWT)
* Database protection
* Rate limiting
* Abuse prevention

---

## 8. Monetization Strategy (Premium Model)

Free Version:

* Limited daily messages
* Limited voice generation
* Standard AI models

Premium Version:

* Unlimited chat
* All 30 voices access
* Faster response models
* Memory expansion
* Priority processing

Subscription options:

* Monthly 0
* Yearly 0 rs

---

## 9. Future Enhancements

Planned upgrades:

* Speech-to-text input
* Offline AI mode
* Custom voice cloning
* Plugin support
* File upload support
* Image generation support
* Code execution support

---

## 10. Success Metrics (KPIs)

Measure product success using:

User metrics:

* Daily active users
* Session duration
* Retention rate

Technical metrics:

* Response latency
* Crash rate
* API success rate

Business metrics:

* Premium conversion rate
* Subscription renewals
* Revenue growth

---

## 11. Release Roadmap

### Version 1.0

Includes:

* Chat system
* Memory system
* 30 TTS voices
* Voice download feature
* Google login
* Chat history

### Version 1.5

Includes:

* Speech-to-text
* More AI models
* UI improvements

### Version 2.0

Includes:

* Voice cloning
* Plugins
* File uploads
* Image generation

---

## Product Positioning

SiddhaBot is positioned as:

"A premium AI chat + voice assistant platform powered by OpenRouter with persistent memory and multi-voice speech generation."
api - YOUR_OPENROUTER_API_KEY