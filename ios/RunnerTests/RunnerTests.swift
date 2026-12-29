import ImageIO
import Testing
import UIKit

@testable import Runner

struct TextReaderTests {
  private let size = CGSize(width: 1200, height: 1600)

  /// A receipt with its labels on the left and its values on the right.
  private func receipt() -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: size, format: format).image { page in
      UIColor.white.setFill()
      page.fill(CGRect(origin: .zero, size: size))
      let font = UIFont.monospacedSystemFont(ofSize: 44, weight: .regular)
      for (y, label, value) in [(300, "Litres", "24.39"), (700, "Price", "2.05"), (1100, "Total", "50.00")] {
        (label as NSString).draw(at: CGPoint(x: 100, y: y), withAttributes: [.font: font])
        (value as NSString).draw(at: CGPoint(x: 850, y: y), withAttributes: [.font: font])
      }
    }
  }

  private func saved(_ image: UIImage, orientation: CGImagePropertyOrientation) throws -> String {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID()).jpg")
    let file = try #require(
      CGImageDestinationCreateWithURL(url as CFURL, "public.jpeg" as CFString, 1, nil))
    let how = [kCGImagePropertyOrientation: orientation.rawValue] as CFDictionary
    CGImageDestinationAddImage(file, try #require(image.cgImage), how)
    #expect(CGImageDestinationFinalize(file))
    return url.path
  }

  private func check(_ found: [[String: Any]]) throws {
    func piece(_ text: String) throws -> [String: Any] {
      try #require(found.first { ($0["text"] as? String)?.contains(text) == true }, "no \(text)")
    }
    let litres = try piece("24.39")
    let total = try piece("50.00")
    let corners = try #require(litres["corners"] as? [Double])
    #expect(corners.count == 8)
    #expect(abs(corners[1] - 300) < 40)
    #expect(corners[0] < corners[2] && corners[1] < corners[7])
    #expect(try #require(litres["bottom"] as? Double) < #require(total["top"] as? Double))
    #expect(try #require(litres["right"] as? Double) <= 1)
  }

  @Test func readsAReceiptFromTheTopDown() throws {
    try check(TextReader.read(saved(receipt(), orientation: .up)))
  }

  /// Phones store an upright photo sideways, with a note to turn it.
  @Test func turnsASidewaysPhoto() throws {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let lying = CGSize(width: size.height, height: size.width)
    let sideways = UIGraphicsImageRenderer(size: lying, format: format).image { page in
      page.cgContext.translateBy(x: 0, y: lying.height)
      page.cgContext.rotate(by: -.pi / 2)
      receipt().draw(at: .zero)
    }
    try check(TextReader.read(saved(sideways, orientation: .right)))
  }

  @Test func saysWhenItIsNotAPhoto() {
    #expect(throws: TextReader.NotAPhoto.self) { try TextReader.read("/nowhere.jpg") }
  }
}
