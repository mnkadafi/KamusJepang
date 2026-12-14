//
//  SpeechService.swift
//  Kamus
//
//  Created by Mochamad Nurkhayal Kadafi on 14/12/26.
//

import AVFoundation

private let speaker = AVSpeechSynthesizer()

func speak(_ text: String) {
    speaker.stopSpeaking(at: .immediate)
    let utterance = AVSpeechUtterance(string: text)
    utterance.voice = AVSpeechSynthesisVoice(language: "ja-JP")
    speaker.speak(utterance)
}
