const fs = require("node:fs");
const assert = require("node:assert/strict");
const path = require("node:path");
const vm = require("node:vm");
const sdk = process.env.DEVECO_SDK_HOME || path.join(process.env.ProgramFiles, "Huawei", "DevEco Studio", "sdk");
const ts = require(path.join(sdk, "default/openharmony/ets/build-tools/ets-loader/node_modules/typescript"));
const context = { cacheDir: "cache", filesDir: "files" };

// Run the same source as the app with in-memory substitutes for the three device kits.
async function check(client) {
    const contents = fs.readFileSync(path.join(__dirname, "../apps", client, "entry/src/main/ets/pages/VoiceNote.ets"), "utf8");
    const js = ts.transpileModule(contents, { compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020 } }).outputText;
    let enabled = false, grant = -1, events = [], callbacks = {}, prepare, failOpen = false;
    const fileIo = {
        OpenMode: { READ_WRITE: 1, CREATE: 2, TRUNC: 4, READ_ONLY: 8 },
        openSync() {
            if (failOpen) throw new Error("missing");
            events.push("open");
            return { fd: 3 };
        },
        closeSync() { events.push("close"); },
        renameSync(source, target) { events.push(source + " -> " + target); }
    };
    const media = {
        AudioSourceType: {}, CodecMimeType: {}, ContainerFormatType: {},
        async createAVRecorder() {
            events.push("recorder");
            return {
                async prepare() { await prepare(); },
                async start() { events.push("start"); },
                async stop() { events.push("stop"); },
                async release() { events.push("release recorder"); }
            };
        },
        async createAVPlayer() {
            return {
                on(name, fn) { callbacks[name] = fn; },
                async release() { events.push("release player"); }
            };
        }
    };
    const abilityAccessCtrl = { createAtManager: () => ({ requestPermissionsFromUser: async () => ({ authResults: [grant] }) }) };
    const modules = { "@kit.MediaKit": { media }, "@kit.CoreFileKit": { fileIo }, "@kit.AbilityKit": { abilityAccessCtrl } };
    const out = {};
    vm.runInNewContext(js, { exports: out, require: key => modules[key], canIUse: () => enabled, Error });
    const voice = new out.VoiceNote();

    // Unsupported device and denied permission must leave the recorder untouched.
    await assert.rejects(voice.start(context), /unavailable/);
    assert.deepEqual(events, []);
    enabled = true;
    await assert.rejects(voice.start(context), /Denied/);
    assert.deepEqual(events, []);
    grant = 0;

    // Preparation failure and cancellation must close each resource exactly once.
    prepare = async () => { throw new Error("device busy"); };
    await assert.rejects(voice.start(context), /device busy/);
    assert.deepEqual(events, ["recorder", "open", "release recorder", "close"]);
    events = [];
    prepare = async () => { await voice.close(); };
    await voice.start(context);
    assert.deepEqual(events, ["recorder", "open", "release recorder", "close"]);
    events = [];
    prepare = async () => { };
    await voice.start(context);
    await voice.finish(context);
    assert.deepEqual(events, ["recorder", "open", "start", "stop", "release recorder", "close", "cache/pending.m4a -> files/parent.m4a"]);

    // Missing drafts and stale callbacks must not keep playback alive.
    events = [];
    failOpen = true;
    await assert.rejects(voice.play(context, () => { }), /missing/);
    assert.deepEqual(events, ["release player"]);
    events = [];
    failOpen = false;
    await voice.play(context, () => events.push("late callback"));
    await voice.close();
    callbacks.error();
    await callbacks.stateChange("completed");
    assert.deepEqual(events, ["open", "release player", "close"]);
    console.log(client, "7 media scenarios passed");
}

async function main() {
    for (const client of ["phone", "watch", "pc"]) await check(client);
}

main().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
