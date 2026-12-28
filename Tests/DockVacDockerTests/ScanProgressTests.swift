import DockVacCore
import DockVacDocker
import Foundation
import XCTest

final class ScanProgressTests: XCTestCase {
  func testSharedImageLayersCountOnceWhenImagesArrive() {
    let images = ["a", "b"].map {
      DockerImage(
        id: $0, repoTags: [], repoDigests: [], created: nil, sizeBytes: 100,
        sharedSizeBytes: 40, containerCount: 0)
    }
    var usage = DockerDiskUsage(images: images)
    func bytesFound() -> UInt64 {
      ScanProgress(stage: .volumes, completedStages: 2, partial: usage, startedAt: Date())
        .bytesFound
    }

    XCTAssertEqual(bytesFound(), 120, "without LayersSize only unique bytes are known")
    usage.layersSizeBytes = 160
    XCTAssertEqual(bytesFound(), 160)
    XCTAssertEqual(bytesFound(), UsageAnalyzer.analyze(usage).totalAttributedBytes)
    usage.layersSizeBytes = 50
    XCTAssertEqual(bytesFound(), 120, "a low estimate cannot erase known unique bytes")
    usage.images = []
    XCTAssertEqual(bytesFound(), 0, "the report has no shared tile without images")
  }
}
