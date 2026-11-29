import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/services.dart';
import 'package:we_care/features/online_doctor/video_call_logger.dart';

/// Where the other side's voice plays during a video call: the loudspeaker
/// or the earpiece. The Jitsi page in the WebView can't choose this, so the
/// call screens set it natively.
///
/// Used by the doctor's and the patient's call screens: [setSpeakerOn] once
/// inside the room and on every speaker toggle, [reset] when the screen
/// closes.
abstract final class CallAudioOutput {
  static Future<void> setSpeakerOn(bool isOn) async {
    try {
      if (Platform.isAndroid) {
        await _setAndroidSpeaker(isOn);
      } else if (Platform.isIOS) {
        await AVAudioSession().overrideOutputAudioPort(
          isOn
              ? AVAudioSessionPortOverride.speaker
              : AVAudioSessionPortOverride.none,
        );
      }
      VideoCallLogger.info('audio output → ${isOn ? 'speaker' : 'earpiece'}');
    } catch (error) {
      VideoCallLogger.warning('audio output switch failed → $error');
    }
  }

  /// Hands the audio route back to the system when the call screen closes.
  static Future<void> reset() async {
    try {
      if (Platform.isAndroid) {
        final manager = AndroidAudioManager();
        try {
          await manager.clearCommunicationDevice();
        } on PlatformException {
          // Below Android 12 — the speakerphone flag is all there is.
        }
        await manager.setSpeakerphoneOn(false);
        await manager.setMode(AndroidAudioHardwareMode.normal);
      } else if (Platform.isIOS) {
        await AVAudioSession()
            .overrideOutputAudioPort(AVAudioSessionPortOverride.none);
      }
    } catch (error) {
      VideoCallLogger.warning('audio output reset failed → $error');
    }
  }

  static Future<void> _setAndroidSpeaker(bool isOn) async {
    final manager = AndroidAudioManager();
    // The speaker switch only applies to call audio.
    await manager.setMode(AndroidAudioHardwareMode.inCommunication);
    try {
      // Android 12+: pick the output device directly.
      final wanted = isOn
          ? AndroidAudioDeviceType.builtInSpeaker
          : AndroidAudioDeviceType.builtInEarpiece;
      final devices = await manager.getAvailableCommunicationDevices();
      final device = devices.where((d) => d.type == wanted).firstOrNull;
      if (device != null) {
        await manager.setCommunicationDevice(device);
      } else {
        // No earpiece (tablets) — let the system choose.
        await manager.clearCommunicationDevice();
      }
    } on PlatformException {
      // Below Android 12.
      await manager.setSpeakerphoneOn(isOn);
    }
  }
}
