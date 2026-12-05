import QtQuick
import QtTest
import "../../ui"
import "../../Look.js" as Look

// Mouse users can play a movie or on-demand video from DetailBox without
// reaching for Enter: either by clicking the [ENTER] Play hint or by
// double-clicking the poster / details panel.
// Run: /usr/lib/qt6/bin/qmltestrunner -input tests/qml/tst_detailbox_play.qml
Item {
  id: root
  width: 1280
  height: 720

  readonly property var retro: ({ text: "#f2f4ff", textDim: "#9fb0f0", accent: "#ffd23f", timeline: "#ff4d4d", cell: "#1b3591", cellBorder: "#3b5bd1", channelCell: "#0f2470", selected: "#ffd23f", selectedText: "#141414", header: "#ffd23f", headerText: "#141414", band: "#030a2b", bandText: "#ffd23f", infoPanel: "#40000000", preview: "#000000", alert: "#ff4d4d", bgTop: "#071447", bgBottom: "#030a2b", ltBg: "#eb081447", ltBorder: "#3b5bd1", ltNumber: "#ffd23f", ltChannel: "#9fb0f0", ltTitle: "#f2f4ff", ltProgress: "#ffd23f", ltTrack: "#1b3591", ltClock: "#f2f4ff", ltTime: "#ffd23f", cardBackdrop: "#d1000000", cardName: "#ffd23f", cardStatus: "#9fb0f0", cardFrame: "#3b5bd1", boxBg: "#071447", boxBorder: "#ffd23f", scrim: "#bf030a2b", keyFace: "#e4e9ff", keyText: "#0b1550", keyEdge: "#46559a", miniBar: "#eb030a2b" })

  QtObject {
    id: guide
    property real u: 16
    property string lastInput: "mouse"
    property bool touchMode: false
    property real fingerPx: 48
    readonly property var colors: root.retro
    readonly property var fonts: ({ body: "Sans", display: "Sans", mono: "Monospace" })
    readonly property var look: Look.resolve({}, {}, guide.colors, guide.fonts, {})
    readonly property var areaImages: ({})
    property bool watching: false
    property string screen: "library"
    property var libDetail: ({ id: "m1", kind: "movie", title: "Big Buck Bunny", sub: "2008",
                               entry: { subtitle: "Short film", description: "A giant rabbit." } })
    property int libEpisode: 0
    property var libDetailRec: null
    property var libDetailRecCard: null
    property var recActions: []
    property var plays: []
    property var pressed: []
    function showTitle(t) { return t || "" }
    function posterFor() { return "" }
    function libResumeAt() { return 0 }
    function libFinished() { return false }
    function libProgress() { return 0 }
    function inLibraryList() { return false }
    function clock() { return "12:00 PM" }
    function dayTime() { return "Today 12:00 PM" }
    function recReason() { return "" }
    function libPlay(fromStart) { plays = plays.concat([!!fromStart]) }
    function recAct() {}
    function touchPress(t) { pressed = pressed.concat([t]); if (t && t.key === Qt.Key_Return) libPlay(false); return true }
  }

  DetailBox {
    id: box
    anchors.fill: parent
    guide: guide
  }

  TestCase {
    name: "DetailBoxMousePlay"
    when: windowShown

    function findHints(item) {
      if (!item) return null
      if (item.hasOwnProperty("touchSplit") && item.visible) return item
      for (var i = 0; i < item.children.length; i++) {
        var r = findHints(item.children[i])
        if (r) return r
      }
      return null
    }

    function test_double_click_panel_and_click_play_hint() {
      waitForRendering(box)
      verify(box.visible)
      // 1. Double-clicking the panel starts playback
      mouseDoubleClickSequence(box, box.width / 2, box.height / 2)
      wait(10)
      compare(guide.plays.length, 1, "double-clicking DetailBox plays the movie/video")

      // 2. Clicking the [ENTER] Play hint in desktop mode also plays it
      var hints = findHints(box)
      verify(hints !== null, "found KeyHints in DetailBox")
      var playHint = null
      for (var i = 0; i < hints.children.length; i++) {
        var c = hints.children[i]
        if (c.hasOwnProperty("modelData") && c.visible && c.modelData.label === "Play") { playHint = c; break }
      }
      verify(playHint !== null, "found Play hint")
      mouseClick(playHint)
      wait(10)
      compare(guide.plays.length, 2, "clicking [ENTER] Play starts playback without hitting Enter")
      compare(guide.pressed[0].key, Qt.Key_Return)
    }
  }
}
