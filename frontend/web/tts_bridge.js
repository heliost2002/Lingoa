// Web TTS Bridge for Flutter Web
// This bridges flutter_tts to browser's SpeechSynthesis API

class TTSBridge {
  constructor() {
    this.synth = window.speechSynthesis;
    this.currentUtterance = null;
  }

  async speak(text, language = 'en-US') {
    return new Promise((resolve) => {
      try {
        // Cancel any ongoing speech
        this.synth.cancel();

        // Create new utterance
        this.currentUtterance = new SpeechSynthesisUtterance(text);
        this.currentUtterance.lang = language;
        this.currentUtterance.rate = 0.5;
        this.currentUtterance.pitch = 1.0;
        this.currentUtterance.volume = 1.0;

        // Event listeners
        this.currentUtterance.onend = () => resolve(1);
        this.currentUtterance.onerror = (e) => {
          console.error('TTS Error:', e);
          resolve(0);
        };

        // Start speaking
        this.synth.speak(this.currentUtterance);
        console.log('TTS: Speaking "' + text.substring(0, 50) + '..." in ' + language);
      } catch (e) {
        console.error('TTS Error:', e);
        resolve(0);
      }
    });
  }

  async stop() {
    this.synth.cancel();
    this.currentUtterance = null;
    return Promise.resolve();
  }

  async setLanguage(language) {
    return Promise.resolve();
  }

  async setSpeechRate(rate) {
    return Promise.resolve();
  }

  async setPitch(pitch) {
    return Promise.resolve();
  }

  async setVolume(volume) {
    return Promise.resolve();
  }
}

// Global instance
window.ttsBridge = new TTSBridge();
console.log('TTS Bridge loaded');
