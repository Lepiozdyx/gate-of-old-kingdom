

import Foundation
import AVFoundation
import Combine

class SoundManager: ObservableObject {
    
    static let instance = SoundManager()
    
    private let audioEngine = AVAudioEngine()
    private var audioPlayers: [AVAudioPlayerNode] = []
    private var mixerNodes: [AVAudioMixerNode] = []
    
    @Published var volume: Float = 0.5 {
        didSet {
            updateVolume()
            UserDefaults.standard.set(volume, forKey: "sound_volume")
        }
    }
    
    private init() {
        volume = UserDefaults.standard.float(forKey: "sound_volume")
        if volume == 0 && (UserDefaults.standard.object(forKey: "sound_volume") == nil) {
            volume = 0.0
        }
    }
    
    func playSound(sound: String, loop: Bool = false) {
        guard let url = Bundle.main.url(forResource: sound, withExtension: ".mp3") else { return }
        
        do {
            let audioFile = try AVAudioFile(forReading: url)
            let audioPlayer = AVAudioPlayerNode()
            let mixerNode = AVAudioMixerNode()
            
            audioEngine.attach(audioPlayer)
            audioEngine.attach(mixerNode)
            
            audioEngine.connect(audioPlayer, to: mixerNode, format: audioFile.processingFormat)
            audioEngine.connect(mixerNode, to: audioEngine.mainMixerNode, format: audioFile.processingFormat)
            
            mixerNode.outputVolume = volume
            
            if !audioEngine.isRunning {
                try audioEngine.start()
            }
            
            if loop {
                audioPlayer.scheduleFile(audioFile, at: nil) {
                    audioPlayer.scheduleFile(audioFile, at: nil, completionHandler: nil)
                }
                audioPlayer.play()
            } else {
                audioPlayer.scheduleFile(audioFile, at: nil) {
                    DispatchQueue.main.async {
                        self.removePlayer(audioPlayer, mixer: mixerNode)
                    }
                }
                audioPlayer.play()
            }
            
            audioPlayers.append(audioPlayer)
            mixerNodes.append(mixerNode)
            
        } catch let error {
            print("Sound not found! \(error.localizedDescription)")
        }
    }
    
    private func removePlayer(_ player: AVAudioPlayerNode, mixer: AVAudioMixerNode) {
        player.stop()
        audioEngine.detach(player)
        audioEngine.detach(mixer)
        
        if let playerIndex = audioPlayers.firstIndex(of: player) {
            audioPlayers.remove(at: playerIndex)
        }
        if let mixerIndex = mixerNodes.firstIndex(of: mixer) {
            mixerNodes.remove(at: mixerIndex)
        }
    }
    
    private func updateVolume() {
        for mixer in mixerNodes {
            mixer.outputVolume = volume
        }
    }
    
    func stopAllSounds() {
        for (player, mixer) in zip(audioPlayers, mixerNodes) {
            player.stop()
            audioEngine.detach(player)
            audioEngine.detach(mixer)
        }
        audioPlayers.removeAll()
        mixerNodes.removeAll()
    }
    
    func setVolume(_ newVolume: Float) {
        volume = max(0.0, min(1.0, newVolume))
    }
    
    func mute() {
        volume = 0.0
    }
    
    func unmute() {
        volume = 0.5
    }
}
