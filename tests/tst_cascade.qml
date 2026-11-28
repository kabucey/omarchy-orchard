import QtQuick
import QtTest
import "../Logic.js" as Logic

// Where a cascaded card's text must stop so a card drawn over it never
// slices through a title.
//
//   QT_QPA_PLATFORM=offscreen QML_XHR_ALLOW_FILE_READ=1 /usr/lib/qt6/bin/qmltestrunner -input tests/tst_cascade.qml
TestCase {
  name: "Cascade"

  function blk(from, to, lane, lanes) {
    return { startMinute: from, endMinute: to, lane: lane, lanes: lanes }
  }

  function test_single_event_keeps_full_width() {
    var a = blk(540, 600, 0, 1)
    compare(Logic.coveredFrom(a, [a], 200, 4), 200)
  }

  function test_front_lane_text_stops_where_next_lane_starts() {
    var a = blk(540, 660, 0, 2), b = blk(570, 630, 1, 2)
    var blocks = [a, b]
    var col = Logic.blockColumn(b, 200, 4)
    compare(Logic.coveredFrom(a, blocks, 200, 4), col.x)
    // The covering card itself has nothing over it.
    compare(Logic.coveredFrom(b, blocks, 200, 4), col.width)
  }

  function test_later_event_outside_the_time_range_does_not_shrink() {
    var a = blk(540, 600, 0, 2), b = blk(600, 660, 1, 2)
    var full = Logic.blockColumn(a, 200, 4).width
    compare(Logic.coveredFrom(a, [a, b], 200, 4), full)
  }

  function test_earlier_drawn_block_does_not_limit() {
    var a = blk(540, 660, 0, 2), b = blk(570, 630, 1, 2)
    // b drawn first: it sits underneath a, so a's text is not covered.
    compare(Logic.coveredFrom(a, [b, a], 200, 4),
            Logic.blockColumn(a, 200, 4).width)
  }

  function test_three_lanes_stop_at_the_nearest_cover() {
    var a = blk(540, 720, 0, 3), b = blk(560, 700, 1, 3), c = blk(580, 690, 2, 3)
    var blocks = [a, b, c]
    var bx = Logic.blockColumn(b, 200, 4).x
    var cx = Logic.blockColumn(c, 200, 4).x
    compare(Logic.coveredFrom(a, blocks, 200, 4), bx)
    compare(Logic.coveredFrom(b, blocks, 200, 4), cx - bx)
    verify(bx < cx)
  }
}
