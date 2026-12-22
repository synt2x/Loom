import XCTest
@testable import LoomGame

final class SpritePauseTests: XCTestCase {
    private func sheet() -> LoomSpriteSheet {
        let clip = LoomSpriteClip(name: "walk", frames: [4, 5], fps: 10,
                                  events: [LoomSpriteEvent(frame: 1, name: "step")])
        return LoomSpriteSheet(image: "walk", frameWidth: 8, frameHeight: 8, columns: 2, clips: [clip])
    }

    func testZeroAndNegativeSpeedDoNotAdvanceOrFireEvents() {
        let sheet = sheet()
        for speed in [Float(0), -1] {
            var animator = LoomSpriteAnimator()
            animator.seek((0.1 as Double).nextDown, sheet: sheet)
            animator.speed = speed
            let before = animator
            var events = 0
            let moved = animator.advance(1.0 / 60, sheet: sheet, event: { _, _ in events += 1 }, ended: { _ in })
            XCTAssertFalse(moved)
            XCTAssertEqual(events, 0)
            XCTAssertEqual(animator, before)
        }
    }

    func testZeroSpeedKeepsPendingTimeAfterBudgetExhaustion() {
        let sheet = sheet()
        var animator = LoomSpriteAnimator()
        animator.advance(100, sheet: sheet, event: { _, _ in }, ended: { _ in })
        let pending = animator.time
        XCTAssertGreaterThan(pending, 0)
        animator.speed = 0
        XCTAssertFalse(animator.advance(1.0 / 60, sheet: sheet, event: { _, _ in }, ended: { _ in }))
        XCTAssertEqual(animator.time, pending)
    }
}
