var XoneK2 = {};

XoneK2.seekRateFast = 3.0;
XoneK2.seekRateSlow = 0.5;

XoneK2.effectsInMiddleMidiChannel = 0xE;
XoneK2.decksInMiddleMidiChannel = 0xD;
XoneK2.decksOnLeftMidiChannel = 0xC;
XoneK2.decksOnRightMidiChannel = 0xB;
XoneK2.fourDecksMidiChannel3124 = 0xA;
XoneK2.fourDecksMidiChannel1234 = 0x9;
XoneK2.fourEffectsMidiChannel3124 = 0x8;
XoneK2.fourEffectsMidiChannel1234 = 0x7;

// The MIDI note offsets for different colors with the layer button is different
// from the rest of the buttons.
XoneK2.layerButtonColors = {
    red: 0x0C,
    amber: 0x10,
    green: 0x14,
}

XoneK2.deckBottomButtonLayers = [
    { name: 'intro_outro', layerButtonNoteNumber: XoneK2.layerButtonColors.amber },
    { name: 'hotcue', layerButtonNoteNumber: XoneK2.layerButtonColors.red },
    { name: 'loop', layerButtonNoteNumber: XoneK2.layerButtonColors.green },
];

// Multiple K2s/K1s can be connected via X-Link and plugged in with one USB
// cable. The MIDI messages of the controllers can be distinguished by setting
// each one to its own MIDI channel. The XoneK2.controllers array maintains state
// for each controller. This also allows the same mapping to  be loaded for
// different use cases as long as the user sets the appropriate MIDI channel for
// the mapping they want.
XoneK2.controllers = [];
for (var ch = 0; ch <= 0xF; ++ch) {
    XoneK2.controllers[ch] = [];
    XoneK2.controllers[ch].columns = [];
    XoneK2.controllers[ch].isShifted = false;
    XoneK2.controllers[ch].isSuperShifted = false; // layer button held
    XoneK2.controllers[ch].leftEncoderIsPressed = false;
    XoneK2.controllers[ch].rightEncoderIsPressed = false;
    XoneK2.controllers[ch].deckPicked = false;
    // This gets incremented to 0 by the init function calling XoneK2.cycleDeckLayer
    XoneK2.controllers[ch].deckLayerIndex = -1;
    XoneK2.controllers[ch].focusedEffectUnit = 1;
    XoneK2.controllers[ch].singleEffectUnitModeActive = false;
}

XoneK2.init = function(id) {
    var channel;

    channel = XoneK2.effectsInMiddleMidiChannel;
    XoneK2.controllers[channel].columns[1] = new XoneK2.Deck(1, 1, channel);
    XoneK2.controllers[channel].columns[2] = new XoneK2.EffectUnit(2, 1, channel, true, 1);
    XoneK2.controllers[channel].columns[3] = new XoneK2.EffectUnit(3, 2, channel, true, 2);
    XoneK2.controllers[channel].columns[4] = new XoneK2.Deck(4, 2, channel);
    XoneK2.cycleDeckLayer(channel, 0x90 + channel);

    channel = XoneK2.decksInMiddleMidiChannel;
    XoneK2.controllers[channel].columns[1] = new XoneK2.EffectUnit(1, 1, channel, true);
    XoneK2.controllers[channel].columns[2] = new XoneK2.Deck(2, 1, channel);
    XoneK2.controllers[channel].columns[3] = new XoneK2.Deck(3, 2, channel);
    XoneK2.controllers[channel].columns[4] = new XoneK2.EffectUnit(4, 2, channel, true);
    XoneK2.cycleDeckLayer(channel, 0x90 + channel);

    channel = XoneK2.decksOnLeftMidiChannel;
    XoneK2.controllers[channel].columns[1] = new XoneK2.Deck(1, 1, channel);
    XoneK2.controllers[channel].columns[2] = new XoneK2.Deck(2, 2, channel);
    XoneK2.controllers[channel].columns[3] = new XoneK2.EffectUnit(3, 1, channel, true);
    XoneK2.controllers[channel].columns[4] = new XoneK2.EffectUnit(4, 2, channel, true);
    XoneK2.cycleDeckLayer(channel, 0x90 + channel);

    channel = XoneK2.decksOnRightMidiChannel;
    XoneK2.controllers[channel].columns[1] = new XoneK2.EffectUnit(1, 1, channel, true);
    XoneK2.controllers[channel].columns[2] = new XoneK2.EffectUnit(2, 2, channel, true);
    XoneK2.controllers[channel].columns[3] = new XoneK2.Deck(3, 1, channel);
    XoneK2.controllers[channel].columns[4] = new XoneK2.Deck(4, 2, channel);
    XoneK2.cycleDeckLayer(channel, 0x90 + channel);

    channel = XoneK2.fourDecksMidiChannel3124;
    XoneK2.controllers[channel].columns[1] = new XoneK2.Deck(1, 3, channel);
    XoneK2.controllers[channel].columns[2] = new XoneK2.Deck(2, 1, channel);
    XoneK2.controllers[channel].columns[3] = new XoneK2.Deck(3, 2, channel);
    XoneK2.controllers[channel].columns[4] = new XoneK2.Deck(4, 4, channel);
    XoneK2.cycleDeckLayer(channel, 0x90 + channel);

    channel = XoneK2.fourDecksMidiChannel1234;
    XoneK2.controllers[channel].columns[1] = new XoneK2.Deck(1, 1, channel);
    XoneK2.controllers[channel].columns[2] = new XoneK2.Deck(2, 2, channel);
    XoneK2.controllers[channel].columns[3] = new XoneK2.Deck(3, 3, channel);
    XoneK2.controllers[channel].columns[4] = new XoneK2.Deck(4, 4, channel);
    XoneK2.cycleDeckLayer(channel, 0x90 + channel);

    channel = XoneK2.fourEffectsMidiChannel3124;
    XoneK2.controllers[channel].columns[1] = new XoneK2.EffectUnit(1, 3, channel);
    XoneK2.controllers[channel].columns[2] = new XoneK2.EffectUnit(2, 1, channel);
    XoneK2.controllers[channel].columns[3] = new XoneK2.EffectUnit(3, 2, channel);
    XoneK2.controllers[channel].columns[4] = new XoneK2.EffectUnit(4, 4, channel);

    channel = XoneK2.fourEffectsMidiChannel1234;
    XoneK2.controllers[channel].columns[1] = new XoneK2.EffectUnit(1, 1, channel);
    XoneK2.controllers[channel].columns[2] = new XoneK2.EffectUnit(2, 2, channel);
    XoneK2.controllers[channel].columns[3] = new XoneK2.EffectUnit(3, 3, channel);
    XoneK2.controllers[channel].columns[4] = new XoneK2.EffectUnit(4, 4, channel);
}

XoneK2.shutdown = function(id) {
    var turnOff = function(component) {
        component.send(0);
    };
    for (var ch = 0; ch <= 0xF; ++ch) {
        for (var z = 1; z <= 4; z++) {
            var column = XoneK2.controllers[ch].columns[z];
            if (column instanceof components.ComponentContainer) {
                column.forEachComponent(turnOff);
            }
        }
    }
}

XoneK2.decksBottomLeftEncoderPress = function(channel, control, value, status) {
    XoneK2.controllers[channel].leftEncoderIsPressed = (status & 0xF0) === 0x90;
    if (XoneK2.controllers[channel].isShifted && XoneK2.controllers[channel].leftEncoderIsPressed) {
        script.toggleControl('[Master]', 'headSplit');
    }
};

XoneK2.decksBottomLeftEncoder = function(channel, control, value, status) {
    if (!XoneK2.controllers[channel].isShifted) {
        if (!XoneK2.controllers[channel].leftEncoderIsPressed) {
            var bpm = engine.getValue("[InternalClock]", "bpm");
            if (value === 1) {
                bpm += 0.2;
            } else {
                bpm -= 0.2;
            }
            engine.setValue("[InternalClock]", "bpm", bpm);
        } else {
            var mix = engine.getValue("[Master]", "headMix");
            if (value === 1) {
                mix += 1;
            } else {
                mix -= 1;
            }
            engine.setValue("[Master]", "headMix", mix);
        }
    } else {
        var gain = engine.getValue("[Master]", "headGain");
        if (value === 1) {
            gain += 0.025;
        } else {
            gain -= 0.025;
        }
        engine.setValue("[Master]", "headGain", gain);
    }
};

XoneK2.decksBottomRightEncoderPress = function(channel, control, value, status) {
    XoneK2.controllers[channel].rightEncoderIsPressed = (status & 0xF0) === 0x90;
    if (XoneK2.controllers[channel].rightEncoderIsPressed) {
        for (var x = 1; x <= 4; ++x) {
            var deckColumn = XoneK2.controllers[channel].columns[x];
            if (!(deckColumn instanceof components.Deck)) {
                continue;
            }
            deckColumn.topButtons[3].startDeckPickMode();
        }
    } else {
        for (var x = 1; x <= 4; ++x) {
            var deckColumn = XoneK2.controllers[channel].columns[x];
            if (!(deckColumn instanceof components.Deck)) {
                continue;
            }
            deckColumn.topButtons[3].stopDeckPickMode();
        }

        if (XoneK2.controllers[channel].deckPicked === true) {
            XoneK2.controllers[channel].deckPicked = false;
        } else {
            engine.setValue("[Playlist]", "LoadSelectedIntoFirstStopped", 1);
        }
    }
};

XoneK2.decksBottomRightEncoder = function(channel, control, value, status) {
    if (!XoneK2.controllers[channel].isShifted) {
        if (value === 1) {
            engine.setValue("[Playlist]", "SelectNextTrack", 1);
        } else {
            engine.setValue("[Playlist]", "SelectPrevTrack", 1);
        }
    } else {
        var gain = engine.getValue("[Master]", "gain");
        if (value === 1) {
            gain += 0.025;
        } else {
            gain -= 0.025;
        }
        engine.setValue("[Master]", "gain", gain);
    }
};

XoneK2.shiftButton = function(channel, control, value, status) {
    XoneK2.controllers[channel].isShifted = (status & 0xF0) === 0x90;
    for (var z = 1; z <= 4; z++) {
        var column = XoneK2.controllers[channel].columns[z];
        // While the layer button is held, deck columns stay in supershift; its
        // release applies the shift state.
        if (XoneK2.controllers[channel].isSuperShifted && column instanceof components.Deck) {
            continue;
        }
        if (XoneK2.controllers[channel].isShifted) {
            column.shift();
        } else {
            column.unshift();
        }
    }
    midi.sendShortMsg(status, 0x0F, XoneK2.controllers[channel].isShifted ? 0x7F : 0x00);
};

// Slip + loop restore key: slip on press; on slip off, come back to where the track
// would be, with the loop exactly as it was on press (enabled state, points, size).
// While slipping, the loop can be enabled and resized freely; it is all undone at the
// end. Like Mixxx's FX buttons: a long press is momentary (slip off on release), a
// short press latches (slip off on the next press).
// Shift + key cancels instead: slip off staying where the playhead is, and the loop
// left as it is now.
//
// Mixxx behaviours this works around:
// - The jump back from slip happens on the next audio buffer, not when slip_enabled
//   is set, so everything that reads the position runs in timed steps afterwards.
// - Mixxx wraps its slip position into the *current* loop if that loop was enabled
//   before slip; resizing the loop while slipping would shift where we come back.
//
// Not handled (untested): Mixxx loop rolls (beatlooproll_*) turn slip off when
// released, so using one while slipping ends the slip early, and the next press then
// only restores the loop (slip itself is already off).
XoneK2.slipLoop = {
    // Shorter presses latch. Same as Mixxx's FX buttons (components longPressTimeout).
    LONG_PRESS_MS: 275,
    // Delay between steps. Must exceed 2 audio buffers (worst case for a seek to be
    // applied): fine up to a ~14 ms audio buffer.
    STEP_MS: 30,
    held: {},      // group -> loop state saved on press, while slipping
    restoring: {}, // group -> loop state being restored, until its steps are done
    timers: {},    // group -> pending step timer
    cancelConnections: {}, // group -> playposition connection of cancel(), until its seek
    // A published position further than this from where the playhead should be is
    // taken as the jump back. Position reads are up to ~2 buffers (~20 ms) old.
    JUMP_TOLERANCE_S: 0.05,
};

// TEMPORARY debug for a jump to the track end after a slip; remove once understood.
XoneK2.slipLoop.debug = function(group, where, state) {
    var v = function(key) { return engine.getValue(group, key); };
    console.warn('SLIPDBG ' + group + ' ' + where +
        ' pos=' + v('playposition') + ' samples=' + v('track_samples') +
        ' loop=' + v('loop_enabled') + ' start=' + v('loop_start_position') +
        ' end=' + v('loop_end_position') + ' size=' + v('beatloop_size') +
        ' slip=' + v('slip_enabled') + ' play=' + v('play') +
        ' rate=' + v('rate') + ' sync=' + v('sync_mode') +
        (state ? ' state=' + JSON.stringify(state) : ''));
};

XoneK2.slipLoop.press = function(group) {
    var sl = XoneK2.slipLoop;
    // Pressed again before the previous restore finished: the loop is not fully
    // back yet, so keep the state that restore was putting back.
    var pending = sl.restoring[group];
    sl.cancelSteps(group);
    sl.held[group] = pending || {
        enabled: engine.getValue(group, 'loop_enabled'),
        start: engine.getValue(group, 'loop_start_position'),
        end: engine.getValue(group, 'loop_end_position'),
        // Loop double/halve and beatloop_size only resize a loop whose length matches
        // beatloop_size, so the size is restored along with the points.
        size: engine.getValue(group, 'beatloop_size'),
    };
    sl.debug(group, 'press', sl.held[group]);
    engine.setValue(group, 'slip_enabled', 1);
    sl.detachSlipFromLoop(group);
    sl.debug(group, 'press-done');
};

XoneK2.slipLoop.release = function(group) {
    var sl = XoneK2.slipLoop;
    var state = sl.held[group];
    delete sl.held[group];
    sl.debug(group, 'release', state);
    engine.setValue(group, 'slip_enabled', 0);
    // A release without a matching press (the press ended a latched slip
    // already) leaves the current loop alone.
    if (state) {
        sl.restore(group, state);
    }
};

// Mixxx has no slip off without the jump back, and applies that jump after any seek
// sent with it: turn slip off, then, once jumped, seek to where the playhead would
// be by now (position on cancel, moved on at the playback speed). The jump back is
// seen as soon as Mixxx publishes it (playposition, every ~2 audio buffers): it is
// heard for ~1-3 buffers. A small jump back (short slip) may not be told apart: then
// the seek comes after STEP_MS. The seek is checked 2 steps later, and done again if
// off. The position read is up to ~2 buffers old: a playing deck may land that much
// early, re-aligned only on a sync follower.
// Mixxx disables the loop when the jump back leaves it: it is put back like restore()
// does, playhead folded into it first.
// Not handled (untested): reverse play and scratching, whose speed is not counted.
XoneK2.slipLoop.cancel = function(group) {
    var sl = XoneK2.slipLoop;
    delete sl.held[group];
    if (!engine.getValue(group, 'slip_enabled')) {
        return;
    }
    var pos = engine.getValue(group, 'playposition');
    var cancelledAt = Date.now();
    var duration = engine.getValue(group, 'duration'); // seconds at rate 1
    var fileBpm = engine.getValue(group, 'file_bpm');
    var speed = 0;
    if (engine.getValue(group, 'play')) {
        speed = fileBpm > 0 ? engine.getValue(group, 'bpm') / fileBpm : 1;
    }
    var loop = {
        enabled: engine.getValue(group, 'loop_enabled'),
        start: engine.getValue(group, 'loop_start_position'),
        end: engine.getValue(group, 'loop_end_position'),
    };
    var keepLoop = loop.enabled && loop.start >= 0 && loop.end > loop.start;
    sl.debug(group, 'cancel', loop);

    // Where the playhead would be now, without the jump back.
    var expected = function() {
        var p = pos;
        if (duration > 0) {
            p += speed * (Date.now() - cancelledAt) / 1000 / duration;
        }
        return keepLoop ? sl.foldIntoRange(group, p, loop.start, loop.end) : p;
    };
    var tolerance = duration > 0 ? sl.JUMP_TOLERANCE_S / duration : 0;
    var samples = engine.getValue(group, 'track_samples');
    // Is a published position away from where the playhead should be?
    var isOff = function(value) {
        if (keepLoop && samples > 0) {
            // Before the jump, the playhead loops: out of the loop is the jump, even
            // in a loop shorter than the tolerance. In it, the distance goes around.
            var inLoop = value * samples >= loop.start && value * samples < loop.end;
            if (!inLoop) {
                return true;
            }
            var loopLength = (loop.end - loop.start) / samples;
            var d = Math.abs(value - expected());
            return Math.min(d, loopLength - d) > tolerance;
        }
        return Math.abs(value - expected()) > tolerance;
    };
    var seekTo = function() {
        engine.setValue(group, 'playposition', expected());
        if (keepLoop) {
            engine.setValue(group, 'loop_enabled', 1); // never jumps
        }
    };
    var seek = function(why) {
        sl.disconnectCancel(group); // also stops seeing our own seek below
        sl.debug(group, 'cancel-jumped (' + why + ')');
        seekTo();
        sl.runSteps(group, [
            // Wait: a position published before the seek applied would look off.
            function() {},
            function() {
                // Seeked too early (a position taken for the jump back that was
                // not), so the jump back came after: seek again.
                if (isOff(engine.getValue(group, 'playposition'))) {
                    sl.debug(group, 'cancel-reseek');
                    seekTo();
                }
            },
            function() {
                sl.debug(group, 'cancel-seeked');
                sl.resyncPhase(group);
            },
            function() {
                sl.debug(group, 'cancel-after');
            },
        ]);
    };

    engine.setValue(group, 'slip_enabled', 0);
    // Fallback, if the jump back is not seen. Before the connection: runSteps drops
    // any connection of a previous cancel.
    sl.runSteps(group, [function() { seek('timer'); }]);
    sl.cancelConnections[group] = engine.makeConnection(group, 'playposition', function(value) {
        console.warn('SLIPDBG ' + group + ' pp +' + (Date.now() - cancelledAt) + 'ms ' + value);
        if (isOff(value)) {
            seek('jump');
        }
    });
};

XoneK2.slipLoop.disconnectCancel = function(group) {
    var connection = XoneK2.slipLoop.cancelConnections[group];
    if (connection) {
        connection.disconnect();
        delete XoneK2.slipLoop.cancelConnections[group];
    }
};

// A play position (fraction of the track) moved into [start, end) (in samples),
// keeping its phase there: it may have run past the loop end meanwhile.
XoneK2.slipLoop.foldIntoRange = function(group, position, start, end) {
    var samples = engine.getValue(group, 'track_samples');
    if (samples <= 0) {
        return position;
    }
    var pos = position * samples;
    if (pos >= start && pos < end) {
        return position;
    }
    var len = end - start;
    return (start + (((pos - start) % len) + len) % len) / samples;
};

// Call with slip just turned off. Puts the saved loop points and size back now,
// then, in steps once the jump back has happened: folds the playhead into the loop
// and re-enables it, then re-aligns phase.
XoneK2.slipLoop.restore = function(group, state) {
    var sl = XoneK2.slipLoop;
    // Disable any loop made while slipping so it does not catch the jump back.
    if (engine.getValue(group, 'loop_enabled')) {
        engine.setValue(group, 'reloop_toggle', 1);
    }
    // Size first: it may resize the current loop, which the points then overwrite.
    engine.setValue(group, 'beatloop_size', state.size);
    engine.setValue(group, 'loop_start_position', state.start);
    engine.setValue(group, 'loop_end_position', state.end);
    var restoreLoop = state.enabled && state.start >= 0 && state.end > state.start;
    sl.debug(group, 'restore-points restoreLoop=' + restoreLoop);

    sl.runSteps(group, [
        function() {
            // Re-enable the loop only now: enabled before the jump, a jump past its
            // end would be caught at the loop start, losing phase.
            sl.debug(group, 'step1');
            if (restoreLoop) {
                sl.foldIntoLoop(group, state);
                engine.setValue(group, 'loop_enabled', 1); // never jumps
            }
            sl.debug(group, 'step1-done');
        },
        function() {
            sl.resyncPhase(group);
            delete sl.restoring[group];
            sl.debug(group, 'step2-done');
        },
        function() {
            sl.debug(group, 'after');
        },
    ]);
    // After runSteps, which cancels (and forgets) any previous restore.
    sl.restoring[group] = state;
};

// Mixxx only wraps its slip position into the loop if that loop was enabled before
// slip (a flag updated whenever looping is enabled or disabled). Toggling the loop
// off and on while slipping clears it: the slip position then runs straight on, and
// restore() folds it into the saved loop. The playhead is inside the loop: no jump.
XoneK2.slipLoop.detachSlipFromLoop = function(group) {
    if (engine.getValue(group, 'loop_enabled')) {
        engine.setValue(group, 'reloop_toggle', 1);
        engine.setValue(group, 'reloop_toggle', 1);
    }
};

// Move the playhead into [start, end), keeping its phase in the loop.
XoneK2.slipLoop.foldIntoLoop = function(group, state) {
    var samples = engine.getValue(group, 'track_samples');
    var pos = engine.getValue(group, 'playposition') * samples;
    if (samples > 0 && (pos < state.start || pos >= state.end)) {
        var len = state.end - state.start;
        pos = state.start + (((pos - state.start) % len) + len) % len;
        console.warn('SLIPDBG ' + group + ' fold to ' + pos + ' = ' + (pos / samples));
        engine.setValue(group, 'playposition', pos / samples);
    }
};

// Mixxx advances the slip position at the rate frozen when slip was enabled. A sync
// follower's rate includes phase corrections, so it comes back slightly out of
// phase: re-align it with the leader. (sync_mode 1 = follower.)
XoneK2.slipLoop.resyncPhase = function(group) {
    if (engine.getValue(group, 'sync_mode') === 1 && engine.getValue(group, 'play')) {
        engine.setValue(group, 'beatsync_phase', 1);
    }
};

// Run steps STEP_MS apart, so a seek in one step is applied by the audio thread
// before the next one reads the position. Replaces any steps still pending.
XoneK2.slipLoop.runSteps = function(group, steps) {
    var sl = XoneK2.slipLoop;
    sl.cancelSteps(group);
    var next = function() {
        sl.timers[group] = 0;
        steps.shift()();
        if (steps.length > 0) {
            sl.timers[group] = engine.beginTimer(sl.STEP_MS, next, true);
        }
    };
    sl.timers[group] = engine.beginTimer(sl.STEP_MS, next, true);
};

XoneK2.slipLoop.cancelSteps = function(group) {
    XoneK2.slipLoop.disconnectCancel(group);
    if (XoneK2.slipLoop.timers[group]) {
        engine.stopTimer(XoneK2.slipLoop.timers[group]);
        XoneK2.slipLoop.timers[group] = 0;
    }
    delete XoneK2.slipLoop.restoring[group];
};

// The Xone K2 uses different control numbers (second MIDI byte) to distinguish between
// different colors for the LEDs. The baseline control number sets the LED to red. Adding
// these offsets to the control number sets the LED to a different color.
XoneK2.color = {
    red: 0,
    amber: 36,
    green: 72
};

components.Component.prototype.color = XoneK2.color.red;
components.Component.prototype.send = function(value) {
    if (this.midi === undefined || this.midi[0] === undefined || this.midi[1] === undefined) {
        return;
    }
    // The LEDs are turned on with a Note On MIDI message (first nybble of first byte 9)
    // and turned off with a Note Off MIDI message (first nybble of first byte 8).
    if (value > 0) {
        midi.sendShortMsg(this.midi[0] + 0x10, this.midi[1] + this.color, value);
    } else {
        midi.sendShortMsg(this.midi[0], this.midi[1], 0x7F);
    }
};
components.Button.prototype.isPress = function(channel, control, value, status) {
    return (status & 0xF0) === 0x90;
}

XoneK2.setTopEncoderPressMidi = function(topEncoderPressObject, columnNumber, midiChannel) {
    topEncoderPressObject.midi = [0x80 + midiChannel, 0x34 + (columnNumber - 1)];
}

XoneK2.setTopButtonsMidi = function(topButtonsObject, columnNumber, midiChannel) {
    for (var c = 1; c <= 3; c++) {
        topButtonsObject[c].midi = [0x80 + midiChannel,
        0x30 - (c - 1) * 4 + (columnNumber - 1)];
    }
};

XoneK2.setBottomButtonsMidi = function(bottomButtonsObject, columnNumber, midiChannel) {
    for (var c = 1; c <= 4; c++) {
        bottomButtonsObject[c].midi = [0x80 + midiChannel,
        0x24 - (c - 1) * 4 + (columnNumber - 1)];
    }
};

XoneK2.setColumnMidi = function(columnObject, columnNumber, midiChannel) {
    XoneK2.setTopEncoderPressMidi(columnObject.encoderPress, columnNumber, midiChannel);
    XoneK2.setTopButtonsMidi(columnObject.topButtons, columnNumber, midiChannel);
    XoneK2.setBottomButtonsMidi(columnObject.bottomButtons, columnNumber, midiChannel);
};

XoneK2.Deck = function(column, deckNumber, midiChannel) {
    var theDeck = this;

    this.deckString = '[Channel' + deckNumber + ']';

    this.encoder = new components.Encoder({
        unshift: function() {
            this.input = function(channel, control, value, status) {
                var direction = (value === 1) ? 1 : -1;
                engine.setValue(this.group, "beatjump", direction * 4);
            };
        },
        shift: function() {
            this.input = function(channel, control, value, status) {
                var direction = (value === 1) ? 1 : -1;
                engine.setValue(this.group, "beatjump", direction);
            };
        },
        supershift: function() {
            this.input = function(channel, control, value, status) {
                var direction = (value === 1) ? 1 : -1;
                engine.setValue(this.group, "jog", direction * 0.5);
            };
        },
    });

    this.encoderPress = new components.Button({
        outKey: 'loop_enabled',
        color: XoneK2.color.green,
        unshift: function() {
            this.group = theDeck.deckString;
            this.inKey = 'loop_exit';
            this.type = components.Button.prototype.types.push;
        },
        shift: function() {
            // this.group = theDeck.deckString;
            // this.inKey = 'rate_set_zero';
            // this.type = components.Button.prototype.types.push;
        },
        supershift: function() {
            // noop// this.group = '[QuickEffectRack1_' + theDeck.deckString + ']';
            // this.inKey = 'enabled';
            // this.type = components.Button.prototype.types.toggle;
        },
    });

    this.knobs = new components.ComponentContainer();
    for (var k = 1; k <= 2; k++) {
        this.knobs[k] = new components.Pot({
            group: '[EqualizerRack1_' + this.deckString + '_Effect1]',
            inKey: 'parameter' + (4 - k),
        });
    }
    // Low EQ knob. With shift, switches to QuickEffect superknob. Stays as
    // QuickEffect superknob until shift is pressed again to allow using the
    // QuickEffect superknob without having to keep shift held down. This
    // allows using the QuickEffect superknob for a transition while using
    // the other hand for another control.
    this.knobs[3] = new components.Pot({
        // hasBeenTurnedSinceShiftToggle: false,
        input: function(channel, control, value, status) {
            components.Pot.prototype.input.call(this, channel, control, value, status);
            //this.hasBeenTurnedSinceShiftToggle = true;
        },
        unshift: function() {
            // if (!this.hasBeenTurnedSinceShiftToggle) {
            // this.disconnect();
            this.group = '[EqualizerRack1_' + theDeck.deckString + '_Effect1]';
            this.inKey = 'parameter1';
            this.connect();
            // }
            // this.hasBeenTurnedSinceShiftToggle = false;
        },
        shift: function() {
            // this.disconnect();
            // this.group = '[QuickEffectRack1_' + theDeck.deckString + ']';
            // this.inKey = 'super1';
            // this.connect();
            // this.hasBeenTurnedSinceShiftToggle = false;
        }
    });

    this.fader = new components.Pot({ inKey: 'volume' });

    this.topButtons = new components.ComponentContainer();
    this.topButtons[1] = new components.Button({
        unshift: function() {
            this.disconnect();
            this.type = components.Button.prototype.types.push;
            this.inKey = 'slip_enabled';
            this.outKey = 'slip_enabled';
            this.color = XoneK2.color.red;
            this.input = function(channel, control, value, status) {
                var group = theDeck.deckString;
                // Use isPress (status-based, see override above), not value > 0: the
                // K2's note-off velocity is unverified, but this file's isPress
                // override suggests it may be non-zero on release.
                if (this.isPress(channel, control, value, status)) {
                    if (XoneK2.controllers[channel].isShifted) {
                        // Its release is ignored: isDown stays false.
                        XoneK2.slipLoop.cancel(group);
                        return;
                    }
                    this.isDown = true;
                    if (XoneK2.slipLoop.held[group]) {
                        // Latched by a short press: this press ends it.
                        this.pressedAt = undefined;
                        XoneK2.slipLoop.release(group);
                    } else {
                        this.pressedAt = Date.now();
                        XoneK2.slipLoop.press(group);
                    }
                } else if (this.isDown) {
                    // A release whose press went to another mode is ignored.
                    this.isDown = false;
                    if (this.pressedAt !== undefined &&
                        Date.now() - this.pressedAt >= XoneK2.slipLoop.LONG_PRESS_MS) {
                        XoneK2.slipLoop.release(group);
                    }
                }
            };
            this.connect();
            this.trigger();
        },
        shift: function() {
            // Keeps the unshift input, which cancels the slip when shift is held.
            // this.disconnect();
            // this.type = components.Button.prototype.types.toggle;
            // this.inKey = 'filterHighKill';
            // this.outKey = 'filterHighKill';
            // this.color = XoneK2.color.red;
            // this.connect();
            // this.trigger();
        },
        supershift: function() {
            this.disconnect();
            // The release of a key held down would go to beats_translate_curpos
            // after this, leaving slip on: end the slip now. A latched slip (key
            // not down) stays on.
            if (this.isDown) {
                this.isDown = false;
                XoneK2.slipLoop.release(theDeck.deckString);
            }
            delete this.input; // drop the unshift input override, use the prototype's
            this.type = components.Button.prototype.types.push;
            this.inKey = 'beats_translate_curpos';
            this.outKey = 'beats_translate_curpos';
            this.color = XoneK2.color.red;
            this.connect();
            this.trigger();
        },
    });
    this.topButtons[2] = new components.Button({
        unshift: function() {
            this.disconnect();
            this.type = components.Button.prototype.types.push;
            this.group = '[QuickEffectRack1_' + theDeck.deckString + '_Effect1]';
            this.inKey = 'enabled';
            this.outKey = 'enabled';
            // INFO: using an input function makes the supershift outKey
            // not working properly
            // this.input = function (channel, control, value, status) {
            //     var group = '[QuickEffectRack1_' + theDeck.deckString + '_Effect1]';
            //     var previousValue = engine.getValue(group, 'enabled');
            //     engine.setValue(group, 'enabled', !previousValue);
            // }
            // this.inKey = 'mute';
            // this.outKey = 'mute';
            this.color = XoneK2.color.red;
            this.connect();
            this.trigger();
        },
        shift: function() {
            this.disconnect();
            this.type = components.Button.prototype.types.toggle;
            this.inKey = 'filterMidKill';
            this.outKey = 'filterMidKill';
            this.color = XoneK2.color.red;
            this.connect();
            this.trigger();
        },
        supershift: function() {
            this.disconnect();
            this.type = components.Button.prototype.types.toggle;
            this.inKey = 'keylock';
            this.outKey = 'keylock';
            this.color = XoneK2.color.amber;
            this.connect();
            this.trigger();
        },
    });
    this.topButtons[3] = new components.Button({
        unshift: function() {
            this.disconnect();
            this.type = components.Button.prototype.types.push;
            this.inKey = 'filterLowKill';
            this.outKey = 'filterLowKill';
            this.color = XoneK2.color.red;
            this.connect();
            this.trigger();
        },
        shift: function() {
            this.disconnect();
            this.type = components.Button.prototype.types.toggle;
            this.inKey = 'filterLowKill';
            this.outKey = 'filterLowKill';
            this.color = XoneK2.color.red;
            this.connect();
            this.trigger();
        },
        supershift: function() {
            this.disconnect();
            this.inKey = 'quantize';
            this.outKey = 'quantize';
            this.color = XoneK2.color.amber;
            this.type = components.Button.prototype.types.toggle;
            this.connect();
            this.trigger();
        },
        startDeckPickMode: function() {
            this.input = function(channel, control, value, status) {
                if (this.isPress(channel, control, value, status)) {
                    engine.setValue(this.group, "LoadSelectedTrack", 1);
                    XoneK2.controllers[channel].deckPicked = true;
                }
            };
        },
        stopDeckPickMode: function() {
            // The inKey and outKey are still set from before startDeckPickMode was
            // called, so all that is needed to get back to that mode is to fall back
            // to the prototype input function.
            this.input = components.Button.prototype.input;
        },
        type: components.Button.prototype.types.toggle,
    });

    // This should not be a ComponentContainer, otherwise strange things will
    // happen when iterating over the Deck with reconnectComponents.
    this.bottomButtonLayers = [];

    var CueAndSeekButton = function(options) {
        if (options.cueName === undefined) {
            print('ERROR! cueName not specified');
        } else if (options.seekRate === undefined) {
            print('ERROR! seekRate not specified');
        }

        this.outKey = options.cueName + '_enabled';
        components.Button.call(this, options);
    };
    CueAndSeekButton.prototype = new components.Button({
        unshift: function() {
            this.inKey = this.cueName + '_activate';
            this.input = components.Button.prototype.input;
            // Avoid log spam on startup
            if (this.group !== undefined) {
                engine.setValue(this.group, 'rateSearch', 0);
            }
        },
        shift: function() {
            this.input = function(channel, control, value, status) {
                if (components.Button.prototype.isPress(channel, control, value, status)) {
                    engine.setValue(this.group, 'rateSearch', this.seekRate);
                } else {
                    engine.setValue(this.group, 'rateSearch', 0);
                }
            };
        },
        supershift: function() {
            this.inKey = this.cueName + '_clear';
            this.input = components.Button.prototype.input;
            engine.setValue(this.group, 'rateSearch', 0);
        }
    });

    this.bottomButtonLayers.intro_outro = new components.ComponentContainer();

    this.bottomButtonLayers.intro_outro[1] = new components.Button({
        unshift: function() {
            this.disconnect();
            this.type = components.Button.prototype.types.toggle;
            this.inKey = 'play';
            this.outKey = 'play';
            this.color = XoneK2.color.green;
            this.connect();
        },
        shift: function() {
            this.disconnect();
            this.type = components.Button.prototype.types.push;
            this.inKey = 'start_stop';
            this.outKey = 'start_stop';
            this.color = XoneK2.color.green;
            this.connect();
        },
        supershift: function() {
            // TODO, or not
        }
    });

    this.bottomButtonLayers.intro_outro[2] = new components.Button({
        unshift: function() {
            this.disconnect();
            this.type = components.Button.prototype.types.push;
            this.inKey = 'cue_default';
            this.outKey = 'cue_default';
            this.color = XoneK2.color.red;
            this.connect();
        },
        shift: function() {
            // TODO, or not
        },
        supershift: function() {
            // TODO, or not
        }
    });

    this.bottomButtonLayers.intro_outro[3] = new components.Button({
        unshift: function() {
            this.disconnect();
            this.group = theDeck.deckString;
            this.inKey = 'sync_enabled';
            this.outKey = 'sync_enabled';
            this.type = components.Button.prototype.types.toggle;
            this.color = XoneK2.color.amber;
            this.connect();
        },
        shift: function() {
            this.color = XoneK2.color.amber;
        },
        input: function(channel, _control, value, _status, _group) {
            // Mixxx has no built-in control to reset the rate to the track's
            // original BPM, so we work around it by setting rate to 0.0
            // (center of the rate slider = no pitch adjustment).
            // isPress filters out the button release message (note-off),
            // so the action only fires once on press.
            if (XoneK2.controllers[channel].isShifted && this.isPress(channel, _control, value, _status)) {
                engine.setValue(theDeck.deckString, 'rate', 0.0);
            } else {
                components.Button.prototype.input.apply(this, arguments);
            }
        },
        supershift: function() {
            // TODO, or not
        }
    });

    this.bottomButtonLayers.intro_outro[4] = new components.Button({
        unshift: function() {
            this.disconnect();
            this.type = components.Button.prototype.types.toggle;
            this.inKey = 'pfl';
            this.outKey = 'pfl';
            this.color = XoneK2.color.red;
            this.connect();
        },
        shift: function() {
            this.group = theDeck.deckString;
            this.inKey = 'LoadSelectedTrack';
            this.type = components.Button.prototype.types.push;
            this.color = XoneK2.color.green;
        },
        supershift: function() {
            // TODO, or not
        }
    });

    this.bottomButtonLayers.hotcue = new components.ComponentContainer();
    this.bottomButtonLayers.hotcue[1] = new CueAndSeekButton({
        cueName: "hotcue_1",
        seekRate: XoneK2.seekRateFast,
        color: XoneK2.color.red,
    });
    this.bottomButtonLayers.hotcue[2] = new CueAndSeekButton({
        cueName: "hotcue_2",
        seekRate: -1 * XoneK2.seekRateFast,
        color: XoneK2.color.red,
    });
    this.bottomButtonLayers.hotcue[3] = new CueAndSeekButton({
        cueName: "hotcue_3",
        seekRate: XoneK2.seekRateSlow,
        color: XoneK2.color.red,
    });
    this.bottomButtonLayers.hotcue[4] = new CueAndSeekButton({
        cueName: "hotcue_4",
        seekRate: -1 * XoneK2.seekRateSlow,
        color: XoneK2.color.red,
    });

    this.bottomButtonLayers.loop = new components.ComponentContainer();

    this.bottomButtonLayers.loop[1] = new components.Button({
        outKey: 'loop_enabled',
        unshift: function() {
            this.inKey = 'reloop_toggle';
        },
        shift: function() {
            this.inKey = 'reloop_andstop';
        },
        supershift: function() {
            this.inKey = 'loop_in';
        },
        color: XoneK2.color.red,
    });

    this.bottomButtonLayers.loop[2] = new components.Button({
        unshift: function() {
            this.inKey = 'beatloop_activate';
        },
        shift: function() {
            this.inKey = 'beatlooproll_activate';
        },
        supershift: function() {
            this.inKey = 'loop_out';
        },
        trigger: function() {
            this.send(this.on);
        },
        color: XoneK2.color.green,
    });

    this.bottomButtonLayers.loop[3] = new components.Button({
        unshift: function() {
            this.inKey = 'loop_double';
            this.input = components.Button.prototype.input;
        },
        shift: function() {
            this.inKey = 'beatjump_forward';
            this.input = components.Button.prototype.input;
        },
        supershift: function() {
            this.input = function(channel, control, value, status) {
                if (this.isPress(channel, control, value, status)) {
                    engine.setValue(this.group, 'beatjump_size',
                        engine.getValue(this.group, 'beatjump_size') * 2);
                }
            };
        },
        trigger: function() {
            this.send(this.on);
        },
        color: XoneK2.color.amber,
    });

    this.bottomButtonLayers.loop[4] = new components.Button({
        unshift: function() {
            this.inKey = 'loop_halve';
            this.input = components.Button.prototype.input;
        },
        shift: function() {
            this.inKey = 'beatjump_backward';
            this.input = components.Button.prototype.input;
        },
        supershift: function() {
            this.input = function(channel, control, value, status) {
                if (this.isPress(channel, control, value, status)) {
                    engine.setValue(this.group, 'beatjump_size',
                        engine.getValue(this.group, 'beatjump_size') / 2);
                }
            };
        },
        trigger: function() {
            this.send(this.on);
        },
        color: XoneK2.color.amber,
    });

    var setGroup = function(component) {
        if (component.group === undefined) {
            component.group = theDeck.deckString;
        }
    };

    for (var memberName in this.bottomButtonLayers) {
        if (this.bottomButtonLayers.hasOwnProperty(memberName)) {
            XoneK2.setBottomButtonsMidi(this.bottomButtonLayers[memberName], column, midiChannel);
            this.bottomButtonLayers[memberName].forEachComponent(setGroup);
        }
    }

    this.bottomButtons = this.bottomButtonLayers[XoneK2.deckBottomButtonLayers[0].name];

    XoneK2.setColumnMidi(this, column, midiChannel);
    this.reconnectComponents(setGroup);

};
XoneK2.Deck.prototype = new components.Deck();

// Applies a shift mode ('shift', 'unshift' or 'supershift') to the deck columns
// only: supershift exists only there. Components without a supershift mode are
// left alone, as they don't change in supershift.
XoneK2.setDecksShiftMode = function(channel, mode) {
    var apply = function(c) {
        if (c.supershift !== undefined && typeof c[mode] === 'function') {
            c[mode]();
        }
    };
    for (var x = 1; x <= 4; ++x) {
        var deckColumn = XoneK2.controllers[channel].columns[x];
        if (!(deckColumn instanceof components.Deck)) {
            continue;
        }
        deckColumn.forEachComponent(apply);
        deckColumn.bottomButtons.forEachComponent(apply);
    }
};

XoneK2.cycleDeckLayer = function(channel, status) {
    XoneK2.controllers[channel].deckLayerIndex++;
    if (XoneK2.controllers[channel].deckLayerIndex === XoneK2.deckBottomButtonLayers.length) {
        XoneK2.controllers[channel].deckLayerIndex = 0;
    }
    var newLayer = XoneK2.deckBottomButtonLayers[XoneK2.controllers[channel].deckLayerIndex];

    for (var x = 1; x <= 4; ++x) {
        var deckColumn = XoneK2.controllers[channel].columns[x];
        if (!(deckColumn instanceof components.Deck)) {
            continue;
        }

        // Layers are cycled with shift held, and only the shown layer follows
        // shift: leave the hidden one unshifted, put the shown one in the
        // current mode. A mode change may connect (intro_outro buttons), so it
        // goes before disconnect.
        deckColumn.bottomButtons.forEachComponent(function(c) {
            if (typeof c.unshift === 'function') {
                c.unshift();
            }
            c.disconnect();
        });
        deckColumn.bottomButtons = deckColumn.bottomButtonLayers[newLayer.name];
        var mode = XoneK2.controllers[channel].isShifted ? 'shift' : 'unshift';
        deckColumn.bottomButtons.forEachComponent(function(c) {
            if (typeof c[mode] === 'function') {
                c[mode]();
            }
            c.disconnect();
            c.connect();
            c.trigger();
        });
    }
    midi.sendShortMsg(status, newLayer.layerButtonNoteNumber, 0x7F);
};

// Layer button: a second shift. Hold it for supershift; shift + layer cycles the
// deck layers.
XoneK2.decksLayerButton = function(channel, control, value, status) {
    var controller = XoneK2.controllers[channel];
    if (components.Button.prototype.isPress(channel, control, value, status)) {
        if (controller.isShifted) {
            XoneK2.cycleDeckLayer(channel, status);
        } else {
            controller.isSuperShifted = true;
            XoneK2.setDecksShiftMode(channel, 'supershift');
        }
    } else if (controller.isSuperShifted) {
        controller.isSuperShifted = false;
        // Shift may have been pressed meanwhile: go back to the mode it gives.
        XoneK2.setDecksShiftMode(channel, controller.isShifted ? 'shift' : 'unshift');
    }
};

XoneK2.EffectUnit = function(column, unitNumber, midiChannel, twoDeck, deckControlled) {
    // "library" refers to the Components library
    // This is a private variable rather than a property of XoneK2.EffectUnit
    // so that components.ComponentContainer.prototype.shift/unshift do not
    // call the shift/unshift methods of the components in libraryEffectUnit
    // when a single effect unit is focused.
    var libraryEffectUnit = new components.EffectUnit([unitNumber], false, {
        unfocused: XoneK2.color.green,
        focusChooseMode: XoneK2.color.green,
        focused: XoneK2.color.amber,
    });

    var unitString = '[EffectRack1_EffectUnit' + unitNumber + ']';

    this.hadParametersShowing = engine.getValue(unitString, 'show_parameters');
    this.hadFocusShowing = engine.getValue(unitString, 'show_focus');

    // this.fader = libraryEffectUnit.dryWetKnob;

    // HERE
    this.fader = new components.Pot({
        group: unitString,
        unshift: function() {
            this.inKey = "mix";
            // this.disconnect();
            this.connect();
        },
        outConnect: false,
    });

    var CueAndSeekButton = function(options) {
        this.group = '[Channel' + options.deckControlled + ']';

        if (options.cueName === undefined) {
            print('ERROR! cueName not specified');
        } else if (options.seekRate === undefined) {
            print('ERROR! seekRate not specified');
        }

        this.outKey = options.cueName + '_enabled';
        components.Button.call(this, options);
    };
    CueAndSeekButton.prototype = new components.Button({
        unshift: function() {
            this.inKey = this.cueName + '_activate';
            this.input = components.Button.prototype.input;
            // Avoid log spam on startup
            if (this.group !== undefined) {
                engine.setValue(this.group, 'rateSearch', 0);
            }
        },
        // shift: function () {
        //     this.input = function (channel, control, value, status) {
        //         if (components.Button.prototype.isPress(channel, control, value, status)) {
        //             engine.setValue(this.group, 'rateSearch', this.seekRate);
        //         } else {
        //             engine.setValue(this.group, 'rateSearch', 0);
        //         }
        //     };
        // },
        shift: function() {
            this.inKey = this.cueName + '_clear';
            this.input = components.Button.prototype.input;
            engine.setValue(this.group, 'rateSearch', 0);
        }
    });

    this.bottomButtons = new components.ComponentContainer();
    this.bottomButtons[1] = new CueAndSeekButton({
        deckControlled: deckControlled,
        cueName: "hotcue_1",
        seekRate: XoneK2.seekRateFast,
        color: XoneK2.color.red,
    });
    this.bottomButtons[2] = new CueAndSeekButton({
        deckControlled: deckControlled,
        cueName: "hotcue_2",
        seekRate: -1 * XoneK2.seekRateFast,
        color: XoneK2.color.red,
    });
    this.bottomButtons[3] = new CueAndSeekButton({
        deckControlled: deckControlled,
        cueName: "hotcue_3",
        seekRate: XoneK2.seekRateSlow,
        color: XoneK2.color.red,
    });
    this.bottomButtons[4] = new CueAndSeekButton({
        deckControlled: deckControlled,
        cueName: "hotcue_4",
        seekRate: -1 * XoneK2.seekRateSlow,
        color: XoneK2.color.red,
    });

    // this.bottomButtons = new components.ComponentContainer();
    // var channelString;
    // libraryEffectUnit.enableOnChannelButtons.addButton('Channel1');
    // this.bottomButtons[1] = libraryEffectUnit.enableOnChannelButtons.Channel1;
    // libraryEffectUnit.enableOnChannelButtons.addButton('Channel2');
    // this.bottomButtons[2] = libraryEffectUnit.enableOnChannelButtons.Channel2;
    // if (twoDeck === true) {
    //     libraryEffectUnit.enableOnChannelButtons.addButton('Master');
    //     this.bottomButtons[3] = libraryEffectUnit.enableOnChannelButtons.Master;
    //     libraryEffectUnit.enableOnChannelButtons.addButton('Headphone');
    //     this.bottomButtons[4] = libraryEffectUnit.enableOnChannelButtons.Headphone;
    // } else {
    //     this.bottomButtons[3] = new components.Button({
    //         group: unitString,
    //         unshift: function () {
    //             this.disconnect();
    //             this.inKey = 'group_[Channel3]_enable';
    //             this.outKey = 'group_[Channel3]_enable';
    //             this.color = XoneK2.color.red;
    //             this.connect();
    //             this.trigger();
    //         },
    //         shift: function () {
    //             this.disconnect();
    //             this.inKey = 'group_[Master]_enable';
    //             this.outKey = 'group_[Master]_enable';
    //             this.color = XoneK2.color.amber;
    //             this.connect();
    //             this.trigger();
    //         },
    //         type: components.Button.prototype.types.toggle,
    //     });
    //     this.bottomButtons[4] = new components.Button({
    //         group: unitString,
    //         unshift: function () {
    //             this.disconnect();
    //             this.inKey = 'group_[Channel4]_enable';
    //             this.outKey = 'group_[Channel4]_enable';
    //             this.color = XoneK2.color.red;
    //             this.connect();
    //             this.trigger();
    //         },
    //         shift: function () {
    //             this.disconnect();
    //             this.inKey = 'group_[Headphone]_enable';
    //             this.outKey = 'group_[Headphone]_enable';
    //             this.color = XoneK2.color.amber;
    //             this.connect();
    //             this.trigger();
    //         },
    //         type: components.Button.prototype.types.toggle,
    //     });
    // }

    if (deckControlled === 1 || deckControlled === 2) {
        var deckString = '[Channel' + deckControlled + ']';

        this.encoder = new components.Encoder({
            unshift: function() {
                this.input = function(channel, control, value, status) {
                    // direction = (value === 1) ? 1 : -1;
                    // var gain = engine.getValue(this.group, "pregain");
                    // engine.setValue(this.group, "pregain", gain + 0.025 * direction);
                    var loopSize = engine.getValue(deckString, "beatloop_size");
                    (value === 1)
                        ? engine.setValue(deckString, "beatloop_size", loopSize * 2)
                        : engine.setValue(deckString, "beatloop_size", loopSize / 2);
                };
                // this.input = function (channel, control, value, status) {
                //     var direction = (value === 1) ? 1 : -1;
                //     engine.setValue(deckString, "beatjump", direction * 4);
                // };
            },
            shift: function() {
                this.input = function(channel, control, value, status) {
                    var direction = (value === 1) ? 1 : -1;
                    var gain = engine.getValue(deckString, "pregain");
                    engine.setValue(deckString, "pregain", gain + 0.025 * direction);
                    // var direction = (value === 1) ? 1 : -1;
                    // engine.setValue(deckString, "beatjump", direction);
                };
            },
            supershift: function() {
                this.input = function(channel, control, value, status) {
                    var direction = (value === 1) ? 1 : -1;
                    engine.setValue(deckString, "jog", direction * 0.5);
                };
                // TODO: does not work, don't know why :o
                // this.input = function (channel, control, value, status) {
                //     direction = (value === 1) ? 1 : -1;
                //     engine.setValue(deckString, "jog", direction * 0.25);
                // };
            },
        });

        // this.encoder
    }

    this.topButtons = new components.ComponentContainer();
    this.knobs = new components.ComponentContainer();

    this.useLibraryEffectUnit = function() {
        //print('*************************************************** COLUMN '
        //    + column + ' USING LIBRARY UNIT');

        this.knobs.forEachComponent(function(component) {
            component.disconnect();
            // delete component.shift;
        });
        this.topButtons.forEachComponent(function(component) {
            component.disconnect();
        });

        this.encoderPress = libraryEffectUnit.effectFocusButton;

        if (deckControlled === 1 || deckControlled === 2) {
            var deckString = '[Channel' + deckControlled + ']';

            this.encoderPress = new components.Button({
                outKey: 'loop_enabled',
                color: XoneK2.color.green,
                unshift: function() {
                    this.group = deckString;
                    // this.inKey = 'loop_exit';
                    this.inKey = 'beatloop_activate';
                    this.type = components.Button.prototype.types.push;
                },
                shift: function() {
                    //     this.group = theDeck.deckString;
                    //     this.inKey = 'rate_set_zero';
                    //     this.type = components.Button.prototype.types.push;
                },
                supershift: function() {
                    // this.group = '[QuickEffectRack1_' + theDeck.deckString + ']';
                    // this.inKey = 'enabled';
                    // this.type = components.Button.prototype.types.toggle;
                },
            });
        }

        // for (var k = 1; k <= 3; k++) {
        //     this.knobs[k] = new components.Pot({
        //         group: "[EffectRack1_EffectUnit" + k + "]",
        //         unshift: function () {
        //             this.input = function(channel, control, value, _status, _group) {
        //                 this.inSetParameter(this.inValueScale(value));
        //             }
        //         },
        //         shift: function () {},
        //         supershift: function () {}
        //     })
        // }


        this.knobs = libraryEffectUnit.knobs;
        this.topButtons = libraryEffectUnit.enableButtons;

        engine.setValue(unitString, 'show_focus', this.hadFocusShowing);
        engine.setValue(unitString, 'show_parameters', this.hadParametersShowing);

        XoneK2.setColumnMidi(this, column, midiChannel);
        if (libraryEffectUnit.hasInitialized) {
            libraryEffectUnit.showParametersConnection =
                engine.makeConnection(unitString,
                    'show_parameters',
                    libraryEffectUnit.onShowParametersChange.bind(this));

            // libraryEffectUnit.knobs.reconnectComponents();
            // libraryEffectUnit.enableButtons.reconnectComponents();
            if (deckControlled !== 1 && deckControlled !== 2) {
                libraryEffectUnit.effectFocusButton.connect();
                libraryEffectUnit.effectFocusButton.trigger();
            }
            libraryEffectUnit.showParametersConnection.trigger();
        } else {
            libraryEffectUnit.init();
        }
    };
    this.useLibraryEffectUnit();

    this.unitFocusButton = new components.Button({
        input: function(channel, control, value, status) {
            if (this.isPress(channel, control, value, status)) {
                if (XoneK2.controllers[channel].focusedEffectUnit === unitNumber) {
                    // Prevent flickering
                    return;
                }

                for (var x = 1; x <= 4; ++x) {
                    var effectUnitColumn = XoneK2.controllers[channel].columns[x];
                    if (!(effectUnitColumn instanceof XoneK2.EffectUnit)) {
                        continue;
                    }

                    XoneK2.controllers[channel].focusedEffectUnit = unitNumber;
                    effectUnitColumn.focusUnit(unitNumber);
                }
            }
        },
        color: XoneK2.color.red,
    });
    XoneK2.setTopEncoderPressMidi(this.unitFocusButton, column, midiChannel);

    this.disconnectShowParameters = function() {
        libraryEffectUnit.showParametersConnection.disconnect();
    };

    this.focusUnit = function(focusedUnitNumber) {
        //print('================================================== COLUMN '
        //    + column + ' FOCUSING UNIT ' + focusedUnitNumber);

        libraryEffectUnit.effectFocusButton.disconnect();
        // The showParametersConnection connection does not belong to any specific
        // Component, so it must be disconnected manually. This script creates
        // objects for every potential layout on different MIDI channels. The
        // showParametersConnection for every XoneK2.EffectUnit must be disconnected
        // or the connections for other MIDI channels will interfere with
        // the MIDI channel actually being used.
        for (var n = 0; n <= 0xF; n++) {
            var col = XoneK2.controllers[n].columns[column];
            if (col instanceof XoneK2.EffectUnit) {
                col.disconnectShowParameters();
            }
        }
        libraryEffectUnit.showParametersConnection.disconnect();
        this.knobs.forEachComponent(function(component) {
            component.disconnect();
        });
        this.topButtons.forEachComponent(function(component) {
            component.disconnect();
        });

        if (!XoneK2.controllers[midiChannel].singleEffectUnitModeActive) {
            this.hadFocusShowing = engine.getValue(unitString, 'show_focus');
            this.hadParametersShowing = engine.getValue(unitString, 'show_parameters');
        }
        engine.setValue(unitString, 'show_focus', 0);
        engine.setValue(unitString, 'show_parameters', focusedUnitNumber === unitNumber);

        this.encoderPress = this.unitFocusButton;
        this.unitFocusButton.send(focusedUnitNumber === unitNumber);

        // The containers must be reassigned to new objects before reassigning
        // the Components within them. Otherwise, the Components in
        // libraryEffectUnit will get reassigned too.
        this.knobs = new components.ComponentContainer();
        this.topButtons = new components.ComponentContainer();
        for (var k = 1; k <= 3; k++) {
            this.knobs[k] = new components.Pot({
                group: '[EffectRack1_EffectUnit' + focusedUnitNumber + '_Effect' + k + ']',
                inKey: 'parameter' + column,
                unshift: function() {
                    this.input = function(channel, control, value, status, group) {
                        this.inSetParameter(this.inValueScale(value));

                        if (this.previousValueReceived === undefined) {
                            engine.softTakeover(this.group, this.inKey, false);
                        }
                        this.previousValueReceived = value;
                    };
                },
                shift: function() {
                    engine.softTakeoverIgnoreNextValue(this.group, this.inKey);
                    this.valueAtLastEffectSwitch = this.previousValueReceived;
                    // Floor the threshold to ensure that every effect can be selected
                    this.changeThreshold = Math.floor(this.max /
                        engine.getValue('[Master]', 'num_effectsavailable'));

                    this.input = function(channel, control, value, status, group) {
                        var change = value - this.valueAtLastEffectSwitch;
                        if (Math.abs(change) >= this.changeThreshold
                            // this.valueAtLastEffectSwitch can be undefined if
                            // shift was pressed before the first MIDI value was received.
                            || this.valueAtLastEffectSwitch === undefined) {
                            engine.setValue(this.group, 'effect_selector', change);
                            this.valueAtLastEffectSwitch = value;
                        }

                        this.previousValueReceived = value;
                    };
                },
            });

            if (column === 1) {
                this.topButtons[k] = new components.Button({
                    group: '[EffectRack1_EffectUnit' + focusedUnitNumber + '_Effect' + k + ']',
                    key: 'enabled',
                    type: components.Button.prototype.types.powerWindow,
                    color: XoneK2.color.amber,
                    outConnect: false, // midi is not defined yet
                });
            } else {
                this.topButtons[k] = new components.Button({
                    group: '[EffectRack1_EffectUnit' + focusedUnitNumber + '_Effect' + k + ']',
                    key: 'button_parameter' + (column - 1),
                    type: components.Button.prototype.types.powerWindow,
                    color: XoneK2.color.green,
                    outConnect: false, // midi is not defined yet
                });
            }
        }
        XoneK2.setTopButtonsMidi(this.topButtons, column, midiChannel);
        this.knobs.reconnectComponents();
        this.topButtons.reconnectComponents();
    };
};
XoneK2.EffectUnit.prototype = new components.ComponentContainer();

// This is only used for the 4 effect unit layouts
XoneK2.effectsLayerButton = function(channel, control, value, status) {
    if (components.Button.prototype.isPress(channel, control, value, status)) {
        for (var x = 1; x <= 4; ++x) {
            var effectUnitColumn = XoneK2.controllers[channel].columns[x];
            if (!(effectUnitColumn instanceof XoneK2.EffectUnit)) {
                continue;
            }

            if (XoneK2.controllers[channel].singleEffectUnitModeActive === true) {
                effectUnitColumn.useLibraryEffectUnit();
            } else {
                effectUnitColumn.focusUnit(XoneK2.controllers[channel].focusedEffectUnit);
            }
        }

        XoneK2.controllers[channel].singleEffectUnitModeActive =
            !XoneK2.controllers[channel].singleEffectUnitModeActive;

        if (XoneK2.controllers[channel].singleEffectUnitModeActive) {
            midi.sendShortMsg(status, XoneK2.layerButtonColors.red, 0x7F);
        } else {
            midi.sendShortMsg(status, XoneK2.layerButtonColors.red, 0x00);
        }
    }
};
