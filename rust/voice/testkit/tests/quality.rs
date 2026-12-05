//! Voice quality presets: each one keeps Opus in a speech mode (SILK or hybrid), which carries
//! the in-band FEC that recovers lost packets, and the higher ones actually use more of the
//! audio range and more bits.

use acre2_voice_codec::{EncoderConfig, FRAME_SAMPLES, VoiceEncoder, VoiceQuality};
use acre2_voice_testkit::signals::{FanNoise, SpeechLike};

const RATE: u32 = 48_000;

/// Opus packet modes, from the TOC byte's configuration number (RFC 6716 §3.1).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Mode {
    Silk,
    HybridSuperwide,
    HybridFullband,
    Celt,
}

fn mode(packet: &[u8]) -> Mode {
    match packet[0] >> 3 {
        0..=11 => Mode::Silk,
        12..=13 => Mode::HybridSuperwide,
        14..=15 => Mode::HybridFullband,
        _ => Mode::Celt,
    }
}

/// Speech with breath and fricative-like hiss across the whole range, so the encoder has
/// something to spend high-frequency bits on.
fn speech(frames: usize) -> Vec<Vec<f32>> {
    let mut voice = SpeechLike::new(RATE, 0.3);
    let mut hiss = FanNoise::new(RATE, 0.02);
    (0..frames)
        .map(|_| {
            let v = voice.next_frame(FRAME_SAMPLES);
            let h = hiss.next_frame(FRAME_SAMPLES);
            v.iter().zip(&h).map(|(a, b)| a + b).collect()
        })
        .collect()
}

/// Modes and average packet size (bytes) once the encoder has settled.
fn encode(quality: VoiceQuality) -> (Vec<Mode>, usize) {
    let mut enc = VoiceEncoder::new(EncoderConfig {
        quality,
        ..EncoderConfig::default()
    })
    .unwrap();
    let packets: Vec<_> = speech(150)
        .iter()
        .map(|f| enc.encode(f).unwrap())
        .skip(50)
        .collect();
    let avg = packets.iter().map(bytes::Bytes::len).sum::<usize>() / packets.len();
    (packets.iter().map(|p| mode(p)).collect(), avg)
}

#[test]
fn every_preset_stays_in_a_speech_mode() {
    for q in VoiceQuality::ALL {
        let (modes, avg) = encode(q);
        eprintln!("{q:?}: {avg} bytes/packet, modes {:?}", {
            let mut m = modes.clone();
            m.dedup();
            m
        });
        assert!(
            !modes.contains(&Mode::Celt),
            "{q:?} switched to CELT, which has no FEC"
        );
        if q.fullband() {
            assert!(
                modes.contains(&Mode::HybridFullband),
                "{q:?} never used the full range"
            );
        } else {
            assert!(!modes.contains(&Mode::HybridFullband), "{q:?} is capped");
        }
    }
}

#[test]
fn higher_presets_spend_more_bits() {
    let sizes: Vec<usize> = VoiceQuality::ALL.iter().map(|q| encode(*q).1).collect();
    assert!(sizes.windows(2).all(|w| w[0] < w[1]), "{sizes:?}");
}

#[test]
fn quality_changes_live() {
    let mut enc = VoiceEncoder::new(EncoderConfig {
        quality: VoiceQuality::Low,
        ..EncoderConfig::default()
    })
    .unwrap();
    let frames = speech(150);
    let low: Vec<_> = frames[..75]
        .iter()
        .map(|f| mode(&enc.encode(f).unwrap()))
        .collect();
    enc.set_quality(VoiceQuality::High).unwrap();
    let high: Vec<_> = frames[75..]
        .iter()
        .map(|f| mode(&enc.encode(f).unwrap()))
        .collect();
    assert!(!low.contains(&Mode::HybridFullband));
    assert!(high.contains(&Mode::HybridFullband));
}
