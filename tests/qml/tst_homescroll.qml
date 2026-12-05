import QtQuick
import QtTest
import "../../ui"
import "../../Look.js" as Look

// Scrolling and clicking cards in HomeScreen and CardRows:
// 1. Model refreshes keep the scrolled vertical and horizontal positions (no snap back to top/left).
// 2. Clicking and double-clicking a scrolled-to card does not slide the card out from under the pointer.
// 3. Clicking or double-clicking a card's title/subtitle caption works like clicking its picture.
// 4. Moving the cursor with keys afterward resumes ApplyRange scrolling.
// Run: QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/qml/tst_homescroll.qml
Item {
  id: root
  width: 1280
  height: 720

  readonly property var retro: ({ text: "#f2f4ff", textDim: "#9fb0f0", accent: "#ffd23f", timeline: "#ff4d4d", cell: "#1b3591", cellBorder: "#3b5bd1", channelCell: "#0f2470", selected: "#ffd23f", selectedText: "#141414", header: "#ffd23f", headerText: "#141414", band: "#030a2b", bandText: "#ffd23f", infoPanel: "#40000000", preview: "#000000", alert: "#ff4d4d", bgTop: "#071447", bgBottom: "#030a2b", ltBg: "#eb081447", ltBorder: "#3b5bd1", ltNumber: "#ffd23f", ltChannel: "#9fb0f0", ltTitle: "#f2f4ff", ltProgress: "#ffd23f", ltTrack: "#1b3591", ltClock: "#f2f4ff", ltTime: "#ffd23f", cardBackdrop: "#d1000000", cardName: "#ffd23f", cardStatus: "#9fb0f0", cardFrame: "#3b5bd1", boxBg: "#071447", boxBorder: "#ffd23f", scrim: "#bf030a2b", keyFace: "#e4e9ff", keyText: "#0b1550", keyEdge: "#46559a", miniBar: "#eb030a2b" })

  function makeCards(prefix, kind, tick) {
    var arr = []
    for (var i = 0; i < 12; i++) {
      arr.push({ id: prefix + ":" + i, kind: kind, shape: "wide", r: i,
                 title: i === 8 ? "NBC Nightly News" : "Show " + i,
                 sub: i === 8 ? "CH 9 · NBC News · 15 min left" : "CH " + (i + 1),
                 poster: "", videoId: "", logo: "", live: false, progress: 0.25 + (tick % 10) * 0.02 })
    }
    return arr
  }
  function makeHomeRows(tick) {
    return [
      { key: "doors:", type: "doors", title: "Tiles", shape: "tile", size: 1,
        cards: [{ id: "door:tv", kind: "door", door: "tv", title: "Live TV", sub: "165 channels" },
                { id: "door:movies", kind: "door", door: "movies", title: "Movies", sub: "0" }] },
      { key: "apps:", type: "apps", title: "Your apps", shape: "thumb", size: 1,
        cards: [{ id: "app:a", kind: "app", appId: "a", title: "Peacock", sub: "Uber TV", color: "#16161d", poster: "", from: "catalog" }] },
      { key: "onNow:", type: "onNow", title: "On now", shape: "thumb", size: 1, cards: makeCards("onNow", "channel", tick) },
      { key: "latest:", type: "latest", title: "New on your channels", shape: "thumb", size: 1, cards: makeCards("latest", "youtube", tick) },
      { key: "soon:", type: "soon", title: "Starting soon", shape: "thumb", size: 1, cards: makeCards("soon", "channel", tick) }
    ]
  }
  function makeCardRows(tick) {
    return [
      { key: "r0", title: "Channels", shape: "thumb", cards: makeCards("c0", "channel", tick) },
      { key: "r1", title: "On now", shape: "thumb", cards: makeCards("c1", "channel", tick) },
      { key: "r2", title: "Later today", shape: "thumb", cards: makeCards("c2", "channel", tick) },
      { key: "r3", title: "Videos", shape: "thumb", cards: makeCards("c3", "youtube", tick) },
      { key: "r4", title: "Movies", shape: "thumb", cards: makeCards("c4", "movie", tick) },
      { key: "r5", title: "More", shape: "thumb", cards: makeCards("c5", "youtube", tick) }
    ]
  }

  QtObject {
    id: guide
    property string lastInput: "pointer"
    function noteInput(kind) { lastInput = kind }
    function keyFirst(event) { return false }
    property bool touchMode: false
    property real fingerPx: 48
    property string screenFit: "expanded"
    property string railShows: "always"
    function isFinger(mouse) { return false }
    property real u: 12
    readonly property var colors: root.retro
    readonly property var fonts: ({ body: "Sans", display: "Sans", mono: "Monospace" })
    readonly property var look: Look.resolve({}, {}, guide.colors, guide.fonts, {})
    readonly property var layout: Look.effectiveLayout({}, {})
    readonly property color ink: colors.text
    readonly property color dimInk: colors.textDim
    readonly property color cellEdge: colors.cellBorder
    readonly property var apps: ({ record: function() { return null } })
    readonly property string homeTop: "selected"
    readonly property var homeHero: ({ kicker: "Welcome", title: "Your TV", meta: "", progress: 0 })
    readonly property var homeLastChannel: ({ kicker: "", title: "", meta: "", progress: 0 })
    property var homeBackground: ({ mode: "none", image: "", dim: 0.6 })
    readonly property string homeBackdrop: ""
    readonly property var homeCard: {
      var s = homeView[homeRow]
      if (!s) return null
      return s.cards[Math.min(s.cards.length - 1, homeCols[s.key] || 0)] || null
    }
    property int tick: 1
    property real now: 1000
    readonly property var homeView: root.makeHomeRows(tick)
    property int homeRow: 0
    property var homeCols: ({})
    property bool remoteEnabled: false
    property var remoteDevices: []
    property real fetchedAt: 0
    property bool showKeyHints: true
    property bool windowed: false
    property bool homeEditing: false
    property bool homeAdding: false
    property int homeOptions: -1
    property bool homeRenaming: false
    property string homeRenameStart: ""
    property var homePanelRows: []
    property int homeCursor: 0
    property var homeSections: []
    property var homeTiles: []
    property string homePictureNote: ""
    property var areaImages: ({})
    readonly property var appHome: ({ pictureBroken: function() {}, pictureDrawn: function() {} })
    function clock(t) { return "11:25 PM" }
    function showTitle(t) { return t }
    function posterFor(entry) { return "" }
    function libProgress(id) { return 0 }
    function libFinished(id) { return false }
    function inLibraryList(id) { return false }
    property var openedCards: []
    function homeOpen() { openedCards = openedCards.concat([homeCard ? homeCard.id : "null"]) }
  }

  HomeScreen { id: home; anchors.fill: parent; guide: guide; visible: root.mode === "home" }

  property string mode: "home"
  property int crRow: 0
  property var crCols: ({})
  property var crOpened: []
  CardRows {
    id: cardRows
    anchors.fill: parent
    guide: guide
    visible: root.mode === "cards"
    rows: root.makeCardRows(guide.tick)
    rowIndex: root.crRow
    cols: root.crCols
    onSelect: function(r, c) {
      root.crRow = r
      var m = {}
      for (var k in root.crCols) m[k] = root.crCols[k]
      m[cardRows.rows[r].key] = c
      root.crCols = m
    }
    onOpen: function(r, c) { select(r, c); root.crOpened = root.crOpened.concat([cardRows.rows[r].cards[c].id]) }
  }

  TestCase {
    name: "HomeScrollAndClick"
    when: windowShown

    function findSections() {
      for (var i = 0; i < home.children.length; i++) {
        var c = home.children[i]
        if (c && c.count === 5 && c.contentY !== undefined) return c
      }
      return null
    }
    function findCards(secItem) {
      for (var i = 0; i < secItem.children.length; i++) {
        var c = secItem.children[i]
        if (c && c.orientation === ListView.Horizontal) return c
      }
      return null
    }

    function init() {
      root.mode = "home"
      guide.openedCards = []
      guide.homeRow = 0
      guide.homeCols = {}
      root.crRow = 0
      root.crCols = {}
      root.crOpened = []
      wait(50)
    }

    function test_home_refresh_keeps_scroll() {
      var sections = findSections()
      verify(sections !== null)
      sections.contentY = 300
      wait(40)
      var row2 = sections.itemAtIndex(2)
      verify(row2 !== null)
      var cards = findCards(row2)
      verify(cards !== null)
      cards.contentX = 650
      wait(40)
      var yBefore = sections.contentY
      var xBefore = cards.contentX
      verify(yBefore >= 290, "scrolled vertically: " + yBefore)
      verify(xBefore >= 600, "scrolled horizontally: " + xBefore)

      // homeView updates (e.g. minute tick / listing update)
      guide.tick += 1
      wait(100)
      verify(Math.abs(sections.contentY - yBefore) < 2, "vertical scroll kept across refresh: " + sections.contentY + " vs " + yBefore)
      row2 = sections.itemAtIndex(2)
      verify(row2 !== null)
      cards = findCards(row2)
      verify(cards !== null)
      verify(Math.abs(cards.contentX - xBefore) < 2, "horizontal scroll kept across refresh: " + cards.contentX + " vs " + xBefore)
    }

    function test_home_double_click_scrolled_card_opens() {
      var sections = findSections()
      verify(sections !== null)
      sections.contentY = 230
      wait(40)
      var row2 = sections.itemAtIndex(2)
      verify(row2 !== null)
      var cards = findCards(row2)
      verify(cards !== null)
      cards.contentX = 650
      wait(40)
      var card8 = cards.itemAtIndex(8)
      verify(card8 !== null, "card 8 (NBC News) visible")
      var yBefore = sections.contentY
      var xBefore = cards.contentX
      var pt = card8.mapToItem(root, card8.width / 2, 40)

      mouseDoubleClickSequence(root, pt.x, pt.y)
      wait(150)
      compare(guide.homeRow, 2, "selected row 2")
      compare(guide.homeCols["onNow:"], 8, "selected card 8")
      compare(guide.openedCards, ["onNow:8"], "double-click opened NBC News instead of sliding away")
      verify(Math.abs(sections.contentY - yBefore) < 2, "sections stayed put: " + sections.contentY + " vs " + yBefore)
      verify(Math.abs(cards.contentX - xBefore) < 2, "cards stayed put: " + cards.contentX + " vs " + xBefore)

      // keyboard navigation afterward resumes ApplyRange
      guide.homeRow = 0
      wait(300)
      verify(sections.contentY < 10, "keyboard move back to row 0 scrolled back to top: " + sections.contentY)
    }

    function test_home_caption_click_and_double_click() {
      var sections = findSections()
      verify(sections !== null)
      sections.contentY = 300
      wait(40)
      var row2 = sections.itemAtIndex(2)
      var cards = findCards(row2)
      cards.contentX = 650
      wait(40)
      var card8 = cards.itemAtIndex(8)
      verify(card8 !== null)
      var ptCap = card8.mapToItem(root, card8.width / 2, card8.height - 10)

      mouseDoubleClickSequence(root, ptCap.x, ptCap.y)
      wait(150)
      compare(guide.homeRow, 2, "caption click selected row 2")
      compare(guide.homeCols["onNow:"], 8, "caption click selected card 8")
      compare(guide.openedCards, ["onNow:8"], "caption double-click opened card 8")
    }

    function test_cardrows_refresh_and_double_click() {
      root.mode = "cards"
      wait(50)
      cardRows.contentY = 260
      wait(40)
      var row2 = cardRows.itemAtIndex(2)
      verify(row2 !== null)
      var cards = findCards(row2)
      verify(cards !== null)
      cards.contentX = 650
      wait(40)
      var yBefore = cardRows.contentY
      var xBefore = cards.contentX

      // refresh keeps scroll
      guide.tick += 1
      wait(100)
      verify(Math.abs(cardRows.contentY - yBefore) < 2, "CardRows vertical scroll kept: " + cardRows.contentY + " vs " + yBefore)
      row2 = cardRows.itemAtIndex(2)
      cards = findCards(row2)
      verify(Math.abs(cards.contentX - xBefore) < 2, "CardRows horizontal scroll kept: " + cards.contentX + " vs " + xBefore)

      // double-clicking scrolled card (and caption) opens it without sliding away
      var card8 = cards.itemAtIndex(8)
      verify(card8 !== null)
      var ptCap = card8.mapToItem(root, card8.width / 2, card8.height - 10)
      mouseDoubleClickSequence(root, ptCap.x, ptCap.y)
      wait(150)
      compare(root.crRow, 2)
      compare(root.crCols["r2"], 8)
      compare(root.crOpened, ["c2:8"], "CardRows double-click on scrolled caption opened c2:8")
    }
  }
}
