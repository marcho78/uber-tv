import QtQuick
import QtTest
import "../../ui"
import "../../Look.js" as Look

// Opening and closing DetailBox for a movie, a series, or a recording must
// render cleanly without logging TypeError warnings during QML property
// binding re-evaluation (when card updates before shown/series).
// Run: /usr/lib/qt6/bin/qmltestrunner -input tests/qml/tst_detailbox.qml
Item {
  id: root
  width: 1280
  height: 720

  readonly property var retro: ({ text: "#f2f4ff", textDim: "#9fb0f0", accent: "#ffd23f", timeline: "#ff4d4d", cell: "#1b3591", cellBorder: "#3b5bd1", channelCell: "#0f2470", selected: "#ffd23f", selectedText: "#141414", header: "#ffd23f", headerText: "#141414", band: "#030a2b", bandText: "#ffd23f", infoPanel: "#40000000", preview: "#000000", alert: "#ff4d4d", bgTop: "#071447", bgBottom: "#030a2b", ltBg: "#eb081447", ltBorder: "#3b5bd1", ltNumber: "#ffd23f", ltChannel: "#9fb0f0", ltTitle: "#f2f4ff", ltProgress: "#ffd23f", ltTrack: "#1b3591", ltClock: "#f2f4ff", ltTime: "#ffd23f", cardBackdrop: "#d1000000", cardName: "#ffd23f", cardStatus: "#9fb0f0", cardFrame: "#3b5bd1", boxBg: "#071447", boxBorder: "#ffd23f", scrim: "#bf030a2b", keyFace: "#e4e9ff", keyText: "#0b1550", keyEdge: "#46559a", miniBar: "#eb030a2b" })

  QtObject {
    id: guide
    property real u: 16
    property string lastInput: "keyboard"
    property bool touchControls: false
    property real fingerPx: 48
    readonly property var colors: root.retro
    readonly property var fonts: ({ body: "Sans", display: "Sans", mono: "Monospace" })
    readonly property var look: Look.resolve({}, {}, guide.colors, guide.fonts, {})
    readonly property var areaImages: ({})
    property bool watching: false
    property string screen: "library"
    property var libDetail: null
    property int libEpisode: 0
    property var libDetailRec: null
    property var libDetailRecCard: null
    property var recActions: []
    function showTitle(t) { return t || "" }
    function posterFor() { return "" }
    function libResumeAt() { return 0 }
    function libFinished() { return false }
    function libProgress() { return 0 }
    function inLibraryList() { return false }
    function clock() { return "12:00 PM" }
    function dayTime() { return "Today 12:00 PM" }
    function recReason() { return "" }
    function libPlay() {}
    function recAct() {}
  }

  DetailBox {
    id: box
    anchors.fill: parent
    guide: guide
  }

  TestCase {
    name: "DetailBoxNullGuard"
    when: windowShown

    function test_open_and_close_cards_without_typeerror() {
      failOnWarning(/TypeError/)
      var movie = { id: "m1", kind: "movie", title: "Big Buck Bunny", sub: "2008",
                    entry: { subtitle: "Short film", description: "A giant rabbit." } }
      var series = { id: "s1", kind: "series", title: "My Series", sub: "2 episodes",
                     episodes: [{ id: "e1", season: 1, episode: 1, title: "Pilot", description: "First" },
                                { id: "e2", season: 1, episode: 2, title: "Second", description: "Next" }] }
      var rec = { id: "r1", kind: "recording", title: "Evening News", sub: "CH 4" }

      // Open movie, switch directly to series, close, open recording, close
      guide.libDetail = movie
      wait(0)
      compare(box.visible, true)
      compare(box.shown.title, "Big Buck Bunny")

      guide.libDetail = null
      wait(0)
      compare(box.visible, false)

      guide.libDetail = series
      wait(0)
      compare(box.series, true)
      compare(box.episode.title, "Pilot")

      guide.libDetail = null
      wait(0)
      compare(box.series, false)

      guide.libDetailRec = { id: "r1", state: "done", kind: "iptv" }
      guide.libDetailRecCard = rec
      guide.libDetail = rec
      wait(0)
      compare(box.recording, true)
      compare(box.shown.title, "Evening News")

      guide.libDetail = null
      guide.libDetailRec = null
      guide.libDetailRecCard = null
      wait(0)
      compare(box.visible, false)
    }
  }
}
