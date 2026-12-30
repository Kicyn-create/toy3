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
    const grant = await abilityAccessCtrl.createAtManager().requestPermissionsFromUser(context, ['ohos.permission.MICROPHONE']);
    if (grant.authResults[0] !== 0 || token !== this.generation) throw new Error('denied');
    const recorder = await media.createAVRecorder();
    if (token !== this.generation) {
      await recorder.release();
      throw new Error('cancelled');
    }
    this.recorder = recorder;
    this.output = fs.openSync(context.cacheDir + '/pending.m4a', fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    const config: media.AVRecorderConfig = {
      audioSourceType: media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC,
      profile: {
        audioBitrate: 64000, audioChannels: 1, audioCodec: media.CodecMimeType.AUDIO_AAC,
        audioSampleRate: 44100, fileFormat: media.ContainerFormatType.CFT_MPEG_4A
      },
      url: 'fd://' + this.output.fd
    };
    await recorder.prepare(config);
    await recorder.start();
  }

  async finish(context: common.UIAbilityContext): Promise<void> {
    const r = this.recorder;
    if (!r) throw new Error('inactive');
    await r.stop();
    await this.close();
    fs.renameSync(context.cacheDir + '/pending.m4a', context.filesDir + '/parent.m4a');
  }

  async play(context: common.UIAbilityContext, done: (ok: boolean) => void): Promise<void> {
    const token = ++this.generation;
    const p = await media.createAVPlayer();
    if (token !== this.generation) {
      await p.release();
      return;
    }
    this.player = p;
    this.input = fs.openSync(context.filesDir + '/parent.m4a', fs.OpenMode.READ_ONLY);
    p.on('error', () => { if (token === this.generation) done(false); });
    p.on('stateChange', async (state: media.AVPlayerState) => {
      if (token !== this.generation) return;
      try {
        if (state === 'initialized') await p.prepare();
        if (state === 'prepared') await p.play();
        if (state === 'completed') done(true);
      } catch {
        if (token === this.generation) done(false);
      }
    });
    p.fdSrc = { fd: this.input.fd };
  }

  async close(): Promise<void> {
    this.generation++;
    const r = this.recorder;
    const p = this.player;
    const out = this.output;
    const input = this.input;
    this.recorder = undefined;
    this.player = undefined;
    this.input = undefined;
    this.output = undefined;
    try { if (r) await r.release(); } catch {}
    try { if (p) await p.release(); } catch {}
    try { if (out) fs.closeSync(out); } catch {}
    try { if (input) fs.closeSync(input); } catch {}
  }
}

