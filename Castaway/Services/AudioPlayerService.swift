import Foundation
import AVFoundation
import MediaPlayer
import Observation

@Observable
final class AudioPlayerService {
    private(set) var currentEpisode: Episode?
    private(set) var isPlaying = false
    private(set) var currentTime: TimeInterval = 0
    private(set) var duration: TimeInterval = 0
    private(set) var isLoading = false

    private var player: AVPlayer?
    private var timeObserver: Any?
    private var itemEndObserver: NSObjectProtocol?
    private var onEpisodeEnded: ((Episode) -> Void)?

    init() {
        configureAudioSession()
        configureRemoteCommands()
    }

    // MARK: - Public API

    func play(episode: Episode, savePosition: ((Episode, TimeInterval) -> Void)? = nil) {
        // Save position on current episode before switching
        if let current = currentEpisode, current.guid != episode.guid {
            saveCurrentPosition()
        }

        guard let url = URL(string: episode.audioURL) else { return }
        stopCurrentItem()

        let item = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: item)
        currentEpisode = episode
        currentTime = 0
        duration = 0
        isLoading = true
        isPlaying = false

        observeItemEnd(episode: episode)

        Task { @MainActor [weak self] in
            guard let self else { return }
            for await status in item.publisher(for: \.status).values {
                guard status == .readyToPlay else { continue }
                self.isLoading = false
                if let dur = try? await item.asset.load(.duration) {
                    let secs = CMTimeGetSeconds(dur)
                    self.duration = secs.isNaN || secs.isInfinite ? 0 : secs
                }
                let resume = episode.playbackPosition
                if resume > 10 {
                    await self.player?.seek(to: CMTime(seconds: resume, preferredTimescale: 600))
                    self.currentTime = resume
                }
                self.player?.play()
                self.isPlaying = true
                self.addPeriodicTimeObserver()
                self.updateNowPlayingInfo()
                break
            }
        }
    }

    func pause() {
        player?.pause()
        isPlaying = false
        saveCurrentPosition()
        updateNowPlayingInfo()
    }

    func resume() {
        player?.play()
        isPlaying = true
        updateNowPlayingInfo()
    }

    func togglePlayPause() {
        isPlaying ? pause() : resume()
    }

    func skip(by seconds: TimeInterval) {
        guard let player else { return }
        let newTime = CMTimeGetSeconds(player.currentTime()) + seconds
        let clamped = max(0, min(newTime, duration > 0 ? duration : Double.greatestFiniteMagnitude))
        player.seek(to: CMTime(seconds: clamped, preferredTimescale: 600))
        currentTime = clamped
        updateNowPlayingInfo()
    }

    func seek(to fraction: Double) {
        guard duration > 0 else { return }
        let target = fraction * duration
        player?.seek(to: CMTime(seconds: target, preferredTimescale: 600))
        currentTime = target
        updateNowPlayingInfo()
    }

    func stop() {
        saveCurrentPosition()
        stopCurrentItem()
        currentEpisode = nil
        currentTime = 0
        duration = 0
        isPlaying = false
        isLoading = false
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    // MARK: - Position Persistence

    private func saveCurrentPosition() {
        guard let episode = currentEpisode else { return }
        episode.playbackPosition = currentTime
    }

    // MARK: - Private Setup

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("AudioSession setup error: \(error)")
        }
    }

    private func stopCurrentItem() {
        removeTimeObserver()
        if let obs = itemEndObserver {
            NotificationCenter.default.removeObserver(obs)
            itemEndObserver = nil
        }
        player?.pause()
        player = nil
    }

    private func addPeriodicTimeObserver() {
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self, !time.seconds.isNaN else { return }
            self.currentTime = time.seconds
        }
    }

    private func removeTimeObserver() {
        if let obs = timeObserver {
            player?.removeTimeObserver(obs)
            timeObserver = nil
        }
    }

    private func observeItemEnd(episode: Episode) {
        itemEndObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player?.currentItem,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            self.isPlaying = false
            episode.isPlayed = true
            episode.playbackPosition = 0
            self.updateNowPlayingInfo()
        }
    }

    // MARK: - Remote Commands

    private func configureRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.addTarget { [weak self] _ in
            self?.resume()
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            self?.pause()
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            self?.togglePlayPause()
            return .success
        }
        center.skipForwardCommand.preferredIntervals = [15]
        center.skipForwardCommand.addTarget { [weak self] _ in
            self?.skip(by: 15)
            return .success
        }
        center.skipBackwardCommand.preferredIntervals = [15]
        center.skipBackwardCommand.addTarget { [weak self] _ in
            self?.skip(by: -15)
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            if let e = event as? MPChangePlaybackPositionCommandEvent {
                self?.player?.seek(to: CMTime(seconds: e.positionTime, preferredTimescale: 600))
                self?.currentTime = e.positionTime
            }
            return .success
        }
    }

    // MARK: - Now Playing Info

    private func updateNowPlayingInfo() {
        guard let episode = currentEpisode else { return }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: episode.title,
            MPMediaItemPropertyArtist: episode.podcast?.title ?? "",
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
        if duration > 0 {
            info[MPMediaItemPropertyPlaybackDuration] = duration
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}
