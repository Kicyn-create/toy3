import { media } from '@kit.MediaKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { abilityAccessCtrl, common } from '@kit.AbilityKit';

export class VoiceNote {
  private recorder?: media.AVRecorder;
  private player?: media.AVPlayer;
  private output?: fs.File;
  private input?: fs.File;
  private generation: number = 0;

  async start(context: common.UIAbilityContext): Promise<void> {
    const token = ++this.generation;
    try {
      if (canIUse('SystemCapability.Multimedia.Media.Core')) {
        if (!canIUse('SystemCapability.Multimedia.Media.AVRecorder')) {
          throw new Error('AVRecorder unavailable');
        }
        const grant = await abilityAccessCtrl.createAtManager()
          .requestPermissionsFromUser(context, ['ohos.permission.MICROPHONE']);
        if (grant.authResults[0] !== 0 || token !== this.generation) {
          throw new Error('Denied or cancelled');
        }
        const recorder = await media.createAVRecorder();
        if (token !== this.generation) {
          await recorder.release();
          return;
        }
        this.recorder = recorder;
        this.output = fs.openSync(context.cacheDir + '/pending.m4a',
          fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
        const config: media.AVRecorderConfig = {
          audioSourceType: media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC,
          profile: {
            audioBitrate: 64000, audioChannels: 1, audioCodec: media.CodecMimeType.AUDIO_AAC,
            audioSampleRate: 44100, fileFormat: media.ContainerFormatType.CFT_MPEG_4A
          },
          url: 'fd://' + this.output.fd
        };
        await recorder.prepare(config);
        if (token === this.generation) {
          await recorder.start();
        }
      } else {
        throw new Error('Recording unavailable');
      }
    } catch (error) {
      if (token === this.generation) {
        await this.close();
        throw error instanceof Error ? error : new Error('Media operation failed');
      }
    }
  }

  async finish(context: common.UIAbilityContext): Promise<void> {
    const recorder = this.recorder;
    if (!recorder) {
      throw new Error('Inactive recorder');
    }
    const token = this.generation;
    try {
      await recorder.stop();
      if (token !== this.generation) return;
      await this.close();
      // close() invalidates callbacks. A further change means the page has left.
      if (this.generation === token + 1) {
        fs.renameSync(context.cacheDir + '/pending.m4a', context.filesDir + '/parent.m4a');
      }
    } catch (error) {
      if (token === this.generation) await this.close();
      throw error instanceof Error ? error : new Error('Media operation failed');
    }
  }

  async play(context: common.UIAbilityContext, done: (ok: boolean) => void): Promise<void> {
    const token = ++this.generation;
    try {
      if (canIUse('SystemCapability.Multimedia.Media.Core')) {
        if (!canIUse('SystemCapability.Multimedia.Media.AVPlayer')) {
          throw new Error('AVPlayer unavailable');
        }
        const player = await media.createAVPlayer();
        if (token !== this.generation) {
          await player.release();
          return;
        }
        this.player = player;
        this.input = fs.openSync(context.filesDir + '/parent.m4a', fs.OpenMode.READ_ONLY);
        player.on('error', () => {
          if (token === this.generation) done(false);
        });
        player.on('stateChange', async (state: media.AVPlayerState) => {
          if (token !== this.generation) return;
          try {
            if (state === 'initialized') await player.prepare();
            if (state === 'prepared') await player.play();
            if (state === 'completed') done(true);
          } catch {
            if (token === this.generation) done(false);
          }
        });
        player.fdSrc = { fd: this.input.fd };
      } else {
        throw new Error('Playback unavailable');
      }
    } catch (error) {
      if (token === this.generation) {
        await this.close();
        throw error instanceof Error ? error : new Error('Media operation failed');
      }
    }
  }

  async close(): Promise<void> {
    this.generation++;
    const recorder = this.recorder;
    const player = this.player;
    const output = this.output;
    const input = this.input;
    this.recorder = undefined;
    this.player = undefined;
    this.input = undefined;
    this.output = undefined;
    try { if (recorder) await recorder.release(); } catch {}
    try { if (player) await player.release(); } catch {}
    try { if (output) fs.closeSync(output); } catch {}
    try { if (input) fs.closeSync(input); } catch {}
  }
}
