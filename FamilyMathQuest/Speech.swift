//
//  Speech.swift
//  FamilyMathQuest
//
//  Created by Jairo Gonzales on 8/18/25.
//

import AVFoundation

final class Speaker {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()
    
    /// Speak text; if `interrupt` is true, stop any current utterance first.
    func speak(_ text: String, interrupt: Bool = true, language: String = "en-US") {
        if interrupt, synth.isSpeaking {
            synth.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        ?? AVSpeechSynthesisVoice(language: AVSpeechSynthesisVoice.currentLanguageCode())
        utterance.rate = 0.45
        synth.speak(utterance)
    }
}
