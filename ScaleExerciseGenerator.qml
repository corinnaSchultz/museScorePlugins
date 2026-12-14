// Scale Exercise Generator
// Generates scale and interval drill exercises for tenor saxophone.
// All pitches shown/chosen in the dialog are written pitch; the score stores
// concert pitch (written - 14 semitones, tpc1 = tpc2 - 2).

import QtQuick
import QtQuick.Layouts

import Muse.Ui
import Muse.UiComponents as MU

import MuseScore 3.0
import FileIO 3.0

MuseScore {
    id: window
    version: "1.0"
    description: "Generates scale and interval drill exercises for tenor saxophone (written pitch)."
    title: "Scale Exercise Generator"
    categoryCode: "composing-arranging-tools"
    requiresScore: true
    pluginType: "dialog"
    readonly property int defaultSpacing: 12
    width: mainColumn.implicitWidth + 2 * defaultSpacing
    height: mainColumn.implicitHeight + 2 * defaultSpacing

    onRun: {
        var logDir = "";
        try { logDir = filePath; } catch (e1) { }
        if (!logDir) { try { logDir = outFile.homePath() + "/Documents/MuseScore4/Plugins"; } catch (e2) { } }
        if (logDir) outFile.source = logDir + "/ScaleExerciseGenerator-output.txt";
        outFile.write("");

        windowNotTenor = false;
        try {
            var iid = curScore.parts[0].instrumentId;
            windowInstrumentId = "" + iid;
            windowNotTenor = (iid !== "tenor-saxophone");
        } catch (e3) {
            windowInstrumentId = "";
            windowNotTenor = true;
        }
    }

    FileIO {
        id: outFile
        onError: console.log(msg)
    }

    property bool windowNotTenor: false
    property string windowInstrumentId: ""
    property int eighthTicks: 240

    // --- dialog state --------------------------------------------------
    property int rootIndex: 8          // F#
    property int runOctave: 4
    property int lowPc: 10             // Bb
    property int lowOctave: 3
    property int highPc: 6             // F#
    property int highOctave: 6
    property bool upDown: true
    property bool repeatTop: false
    property bool addLyrics: true
    property var cellState: defaultCellState()

    property bool rangeInvalid: lowPitch() >= highPitch()
    property int sectionCount: countSelected()

    function lowPitch() { return lowPc + 12 * (lowOctave + 1); }
    function highPitch() { return highPc + 12 * (highOctave + 1); }

    function defaultCellState() {
        // default ticks per design table: columns Octave,Full,2,3,4,5,6,7
        var defs = [
            [1, 1, 1, 1, 1, 1, 1, 1],   // Major
            [1, 1, 0, 1, 1, 0, 0, 0],   // Dorian
            [1, 1, 0, 1, 1, 1, 1, 0],   // Mixolydian
            [1, 1, 0, 1, 1, 1, 0, 0],   // Major pentatonic
            [1, 1, 1, 1, 1, 0, 0, 0],   // Minor pentatonic
            [1, 1, 0, 1, 1, 0, 0, 0],   // Major blues
            [1, 1, 1, 1, 1, 0, 0, 0]    // Minor blues
        ];
        return defs.map(function (r) { return r.slice(); });
    }

    // An interval column di (2nds..7ths -> s = di-1) exists only when
    // s < number of notes in the scale.
    function cellEnabled(si, di) {
        return di < 2 || (di - 1) < scaleList[si].degrees.length;
    }

    function setCell(si, di, v) {
        var cs = cellState.map(function (r) { return r.slice(); });
        cs[si][di] = v;
        cellState = cs;
    }

    function setRow(si, v) {
        var cs = cellState.map(function (r) { return r.slice(); });
        for (var d = 0; d < 8; d++) cs[si][d] = v;
        cellState = cs;
    }

    function setAllCells(v) {
        var cs = cellState.map(function (r) { return r.slice(); });
        for (var si = 0; si < scaleList.length; si++) {
            for (var d = 0; d < 8; d++) cs[si][d] = v;
        }
        cellState = cs;
    }

    function selectAllCells() {
        var cs = cellState.map(function (r) { return r.slice(); });
        for (var si = 0; si < scaleList.length; si++) {
            for (var d = 0; d < 8; d++) {
                if (cellEnabled(si, d)) cs[si][d] = 1;
            }
        }
        cellState = cs;
    }

    // Column header toggle: if every enabled cell in column di is ticked,
    // clear the column; otherwise tick every enabled cell.
    function toggleColumn(di) {
        var allOn = true;
        for (var si = 0; si < scaleList.length; si++) {
            if (cellEnabled(si, di) && cellState[si][di] !== 1) allOn = false;
        }
        var cs = cellState.map(function (r) { return r.slice(); });
        for (var si2 = 0; si2 < scaleList.length; si2++) {
            if (cellEnabled(si2, di)) cs[si2][di] = allOn ? 0 : 1;
        }
        cellState = cs;
    }

    // "Only": clear every other row, then set this row to its defaults.
    // If this row's current ticks already equal its defaults and all other
    // rows are empty, tick all of its enabled cells instead.
    function onlyRow(si) {
        var defs = defaultCellState();
        var matchesDefaults = true;
        var othersEmpty = true;
        for (var r = 0; r < scaleList.length; r++) {
            for (var c = 0; c < 8; c++) {
                if (r === si) {
                    if (cellState[r][c] !== defs[r][c]) matchesDefaults = false;
                } else {
                    if (cellState[r][c] !== 0) othersEmpty = false;
                }
            }
        }
        var cs = cellState.map(function (row) { return row.slice(); });
        for (var r2 = 0; r2 < scaleList.length; r2++) {
            for (var c2 = 0; c2 < 8; c2++) cs[r2][c2] = 0;
        }
        if (matchesDefaults && othersEmpty) {
            for (var c3 = 0; c3 < 8; c3++) {
                if (cellEnabled(si, c3)) cs[si][c3] = 1;
            }
        } else {
            for (var c4 = 0; c4 < 8; c4++) cs[si][c4] = defs[si][c4];
        }
        cellState = cs;
    }

    function countSelected() {
        var n = 0;
        for (var si = 0; si < scaleList.length; si++) {
            for (var d = 0; d < 8; d++) {
                if (cellEnabled(si, d) && cellState[si][d] === 1) n++;
            }
        }
        return n;
    }

    function restoreDefaults() {
        rootIndex = 8;
        runOctave = 4;
        lowPc = 10;
        lowOctave = 3;
        highPc = 6;
        highOctave = 6;
        upDown = true;
        repeatTop = false;
        addLyrics = true;
        cellState = defaultCellState();
    }

    function collectSettings() {
        return {
            rootIdx: rootIndex,
            octave: runOctave,
            low: lowPitch(),
            high: highPitch(),
            upDown: upDown,
            repeatTop: repeatTop,
            lyrics: addLyrics,
            drills: cellState.map(function (r) { return r.slice(); })
        };
    }

    function appendLog(text) {
        var existing = "";
        try { existing = outFile.read(); } catch (e) { existing = ""; }
        outFile.write(existing + text);
    }

    /* PURE-JS-BEGIN */
    // ------------------------------------------------------------------
    // Data + generators: pure JavaScript, no MuseScore API calls.
    // ------------------------------------------------------------------

    property var naturalPc: [0, 2, 4, 5, 7, 9, 11];          // C D E F G A B
    property var letterName: ["C", "D", "E", "F", "G", "A", "B"];
    property var baseTpc: [14, 16, 18, 13, 15, 17, 19]; // C D E F G A B

    // 17 written-pitch root spellings: {name, letter (0=C..6=B), acc (-2..2)}
    property var rootList: [
        { name: "C",  letter: 0, acc: 0 },
        { name: "C♯", letter: 0, acc: 1 },
        { name: "D♭", letter: 1, acc: -1 },
        { name: "D",  letter: 1, acc: 0 },
        { name: "D♯", letter: 1, acc: 1 },
        { name: "E♭", letter: 2, acc: -1 },
        { name: "E",  letter: 2, acc: 0 },
        { name: "F",  letter: 3, acc: 0 },
        { name: "F♯", letter: 3, acc: 1 },
        { name: "G♭", letter: 4, acc: -1 },
        { name: "G",  letter: 4, acc: 0 },
        { name: "G♯", letter: 4, acc: 1 },
        { name: "A♭", letter: 5, acc: -1 },
        { name: "A",  letter: 5, acc: 0 },
        { name: "A♯", letter: 5, acc: 1 },
        { name: "B♭", letter: 6, acc: -1 },
        { name: "B",  letter: 6, acc: 0 }
    ];

    // Degrees: {d: letter steps above root, c: semitones above root, label}
    property var scaleList: [
        { name: "Major",           staffName: "major",
          degrees: [ {d:0,c:0,label:"1"}, {d:1,c:2,label:"2"}, {d:2,c:4,label:"3"}, {d:3,c:5,label:"4"}, {d:4,c:7,label:"5"}, {d:5,c:9,label:"6"}, {d:6,c:11,label:"7"} ] },
        { name: "Dorian",          staffName: "dorian",
          degrees: [ {d:0,c:0,label:"1"}, {d:1,c:2,label:"2"}, {d:2,c:3,label:"b3"}, {d:3,c:5,label:"4"}, {d:4,c:7,label:"5"}, {d:5,c:9,label:"6"}, {d:6,c:10,label:"b7"} ] },
        { name: "Mixolydian",      staffName: "mixolydian",
          degrees: [ {d:0,c:0,label:"1"}, {d:1,c:2,label:"2"}, {d:2,c:4,label:"3"}, {d:3,c:5,label:"4"}, {d:4,c:7,label:"5"}, {d:5,c:9,label:"6"}, {d:6,c:10,label:"b7"} ] },
        { name: "Major pentatonic", staffName: "maj. pent.",
          degrees: [ {d:0,c:0,label:"1"}, {d:1,c:2,label:"2"}, {d:2,c:4,label:"3"}, {d:4,c:7,label:"5"}, {d:5,c:9,label:"6"} ] },
        { name: "Minor pentatonic", staffName: "min. pent.",
          degrees: [ {d:0,c:0,label:"1"}, {d:2,c:3,label:"b3"}, {d:3,c:5,label:"4"}, {d:4,c:7,label:"5"}, {d:6,c:10,label:"b7"} ] },
        { name: "Major blues",     staffName: "maj. blues",
          degrees: [ {d:0,c:0,label:"1"}, {d:1,c:2,label:"2"}, {d:2,c:3,label:"b3"}, {d:2,c:4,label:"3"}, {d:4,c:7,label:"5"}, {d:5,c:9,label:"6"} ] },
        { name: "Minor blues",     staffName: "min. blues",
          degrees: [ {d:0,c:0,label:"1"}, {d:2,c:3,label:"b3"}, {d:3,c:5,label:"4"}, {d:4,c:6,label:"b5"}, {d:4,c:7,label:"5"}, {d:6,c:10,label:"b7"} ] }
    ];

    property var drillColumns: ["Octave", "Full range", "2nds", "3rds", "4ths", "5ths", "6ths", "7ths"];

    function rootPc(root) {
        return naturalPc[root.letter] + root.acc;
    }

    // Spell a note of {scale degree, absolute written pitch w}.
    // letter = root letter + degree.d; accidental = w%12 - natural pitch of
    // that letter, normalised to -2..+2; tpc = baseTpc[letter] + 7*acc.
    function spell(root, degree, w) {
        var letter = (root.letter + degree.d) % 7;
        var diff = ((w - naturalPc[letter]) % 12 + 12) % 12;
        var acc = (diff + 6) % 12 - 6;   // -6..+5, expected -2..+2 for listed roots
        return { w: w, tpc: baseTpc[letter] + 7 * acc, label: degree.label, letter: letter, acc: acc };
    }

    function accName(acc) {
        if (acc === -2) return "𝄫";
        if (acc === -1) return "♭";
        if (acc === 1) return "♯";
        if (acc === 2) return "𝄪";
        return "";
    }

    function noteName(note) {
        return letterName[note.letter] + accName(note.acc) + (Math.floor(note.w / 12) - 1);
    }

    // Every scale tone root + c + 12k inside [low, high], ascending.
    function scaleTones(scale, root, low, high) {
        var pc = rootPc(root);
        var tones = [];
        for (var k = -12; k < 12; k++) {
            for (var i = 0; i < scale.degrees.length; i++) {
                var w = pc + scale.degrees[i].c + 12 * k;
                if (w >= low && w <= high) {
                    tones.push(spell(root, scale.degrees[i], w));
                }
            }
        }
        tones.sort(function (a, b) { return a.w - b.w; });
        return tones;
    }

    // One-octave run from the root in the chosen octave up to the root an
    // octave higher (label "8"); with upDown it returns to the root.
    function genOctave(scale, root, octave, low, high, upDown) {
        var base = rootPc(root) + 12 * (octave + 1);
        var notes = [];
        var n = scale.degrees.length;
        for (var i = 0; i <= n; i++) {
            var deg = scale.degrees[i % n];
            var w = base + deg.c + 12 * Math.floor(i / n);
            var note = spell(root, deg, w);
            if (i === n) note.label = "8";
            if (w >= low && w <= high) notes.push(note);
        }
        if (upDown) {
            for (var j = n - 1; j >= 0; j--) {
                var deg2 = scale.degrees[j % n];
                var w2 = base + deg2.c + 12 * Math.floor(j / n);
                if (w2 >= low && w2 <= high) notes.push(spell(root, deg2, w2));
            }
        }
        return notes;
    }

    // Full-range run: up T[0]..T[L-1], down T[L-2]..T[0] (top not repeated),
    // then up T[1]..first root at or above T[0] (bottom not repeated).
    // If T[0] is a root the run ends there.
    function genFullRange(scale, root, low, high) {
        var T = scaleTones(scale, root, low, high);
        var notes = [];
        var i;
        for (i = 0; i < T.length; i++) notes.push(T[i]);
        for (i = T.length - 2; i >= 0; i--) notes.push(T[i]);
        if (T.length > 0 && T[0].label !== "1") {
            for (i = 1; i < T.length; i++) {
                notes.push(T[i]);
                if (T[i].label === "1") break;
            }
        }
        return notes;
    }

    // Interval drill: an "Nth" is s = N-1 scale tones apart.
    // Up: pairs (T[i], T[i+s]) for i = 0..L-1-s.
    // Down (upDown): the up note sequence reversed; the top note is played
    // once unless repeatTop is set.
    function genInterval(scale, root, s, low, high, upDown, repeatTop) {
        var T = scaleTones(scale, root, low, high);
        var notes = [];
        var i;
        for (i = 0; i + s < T.length; i++) {
            notes.push(T[i]);
            notes.push(T[i + s]);
        }
        if (upDown) {
            for (i = notes.length - (repeatTop ? 1 : 2); i >= 0; i--) notes.push(notes[i]);
        }
        return notes;
    }

    function intervalExists(scale, s) {
        return s < scale.degrees.length;
    }

    // settings: {rootIdx, octave, low, high, upDown, lyrics,
    //            drills: [[bool x 8] per scale]}
    // Returns [{label, notes:[{w,tpc,label}]}] in spec order:
    // per scale -> Octave, Full range, 2nds..7ths.
    function buildSections(settings) {
        var root = rootList[settings.rootIdx];
        var sections = [];
        for (var si = 0; si < scaleList.length; si++) {
            var scale = scaleList[si];
            var row = settings.drills[si];
            if (row[0]) {
                sections.push({
                    label: scale.staffName + " octave",
                    notes: genOctave(scale, root, settings.octave, settings.low, settings.high, settings.upDown)
                });
            }
            if (row[1]) {
                sections.push({
                    label: scale.staffName + " full range",
                    notes: genFullRange(scale, root, settings.low, settings.high)
                });
            }
            var nthNames = ["2nds", "3rds", "4ths", "5ths", "6ths", "7ths"];
            for (var s = 1; s <= 6; s++) {
                if (row[s + 1] && intervalExists(scale, s)) {
                    sections.push({
                        label: scale.staffName + " " + nthNames[s - 1],
                        notes: genInterval(scale, root, s, settings.low, settings.high, settings.upDown, settings.repeatTop)
                    });
                }
            }
        }
        return sections;
    }
    /* PURE-JS-END */

    // ------------------------------------------------------------------
    // Writing (MuseScore API)
    // ------------------------------------------------------------------

    function scoreHasNotes() {
        var c = curScore.newCursor();
        c.rewind(0);
        c.staffIdx = 0;
        c.voice = 0;
        var guard = 0;
        while (c.segment && guard < 5000) {
            var el = c.element;
            if (el && el.type === Element.CHORD && el.notes && el.notes.length > 0) return true;
            c.next();
            guard++;
        }
        return false;
    }

    function fixNotes(section, sectionStart) {
        var c = curScore.newCursor();
        c.staffIdx = 0;
        c.voice = 0;
        c.track = 0;
        var lyricsAdded = 0;
        for (var k = 0; k < section.notes.length; k++) {
            var tick = sectionStart + eighthTicks * k;
            c.rewindToTick(tick);
            var el = c.element;
            if (!el || el.type !== Element.CHORD || !el.notes) {
                appendLog("  fix: no chord at tick=" + tick + "\n");
                continue;
            }
            var note = el.notes[0];
            var target = section.notes[k];
            var wantPitch = target.w - 14;
            try {
                if (note.pitch !== wantPitch) note.pitch = wantPitch;
                note.tpc2 = target.tpc;
                note.tpc1 = target.tpc - 2;
            } catch (e) {
                appendLog("  fix: note set error at tick=" + tick + ": " + e + "\n");
            }
            if (addLyrics) {
                try {
                    var lyr = newElement(Element.LYRICS);
                    lyr.text = target.label;
                    el.add(lyr);
                    lyricsAdded++;
                } catch (e2) {
                    appendLog("  lyric error at tick=" + tick + ": " + e2 + "\n");
                }
            }
        }
        if (addLyrics) {
            appendLog("  lyrics added: " + lyricsAdded + "/" + section.notes.length + "\n");
        }
    }

    function addLabel(section, sectionStart) {
        try {
            var c = curScore.newCursor();
            c.staffIdx = 0;
            c.voice = 0;
            c.track = 0;
            c.rewindToTick(sectionStart);
            var st = newElement(Element.STAFF_TEXT);
            st.text = section.label;
            c.add(st);
            appendLog("  staff text OK\n");
        } catch (e) {
            appendLog("  staff text error: " + e + "\n");
        }
    }

    function setDoubleBar(sectionStart, measuresInSection) {
        try {
            var c = curScore.newCursor();
            c.staffIdx = 0;
            c.voice = 0;
            c.track = 0;
            c.rewindToTick(sectionStart);
            for (var m = 0; m < measuresInSection - 1; m++) {
                if (!c.nextMeasure()) break;
            }
            var seg = c.measure ? c.measure.lastSegment : null;
            var bl = seg ? seg.elementAt(0) : null;
            if (bl && bl.type === Element.BAR_LINE) {
                bl.barlineType = 2;   // BarLineType::DOUBLE
                appendLog("  double bar OK at section tick=" + sectionStart + "\n");
                return true;
            }
            appendLog("  double bar: no bar line element found at section tick=" + sectionStart
                + " (segment=" + (seg ? seg.segmentType : "none")
                + " element=" + (bl ? bl.type : "none") + ")\n");
        } catch (e) {
            appendLog("  double bar error: " + e + "\n");
        }
        return false;
    }

    function setDoubleBars(targets) {
        var failed = [];
        for (var i = 0; i < targets.length; i++) {
            if (!setDoubleBar(targets[i].start, targets[i].measures)) failed.push(targets[i]);
        }
        return failed;
    }

    function writeSection(section, sectionStart) {
        var c = curScore.newCursor();
        c.staffIdx = 0;
        c.voice = 0;
        c.track = 0;
        c.rewindToTick(sectionStart);
        for (var k = 0; k < section.notes.length; k++) {
            c.setDuration(1, 8);
            c.addNote(section.notes[k].w - 14);   // concert pitch; do NOT rewind between addNote calls
        }
        fixNotes(section, sectionStart);
        addLabel(section, sectionStart);
    }

    function writeAll(sections, measureTicks) {
        var hasNotes = scoreHasNotes();
        var measureCounts = [];
        var totalMeasures = 0;
        for (var i = 0; i < sections.length; i++) {
            var mc = Math.max(1, Math.ceil(sections[i].notes.length * eighthTicks / measureTicks));
            measureCounts.push(mc);
            totalMeasures += mc;
        }
        var startTick;
        var toAppend;
        if (hasNotes) {
            var lm = curScore.lastMeasure;
            startTick = lm.tick.ticks + lm.ticks.ticks;
            toAppend = totalMeasures;
        } else {
            startTick = 0;
            toAppend = Math.max(0, totalMeasures - curScore.nmeasures);
        }
        appendLog("hasNotes=" + hasNotes + " startTick=" + startTick
            + " totalMeasures=" + totalMeasures + " append=" + toAppend + "\n");
        if (toAppend > 0) curScore.appendMeasures(toAppend);

        var sectionStart = startTick;
        var barTargets = [];
        for (var s2 = 0; s2 < sections.length; s2++) {
            appendLog("writing: " + sections[s2].label + " notes=" + sections[s2].notes.length
                + " measures=" + measureCounts[s2] + " at tick=" + sectionStart + "\n");
            writeSection(sections[s2], sectionStart);
            barTargets.push({ start: sectionStart, measures: measureCounts[s2] });
            sectionStart += measureCounts[s2] * measureTicks;
        }

        // New measures may not have end bar lines until layout runs,
        // so lay them out before setting the double bars.
        try {
            curScore.doLayout(fraction(startTick, 1920), fraction(sectionStart, 1920));
            appendLog("doLayout OK\n");
        } catch (eL) {
            appendLog("doLayout error: " + eL + "\n");
        }
        var failedBars = setDoubleBars(barTargets);

        // read-back verification
        appendLog("\n--- read-back ---\n");
        sectionStart = startTick;
        var c = curScore.newCursor();
        c.staffIdx = 0;
        c.voice = 0;
        c.track = 0;
        var mismatches = 0;
        for (var s3 = 0; s3 < sections.length; s3++) {
            var sec = sections[s3];
            for (var k2 = 0; k2 < sec.notes.length; k2++) {
                var tick2 = sectionStart + eighthTicks * k2;
                c.rewindToTick(tick2);
                var el2 = c.element;
                if (!el2 || el2.type !== Element.CHORD || !el2.notes || el2.notes.length === 0) {
                    appendLog(sec.label + " tick=" + tick2 + ": no chord\n");
                    mismatches++;
                    continue;
                }
                var n2 = el2.notes[0];
                var wantP = sec.notes[k2].w - 14;
                var wantT2 = sec.notes[k2].tpc;
                var wantT1 = sec.notes[k2].tpc - 2;
                if (n2.pitch !== wantP || n2.tpc1 !== wantT1 || n2.tpc2 !== wantT2) {
                    appendLog(sec.label + " tick=" + tick2 + " " + noteName(sec.notes[k2])
                        + ": pitch=" + n2.pitch + "/" + wantP
                        + " tpc1=" + n2.tpc1 + "/" + wantT1
                        + " tpc2=" + n2.tpc2 + "/" + wantT2 + "\n");
                    mismatches++;
                }
            }
            sectionStart += measureCounts[s3] * measureTicks;
        }
        appendLog("read-back mismatches: " + mismatches + "\n");
        return failedBars;
    }

    function runGeneration() {
        var settings = collectSettings();
        appendLog("=== Scale Exercise Generator ===\n");
        appendLog("settings: root=" + rootList[settings.rootIdx].name
            + " octave=" + settings.octave
            + " range=" + settings.low + "-" + settings.high
            + " upDown=" + settings.upDown
            + " repeatTop=" + settings.repeatTop
            + " lyrics=" + settings.lyrics + "\n");
        var sections = buildSections(settings);
        if (sections.length === 0) {
            appendLog("no drills selected; nothing written.\n");
            quit();
            return;
        }
        for (var i = 0; i < sections.length; i++) {
            var names = [];
            for (var j = 0; j < sections[i].notes.length; j++) names.push(noteName(sections[i].notes[j]));
            appendLog(sections[i].label + " (" + sections[i].notes.length + " notes): "
                + names.join(" ") + "\n");
        }
        var measureTicks = eighthTicks * 8;
        try {
            var lm0 = curScore.lastMeasure;
            if (lm0 && lm0.ticks && lm0.ticks.ticks) measureTicks = lm0.ticks.ticks;
        } catch (e0) { }
        appendLog("measureTicks=" + measureTicks + "\n");

        var failedBars = [];
        curScore.startCmd("Scale exercises");
        try {
            failedBars = writeAll(sections, measureTicks);
            curScore.endCmd();
        } catch (e) {
            appendLog("ERROR: " + e + " (rolled back)\n");
            curScore.endCmd(true);
        }
        if (failedBars.length > 0) {
            appendLog("retrying " + failedBars.length + " double bar(s) after layout\n");
            curScore.startCmd("Scale exercises: double bars");
            var stillFailed = setDoubleBars(failedBars);
            curScore.endCmd();
            appendLog("double bars still missing: " + stillFailed.length + "\n");
        }
        appendLog("Done.\n");
        quit();
    }


    // ------------------------------------------------------------------
    // Dialog (pluginType "dialog": the MuseScore object itself is the window)
    // ------------------------------------------------------------------

    ColumnLayout {
        id: mainColumn
        anchors.centerIn: parent
        spacing: window.defaultSpacing

        MU.StyledTextLabel {
            text: "Root"
            font: ui.theme.bodyBoldFont
            horizontalAlignment: Text.AlignLeft
            Layout.fillWidth: true
        }
        Row {
            spacing: window.defaultSpacing
            MU.StyledTextLabel {
                text: "Root (written pitch)"
                anchors.verticalCenter: parent.verticalCenter
            }
            MU.StyledDropdown {
                model: rootList.map(function (r) { return { text: r.name }; })
                currentIndex: rootIndex
                onActivated: function (index, value) { rootIndex = index }
            }
            MU.StyledTextLabel {
                text: "Octave run starts in octave"
                anchors.verticalCenter: parent.verticalCenter
            }
            MU.StyledDropdown {
                model: [{ text: "3" }, { text: "4" }, { text: "5" }]
                currentIndex: runOctave - 3
                onActivated: function (index, value) { runOctave = index + 3 }
            }
        }
        MU.StyledTextLabel {
            Layout.preferredWidth: 600
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignLeft
            text: "All pitches are written pitch for tenor saxophone (B♭, sounds a major 9th lower). Written C4 = low C, all fingers down."
        }
        MU.StyledTextLabel {
            Layout.preferredWidth: 600
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignLeft
            color: "#d9534f"
            visible: windowNotTenor
            text: "Warning: this score's first staff is not a tenor saxophone (instrumentId=\""
                + windowInstrumentId + "\"). Exercises will still be written to staff 1."
        }

        MU.StyledTextLabel {
            text: "Range"
            font: ui.theme.bodyBoldFont
            horizontalAlignment: Text.AlignLeft
            Layout.fillWidth: true
        }
        Row {
            spacing: window.defaultSpacing
            MU.StyledDropdown {
                model: ["C", "C♯/D♭", "D", "D♯/E♭", "E", "F", "F♯/G♭", "G", "G♯/A♭", "A", "A♯/B♭", "B"]
                    .map(function (n) { return { text: n }; })
                currentIndex: lowPc
                onActivated: function (index, value) { lowPc = index }
            }
            MU.StyledDropdown {
                model: [2, 3, 4, 5, 6, 7].map(function (o) { return { text: "" + o }; })
                currentIndex: lowOctave - 2
                onActivated: function (index, value) { lowOctave = index + 2 }
            }
            MU.StyledTextLabel {
                text: "to"
                anchors.verticalCenter: parent.verticalCenter
            }
            MU.StyledDropdown {
                model: ["C", "C♯/D♭", "D", "D♯/E♭", "E", "F", "F♯/G♭", "G", "G♯/A♭", "A", "A♯/B♭", "B"]
                    .map(function (n) { return { text: n }; })
                currentIndex: highPc
                onActivated: function (index, value) { highPc = index }
            }
            MU.StyledDropdown {
                model: [2, 3, 4, 5, 6, 7].map(function (o) { return { text: "" + o }; })
                currentIndex: highOctave - 2
                onActivated: function (index, value) { highOctave = index + 2 }
            }
        }
        MU.StyledTextLabel {
            color: "#d9534f"
            opacity: rangeInvalid ? 1 : 0
            horizontalAlignment: Text.AlignLeft
            text: "Low range must be below high range."
        }

        MU.StyledTextLabel {
            text: "Scales and drills"
            font: ui.theme.bodyBoldFont
            horizontalAlignment: Text.AlignLeft
            Layout.fillWidth: true
        }
        Row {
            spacing: window.defaultSpacing
            MU.FlatButton {
                text: "Clear all"
                onClicked: setAllCells(0)
            }
            MU.FlatButton {
                text: "Defaults"
                onClicked: cellState = defaultCellState()
            }
            MU.FlatButton {
                text: "Select all"
                onClicked: selectAllCells()
            }
        }
        Column {
            spacing: 2
            Row {
                Item { width: 140; height: 1 }
                Repeater {
                    model: drillColumns.length
                    MU.FlatButton {
                        property int colIdx: index
                        width: 64
                        text: drillColumns[colIdx]
                        onClicked: toggleColumn(colIdx)
                    }
                }
            }
            Repeater {
                model: scaleList.length
                delegate: Row {
                    property int rowIdx: index
                    MU.StyledTextLabel {
                        text: scaleList[rowIdx].name
                        width: 140
                        horizontalAlignment: Text.AlignLeft
                    }
                    Repeater {
                        model: 8
                        Item {
                            property int colIdx: index
                            width: 64
                            height: cellBox.implicitHeight
                            MU.CheckBox {
                                id: cellBox
                                anchors.centerIn: parent
                                enabled: cellEnabled(rowIdx, parent.colIdx)
                                checked: enabled && cellState[rowIdx][parent.colIdx] === 1
                                onClicked: setCell(rowIdx, parent.colIdx, cellState[rowIdx][parent.colIdx] === 1 ? 0 : 1)
                            }
                        }
                    }
                    MU.FlatButton {
                        text: "Only"
                        width: 52
                        onClicked: onlyRow(rowIdx)
                    }
                    MU.FlatButton {
                        text: "All"
                        width: 48
                        onClicked: setRow(rowIdx, 1)
                    }
                    MU.FlatButton {
                        text: "None"
                        width: 56
                        onClicked: setRow(rowIdx, 0)
                    }
                }
            }
        }

        MU.StyledTextLabel {
            text: "Direction"
            font: ui.theme.bodyBoldFont
            horizontalAlignment: Text.AlignLeft
            Layout.fillWidth: true
        }
        Row {
            spacing: window.defaultSpacing
            MU.RoundedRadioButton {
                text: "Up and down"
                checked: upDown
                onToggled: upDown = true
            }
            MU.RoundedRadioButton {
                text: "Up only"
                checked: !upDown
                onToggled: upDown = false
            }
        }
        MU.CheckBox {
            text: "Repeat the top note when turning around (interval drills)"
            enabled: upDown
            checked: repeatTop
            onClicked: repeatTop = !repeatTop
        }

        MU.CheckBox {
            text: "Add degree labels as lyrics"
            checked: addLyrics
            onClicked: addLyrics = !addLyrics
        }

        MU.StyledTextLabel {
            text: sectionCount + " section" + (sectionCount === 1 ? "" : "s") + " selected"
            horizontalAlignment: Text.AlignLeft
            Layout.fillWidth: true
        }

        RowLayout {
            spacing: window.defaultSpacing
            MU.FlatButton {
                text: "Restore defaults"
                onClicked: restoreDefaults()
            }
            Item { Layout.fillWidth: true }
            MU.FlatButton {
                text: "Cancel"
                onClicked: quit()
            }
            MU.FlatButton {
                text: "Run"
                accentButton: true
                enabled: !rangeInvalid && sectionCount > 0
                onClicked: runGeneration()
            }
        }
    }
}
