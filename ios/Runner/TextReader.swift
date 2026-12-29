import Foundation
import ImageIO
import Vision

/// Reads the text on a dashboard or a receipt with Apple's Vision, on the phone.
/// Gives what DashboardReader.kt gives on Android. Slow: not for the main thread.
enum TextReader {
  struct NotAPhoto: LocalizedError {
    var errorDescription: String? { "Not a photo" }
  }

  /// Sharp enough for a receipt's small print.
  private static let longSide = 4000

  /// Each piece of text with how sure Vision is and its place, as fractions of the photo. Also its
  /// corners in pixels, clockwise from the top left, which show how far the photo is tilted.
  static func read(_ path: String) throws -> [[String: Any]] {
    let photo = try uprightPhoto(path)
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.recognitionLanguages = ["en-US"]
    // It would turn numbers and codes into words.
    request.usesLanguageCorrection = false
    // Otherwise text under 1/32 of the photo's height may be skipped.
    request.minimumTextHeight = 0
    try VNImageRequestHandler(cgImage: photo).perform([request])

    let width = Double(photo.width)
    let height = Double(photo.height)
    return (request.results ?? []).compactMap { found in
      guard let best = found.topCandidates(1).first else { return nil }
      // Vision measures up from the bottom; the app measures down from the top.
      let corners = [found.topLeft, found.topRight, found.bottomRight, found.bottomLeft]
        .map { (x: Double($0.x), y: 1 - Double($0.y)) }
      let xs = corners.map { min(max($0.x, 0), 1) }
      let ys = corners.map { min(max($0.y, 0), 1) }
      return [
        "text": best.string,
        "sure": Double(best.confidence),
        "corners": corners.flatMap { [$0.x * width, $0.y * height] },
        "left": xs.min()!,
        "top": ys.min()!,
        "right": xs.max()!,
        "bottom": ys.max()!,
      ]
    }
  }

  /// The photo at `path` the right way up, its long side at most `longSide`.
  private static func uprightPhoto(_ path: String) throws -> CGImage {
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: longSide,
    ]
    guard
      let file = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
      let photo = CGImageSourceCreateThumbnailAtIndex(file, 0, options as CFDictionary)
    else { throw NotAPhoto() }
    return photo
  }
}
